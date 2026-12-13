-- oink.industries
-- lua source: addons/mrp_cooking/lua/autorun/mrp_cooking.lua
AddCSLuaFile()





















MRP_Cooking = MRP_Cooking or {}

local SHARED = { "sh_config.lua", "sh_settings.lua", "sh_food.lua", "sh_sounds.lua", "sh_games.lua", "sh_catalog.lua", "sh_knife.lua", "sh_rollingpin.lua", "sh_darkrp.lua" }
local SERVER_FILES = { "sv_data.lua", "sv_hunger.lua", "sv_kitchen.lua", "sv_food.lua", "sv_prep.lua", "sv_oven.lua", "sv_orders.lua", "sv_fx.lua", "sv_net.lua" }
local CLIENT_FILES = { "cl_state.lua", "cl_parts.lua", "cl_screen.lua", "cl_looks.lua", "cl_cut.lua", "cl_pan.lua", "cl_prep.lua", "cl_fridge.lua", "cl_manage.lua", "cl_editor.lua" }

 
 
if SERVER then
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_cooking/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_cooking/" .. f) end
end

local loaded = false

local function boot()
	if loaded then return end

	if not istable(MRP) or not MRP.Settings then
		MsgC(Color(255, 179, 64), "[mrp_cooking] mrp_core introuvable : cuisine non chargée.\n")
		return
	end

	loaded = true

	for _, f in ipairs(SHARED) do include("mrp_cooking/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_cooking/" .. f) end
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_cooking/" .. f) end
	end
end

if istable(MRP) and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "MRP_Cooking.Boot", boot)
end

