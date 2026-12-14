package suqingdryingrack;

import java.io.BufferedOutputStream;
import java.io.DataOutputStream;
import java.io.IOException;
import java.io.OutputStream;
import java.nio.BufferUnderflowException;
import java.nio.channels.Channels;
import java.nio.channels.FileChannel;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.nio.file.StandardOpenOption;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.Arrays;
import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.ScheduledThreadPoolExecutor;
import java.util.concurrent.Semaphore;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicBoolean;

final class RackJournal {
    static final String DIRECTORY = "suqing-rack-save-guard";
    static final int PAYLOAD_LIMIT = 256 * 1024;
    private static final int CHUNK_LIMIT = 8 * 1024 * 1024;
    private static final int META_LIMIT = 32 * 1024 * 1024;
    private static final int[] CHECK_DELAY_SECONDS = {1, 4, 12, 30, 60};
    private static final int MAX_TRACKED = 128;
    private static final ScheduledThreadPoolExecutor WORKER = new ScheduledThreadPoolExecutor(1, task -> {
        Thread thread = new Thread(task, "SuQingRackSaveGuard");
        thread.setDaemon(true);
        return thread;
    });
    private static final Semaphore QUEUE_SPACE = new Semaphore(MAX_TRACKED);
    private static final AtomicBoolean OVERLOAD_REPORTED = new AtomicBoolean();
    private static final Map<Path, RackSnapshot> PENDING = new HashMap<>();

    private RackJournal() {}

    static void submit(RackSnapshot snapshot) {
        if (!QUEUE_SPACE.tryAcquire()) {
            if (OVERLOAD_REPORTED.compareAndSet(false, true)) System.err.println("[SuQingRackSaveGuard] journal queue is full");
            return;
        }
        WORKER.execute(() -> {
            try {
                Path base = base(snapshot);
                if (PENDING.size() >= MAX_TRACKED && !PENDING.containsKey(base)) {
                    if (OVERLOAD_REPORTED.compareAndSet(false, true)) System.err.println("[SuQingRackSaveGuard] too many pending snapshots");
                    return;
                }
                write(base.resolveSibling(base.getFileName() + ".candidate"), snapshot, null);
                PENDING.put(base, snapshot);
                schedule(base, snapshot, 0);
            } catch (IOException | RuntimeException failure) {
                System.err.println("[SuQingRackSaveGuard] snapshot could not be saved: " + failure);
            } finally {
                QUEUE_SPACE.release();
            }
        });
    }

    private static Path base(RackSnapshot snapshot) {
        String kind = snapshot.inline() ? ".inline" : ".offload";
        return snapshot.world().resolve(DIRECTORY).resolve(snapshot.rack().filename() + kind);
    }

    private static void schedule(Path base, RackSnapshot snapshot, int attempt) {
        WORKER.schedule(() -> {
            if (PENDING.get(base) != snapshot) return;
            try {
                VerifiedSnapshot verified = inspect(snapshot);
                if (verified != null) {
                    write(base.resolveSibling(base.getFileName() + ".verified"), snapshot, verified);
                    PENDING.remove(base, snapshot);
                    return;
                }
            } catch (IOException | BufferUnderflowException | IllegalArgumentException failure) {
                // Native writes can be in progress. Retain the sidecar candidate and retry.
            }
            if (attempt + 1 < CHECK_DELAY_SECONDS.length) {
                schedule(base, snapshot, attempt + 1);
            } else {
                PENDING.remove(base, snapshot);
                System.err.println("[SuQingRackSaveGuard] unverified " + snapshot.rack().script()
                    + " at " + snapshot.rack().filename() + "; retained candidate for manual inspection");
            }
        }, CHECK_DELAY_SECONDS[attempt], TimeUnit.SECONDS);
    }

    static VerifiedSnapshot inspect(RackSnapshot snapshot) throws IOException {
        byte[] chunk = readBounded(snapshot.chunkFile(), CHUNK_LIMIT);
        if (!NativeRackFormat.validChunk(chunk)) return null;
        byte[] hash = digest(chunk);
        byte[] binding = null;
        if (snapshot.inline()) {
            if (!Arrays.equals(hash, snapshot.chunkHash())) return null;
        } else {
            binding = NativeRackFormat.binding(snapshot.rack().id());
            if (NativeRackFormat.uniqueOffset(chunk, binding) < 0) return null;
        }
        Path metaFile = snapshot.world().resolve("entity_data.bin");
        byte[] meta = readBounded(metaFile, META_LIMIT);
        byte[] record = NativeRackFormat.findMeta(meta, snapshot.rack(), snapshot.components());
        if (snapshot.inline() ? record != null : record == null) return null;
        // Observe both files twice to avoid promoting an in-progress write.
        if (!Arrays.equals(chunk, readBounded(snapshot.chunkFile(), CHUNK_LIMIT))
            || !Arrays.equals(meta, readBounded(metaFile, META_LIMIT))) return null;
        return new VerifiedSnapshot(hash, binding, record);
    }

    private static byte[] readBounded(Path path, int limit) throws IOException {
        try (var stream = Files.newInputStream(path)) {
            byte[] bytes = stream.readNBytes(limit + 1);
            if (bytes.length > limit) throw new IOException("File over read limit: " + path.getFileName());
            return bytes;
        }
    }

    static byte[] digest(byte[] bytes) {
        return digest(bytes, 0, bytes.length);
    }

    static byte[] digest(byte[] bytes, int offset, int length) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            digest.update(bytes, offset, length);
            return digest.digest();
        } catch (NoSuchAlgorithmException impossible) {
            throw new IllegalStateException(impossible);
        }
    }

    private static void write(Path target, RackSnapshot snapshot, VerifiedSnapshot checked) throws IOException {
        Files.createDirectories(target.getParent());
        Path temporary = Files.createTempFile(target.getParent(), "rack-", ".partial");
        try {
            RackIdentity rack = snapshot.rack();
            try (FileChannel channel = FileChannel.open(temporary, StandardOpenOption.WRITE);
                 OutputStream bytes = Channels.newOutputStream(channel);
                 DataOutputStream out = new DataOutputStream(new BufferedOutputStream(bytes))) {
                out.writeInt(0x53515247); // SQRG
                out.writeByte(1);
                out.writeLong(snapshot.time());
                out.writeLong(checked == null ? 0 : System.currentTimeMillis());
                out.writeLong(rack.id());
                out.writeInt(rack.x());
                out.writeInt(rack.y());
                out.writeInt(rack.z());
                out.writeInt(rack.index());
                out.writeUTF(rack.script());
                out.writeUTF(rack.sprite());
                out.writeBoolean(snapshot.inline());
                putBytes(out, snapshot.inlineObject());
                putBytes(out, snapshot.components());
                putBytes(out, checked == null ? snapshot.chunkHash() : checked.chunkHash());
                putBytes(out, checked == null ? null : checked.binding());
                putBytes(out, checked == null ? null : checked.metaRecord());
                out.flush();
                channel.force(true);
            }
            Files.move(temporary, target, StandardCopyOption.ATOMIC_MOVE, StandardCopyOption.REPLACE_EXISTING);
        } finally {
            Files.deleteIfExists(temporary);
        }
    }

    private static void putBytes(DataOutputStream out, byte[] bytes) throws IOException {
        out.writeInt(bytes == null ? 0 : bytes.length);
        if (bytes != null) out.write(bytes);
    }
}
