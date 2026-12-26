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

/** Optional single-player batch writer for the existing upgrade patch. Verified Java refresh callback for 0.8.8, legacy Lua path for 0.8.7. */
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

    static final String UPSTREAM = "f3fc80e5156e913b3a2a690a0dced07668773722daada11a4da6eba237b8d598";
    static final String ENGINE = "gfl2.shared.WeaponBalanceEngine";
    static boolean verified(Path gfl, Path mfs, Path mine) throws Exception {
        var build=new Properties();
        try(var stream=Files.newInputStream(Path.of("pzopt/build-info.properties"))) {build.load(stream);}
        return "427c0395-dirty".equals(build.getProperty("commit")) && "bda9fe80f6".equals(build.getProperty("revision"))
            && GAME.equals(build.getProperty("jar.sha256")) && GAME.equals(hash(Path.of("projectzomboid.jar")))
            && BUDDY.equals(hash(Path.of(Loader.class.getProtectionDomain().getCodeSource().getLocation().toURI())))
            && "0b15f5100e3625b0d237359bd7a8010d20d8ba758f2e66d9dfc8a8c6fac9b346".equals(hash(Path.of("pzopt/agent/pzopt-agent.jar")))
            && "420b03816a155a3ba0ce6b8a41d2b1fcac7be6cbcf0c0fe6048c4e556a82d883".equals(hash(Path.of("media/lua/shared/luautils.lua")))
            && (Files.isRegularFile(gfl.resolve("ZZ_GFL2ModernFirearmsSharedCompat.lua")) ?
                ("27a69b21cdbb6676a3474082c5cc710ced86da8563ae3e92ae9eef36201509a7".equals(hash(gfl.resolve("ZZ_GFL2ModernFirearmsSharedCompat.lua")))
            && "421db07e1d794b6016207efdf1a42db11c881e4228d5a0e75834f4fef94fb816".equals(hash(gfl.resolve("GFL2WeaponBalance.lua")))
            && "0b84487acacedb6aed635f98f466bf8bdcdd93e16cd7b8305a89b5ba5849d8be".equals(hash(gfl.resolve("GFL2WeaponAttachments.lua")))) :
                UPSTREAM.equals(hash(gfl.resolve("../../java/shared/GFL2Exilium.jar").normalize())))
            && "b2d72c80678e061d2258bc579971f467bb0f8fb43d64189ae6e4ca5d3f199044".equals(hash(mfs.resolve("shared/Gun_Vars/EFK_Part_Stat_Set.lua")))
            && "f72d1c090a0f6295bc1137633ff37cfb5ef19258b40298f4a038476253158c1f".equals(hash(mfs.resolve("client/WeaponAbility/CustomGunShotSound.lua")))
            && "f6c95701a3e29d4f6ef41d341ea96eb896c9cd510956f52abbe214dfca0a2068".equals(hash(mine.resolve("shared/SuQingMFSFirearmUpgrade/Core.lua")))
            && "a52a8e25bd369158a9d560a4766c04ac78f5cf701e39f6e85217dfabfb563870".equals(hash(mine.resolve("client/SuQingUpgradeRefresh.lua")));
    }

    public static void refreshExit(HandWeapon item) {
        World.visits++;
        World.after(item);
    }
    private static final String KEY = "SuQingMFSFirearmUpgrade";
    private static boolean local() {
        var mods = ZomboidFileSystem.instance.getModIDs();
        return !GameClient.client && !GameServer.server && mods.contains(ID)
            && mods.contains("GFL2Exilium") && mods.contains("ModernFirearmsSystem")
            && !mods.contains("ModernFirearmsSystemDamageSandbox");
    }

    // Rebind the Lua callback on world entry and release it on menu return.
    public static final class World {
        private static volatile Thread owner;
        private static boolean reported;
        private static boolean modern, busy, warned;
        private static Object callback;
        private static Class<?> engine;
        private static java.lang.reflect.Method slots, preview, multiplier;
        private static long visits;
        public static synchronized boolean listen(Object fn) {
            if (!modern || Thread.currentThread()!=owner || !(fn instanceof se.krka.kahlua.vm.LuaClosure)) return false;
            callback=fn;
            return true;
        }

        private static void setup(Path dir) throws Exception {
            var jar=dir.resolve("media/java/shared/GFL2Exilium.jar");
            engine=Class.forName(ENGINE,false,Main.class.getClassLoader());
            var loaded=Path.of(engine.getProtectionDomain().getCodeSource().getLocation().toURI());
            if (!Files.isSameFile(loaded,jar) || !UPSTREAM.equals(hash(jar))) throw new IllegalStateException("unverified GFL2");
            slots=engine.getDeclaredMethod("readSlots",KahluaTable.class);
            slots.setAccessible(true);
            multiplier=engine.getMethod("damageMultiplier");
            preview=engine.getMethod("previewStats",String.class,int.class,java.util.Map.class);
            modern=true;
        }
        private static double number(Object object, String method) throws Exception {
            return ((Number)object.getClass().getMethod(method).invoke(object)).doubleValue();
        }
        public static KahluaTable stats(HandWeapon item) {
            if (item==null || Thread.currentThread()!=owner || !modern || !local()) return null;
            try {
                if (!item.hasModData() || !item.getFullType().startsWith("GFL2.")) return null;
                var data=item.getModData();
                double cal=value(data,"GFL2BalanceCal");
                if (!integer(cal) || value(data,"GFL2BalanceBase")!=9) return null;
                var raw=slots.invoke(null,data);
                var spec=engine.getMethod("specFor",String.class).invoke(null,item.getFullType());
                if (spec==null) return null;
                var provider=engine.getMethod("getAttachmentProvider").invoke(null);
                var type=Class.forName(ENGINE+"$AttachmentProvider",false,engine.getClassLoader());
                var valid=type.getMethod("sanitizeFunctionalSlots",java.util.Map.class,String.class)
                        .invoke(provider,raw,spec.getClass().getMethod("cat").invoke(spec));
                var selected=valid==null ? raw : valid.getClass().getMethod("slots").invoke(valid);
                var st=preview.invoke(null,item.getFullType(),(int)cal,selected);
                if (st==null || Boolean.TRUE.equals(st.getClass().getMethod("melee").invoke(st))) return null;
                var t=zombie.Lua.LuaManager.platform.newTable();
                for (var key : new String[]{"minD","maxD","rng","hit","crit","critM","soundRadius"}) t.rawset(key,number(st,key));
                t.rawset("multiplier",((Number)multiplier.invoke(null)).doubleValue());
                return value(data,"GFL2BalanceMult")==value(t,"multiplier") ? t : null;
            } catch (Exception | LinkageError ex) {
                if(!warned) System.err.println(LOG+"preview skipped: "+ex);
                warned=true;
                return null;
            }
        }

        // Never mutate the original return or propagate a failure into the upstream call.
        static void after(HandWeapon item) {
            if (Thread.currentThread()!=owner || busy || !modern || callback==null || item==null) return;
            try {
                if (!item.hasModData() || !(item.getModData().rawget(KEY) instanceof KahluaTable) ||
                        !item.getFullType().startsWith("GFL2.") || !local()) return;
                busy=true;
                var t=stats(item);
                if (t==null) return;
                zombie.Lua.LuaManager.caller.protectedCallBoolean(zombie.Lua.LuaManager.thread,callback,item,t);
            } catch (Exception | LinkageError ex) {
                if(!warned) System.err.println(LOG+"refresh skipped: "+ex);
                warned=true;
            } finally {busy=false;}
        }
        private World() {}
        public static synchronized void leave() {
            owner = null;
            callback=null; modern=false; warned=false; engine=null; slots=preview=multiplier=null;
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
                if (self == null || mfs == null || upstream == null || !"0.14.3".equals(self.getModVersion())
                        || !("0.8.7".equals(upstream.getModVersion()) || "0.8.8".equals(upstream.getModVersion()))
                        || !verified(Path.of(upstream.getVersionDir(), "media/lua/shared"),
                            Path.of(mfs.getVersionDir(), "media/lua"), Path.of(self.getVersionDir(), "media/lua")))
                    return false;
                if ("0.8.8".equals(upstream.getModVersion())) setup(Path.of(upstream.getVersionDir()));
                else if (!Files.isRegularFile(Path.of(upstream.getVersionDir(),"media/lua/shared/GFL2WeaponBalance.lua"))) return false;
                owner = Thread.currentThread();
                System.out.println(LOG + "0.14.3 refresh bridge verified");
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
