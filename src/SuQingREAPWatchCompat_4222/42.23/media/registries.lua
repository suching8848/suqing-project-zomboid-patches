for _, id in ipairs({ "suqing_reap_watch:forearm_left", "suqing_reap_watch:forearm_right" }) do
    if not ItemBodyLocation.get(ResourceLocation.of(id)) then
        ItemBodyLocation.register(id)
    end
end
