-- oink.industries
-- lua source: addons/mrp_discord/lua/autorun/mrp_discord.lua
AddCSLuaFile()
























MRP_Discord = MRP_Discord or {}
MRP_Discord.Version = "2.4.0"

local SHARED_FILES = { "sh_settings.lua" }
local SERVER_FILES = { "sv_api.lua", "sv_discord.lua", "sv_profil.lua", "sv_annonces.lua", "sv_site.lua", "sv_blocage.lua", "sv_achats.lua" }
local CLIENT_FILES = { "cl_discord.lua" }

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_discord/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_discord/" .. f) end
end

local function boot()
	if not MRP or not MRP.Settings then
		MsgC(Color(255, 90, 90), "[mrp_discord] mrp_core introuvable : liaison Discord non chargée.\n")
		return
	end

	for _, f in ipairs(SHARED_FILES) do include("mrp_discord/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_discord/" .. f) end
		print(("[mrp_discord] liaison Discord v%s chargée"):format(MRP_Discord.Version))
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_discord/" .. f) end
	end
end

if MRP and MRP.Settings then boot() else hook.Add("Initialize", "MRP_Discord.Boot", boot) end

