package suqingfirearmupgradeweight;

import me.zed_0xff.zombie_buddy.Patch;
import se.krka.kahlua.vm.KahluaTable;
import zombie.inventory.types.HandWeapon;
import zombie.network.GameClient;
import zombie.network.GameServer;

@Patch(className = "zombie.inventory.types.HandWeapon", methodName = "getActualWeight", strictMatch = true)
public final class PatchWeight {
    private static final String UPGRADE_KEY = "SuQingMFSFirearmUpgrade";
    private static final double STATE_VERSION = 2.0;
    private static final double MAX_LEVEL = 5.0;

    private PatchWeight() {}

    @Patch.OnExit
    public static void exit(@Patch.This HandWeapon weapon, @Patch.Return(readOnly = false) float result) {
        result = adjustedWeight(weapon, result);
    }

    public static float adjustedWeight(HandWeapon weapon, float weight) {
        if (!Main.supportedBuild() || !weapon.isRanged() || !weapon.isAimedFirearm()
                || !weapon.hasModData() || GameClient.client || GameServer.server) {
            return weight;
        }
        if (!(weapon.getModData().rawget(UPGRADE_KEY) instanceof KahluaTable upgrade)
                || !sameNumber(upgrade.rawget("version"), STATE_VERSION)
                || !sameNumber(upgrade.rawget("level"), MAX_LEVEL)
                || !(upgrade.rawget("fullType") instanceof String fullType)
                || !fullType.equals(weapon.getFullType())) {
            return weight;
        }
        return weight * 0.5f;
    }

    private static boolean sameNumber(Object value, double expected) {
        return value instanceof Number number && number.doubleValue() == expected;
    }
}
