-- oink.industries
-- lua source: addons/mrp_police/lua/autorun/mrp_armory.lua
















AddCSLuaFile()

MRP_Armory = MRP_Armory or {}
MRP_Armory.Version = "1.1.0"

local SHARED = {
	"mrp_armory/sh_config.lua",
	"mrp_armory/sh_settings.lua",
	"mrp_armory/sh_catalog.lua",
	"mrp_armory/sh_rules.lua",
}

local SERVER_FILES = {
	"mrp_armory/sv_data.lua",
	"mrp_armory/sv_stock.lua",
	"mrp_armory/sv_loans.lua",
	"mrp_armory/sv_serial.lua",
	"mrp_armory/sv_alert.lua",
	"mrp_armory/sv_robbery.lua",
	"mrp_armory/sv_bag.lua",
	"mrp_armory/sv_net.lua",
	"mrp_armory/sv_prefs.lua",
	"mrp_armory/sv_admin.lua",
}

local CLIENT_FILES = {
	"mrp_armory/cl_armory.lua",
	"mrp_armory/cl_robbery.lua",
	"mrp_armory/cl_hud.lua",
	"mrp_armory/cl_editor.lua",
	"mrp_armory/cl_pieces.lua",
}

if SERVER then
	for _, path in ipairs(SHARED) do AddCSLuaFile(path) end
	for _, path in ipairs(CLIENT_FILES) do AddCSLuaFile(path) end
end

local function boot()
	if not MRP or not MRP.Net or not MRP.Settings then
		MsgC(Color(255, 90, 90), "[mrp_armory] mrp_core introuvable : armurerie non chargée.\n")
		return
	end

	for _, path in ipairs(SHARED) do include(path) end

	if SERVER then
		for _, path in ipairs(SERVER_FILES) do include(path) end
	else
		for _, path in ipairs(CLIENT_FILES) do include(path) end
	end

	MRP_Armory.Booted = true

	hook.Run("MRP_Armory.Loaded")

	MsgC(Color(77, 157, 253), ("[mrp_armory] v%s chargée.\n"):format(MRP_Armory.Version))
end

if MRP and MRP.Net and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "MRP_Armory.Boot", boot)
end

