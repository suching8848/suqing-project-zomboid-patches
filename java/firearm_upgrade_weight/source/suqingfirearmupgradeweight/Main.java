package suqingfirearmupgradeweight;

import java.io.IOException;
import java.io.InputStream;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.HexFormat;
import zombie.core.Core;

public final class Main {
    private static final String LOG = "[SuQingMFSFirearmUpgradeWeight] ";
    private static final String HAND_WEAPON_HASH =
        "db86fba1c10ba18c1100fdc54f982f1fb5e0d04dcc765680fa1489563b28ce85";
    private static volatile boolean supportedBuild;

    private Main() {}

    public static void main(String[] args) {
        Core core = Core.getInstance();
        supportedBuild = "42.22.2".equals(core.getGameAndBuildVersion())
            && "3d39148846".equals(core.getGitSha()) && verifyHandWeapon();
        if (supportedBuild) {
            System.out.println(LOG + "B42.22.2 verified; +5 firearm weight rule registered.");
        } else {
            System.err.println(LOG + "inactive: the installed HandWeapon build differs from B42.22.2 (3d39148846).");
        }
    }

    static boolean supportedBuild() {
        return supportedBuild;
    }

    private static boolean verifyHandWeapon() {
        String path = "zombie/inventory/types/HandWeapon.class";
        try (InputStream input = Main.class.getClassLoader().getResourceAsStream(path)) {
            if (input == null) return false;
            byte[] hash = MessageDigest.getInstance("SHA-256").digest(input.readAllBytes());
            return HAND_WEAPON_HASH.equals(HexFormat.of().formatHex(hash));
        } catch (IOException | NoSuchAlgorithmException error) {
            System.err.println(LOG + error);
            return false;
        }
    }
}
