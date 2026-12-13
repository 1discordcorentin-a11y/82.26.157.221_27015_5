-- oink.industries
-- lua source: addons/vip_appartements/lua/autorun/aptinst_init.lua















AptInst = AptInst or {}

local shared = { "aptinst/sh_config.lua", "aptinst/sh_data.lua", "aptinst/sh_fixes.lua", "aptinst/sh_settings.lua" }
local client = { "aptinst/cl_render.lua", "aptinst/cl_extras.lua", "aptinst/cl_zone.lua", "aptinst/cl_showcase.lua", "aptinst/cl_ui.lua", "aptinst/cl_armory.lua", "aptinst/cl_hifi.lua", "aptinst/cl_prep.lua", "aptinst/cl_safe.lua", "aptinst/cl_bar.lua" }
local server = { "aptinst/sv_core.lua", "aptinst/sv_weapons.lua", "aptinst/sv_isolation.lua", "aptinst/sv_access.lua", "aptinst/sv_shop.lua", "aptinst/sv_tour.lua", "aptinst/sv_zones.lua", "aptinst/sv_armory.lua", "aptinst/sv_radio.lua", "aptinst/sv_wardrobe.lua", "aptinst/sv_prep.lua", "aptinst/sv_safe.lua", "aptinst/sv_deco.lua", "aptinst/sv_dev.lua" }

 
if SERVER then
	for _, f in ipairs(shared) do AddCSLuaFile(f) end
	for _, f in ipairs(client) do AddCSLuaFile(f) end
end








local function boot()
	if not MRP then
		ErrorNoHalt("[AptInst] mrp_core absent : l'addon ne se charge pas\n")
		return
	end

	for _, f in ipairs(shared) do include(f) end

	if CLIENT then
		for _, f in ipairs(client) do include(f) end
	else
		for _, f in ipairs(server) do include(f) end
	end
end

if MRP then
	boot()
else
	hook.Add("Initialize", "AptInst.Boot", boot)
end

