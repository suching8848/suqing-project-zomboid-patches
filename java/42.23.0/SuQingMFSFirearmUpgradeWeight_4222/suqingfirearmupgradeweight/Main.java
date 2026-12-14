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
        "b8c4d1b4e4b8936dd25a311f2db4db0d2d644ce34abc5e1f20807d821dad0889";
    private static volatile boolean supportedBuild;

    private Main() {}

    public static void main(String[] args) {
        Core core = Core.getInstance();
        supportedBuild = "42.23.0".equals(core.getVersionNumber())
            && "bda9fe80f6".equals(core.getGitSha()) && verifyHandWeapon();
        if (supportedBuild) {
            System.out.println(LOG + "B42.23.0 verified; +5 firearm weight rule registered.");
        } else {
            System.err.println(LOG + "inactive: the installed HandWeapon build differs from B42.23.0 (bda9fe80f6).");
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
