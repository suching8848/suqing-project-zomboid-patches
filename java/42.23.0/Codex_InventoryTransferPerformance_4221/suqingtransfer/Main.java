package suqingtransfer;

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
import zombie.inventory.ItemContainer;
import zombie.network.GameClient;
import zombie.network.GameServer;

/** Optional read-only acceleration for the existing CleanUI patch. No transformer. */
public final class Main {
    static final String ID="Codex_InventoryTransferPerformance_4221";
    static final String LOG="["+ID+"] ";
    static final String GAME="88987df1947615122ef2e565f16ea61ad8c090e32107efed7511416ca45e436f";
    static final String BUDDY="eb79b9876332010733a8e0d7ce4fe0377846059a9e28859029e2a0fb449f6cf2";
    private static final Delta[] slots={new Delta(),new Delta(),new Delta(),new Delta()};
    private static Thread owner;
    private Main() {}

    public static void main(String[] args) {
        Exposer.exposeClass(World.class,"SuQingTransferBridge");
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

    static boolean verified(Path clean) throws Exception {
        var build=new Properties();
        try(var stream=Files.newInputStream(Path.of("pzopt/build-info.properties"))) {build.load(stream);}
        return "427c0395-dirty".equals(build.getProperty("commit")) && "bda9fe80f6".equals(build.getProperty("revision"))
            && GAME.equals(build.getProperty("jar.sha256")) && GAME.equals(hash(Path.of("projectzomboid.jar")))
            && BUDDY.equals(hash(Path.of(Loader.class.getProtectionDomain().getCodeSource().getLocation().toURI())))
            && "0b15f5100e3625b0d237359bd7a8010d20d8ba758f2e66d9dfc8a8c6fac9b346".equals(hash(Path.of("pzopt/agent/pzopt-agent.jar")))
            && "420b03816a155a3ba0ce6b8a41d2b1fcac7be6cbcf0c0fe6048c4e556a82d883".equals(hash(Path.of("media/lua/shared/luautils.lua")))
            && "7a6a92a82a82e12bd332c1a2152f9d9528ad0e8cb2895c372cec3243f3dae0f4".equals(hash(clean.resolve("ISInventoryPane.lua")))
            && "b2dd65a72eaa7dcad29c3ca4bbbaabd0f5feda744cf89d867a2876120fbe655a".equals(hash(clean.resolve("ISInventoryPage.lua")));
    }

    static boolean local() {
        return !GameClient.client && !GameServer.server &&
            ZomboidFileSystem.instance.getModIDs().contains(ID);
    }

    private static int slot(double number) {
        return number>=0 && number<slots.length && number==(int)number ? (int)number : -1;
    }

    public static final class World {
        private World() {}
        public static synchronized void leave() {
            owner=null;
            for (Delta d:slots) d.clear();
        }

        public static synchronized boolean enter() {
            leave();
            try {
                if (!local() || !"42.23.0".equals(Core.getInstance().getVersionNumber())
                        || !"bda9fe80f6".equals(Core.getGitRevisionString()) || !"2.3.4".equals(ZombieBuddy.getVersion()))
                    throw new IllegalStateException("single player 42.23.0 / ZB 2.3.4 required");
                var ui=ChooseGameInfo.getModDetails("CleanUI");
                var me=ChooseGameInfo.getModDetails(ID);
                if (ui==null || me==null || !"1.3.0".equals(me.getModVersion())
                        || !"2.11.0".equals(ui.getModVersion())
                        || !verified(Path.of(ui.getVersionDir(),"media/lua/client/ISUI")))
                    throw new IllegalStateException("unverified PZO, game, CleanUI or local patch");
                owner=Thread.currentThread();
                System.out.println(LOG+"1.3.0 ordered transfer checks and recursive counter active");
                return true;
            } catch (Exception | LinkageError failure) {
                System.err.println(LOG+"retaining Lua coalescing: "+failure);
                return false;
            }
        }

        public static synchronized void reset(double player) {
            int k=slot(player);
            if (k>=0 && owner==Thread.currentThread()) slots[k].clear();
        }

        public static synchronized boolean observe(double player, Object from, Object to) {
            int k=slot(player);
            if (owner!=Thread.currentThread() || k<0) return false;
            try {
                if (local() && from instanceof ItemContainer a && to instanceof ItemContainer b)
                    return slots[k].observe(a,b,System.nanoTime());
            } catch (RuntimeException | LinkageError unavailable) { /* keep normal refresh */ }
            slots[k].clear();
            return false;
        }

        public static synchronized double count(Object root) {
            try {
                if (owner==Thread.currentThread() && local() && root instanceof ItemContainer items)
                    return Delta.count(items);
            } catch (RuntimeException | LinkageError unavailable) { /* use the original Lua counter */ }
            return -1;
        }
    }
}
