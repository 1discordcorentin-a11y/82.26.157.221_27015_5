-- oink.industries
-- lua source: addons/mrp_tagsteam/lua/autorun/mrp_tagsteam.lua
AddCSLuaFile()


















MRP_TagSteam = MRP_TagSteam or {}
MRP_TagSteam.Version = "1.0.0"

local SHARED_FILES = { "sh_settings.lua" }
local SERVER_FILES = { "sv_tagsteam.lua" }
local CLIENT_FILES = { "cl_tagsteam.lua" }

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_tagsteam/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_tagsteam/" .. f) end
end

local function boot()
	if not MRP or not MRP.Settings then
		MsgC(Color(255, 90, 90), "[mrp_tagsteam] mrp_core introuvable : tag Steam non chargé.\n")
		return
	end

	for _, f in ipairs(SHARED_FILES) do include("mrp_tagsteam/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_tagsteam/" .. f) end
		print(("[mrp_tagsteam] tag Steam v%s chargé"):format(MRP_TagSteam.Version))
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_tagsteam/" .. f) end
	end
end

if MRP and MRP.Settings then boot() else hook.Add("Initialize", "MRP_TagSteam.Boot", boot) end

