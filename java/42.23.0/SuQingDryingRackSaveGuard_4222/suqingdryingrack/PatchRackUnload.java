package suqingdryingrack;

import me.zed_0xff.zombie_buddy.Patch;
import zombie.entity.GameEntity;

@Patch(className = "zombie.entity.GameEntityManager", methodName = "UnregisterEntity", strictMatch = true)
public final class PatchRackUnload {
    @Patch.OnEnter
    public static void enter(@Patch.Argument(0) GameEntity entity, @Patch.Argument(1) boolean offload) {
        try {
            RackCapture.beforeUnload(entity, offload);
        } catch (RuntimeException | LinkageError failure) {
            RackCapture.captureFailed(failure);
        }
    }
}
