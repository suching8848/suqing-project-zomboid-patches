package suqingmeleeupgrade;

import me.zed_0xff.zombie_buddy.Patch;
import zombie.inventory.types.HandWeapon;

@Patch(className = "zombie.inventory.types.HandWeapon", methodName = "getCriticalChance", strictMatch = true)
public final class PatchCriticalChance {
    private PatchCriticalChance() {}

    static int points(int level) {
        return switch (level) {
            case 1 -> 15;
            case 2 -> 30;
            case 3 -> 50;
            default -> 0;
        };
    }

    static float preview(float currentChance, int nextLevel) {
        return Math.min(100.0f, currentChance + (points(nextLevel) - points(nextLevel - 1)));
    }

    public static float adjusted(HandWeapon weapon, float chance) {
        if (!weapon.hasModData() || !WeaponPersistence.isSupported()) return chance;
        int bonus = points(WeaponPersistence.validLevel(weapon));
        return bonus == 0 ? chance : Math.min(100.0f, chance + bonus);
    }

    @Patch.OnExit
    public static void exit(@Patch.This HandWeapon weapon, @Patch.Return(readOnly = false) float chance) {
        chance = adjusted(weapon, chance);
    }
}
