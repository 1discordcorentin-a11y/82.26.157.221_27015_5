-- oink.industries
-- lua source: addons/mrp_miner/lua/autorun/mrp_miner.lua
AddCSLuaFile()














MRP_Miner = MRP_Miner or {}

local EARLY = { "sh_config.lua", "sh_job.lua" }
local SHARED = { "sh_settings.lua", "sh_coffre.lua", "sh_anchors.lua", "sh_talents.lua", "sh_tool.lua", "sh_ingot.lua", "sh_filon.lua", "sh_hub.lua", "sh_packer.lua", "sh_power.lua", "sh_pickaxe.lua" }
local SERVER_FILES = { "sv_player.lua", "sv_talents.lua", "sv_mine.lua", "sv_smelt.lua", "sv_packer.lua", "sv_buyer.lua", "sv_trader.lua", "sv_place.lua", "sv_flow.lua", "sv_hub.lua", "sv_power.lua", "sv_build.lua", "sv_net.lua", "sv_coffre.lua" }
local CLIENT_FILES = { "cl_materials.lua", "cl_core.lua", "cl_fx.lua", "cl_plates.lua", "cl_panels.lua", "cl_hud.lua", "cl_bag.lua", "cl_talents.lua", "cl_hub.lua", "cl_buyer.lua", "cl_trader.lua", "cl_power.lua", "cl_admin.lua", "cl_juice.lua", "cl_coffre.lua" }

if SERVER then
	for _, f in ipairs(EARLY) do AddCSLuaFile("mrp_miner/" .. f) end
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_miner/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_miner/" .. f) end
end

for _, f in ipairs(EARLY) do include("mrp_miner/" .. f) end

local function boot()
	if MRP_Miner.Booted then return end

	if not MRP or not MRP.Settings then
		if SERVER then MsgC(Color(255, 90, 90), "[mrp_miner] mrp_core introuvable : addon non chargé.\n") end
		return
	end

	for _, f in ipairs(SHARED) do include("mrp_miner/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_miner/" .. f) end
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_miner/" .. f) end
	end

	MRP_Miner.Booted = true
	MsgC(Color(150, 160, 175), "[mrp_miner] chargé.\n")
end

if MRP and MRP.Settings then
	boot()
else
	 
	hook.Add("Initialize", "MRP_Miner.Boot", function() boot() end)
end

