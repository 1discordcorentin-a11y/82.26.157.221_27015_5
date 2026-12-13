-- oink.industries
-- lua source: addons/mrp_contenu/lua/autorun/mrp_contenu.lua
AddCSLuaFile()























MRP_Contenu = MRP_Contenu or {}
MRP_Contenu.Version = "1.2.0"

if SERVER then
	AddCSLuaFile("mrp_contenu/sh_config.lua")
	AddCSLuaFile("mrp_contenu/cl_contenu.lua")
end

local function boot()
	if not MRP or not MRP.Settings then
		MsgC(Color(255, 90, 90), "[mrp_contenu] mrp_core introuvable : contenu non gere.\n")
		return
	end

	include("mrp_contenu/sh_config.lua")

	if SERVER then
		include("mrp_contenu/sv_contenu.lua")
		print(("[mrp_contenu] v%s chargé"):format(MRP_Contenu.Version))
	else
		include("mrp_contenu/cl_contenu.lua")
	end
end

 
if MRP and MRP.Settings then boot() else hook.Add("Initialize", "MRP_Contenu.Boot", boot) end

