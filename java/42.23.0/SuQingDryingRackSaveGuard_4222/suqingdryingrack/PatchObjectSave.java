package suqingdryingrack;

import java.nio.ByteBuffer;
import me.zed_0xff.zombie_buddy.Patch;
import zombie.iso.IsoObject;

@Patch(className = "zombie.iso.IsoObject", methodName = "save", strictMatch = true)
public final class PatchObjectSave {
    @Patch.OnEnter
    public static void enter(@Patch.This IsoObject object, @Patch.Argument(0) ByteBuffer output,
                             @Patch.Argument(1) boolean detailed) {
        try {
            RackCapture.beginObject(object, output, detailed);
        } catch (RuntimeException | LinkageError failure) {
            RackCapture.captureFailed(failure);
        }
    }

    @Patch.OnExit(onThrowable = Throwable.class, suppress = Exception.class)
    public static void exit(@Patch.This IsoObject object, @Patch.Argument(0) ByteBuffer output,
                            @Patch.Thrown Throwable thrown) {
        RackCapture.endObject(object, output, thrown);
    }
}
