package suqingdryingrack;

import java.nio.file.Path;

record RackIdentity(long id, int x, int y, int z, int index, String script, String sprite) {
    int chunkX() { return Math.floorDiv(x, 8); }
    int chunkY() { return Math.floorDiv(y, 8); }
    String filename() { return x + "_" + y + "_" + z + "_" + index + "_" + Long.toUnsignedString(id); }
}

record RackSnapshot(Path world, RackIdentity rack, long time, byte[] inlineObject, byte[] chunkHash, byte[] components) {
    boolean inline() { return inlineObject != null; }
    Path chunkFile() {
        return world.resolve("map").resolve(Integer.toString(rack.chunkX())).resolve(rack.chunkY() + ".bin");
    }
}

record VerifiedSnapshot(byte[] chunkHash, byte[] binding, byte[] metaRecord) {}
