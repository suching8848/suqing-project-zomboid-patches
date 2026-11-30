package suqingdryingrack;

import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;
import java.util.List;
import java.util.zip.CRC32;

public final class RackJournalAudit {
    private static int checks;

    public static void main(String[] args) throws Exception {
        Path healthy = Path.of(args[0]);
        Path interrupted = Path.of(args[1]);
        Path current = Path.of(args[2]);
        Path sandbox = Path.of(args[3]);
        List<RackIdentity> racks = List.of(
            new RackIdentity(3299117830339L, 4291, 8895, 0, 0, "Base.DryingRackSmall", "crafted_05_74"),
            new RackIdentity(2199606268101L, 4293, 8896, 0, 0, "Base.DryingRackLarge", "crafted_05_80"),
            new RackIdentity(3299117830344L, 4296, 8895, 0, 0, "Base.DryingRackMedium", "crafted_05_108"));
        byte[] baseline = Files.readAllBytes(healthy.resolve("entity_data.bin"));
        for (RackIdentity rack : racks) {
            byte[] nativeMeta = NativeRackFormat.findMeta(baseline, rack, null);
            check(nativeMeta != null, rack.script() + " native record located");
            byte[] components = Arrays.copyOfRange(nativeMeta, 22, nativeMeta.length);
            byte[] reordered = reverseBlocks(components);
            RackSnapshot healthySnapshot = offload(healthy, rack, reordered);
            VerifiedSnapshot verified = RackJournal.inspect(healthySnapshot);
            check(verified != null && Arrays.equals(verified.metaRecord(), nativeMeta),
                rack.script() + " verified with reordered native components and exact matching tag");
            check(RackJournal.inspect(offload(interrupted, rack, components)) == null, "pre-REAP torn write rejected");
            check(RackJournal.inspect(offload(current, rack, components)) == null, "current lost record rejected");
            var wrong = new RackIdentity(rack.id(), rack.x() + 1, rack.y(), rack.z(), rack.index(), rack.script(), rack.sprite());
            check(NativeRackFormat.findMeta(baseline, wrong, components) == null, "mismatched coordinates rejected");
            var altered = components.clone();
            altered[altered.length - 1] ^= 1;
            check(NativeRackFormat.findMeta(baseline, rack, altered) == null, "changed saved component rejected");
        }

        RackIdentity rack = racks.get(0);
        RackSnapshot reference = offload(healthy, rack, null);
        byte[] sourceChunk = Files.readAllBytes(reference.chunkFile());
        byte[] components = Arrays.copyOfRange(NativeRackFormat.findMeta(baseline, rack, null), 22,
            NativeRackFormat.findMeta(baseline, rack, null).length);
        RackSnapshot test = offload(sandbox, rack, components);
        Files.createDirectories(test.chunkFile().getParent());
        Files.write(test.chunkFile(), sourceChunk);
        Files.write(sandbox.resolve("entity_data.bin"), baseline);

        RackJournal.submit(test);
        Path directory = sandbox.resolve(RackJournal.DIRECTORY);
        Path committed = directory.resolve(rack.filename() + ".offload.verified");
        await(committed);
        byte[] previous = Files.readAllBytes(committed);
        check(ByteBuffer.wrap(previous).getInt() == 0x53515247, "atomic verified record written");

        Files.write(sandbox.resolve("entity_data.bin"), new byte[4]);
        RackJournal.submit(offload(sandbox, rack, components));
        Thread.sleep(1500);
        check(Arrays.equals(previous, Files.readAllBytes(committed)), "one-sided write preserved previous verified record");
        check(Files.isRegularFile(directory.resolve(rack.filename() + ".offload.candidate")), "unverified data remains a candidate");

        byte[] inlineBytes = sourceChunk.clone();
        int marker = NativeRackFormat.uniqueOffset(inlineBytes, NativeRackFormat.binding(rack.id()));
        inlineBytes[marker] = 0;
        CRC32 crc = new CRC32();
        crc.update(inlineBytes, 17, inlineBytes.length - 17);
        ByteBuffer.wrap(inlineBytes).putLong(9, crc.getValue());
        Files.write(test.chunkFile(), inlineBytes);
        RackSnapshot inline = new RackSnapshot(sandbox, rack, System.currentTimeMillis(), new byte[] {1, 2},
            RackJournal.digest(inlineBytes), null);
        check(RackJournal.inspect(inline) != null, "inline evidence verified with exact chunk fingerprint and no meta record");
        Files.write(sandbox.resolve("entity_data.bin"), baseline);
        check(RackJournal.inspect(inline) == null, "inline evidence rejected while detached record still exists");
        check(RackJournal.inspect(test) == null, "meta-only write rejected when the new chunk binding is absent");
        Files.write(test.chunkFile(), sourceChunk);
        RackJournal.submit(offload(sandbox, rack, components));
        awaitReplacement(committed, previous);
        check(!Arrays.equals(previous, Files.readAllBytes(committed)), "verified record can be atomically replaced after both writes match");
        Files.write(test.chunkFile(), inlineBytes);
        inlineBytes[19] ^= 1;
        Files.write(test.chunkFile(), inlineBytes);
        check(RackJournal.inspect(inline) == null, "invalid chunk CRC rejected");

        var duplicate = new byte[] {1, 2, 3, 1, 2, 3};
        check(NativeRackFormat.uniqueOffset(duplicate, new byte[] {1, 2, 3}) == -1, "ambiguous tag cannot be verified");
        System.out.println("PASS journal and native save fixture checks (" + checks + ")");
    }

    private static byte[] reverseBlocks(byte[] components) {
        ByteBuffer input = ByteBuffer.wrap(components);
        int count = Byte.toUnsignedInt(input.get());
        ByteBuffer output = ByteBuffer.allocate(components.length).put((byte) count);
        byte[][] encoded = new byte[count][];
        for (int i = 0; i < count; i++) {
            int start = input.position();
            int length = input.getInt();
            input.position(input.position() + length);
            encoded[i] = Arrays.copyOfRange(components, start, input.position());
        }
        for (int i = count - 1; i >= 0; i--) output.put(encoded[i]);
        return output.array();
    }

    private static RackSnapshot offload(Path world, RackIdentity rack, byte[] components) {
        return new RackSnapshot(world, rack, System.currentTimeMillis(), null, null, components);
    }

    private static void await(Path path) throws Exception {
        for (int retries = 0; retries < 60; retries++) {
            if (Files.exists(path)) return;
            Thread.sleep(100);
        }
        throw new IOException("Timed out waiting for " + path);
    }

    private static void awaitReplacement(Path path, byte[] previous) throws Exception {
        for (int retries = 0; retries < 60; retries++) {
            if (!Arrays.equals(previous, Files.readAllBytes(path))) return;
            Thread.sleep(100);
        }
        throw new IOException("Timed out waiting for replacement of " + path);
    }

    private static void check(boolean pass, String description) {
        if (!pass) throw new AssertionError(description);
        System.out.println("PASS " + description);
        checks++;
    }
}
