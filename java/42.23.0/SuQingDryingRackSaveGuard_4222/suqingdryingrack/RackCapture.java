package suqingdryingrack;

import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

import zombie.ZomboidFileSystem;
import zombie.entity.ComponentType;
import zombie.entity.GameEntity;
import zombie.entity.meta.MetaTagComponent;
import zombie.iso.IsoChunk;
import zombie.iso.IsoGridSquare;
import zombie.iso.IsoObject;

public final class RackCapture {
    private static final Set<String> SCRIPTS = Set.of("Base.DryingRackSmall", "Base.DryingRackMedium", "Base.DryingRackLarge");
    private static final Set<String> RACK_SPRITES = Set.of(
        "crafted_05_74", "crafted_05_75", "crafted_05_80", "crafted_05_81", "crafted_05_82", "crafted_05_83",
        "crafted_05_84", "crafted_05_85", "crafted_05_86", "crafted_05_87",
        "crafted_05_108", "crafted_05_109", "crafted_05_110", "crafted_05_111");
    private static final int MAX_RACKS_PER_CHUNK = 64;
    private static final ThreadLocal<ChunkCapture> CHUNK = new ThreadLocal<>();
    private static final Set<String> REPORTED = new HashSet<>();
    private static final ThreadLocal<Registration> REGISTERING = new ThreadLocal<>();
    private static final ThreadLocal<ByteBuffer> ENTITY_BUFFER = ThreadLocal.withInitial(
        () -> ByteBuffer.allocate(RackJournal.PAYLOAD_LIMIT));

    private RackCapture() {}

    private record Registration(IsoObject object, long binding) {}
    private record ObjectFrame(IsoObject object, RackIdentity identity, int start) {}
    private record InlineRecord(RackIdentity identity, byte[] bytes) {}

    private static final class ChunkCapture {
        final IsoChunk chunk;
        final List<InlineRecord> records = new ArrayList<>();
        ObjectFrame frame;

        ChunkCapture(IsoChunk chunk) {
            this.chunk = chunk;
        }
    }

    public static void beforeUnload(GameEntity entity, boolean offload) {
        if (!offload || !(entity instanceof IsoObject object)) return;
        RackIdentity identity = identify(object);
        if (identity == null || !Compatibility.enabled()) return;
        ByteBuffer buffer = ENTITY_BUFFER.get();
        buffer.clear();
        try {
            object.saveEntity(buffer);
            byte[] components = copy(buffer, 0, buffer.position());
            if (NativeRackFormat.healthy(NativeRackFormat.components(ByteBuffer.wrap(components)), identity.script())) {
                RackJournal.submit(new RackSnapshot(savePath(), identity, System.currentTimeMillis(), null, null, components));
            }
        } catch (IOException | RuntimeException failure) {
            reportOnce("could not capture unloading rack", identity.filename() + ": " + failure);
        }
    }

    public static void beginChunk(IsoChunk chunk) {
        if (Compatibility.enabled()) CHUNK.set(new ChunkCapture(chunk));
    }

    public static void endChunk(IsoChunk chunk, ByteBuffer output) {
        ChunkCapture state = CHUNK.get();
        CHUNK.remove();
        if (state == null || state.chunk != chunk || output == null || state.records.isEmpty()) return;
        ByteBuffer bytes = output.duplicate();
        bytes.flip();
        byte[] hash;
        if (bytes.hasArray()) {
            hash = hashArray(bytes);
        } else {
            byte[] serialized = new byte[bytes.remaining()];
            bytes.get(serialized);
            hash = RackJournal.digest(serialized);
        }
        Path world = savePath();
        long time = System.currentTimeMillis();
        for (InlineRecord record : state.records) {
            RackJournal.submit(new RackSnapshot(world, record.identity(), time, record.bytes(), hash, null));
        }
    }

    private static byte[] hashArray(ByteBuffer read) {
        return RackJournal.digest(read.array(), read.arrayOffset(), read.remaining());
    }

    public static void beginObject(IsoObject object, ByteBuffer output, boolean detailed) {
        ChunkCapture state = CHUNK.get();
        if (state == null || detailed || state.frame != null || state.records.size() >= MAX_RACKS_PER_CHUNK) return;
        RackIdentity identity = identify(object);
        if (identity != null && identity.chunkX() == state.chunk.wx && identity.chunkY() == state.chunk.wy) {
            state.frame = new ObjectFrame(object, identity, output.position());
        }
    }

    public static void endObject(IsoObject object, ByteBuffer output, Throwable thrown) {
        ChunkCapture state = CHUNK.get();
        if (state == null || state.frame == null || state.frame.object() != object) return;
        ObjectFrame frame = state.frame;
        state.frame = null;
        int length = output.position() - frame.start();
        if (thrown == null && length > 1 && length <= RackJournal.PAYLOAD_LIMIT) {
            state.records.add(new InlineRecord(frame.identity(), copy(output, frame.start(), output.position())));
        }
    }

    public static void beforeRegister(GameEntity entity) {
        if (!(entity instanceof IsoObject object) || !RACK_SPRITES.contains(sprite(object))
            || REGISTERING.get() != null || !Compatibility.enabled()) return;
        MetaTagComponent tag = object.getComponent(ComponentType.MetaTag);
        if (tag != null) REGISTERING.set(new Registration(object, tag.getStoredID()));
    }

    public static void afterRegister(GameEntity entity, Throwable thrown) {
        Registration attempt = REGISTERING.get();
        if (attempt == null || attempt.object() != entity) return;
        REGISTERING.remove();
        IsoObject object = attempt.object();
        IsoGridSquare square = object.getSquare();
        if (thrown == null && square != null && !object.hasComponent(ComponentType.DryingCraftLogic)) {
            reportOnce("rack binding still unresolved after native registration",
                square.getX() + "," + square.getY() + "," + square.getZ() + " / " + sprite(object)
                    + " / entity " + attempt.binding());
        }
    }

    private static RackIdentity identify(IsoObject object) {
        if (!object.hasComponent(ComponentType.DryingCraftLogic) || !object.hasComponent(ComponentType.UiConfig)
            || !object.hasComponent(ComponentType.Resources) || object.hasComponent(ComponentType.MetaTag)) return null;
        var definition = object.getEntityScript();
        if (definition == null || !SCRIPTS.contains(definition.getFullName())) return null;
        IsoGridSquare square = object.getSquare();
        String sprite = sprite(object);
        int index = object.getObjectIndex();
        if (square == null || sprite.isEmpty() || index < 0) return null;
        long id = object.getEntityNetID();
        if (id == -1 || id == Long.MIN_VALUE) return null;
        return new RackIdentity(id, square.getX(), square.getY(), square.getZ(), index, definition.getFullName(), sprite);
    }

    private static String sprite(IsoObject object) {
        var sprite = object.getSprite();
        return sprite == null || sprite.getName() == null ? "" : sprite.getName();
    }

    private static Path savePath() {
        return ZomboidFileSystem.instance.getFileInCurrentSave("entity_data.bin").toPath().toAbsolutePath().normalize().getParent();
    }

    private static byte[] copy(ByteBuffer source, int start, int end) {
        byte[] bytes = new byte[end - start];
        source.duplicate().position(start).limit(end).get(bytes);
        return bytes;
    }

    public static void captureFailed(Throwable failure) {
        reportOnce("capture failed", failure.toString());
    }

    private static synchronized void reportOnce(String reason, String detail) {
        if (REPORTED.size() < 128 && REPORTED.add(reason + detail)) {
            System.err.println("[SuQingRackSaveGuard] " + reason + ": " + detail);
        }
    }
}
