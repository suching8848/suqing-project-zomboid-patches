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
                && Core.getGitRevisionString().equals(p.getProperty("revision")) && "427c0395-dirty".equals(p.getProperty("commit"))
                && HexFormat.of().formatHex(RackJournal.digest(Files.readAllBytes(Path.of("pzopt", "agent", "pzopt-agent.jar")))).equals("0b15f5100e3625b0d237359bd7a8010d20d8ba758f2e66d9dfc8a8c6fac9b346")
                && matchesOverride("zombie/iso/IsoChunk.class", "2c86db4966e30727b289c59e1de0d6eed8cafb0628ab378d452d51960d480866")
                && matchesOverride("zombie/iso/IsoObject.class", "1da4908fdc99ce7acb83cbb9fd04bdf4d02fea518cd4cba9b57a509dc592d18d")
                && matches("zombie/entity/GameEntityManager.class", "0ec91abcd0a14eebb17e1016213c450c9ccc416e94cf739d22bea26f0b68e6eb")
                && matches("zombie/entity/MetaEntitySystem.class", "3759df1e5bf3a69856f501ee3c48ae04c173b01224703d2912e3692e0c939ac5")
                && matches("zombie/entity/GameEntityFactory.class", "b1228567c4e1720d5fd6db9af2638a4058871902fa755bf8dc70ceab30b47299")
                && matches("zombie/entity/GameEntity.class", "48ae3968d3bbfaabae9611f83c261ecf05e8fe6eccfcde2e998ef765b71c68fd")
                && matches("zombie/entity/components/spriteconfig/SpriteConfigManager.class", "ef52c9f6406c594784183ac8598db2bf3d4a8db7933981956e1d79d7b40ba10e")
                && matches("zombie/entity/components/spriteconfig/SpriteConfig.class", "85ca8274f4e97732da6d43dce9204bac247c9f3facb09511dc728a029c9e6a1b")
                && matches("zombie/entity/MetaEntity.class", "266a8978556ce2b47e38b72eb40dca8443e2169da19eb2d6d84dc6827a653a5f")
                && matches("zombie/entity/meta/MetaTagComponent.class", "ea8e7386b1a3708f1732a12f0e12b26d0b0e999a875d86eaf07d122e4eec9289");
            System.out.println("[SuQingRackSaveGuard] " + (supported ? "verified 42.23.0 / PZO " + p.getProperty("commit") + " profile" : "unsupported game/PZO profile"));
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
