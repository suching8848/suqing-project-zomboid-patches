package suqingdryingrack;

import me.zed_0xff.zombie_buddy.Patch;
import zombie.entity.GameEntity;

@Patch(className = "zombie.entity.GameEntityManager", methodName = "RegisterEntity", strictMatch = true)
public final class PatchRackRegister {
    @Patch.OnEnter
    public static void enter(@Patch.Argument(0) GameEntity entity) {
        try {
            RackCapture.beforeRegister(entity);
        } catch (RuntimeException | LinkageError failure) {
            RackCapture.captureFailed(failure);
        }
    }

    @Patch.OnExit(onThrowable = Throwable.class, suppress = Exception.class)
    public static void exit(@Patch.Argument(0) GameEntity entity, @Patch.Thrown Throwable thrown) {
        RackCapture.afterRegister(entity, thrown);
    }
}
