package suqingdryingrack;

import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import java.util.HashMap;
import java.util.Map;
import java.util.zip.CRC32;

final class NativeRackFormat {
    private static final int CHUNK_HEADER = 17;
    private static final int WORLD_VERSION = zombie.iso.IsoWorld.WorldVersion;
    private static final int META_HEADER = 22;
    private static final int META_TAG = 17;
    private static final int SCRIPT = 9;
    private static final int UI_CONFIG = 11;
    private static final int RESOURCES = 18;
    private static final int DRYING_CRAFT = 22;

    private NativeRackFormat() {}

    static boolean validChunk(byte[] bytes) {
        if (bytes.length < CHUNK_HEADER) return false;
        ByteBuffer header = ByteBuffer.wrap(bytes);
        header.get();
        if (header.getInt() != WORLD_VERSION || header.getInt() != bytes.length) return false;
        CRC32 crc = new CRC32();
        crc.update(bytes, CHUNK_HEADER, bytes.length - CHUNK_HEADER);
        return crc.getValue() == header.getLong();
    }

    static byte[] binding(long entityId) {
        return ByteBuffer.allocate(15).put((byte) 1).putInt(10).putShort((short) META_TAG).putLong(entityId).array();
    }

    static int uniqueOffset(byte[] bytes, byte[] pattern) {
        int found = -1;
        for (int i = 0; i <= bytes.length - pattern.length; i++) {
            if (bytes[i] == pattern[0] && Arrays.equals(bytes, i, i + pattern.length, pattern, 0, pattern.length)) {
                if (found >= 0) return -1;
                found = i;
            }
        }
        return found;
    }

    static Map<Integer, byte[]> components(ByteBuffer input) throws IOException {
        int count = Byte.toUnsignedInt(input.get());
        Map<Integer, byte[]> parts = new HashMap<>(count);
        for (int i = 0; i < count; i++) {
            int length = input.getInt();
            if (length < Short.BYTES || length > input.remaining()) throw new IOException("Invalid component length");
            int id = Short.toUnsignedInt(input.getShort());
            byte[] data = new byte[length - Short.BYTES];
            input.get(data);
            if (parts.put(id, data) != null) throw new IOException("Repeated component " + id);
        }
        return parts;
    }

    static byte[] findMeta(byte[] file, RackIdentity rack, byte[] expectedComponents) throws IOException {
        ByteBuffer input = ByteBuffer.wrap(file);
        int count = input.getInt();
        if (count < 0 || count > input.remaining() / (META_HEADER + 1)) throw new IOException("Invalid entity count");
        byte[] result = null;
        boolean seen = false;
        for (int i = 0; i < count; i++) {
            int start = input.position();
            long id = input.getLong();
            int entityType = Byte.toUnsignedInt(input.get());
            float x = input.getFloat(), y = input.getFloat(), z = input.getFloat();
            int outside = Byte.toUnsignedInt(input.get());
            if (outside > 1) throw new IOException("Invalid outside flag");
            if (id != rack.id()) {
                skipComponents(input);
                continue;
            }
            if (seen) throw new IOException("Duplicated meta entity");
            seen = true;
            Map<Integer, byte[]> parts = components(input);
            if (expectedComponents == null) {
                result = Arrays.copyOfRange(file, start, input.position());
                continue;
            }
            if (entityType != 1 || x != rack.x() || y != rack.y() || z != rack.z()) continue;
            if (!healthy(parts, rack.script())) continue;
            Map<Integer, byte[]> expected = components(ByteBuffer.wrap(expectedComponents));
            // Only a live SpriteConfig-first snapshot and a native
            // script-first record can have a different master bit.
            boolean offloadOrder = expectedComponents.length > 6 && expectedComponents[0] == 8
                    && ByteBuffer.wrap(expectedComponents).getShort(5) == 3
                    && input.get(start + META_HEADER) == 8 && input.getShort(start + META_HEADER + 5) == SCRIPT;
            if (sameComponents(expected, parts, offloadOrder)) result = Arrays.copyOfRange(file, start, input.position());
        }
        if (input.hasRemaining()) throw new IOException("Trailing entity data");
        return result;
    }

    private static void skipComponents(ByteBuffer input) throws IOException {
        int count = Byte.toUnsignedInt(input.get());
        for (int i = 0; i < count; i++) {
            int length = input.getInt();
            if (length < Short.BYTES || length > input.remaining()) throw new IOException("Invalid component length");
            input.position(input.position() + length);
        }
    }

    static boolean healthy(Map<Integer, byte[]> parts, String script) {
        byte[] name = parts.get(SCRIPT);
        byte[] expected = script.getBytes(StandardCharsets.UTF_8);
        return name != null && uniqueOffset(name, expected) >= 0 && parts.containsKey(UI_CONFIG)
            && parts.containsKey(RESOURCES) && parts.containsKey(DRYING_CRAFT) && !parts.containsKey(META_TAG);
    }

    private static boolean sameComponents(Map<Integer, byte[]> expected, Map<Integer, byte[]> actual, boolean offloadOrder) {
        if (!expected.keySet().equals(actual.keySet())) return false;
        for (var entry : expected.entrySet()) {
            byte[] live = entry.getValue();
            byte[] detached = actual.get(entry.getKey());
            if (Arrays.equals(live, detached)) continue;
            // B42.23 writes SpriteConfig.isMultiSquareMaster() last. An
            // unloaded MetaEntity has no tile. Only the 1 -> 0 transition
            // is allowed, with the same dictionary entry, version and all
            // other component bytes. The ID, position and binding were
            // checked independently. Never modify either payload.
            if (!offloadOrder || entry.getKey() != 3 || live.length != 13 || detached.length != 13
                    || live[0] != 1 || live[1] != 1 || live[12] != 1 || detached[12] != 0
                    || !Arrays.equals(live, 0, 12, detached, 0, 12)) return false;
        }
        return true;
    }
}
