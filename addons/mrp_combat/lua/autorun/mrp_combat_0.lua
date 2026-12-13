-- oink.industries
-- lua source: addons/mrp_combat/lua/autorun/mrp_combat.lua
AddCSLuaFile()

















MRP_Combat = MRP_Combat or {}
MRP_Combat.Version = "0.2.0"

local EARLY = { "sh_config.lua", "sh_clips_data.lua", "sh_clips.lua", "sh_state.lua" }
local SHARED = { "sh_settings.lua" }
local SERVER_FILES = { "sv_combat.lua", "sv_suplex.lua", "sv_staff.lua", "sv_shop.lua", "sv_hitbox.lua" }
local CLIENT_FILES = { "cl_anim.lua", "cl_view.lua", "cl_legs.lua", "cl_hud.lua", "cl_supers.lua", "cl_hitbox.lua" }

if SERVER then
	for _, f in ipairs(EARLY) do AddCSLuaFile("mrp_combat/" .. f) end
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_combat/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_combat/" .. f) end
end

for _, f in ipairs(EARLY) do include("mrp_combat/" .. f) end

local function boot()
	if not MRP or not MRP.Settings then
		if SERVER then MsgC(Color(255, 90, 90), "[mrp_combat] mrp_core introuvable : addon non chargé.\n") end
		return
	end

	for _, f in ipairs(SHARED) do include("mrp_combat/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_combat/" .. f) end
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_combat/" .. f) end
	end

	MRP_Combat.Booted = true
	MsgC(Color(237, 107, 82), ("[mrp_combat] chargé (%d animations).\n"):format(table.Count(MRP_Combat.Clips or {})))
end

if MRP and MRP.Settings then
	boot()
else
	 
	hook.Add("Initialize", "MRP_Combat.Boot", function() boot() end)
end

