-- oink.industries
-- lua source: addons/mrp_rpd_bot/lua/autorun/mrp_rpd_bot.lua
AddCSLuaFile()























MRP_RPDBot = MRP_RPDBot or {}
MRP_RPDBot.Version = "1.0.0"

local SHARED_FILES = { "sh_settings.lua" }
local SERVER_FILES = { "sv_api.lua", "sv_effectif.lua", "sv_police.lua" }

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_rpd_bot/" .. f) end
end

local function boot()
	if not MRP or not MRP.Settings then
		MsgC(Color(255, 90, 90), "[mrp_rpd_bot] mrp_core introuvable : pont vers le bot RPD non chargé.\n")
		return
	end

	for _, f in ipairs(SHARED_FILES) do include("mrp_rpd_bot/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_rpd_bot/" .. f) end
		print(("[mrp_rpd_bot] pont vers le bot RPD v%s chargé"):format(MRP_RPDBot.Version))
	end
end

if MRP and MRP.Settings then boot() else hook.Add("Initialize", "MRP_RPDBot.Boot", boot) end

