-- oink.industries
-- lua source: addons/mrp_mairie/lua/autorun/mrp_mairie.lua
















AddCSLuaFile()

MRP_Mairie = MRP_Mairie or {}
MRP_Mairie.Version = "0.5.1"

local SHARED = {
	"mrp_mairie/sh_config.lua",
	"mrp_mairie/sh_settings.lua",
	"mrp_mairie/sh_election.lua",
	"mrp_mairie/sh_regime.lua",
	"mrp_mairie/sh_guichet.lua",
	"mrp_mairie/sh_phone.lua",
	"mrp_mairie/sh_services.lua",
}

local SERVER_FILES = {
	"mrp_mairie/sv_caisse.lua",
	"mrp_mairie/sv_demandes.lua",
	"mrp_mairie/sv_ville.lua",
	"mrp_mairie/sv_actions.lua",
	"mrp_mairie/sv_poste.lua",
	"mrp_mairie/sv_election.lua",
	"mrp_mairie/sv_regime.lua",
	"mrp_mairie/sv_panique.lua",
	"mrp_mairie/sv_coffre.lua",
	"mrp_mairie/sv_rancon.lua",
	"mrp_mairie/sv_phone.lua",
	"mrp_mairie/sv_staff.lua",
}

local CLIENT_FILES = {
	"mrp_mairie/cl_annonce.lua",
	"mrp_mairie/cl_mairie.lua",
	"mrp_mairie/cl_poste.lua",
	"mrp_mairie/cl_balise.lua",
	"mrp_mairie/cl_titre.lua",    
}

if SERVER then
	for _, path in ipairs(SHARED) do AddCSLuaFile(path) end
	for _, path in ipairs(CLIENT_FILES) do AddCSLuaFile(path) end
end

local function boot()
	if not MRP or not MRP.Net or not MRP.Settings then
		MsgC(Color(255, 90, 90), "[mrp_mairie] mrp_core introuvable : mairie non chargée.\n")
		return
	end

	for _, path in ipairs(SHARED) do include(path) end

	if SERVER then
		for _, path in ipairs(SERVER_FILES) do include(path) end
	else
		 
		 
		for _, path in ipairs(CLIENT_FILES) do
			if file.Exists(path, "LUA") then include(path) end
		end
	end

	MRP_Mairie.Booted = true

	hook.Run("MRP_Mairie.Loaded")

	MsgC(Color(245, 162, 125), ("[mrp_mairie] v%s chargée.\n"):format(MRP_Mairie.Version))
end

if MRP and MRP.Net and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "MRP_Mairie.Boot", boot)
end

