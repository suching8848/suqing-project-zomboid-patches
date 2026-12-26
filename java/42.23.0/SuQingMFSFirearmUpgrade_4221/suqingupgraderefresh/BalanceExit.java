package suqingupgraderefresh;
import me.zed_0xff.zombie_buddy.Patch;
import zombie.inventory.types.HandWeapon;
@Patch(className="gfl2.shared.WeaponBalanceEngine",methodName="applyWeapon")
public final class BalanceExit {
    @Patch.OnExit
    public static void exit(@Patch.Argument(0) HandWeapon item, @Patch.AllArguments Object[] args) {
        if(args.length==5) Main.refreshExit(item);
    }
}
