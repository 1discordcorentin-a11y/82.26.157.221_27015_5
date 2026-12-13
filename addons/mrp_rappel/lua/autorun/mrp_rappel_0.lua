-- oink.industries
-- lua source: addons/mrp_rappel/lua/autorun/mrp_rappel.lua
AddCSLuaFile()



























MRP_Rappel = MRP_Rappel or {}
MRP_Rappel.Version = "1.0.0"
MRP_Rappel.Ropes = MRP_Rappel.Ropes or {}

local SHARED_FILES = { "sh_settings.lua", "sh_rappel.lua" }
local SERVER_FILES = { "sv_rappel.lua" }
local CLIENT_FILES = { "cl_rappel.lua", "cl_hud.lua" }

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_rappel/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_rappel/" .. f) end
end

local function boot()
	if not MRP or not MRP.Settings then
		MsgC(Color(255, 90, 90), "[mrp_rappel] mrp_core introuvable : rappel non chargé.\n")
		return
	end

	for _, f in ipairs(SHARED_FILES) do include("mrp_rappel/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_rappel/" .. f) end
		print(("[mrp_rappel] rappel v%s chargé"):format(MRP_Rappel.Version))
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_rappel/" .. f) end
	end
end

 
 
if MRP and MRP.Settings then boot() else hook.Add("Initialize", "MRP_Rappel.Boot", boot) end

