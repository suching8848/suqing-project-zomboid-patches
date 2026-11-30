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
            boolean supported = "42.22.2".equals(Core.getInstance().getGameAndBuildVersion())
                && "3d39148846".equals(Core.getGitRevisionString())
                && "3d39148846".equals(p.getProperty("revision")) && "fad57862".equals(p.getProperty("commit"))
                && matchesOverride("zombie/iso/IsoChunk.class", "f8eb5895109cf4e0cd764d517aa3cc935d9222b55e560f385d906b831c97e88b")
                && matchesOverride("zombie/iso/IsoObject.class", "2e2a6f9ab612e5e2533aac93ccec44223a78243271e13041ddc24cb612902f6f")
                && matches("zombie/entity/GameEntityManager.class", "15ac8173e8a81f72d3d93792f6fb77d7e6a0c8f997b0b44ec7830f9052f25f62")
                && matches("zombie/entity/MetaEntitySystem.class", "3759df1e5bf3a69856f501ee3c48ae04c173b01224703d2912e3692e0c939ac5")
                && matches("zombie/entity/meta/MetaTagComponent.class", "8d6e7f2efdfcf7057d2cff2edf2f992fd3f167847438c06418bcee41d89974a9");
            System.out.println("[SuQingRackSaveGuard] " + (supported ? "verified 42.22.2 / PZO fad57862 profile" : "unsupported game/PZO profile"));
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
