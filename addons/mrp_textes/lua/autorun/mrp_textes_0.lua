-- oink.industries
-- lua source: addons/mrp_textes/lua/autorun/mrp_textes.lua



















AddCSLuaFile()

MRP_Textes = MRP_Textes or {}
MRP_Textes.Version = "1.0.0"

if SERVER then
	AddCSLuaFile("mrp_textes/sh_textes.lua")
	AddCSLuaFile("mrp_textes/cl_rendu.lua")
	AddCSLuaFile("mrp_textes/cl_editeur.lua")

	include("mrp_textes/sh_textes.lua")
	include("mrp_textes/sv_textes.lua")
	include("mrp_textes/sv_staff.lua")
else
	include("mrp_textes/sh_textes.lua")
	include("mrp_textes/cl_rendu.lua")
	include("mrp_textes/cl_editeur.lua")
end

 
MRP_Textes.DeclarerReglages()
hook.Add("Initialize", "MRP_Textes.Reglages", function() MRP_Textes.DeclarerReglages() end)

