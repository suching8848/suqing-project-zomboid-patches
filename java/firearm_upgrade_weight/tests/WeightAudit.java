import java.nio.ByteBuffer;
import java.nio.file.Path;
import java.nio.file.Files;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import me.zed_0xff.zombie_buddy.ZombieBuddy;
import zombie.Lua.LuaManager;
import zombie.ZomboidFileSystem;
import zombie.core.random.RandLua;
import zombie.core.random.RandStandard;
import zombie.inventory.types.HandWeapon;
import zombie.inventory.types.WeaponPart;
import zombie.iso.IsoWorld;
import zombie.network.GameClient;
import zombie.scripting.objects.Item;
import zombie.scripting.objects.ScriptModule;
import zombie.scripting.objects.WeaponCategory;

public final class WeightAudit {
    private static final String UPGRADE = "SuQingMFSFirearmUpgrade";
    private static final String WEIGHT = "SuQingMFSFirearmUpgradeWeight_4222";
    private static final String MELEE = "SuQingMeleeUpgrade_4222";
    private static int checks;

    private static void check(boolean condition, String description) {
        if (!condition) throw new AssertionError(description);
        checks++;
        System.out.println("PASS " + description);
    }

    private static void near(float actual, float expected, String description) {
        check(Math.abs(actual - expected) < 0.00002f, description + ": " + actual);
    }

    private static Item script(String name, float weight, boolean firearm) throws Exception {
        var module = new ScriptModule();
        module.name = "Base";
        var item = new Item();
        item.setModule(module);
        String type = firearm ? "Weapon" : "Melee";
        item.Load(name, "item " + name + " { ItemType = base:weapon, Weight = " + weight
            + ", ConditionMax = 30, MaxDamage = 3.2, MinDamage = 2, MaxRange = 45,"
            + " Ranged = " + firearm
            + ", DisplayCategory = " + type + ", }");
        item.isAimedFirearm = firearm;
        return item;
    }

    private static HandWeapon firearm(Item script) {
        var weapon = (HandWeapon) script.InstanceItem(null);
        weapon.setRanged(true);
        weapon.isAimedFirearm = true;
        return weapon;
    }

    private static void mark(HandWeapon weapon, double level) {
        var record = LuaManager.platform.newTable();
        record.rawset("version", 2.0);
        record.rawset("fullType", weapon.getFullType());
        record.rawset("level", level);
        record.rawset("baseMinDamage", 2.0);
        record.rawset("baseMaxDamage", 3.2);
        record.rawset("baseMaxRange", 45.0);
        record.rawset("minDelta", 1.0);
        record.rawset("maxDelta", 1.6);
        weapon.getModData().rawset(UPGRADE, record);
    }

    private static void exercise(boolean approved) throws Exception {
        Item template = script("MaoMaoDianLanZhuZui", 2.25f, true);
        var cat = firearm(template);
        var sameType = firearm(template);
        check(cat.isAimedFirearm() && cat.isRanged()
            && cat.getFullType().equals("Base.MaoMaoDianLanZhuZui"), "native cat rifle instance and type");

        float multiplier = approved ? 0.5f : 1.0f;
        mark(cat, 4);
        near(cat.getActualWeight(), 2.25f, "+4 weight");
        mark(cat, 5);
        cat.setMinDamage(3.0f);
        cat.setMaxDamage(4.8f);
        near(cat.getActualWeight(), 2.25f * multiplier, "+5 raw gun weight");
        near(cat.getWeight(), 2.25f * multiplier, "native item weight path");
        near(cat.getUnequippedWeight(), 2.25f * multiplier, "native inventory weight path");
        near(sameType.getActualWeight(), 2.25f, "same type without upgrade retains its weight");
        near(cat.getMinDamage(), 3.0f, "the weight path preserves upgraded minimum damage");
        near(cat.getMaxDamage(), 4.8f, "the weight path preserves upgraded maximum damage");

        var content = ByteBuffer.allocate(8192);
        cat.save(content, false);
        content.flip();
        content.position(3);
        var reloaded = firearm(template);
        reloaded.load(content, IsoWorld.WorldVersion);
        check(!content.hasRemaining(), "native serialization fully consumed");
        near(reloaded.getActualWeight(), 2.25f * multiplier, "existing +5 survives native save and load");

        var charm = new WeaponPart("CodexPetGunWeightKits", "Fixture", "LightWeightKitMisc", "Item_Default");
        charm.setScriptItem(new Item());
        charm.setPartType("Misc");
        charm.setWeightModifier(-1.5f);
        cat.attachWeaponPart(charm, false);
        near(cat.getActualWeight(), 0.75f * multiplier, "native active light-charm weight composes with +5");
        charm.setWeightModifier(-1.0f);
        near(cat.getActualWeight(), 1.25f * multiplier, "charm recomputation is reflected on the next read");
        cat.detachWeaponPart(charm);
        cat.getModData().rawset(UPGRADE, null);
        near(cat.getActualWeight(), 2.25f, "clearing the Lua upgrade restores the original weight");

        mark(cat, 5.5);
        near(cat.getActualWeight(), 2.25f, "invalid level is ignored");
        mark(cat, 5);
        GameClient.client = true;
        near(cat.getActualWeight(), 2.25f, "weight extension is disabled for multiplayer");
        GameClient.client = false;

        var meleeTemplate = new Item();
        var meleeModule = new ScriptModule();
        meleeModule.name = "Base";
        meleeTemplate.setModule(meleeModule);
        meleeTemplate.setConditionMax(30);
        meleeTemplate.setActualWeight(3f);
        var melee = new HandWeapon("Base", "Fixture", "FixtureKnife", meleeTemplate);
        melee.setConditionMax(30);
        melee.setWeaponCategories(Set.of(WeaponCategory.SMALL_BLADE));
        melee.setScriptItem(meleeTemplate);
        mark(melee, 5);
        near(melee.getActualWeight(), 3.0f, "firearm data leaves melee weight alone");
        var meleeUpgrade = LuaManager.platform.newTable();
        meleeUpgrade.rawset("version", 1.0);
        meleeUpgrade.rawset("fullType", melee.getFullType());
        meleeUpgrade.rawset("level", 3.0);
        meleeUpgrade.rawset("baseMaxCondition", 30.0);
        meleeUpgrade.rawset("baseMinDamage", 2.0);
        meleeUpgrade.rawset("baseMaxDamage", 3.2);
        if (melee.hasHeadCondition()) meleeUpgrade.rawset("baseHeadMax", (double) melee.getHeadConditionMax());
        melee.getModData().rawset("SuQingMeleeUpgrade", meleeUpgrade);
        melee.setConditionMax(127);
        var meleePersistence = Class.forName("suqingmeleeupgrade.WeaponPersistence");
        int level = (Integer) meleePersistence.getMethod("validLevel", HandWeapon.class).invoke(null, melee);
        check(level == 3, "valid melee upgrade fixture (melee=" + melee.isMelee() + ", ranged=" + melee.isRanged()
            + ", headCondition=" + melee.hasHeadCondition() + ")");
        near(melee.getActualWeight(), 1.5f, "existing melee +3 weight advice still composes");
    }

    public static void main(String[] args) throws Exception {
        boolean approved = Boolean.parseBoolean(args[1]);
        check("2.3.4".equals(ZombieBuddy.getVersion()), "native ZombieBuddy 2.3.4");
        var fs = ZomboidFileSystem.instance;
        fs.setCacheDir(Path.of(args[0]).toString());
        fs.setModFoldersOrder("mods");
        fs.init();
        var folders = new ArrayList<String>();
        var discover = ZomboidFileSystem.class.getDeclaredMethod("getAllModFoldersAux", String.class, List.class);
        discover.setAccessible(true);
        discover.invoke(fs, Path.of(args[0]).resolve("mods").toString(), folders);
        for (String parent : Files.readAllLines(Path.of(args[2]))) {
            if (!parent.isBlank()) discover.invoke(fs, parent, folders);
        }
        var modFolders = ZomboidFileSystem.class.getDeclaredField("modFolders");
        modFolders.setAccessible(true);
        modFolders.set(fs, folders);
        RandStandard.INSTANCE.init();
        RandLua.INSTANCE.init();
        LuaManager.init();
        fs.loadMods(List.of("ZombieBuddy", "Roccos_Tiles", "UnofficialMappersCommunityTilePack",
            "ThermoNewburbs", "Nekomata Ridge", "ModernFirearmsSystem", UPGRADE + "_4221", MELEE, WEIGHT));
        check(fs.getModIDs().containsAll(List.of(MELEE, WEIGHT)), "native local fixture found both weight-related mods");
        exercise(approved);
        System.out.println("FIREARM_WEIGHT_AUDIT PASS checks=" + checks + " approved=" + approved);
    }
}
