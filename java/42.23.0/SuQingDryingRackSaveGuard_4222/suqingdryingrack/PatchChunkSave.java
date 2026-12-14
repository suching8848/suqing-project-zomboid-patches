package suqingdryingrack;

import java.nio.ByteBuffer;
import java.util.zip.CRC32;
import me.zed_0xff.zombie_buddy.Patch;
import zombie.iso.IsoChunk;

@Patch(className = "zombie.iso.IsoChunk", methodName = "Save", strictMatch = true)
public final class PatchChunkSave {
    @Patch.OnEnter
    public static void enter(@Patch.This IsoChunk chunk, @Patch.Argument(0) ByteBuffer output,
                             @Patch.Argument(1) CRC32 crc, @Patch.Argument(2) boolean partial) {
        try {
            RackCapture.beginChunk(chunk);
        } catch (RuntimeException | LinkageError failure) {
            RackCapture.captureFailed(failure);
        }
    }

    @Patch.OnExit(onThrowable = Throwable.class, suppress = Exception.class)
    public static void exit(@Patch.This IsoChunk chunk, @Patch.Return ByteBuffer result) {
        RackCapture.endChunk(chunk, result);
    }
}
