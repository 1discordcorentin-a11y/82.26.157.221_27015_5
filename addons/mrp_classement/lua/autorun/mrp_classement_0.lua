-- oink.industries
-- lua source: addons/mrp_classement/lua/autorun/mrp_classement.lua

















AddCSLuaFile()

MRP_Classement = MRP_Classement or {}
MRP_Classement.Version = "1.0.0"

local SHARED = {
	"mrp_classement/sh_config.lua",
	"mrp_classement/sh_settings.lua",
}

local SERVER_FILES = {
	"mrp_classement/sv_classement.lua",
	"mrp_classement/sv_ecran.lua",
}

local CLIENT_FILES = {
	"mrp_classement/cl_tableau.lua",
	"mrp_classement/cl_classement.lua",
}

if SERVER then
	for _, path in ipairs(SHARED) do AddCSLuaFile(path) end
	for _, path in ipairs(CLIENT_FILES) do AddCSLuaFile(path) end
end

local function boot()
	if not MRP or not MRP.Net or not MRP.Settings then
		MsgC(Color(255, 90, 90), "[mrp_classement] mrp_core introuvable : tableau d'honneur non chargé.\n")
		return
	end

	for _, path in ipairs(SHARED) do include(path) end

	if SERVER then
		for _, path in ipairs(SERVER_FILES) do include(path) end
	else
		for _, path in ipairs(CLIENT_FILES) do include(path) end
	end

	MRP_Classement.Booted = true

	MsgC(Color(245, 162, 125), ("[mrp_classement] v%s chargé.\n"):format(MRP_Classement.Version))
end

if MRP and MRP.Net and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "MRP_Classement.Boot", boot)
end

