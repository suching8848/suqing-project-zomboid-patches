package suqingdryingrack;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.HexFormat;
import java.util.Properties;
import zombie.core.Core;
import zombie.network.GameClient;
import zombie.network.GameServer;

final class Compatibility {
    private Compatibility() {}

    private static final class Profile {
        static final boolean SUPPORTED = verify();
    }

    static boolean enabled() {
        return !GameClient.client && !GameServer.server && Profile.SUPPORTED && !Core.getInstance().isNoSave();
    }

    private static boolean verify() {
        try {
            Properties p = new Properties();
            try (var in = Files.newInputStream(Path.of("pzopt", "build-info.properties"))) {
                p.load(in);
            }
            boolean supported = "42.23.0".equals(Core.getInstance().getVersionNumber())
                && "bda9fe80f6".equals(Core.getGitRevisionString())
                && Core.getGitRevisionString().equals(p.getProperty("revision")) && "25212dd7".equals(p.getProperty("commit"))
                && matchesOverride("zombie/iso/IsoChunk.class", "d8f789caa05bf142584eee83cee70a453a2707ef89a2fd0650dcfa1d21dda1b1")
                && matchesOverride("zombie/iso/IsoObject.class", "a42eb810cc51cd3442355a6f9326b84994401a275691ca671d94e0d82bcb0c65")
                && matches("zombie/entity/GameEntityManager.class", "0ec91abcd0a14eebb17e1016213c450c9ccc416e94cf739d22bea26f0b68e6eb")
                && matches("zombie/entity/MetaEntitySystem.class", "3759df1e5bf3a69856f501ee3c48ae04c173b01224703d2912e3692e0c939ac5")
                && matches("zombie/entity/meta/MetaTagComponent.class", "ea8e7386b1a3708f1732a12f0e12b26d0b0e999a875d86eaf07d122e4eec9289");
            System.out.println("[SuQingRackSaveGuard] " + (supported ? "verified 42.23.0 / PZO 25212dd7 profile" : "unsupported game/PZO profile"));
            return supported;
        } catch (Exception | LinkageError failure) {
            System.err.println("[SuQingRackSaveGuard] profile check failed: " + failure);
            return false;
        }
    }

    private static boolean matchesOverride(String name, String expected) throws java.io.IOException {
        byte[] bytes = Files.readAllBytes(Path.of("pzopt", "overrides", name));
        return HexFormat.of().formatHex(RackJournal.digest(bytes)).equals(expected);
    }

    private static boolean matches(String name, String expected) throws java.io.IOException {
        try (var stream = Compatibility.class.getClassLoader().getResourceAsStream(name)) {
            return stream != null && HexFormat.of().formatHex(RackJournal.digest(stream.readAllBytes())).equals(expected);
        }
    }
}
