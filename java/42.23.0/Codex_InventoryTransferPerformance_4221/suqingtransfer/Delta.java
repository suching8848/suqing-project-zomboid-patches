package suqingtransfer;

import java.util.ArrayList;
import java.util.IdentityHashMap;
import java.util.List;
import zombie.inventory.InventoryItem;
import zombie.inventory.ItemContainer;
import zombie.inventory.types.InventoryContainer;
import zombie.scripting.objects.ItemTag;
import zombie.scripting.objects.ItemType;

/**
 * Accept only an ordered removal from one list and an exact append to the other.
 * Equal IDs, types, counts or hashes aren't proof of identity. Never edit game lists.
 * The copies belong to one player's current transfer and are dropped at its end.
 */
final class Delta {
    static final int CAP = 65536;
    private final ArrayList<InventoryItem> before = new ArrayList<>();
    private final ArrayList<InventoryItem> after = new ArrayList<>();
    private final IdentityHashMap<InventoryItem, Boolean> removed = new IdentityHashMap<>();
    private ItemContainer src, dst;
    private long captured;

    void clear() {
        src = dst = null;
        captured = 0;
        before.clear(); after.clear(); removed.clear();
    }

    boolean observe(ItemContainer from, ItemContainer to, long now) {
        if (from == null || to == null || from == to || "floor".equals(from.getType())
                || "floor".equals(to.getType())) {
            clear(); return false;
        }
        var a = from.getItems();
        var b = to.getItems();
        if (a == null || b == null || a == b || a.size() > CAP || b.size() > CAP) {
            clear(); return false;
        }
        if (from == src && to == dst && now >= captured && now - captured < 3_000_000_000L
                && movedExactly(a,b)) {
            snapshot(from, to, a, b, now);
            return true;
        }
        snapshot(from, to, a, b, now);
        return false;
    }

    private static void replace(ArrayList<InventoryItem> saved, List<InventoryItem> current) {
        saved.clear();
        saved.ensureCapacity(current.size());
        for (int i=0, n=current.size(); i<n; i++) saved.add(current.get(i));
    }

    private void snapshot(ItemContainer from, ItemContainer to, List<InventoryItem> a,
                          List<InventoryItem> b, long now) {
        replace(before,a);
        replace(after,b);
        src=from; dst=to; captured=now;
        removed.clear();
    }

    private boolean movedExactly(List<InventoryItem> a, List<InventoryItem> b) {
        int count=before.size()-a.size();
        if (count<=0 || b.size()-after.size()!=count) return false;
        for (int i=0; i<after.size(); i++) if (b.get(i)!=after.get(i)) return false;
        int j=0;
        for (int i=0; i<before.size(); i++) {
            var item=before.get(i);
            if (j<a.size() && a.get(j)==item) {
                j++;
            } else if (item==null || item instanceof InventoryContainer
                    || item.isItemType(ItemType.KEY_RING) || item.hasTag(ItemTag.KEY_RING)
                    || removed.put(item,Boolean.TRUE)!=null) {
                return false;
            }
        }
        if (j!=a.size() || removed.size()!=count) return false;
        for (int i=after.size(); i<b.size(); i++) {
            if (removed.remove(b.get(i))==null) return false;
        }
        return removed.isEmpty();
    }

    // Mirrors luautils.countItemsRecursive: count every immediate item on each
    // level and descend only through getItemsFromCategory("Container").
    // No stored counts: the UI gets a new result on each request.
    static int count(ItemContainer root) {
        if (root==null) return -1;
        var queue=new ArrayList<ItemContainer>();
        var seen=new IdentityHashMap<ItemContainer,Boolean>();
        queue.add(root);
        int total=0;
        for (int i=0;i<queue.size();i++) {
            ItemContainer here=queue.get(i);
            if (here==null || seen.put(here,Boolean.TRUE)!=null) return -1;
            var children=here.getItemsFromCategory("Container");
            var items=here.getItems();
            if (children==null || items==null || children.size()>CAP-queue.size()
                    || items.size()>Integer.MAX_VALUE-total) return -1;
            total+=items.size();
            for (int j=0;j<children.size();j++) {
                if (!(children.get(j) instanceof InventoryContainer bag)) return -1;
                var next=bag.getInventory();
                if (next==null) return -1;
                queue.add(next);
            }
        }
        return total;
    }
}
