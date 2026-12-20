package suqingdryingrack;

import zombie.entity.ComponentType;
import zombie.entity.GameEntity;
import zombie.entity.GameEntityFactory;
import zombie.entity.GameEntityManager;
import zombie.entity.MetaEntity;
import zombie.entity.components.spriteconfig.SpriteConfigManager;
import zombie.entity.meta.MetaTagComponent;
import zombie.iso.IsoObject;
import zombie.scripting.ScriptManager;
import zombie.scripting.entity.GameEntityScript;
import zombie.scripting.entity.components.spriteconfig.SpriteConfigScript;

/** Repairs the root before native registration. Never copies items or progress from a journal. */
final class RackRepair {
    private RackRepair() {}

    static String scriptFor(String sprite) {
        return switch (sprite) {
            case "crafted_05_74", "crafted_05_75" -> "Base.DryingRackSmall";
            case "crafted_05_108", "crafted_05_109", "crafted_05_110", "crafted_05_111" -> "Base.DryingRackMedium";
            case "crafted_05_80", "crafted_05_81", "crafted_05_82", "crafted_05_83",
                 "crafted_05_84", "crafted_05_85", "crafted_05_86", "crafted_05_87" -> "Base.DryingRackLarge";
            case "vegetation_drying_01_16", "vegetation_drying_01_17", "vegetation_drying_01_18",
                 "vegetation_drying_01_19", "vegetation_drying_01_20", "vegetation_drying_01_21",
                 "vegetation_drying_01_22", "vegetation_drying_01_23" -> "Base.Drying_Rack";
            case "vegetation_drying_01_0", "vegetation_drying_01_1",
                 "vegetation_drying_01_8", "vegetation_drying_01_9" -> "Base.Herb_Drying_Rack";
            default -> null;
        };
    }

    static boolean complete(GameEntity item, String name) {
        return item.hasComponent(ComponentType.DryingCraftLogic)
            && item.hasComponent(ComponentType.UiConfig) && item.hasComponent(ComponentType.Resources)
            && item.hasComponent(ComponentType.SpriteConfig) && !item.hasComponent(ComponentType.MetaTag)
            && item.getEntityScript() != null && name.equals(item.getEntityScript().getFullName());
    }

    private static GameEntityScript master(String sprite, String expected) {
        var script = ScriptManager.instance.getGameEntityScript(expected);
        if (script == null || !expected.equals(script.getFullName())
                || !script.containsComponent(ComponentType.UiConfig) || !script.containsComponent(ComponentType.Resources)
                || !script.containsComponent(ComponentType.DryingCraftLogic)
                || !script.containsComponent(ComponentType.SpriteConfig)) return null;
        SpriteConfigScript config = script.getComponentScriptFor(ComponentType.SpriteConfig);
        if (config == null) return null;
        var obj = SpriteConfigManager.GetObjectInfo(config.getName());
        if (obj == null || obj.getScript() != config) return null;
        var face = obj.getFaceForSprite(sprite);
        var tile = face == null ? null : face.getTileInfoForSprite(sprite);
        return tile != null && tile.isMaster() ? script : null;
    }

    enum Action { KEEP, BIND, EMPTY, REPLACE_DANGLING }
    static Action choose(int count, boolean tag, long stored, long netId,
                         boolean occupied, boolean sameDetachedRack) {
        if (netId == -1 || netId == Long.MIN_VALUE) return Action.KEEP;
        if (tag) {
            // Existing native metadata always has priority. Even an unfamiliar
            // binding belongs to vanilla, never replace it by inference.
            if (count != 1 || stored != netId || occupied) return Action.KEEP;
            return Action.REPLACE_DANGLING;
        }
        if (count != 0) return Action.KEEP;
        if (!occupied) return Action.EMPTY;
        return sameDetachedRack ? Action.BIND : Action.KEEP;
    }

    private static void attachTag(IsoObject item, long id) {
        var tag = (MetaTagComponent)ComponentType.MetaTag.CreateComponent();
        tag.setStoredID(id);
        GameEntityFactory.AddComponent(item, false, tag);
    }

    static void prepare(IsoObject item, String sprite, String name) {
        if (item.isAddedOrScheduledForEngine() || item.getSquare() == null || item.getObjectIndex() < 0) return;
        var tag = (MetaTagComponent)item.getComponent(ComponentType.MetaTag);
        // Never replace partially populated objects or secondary tiles.
        if (item.hasComponents() && (tag == null || item.componentSize() != 1)) return;
        long id = item.getEntityNetID();
        long old = tag == null ? -1L : tag.getStoredID();
        if (id == -1 || id == Long.MIN_VALUE || (tag != null && old != id)) return;
        var record = GameEntityManager.GetEntity(id);
        if (tag != null && record != null) return;
        var script = master(sprite, name);
        if (script == null) return;
        var square = item.getSquare();
        boolean match = record instanceof MetaEntity meta && meta.getOriginalGameEntityType() == item.getGameEntityType()
            && meta.getEntityNetID() == id && meta.getX() == square.getX() && meta.getY() == square.getY()
            && meta.getZ() == square.getZ() && complete(meta, name);
        Action action = choose(item.componentSize(), tag != null, old, id, record != null, match);
        String where = square.getX() + "," + square.getY() + "," + square.getZ() + " " + name;
        if (action == Action.KEEP) {
            if (record != null) RackCapture.reportOnce("occupied entity ID, skipped", where);
            return;
        }
        if (action == Action.BIND) {
            attachTag(item, id);
            RackCapture.reportOnce("relinking intact native entity", where);
            return;
        }
        // Built only from the installed script, on the same object. No first-
        // creation rewards and no item or recipe resurrection. Do not touch
        // the underlying object, sprite, square, custom mod data or health.
        if (tag != null) GameEntityFactory.RemoveComponent(item, tag);
        if (item.hasComponents()) return;
        boolean ok = false;
        try {
            GameEntityFactory.CreateIsoObjectEntity(item, script, false);
            ok = complete(item, name) && item.getSpriteConfig().isMultiSquareMaster()
                    && item.getEntityNetID() == id;
        } finally {
            if (!ok) {
                // Only the newly instantiated components can be present here.
                for (int i = item.componentSize() - 1; i >= 0; --i) {
                    GameEntityFactory.RemoveComponent(item, item.getComponentForIndex(i));
                }
                if (tag != null && !item.hasComponents()) attachTag(item, old);
                RackCapture.reportOnce("incomplete reconstruction, rolled back", where);
            }
        }
        if (ok) RackCapture.reportOnce("reconstructed empty rack " + action, where);
    }
}
