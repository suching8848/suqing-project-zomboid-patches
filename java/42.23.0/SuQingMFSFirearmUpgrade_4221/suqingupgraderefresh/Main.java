package suqingupgraderefresh;

import java.nio.file.Files;
import java.nio.file.Path;
import java.security.MessageDigest;
import java.util.HexFormat;
import java.util.Properties;
import me.zed_0xff.zombie_buddy.Exposer;
import me.zed_0xff.zombie_buddy.Loader;
import me.zed_0xff.zombie_buddy.ZombieBuddy;
import zombie.ZomboidFileSystem;
import zombie.core.Core;
import zombie.gameStates.ChooseGameInfo;
import zombie.inventory.types.HandWeapon;
import se.krka.kahlua.vm.KahluaTable;
import zombie.network.GameClient;
import zombie.network.GameServer;

/** Optional single-player batch writer for the existing upgrade patch. No transformer. */
public final class Main {
    static final String ID="SuQingMFSFirearmUpgrade_4221";
    static final String LOG="["+ID+"] ";
    static final String GAME="88987df1947615122ef2e565f16ea61ad8c090e32107efed7511416ca45e436f";
    static final String BUDDY="eb79b9876332010733a8e0d7ce4fe0377846059a9e28859029e2a0fb449f6cf2";
    private Main() {}

    public static void main(String[] args) {
        Exposer.exposeClass(World.class,"SuQingUpgradeRefreshBridge");
    }

    static String hash(Path file) throws Exception {
        var md=MessageDigest.getInstance("SHA-256");
        try (var stream=Files.newInputStream(file)) {
            byte[] buf=new byte[65536];
            int n;
            while ((n=stream.read(buf))>0) md.update(buf,0,n);
        }
        return HexFormat.of().formatHex(md.digest());
    }

    static boolean verified(Path gfl, Path mfs, Path mine) throws Exception {
        var build=new Properties();
        try(var stream=Files.newInputStream(Path.of("pzopt/build-info.properties"))) {build.load(stream);}
        return "c6429016-dirty".equals(build.getProperty("commit")) && "bda9fe80f6".equals(build.getProperty("revision"))
            && GAME.equals(build.getProperty("jar.sha256")) && GAME.equals(hash(Path.of("projectzomboid.jar")))
            && BUDDY.equals(hash(Path.of(Loader.class.getProtectionDomain().getCodeSource().getLocation().toURI())))
            && "415435fcc1ac2addc7e9f8f87f8333c91d86985a9fda41a16cf97b7b45c98a15".equals(hash(Path.of("pzopt/agent/pzopt-agent.jar")))
            && "420b03816a155a3ba0ce6b8a41d2b1fcac7be6cbcf0c0fe6048c4e556a82d883".equals(hash(Path.of("media/lua/shared/luautils.lua")))
            && "023e4eeba9ddbbd113ccaade4f27b401b5b37b624b68eae325b1cca246554806".equals(hash(gfl.resolve("GFL2WeaponBalance.lua")))
            && "2a15d12ad68cbf7b3be14202098800ec90ec6f5535420f4f6f0d29ca711aaa35".equals(hash(gfl.resolve("GFL2WeaponAttachments.lua")))
            && "b2d72c80678e061d2258bc579971f467bb0f8fb43d64189ae6e4ca5d3f199044".equals(hash(mfs.resolve("shared/Gun_Vars/EFK_Part_Stat_Set.lua")))
            && "f72d1c090a0f6295bc1137633ff37cfb5ef19258b40298f4a038476253158c1f".equals(hash(mfs.resolve("client/WeaponAbility/CustomGunShotSound.lua")))
            && "95073a1e4dc7620bdb9a3409d2e990aab1510aaf48c6baf0768c67c30ae3849a".equals(hash(mine.resolve("shared/SuQingMFSFirearmUpgrade/Core.lua")))
            && "576c29c9f08159e0796c12f59aa5725d57ebb681d913cb11822e4bea604bc293".equals(hash(mine.resolve("client/SuQingUpgradeRefresh.lua")));
    }

    private static final String KEY = "SuQingMFSFirearmUpgrade";
    private static boolean local() {
        var mods = ZomboidFileSystem.instance.getModIDs();
        return !GameClient.client && !GameServer.server && mods.contains(ID)
            && mods.contains("GFL2Exilium") && mods.contains("ModernFirearmsSystem")
            && !mods.contains("ModernFirearmsSystemDamageSandbox");
    }

    // Only a game-thread reference is retained. No hooks into engine setters.
    public static final class World {
        private static volatile Thread owner;
        private static boolean reported;
        private World() {}
        public static synchronized void leave() {
            owner = null;
            reported = false;
        }

        public static synchronized boolean enter() {
            leave();
            try {
                if (!local() || !"42.23.0".equals(Core.getInstance().getVersionNumber())
                        || !"bda9fe80f6".equals(Core.getGitRevisionString()) || !"2.3.4".equals(ZombieBuddy.getVersion()))
                    return false;
                var upstream = ChooseGameInfo.getModDetails("GFL2Exilium");
                var mfs = ChooseGameInfo.getModDetails("ModernFirearmsSystem");
                var self = ChooseGameInfo.getModDetails(ID);
                if (self == null || mfs == null || upstream == null || !"0.14.1".equals(self.getModVersion())
                        || !"0.8.6".equals(upstream.getModVersion())
                        || !verified(Path.of(upstream.getVersionDir(), "media/lua/shared"),
                            Path.of(mfs.getVersionDir(), "media/lua"), Path.of(self.getVersionDir(), "media/lua")))
                    return false;
                owner = Thread.currentThread();
                System.out.println(LOG + "0.14.1 refresh bridge verified");
                return true;
            } catch (Exception | LinkageError failure) {
                System.err.println(LOG + "Lua fallback: " + failure);
                return false;
            }
        }

        private static double value(KahluaTable data, String key) {
            return data.rawget(key) instanceof Number n ? n.doubleValue() : Double.NaN;
        }
        private static boolean integer(double n) {
            return n == (int)n;
        }

        /** Targets are absolute. Check identity and validate the complete batch before publishing. */
        public static boolean publish(HandWeapon item, KahluaTable state, KahluaTable t) {
            if (Thread.currentThread() != owner || item == null || state == null || t == null || !local()
                    || !item.hasModData() || item.getModData().rawget(KEY) != state
                    || !item.getFullType().startsWith("GFL2.") || !item.getFullType().equals(state.rawget("fullType"))
                    || value(state, "version") != 2 || value(item.getModData(), "GFL2BalanceBase") != 9) return false;
            double level = value(state, "level");
            if (!integer(level) || level < 0 || level > 5 ||
                    (level == 0 && !Boolean.TRUE.equals(state.rawget("gfl2")))) return false;
            double lo = value(t, "lo"), hi = value(t, "hi"), range = value(t, "range"),
                hit = value(t, "hit"), radius = value(t, "radius"), chance = value(t, "chance"),
                factor = value(t, "factor"), wear = value(t, "wear");
            if (!(lo >= 0 && hi >= lo && hi > 0 && hi <= Float.MAX_VALUE && range > 0 && range <= Float.MAX_VALUE
                    && chance >= 0 && chance <= Float.MAX_VALUE && factor >= 0 && factor <= Float.MAX_VALUE
                    && integer(hit) && integer(radius) && radius >= 0 && integer(wear))) return false;
            if (item.getMinDamage() != (float)lo) item.setMinDamage((float)lo);
            if (item.getMaxDamage() != (float)hi) item.setMaxDamage((float)hi);
            if (item.getMaxRange() != (float)range) item.setMaxRange((float)range);
            if (item.getHitChance() != (int)hit) item.setHitChance((int)hit);
            if (item.getSoundRadius() != (int)radius) item.setSoundRadius((int)radius);
            if (item.getCriticalChance() != (float)chance) item.setCriticalChance((float)chance);
            if (item.getCriticalDamageMultiplier() != (float)factor) item.setCriticalDamageMultiplier((float)factor);
            if (item.getConditionLowerChance() != (int)wear) item.setConditionLowerChance((int)wear);
            if (!reported) {
                reported = true;
                System.out.println(LOG + "first GFL2 refresh batch published");
            }
            return true;
        }
    }
}
