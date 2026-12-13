-- oink.industries
-- lua source: addons/mrp_tabac/lua/autorun/mrp_tabac.lua


















AddCSLuaFile()

MRP_Tabac = MRP_Tabac or {}
MRP_Tabac.Cig = MRP_Tabac.Cig or {}
MRP_Tabac.Vape = MRP_Tabac.Vape or {}

if SERVER then
	AddCSLuaFile("mrp_tabac/sh_config.lua")
	AddCSLuaFile("mrp_tabac/sh_vape.lua")
	AddCSLuaFile("mrp_tabac/cl_fumee.lua")
	AddCSLuaFile("mrp_tabac/cl_tabac.lua")
	AddCSLuaFile("mrp_tabac/cl_cigarette_bras.lua")
	AddCSLuaFile("mrp_tabac/cl_vape.lua")
	AddCSLuaFile("mrp_tabac/cl_vape_bras.lua")
	AddCSLuaFile("mrp_tabac/cl_aide.lua")
end

include("mrp_tabac/sh_config.lua")
include("mrp_tabac/sh_vape.lua")

if SERVER then
	include("mrp_tabac/sv_tabac.lua")
	include("mrp_tabac/sv_vape.lua")
else
	include("mrp_tabac/cl_tabac.lua")
	include("mrp_tabac/cl_cigarette_bras.lua")
	include("mrp_tabac/cl_vape.lua")
	include("mrp_tabac/cl_vape_bras.lua")
	include("mrp_tabac/cl_aide.lua")
end

 
 
for _, c in ipairs(MRP_Tabac.Couleurs) do
	weapons.Register({
		Base = "weapon_mrp_vape",
		PrintName = "Vape XROS 2 - " .. c.nom,
		Category = "ModernlyRP - Tabac",
		Spawnable = true,
		AdminOnly = true,
		IconOverride = c.icone,
		VapeSkin = c.skin,
	}, "weapon_mrp_vape_" .. c.id)
end

for _, c in ipairs(MRP_Tabac.PaquetCouleurs) do
	weapons.Register({
		Base = "weapon_mrp_paquet",
		PrintName = "Paquet de cigarettes - " .. c.nom,
		Category = "ModernlyRP - Tabac",
		Spawnable = true,
		AdminOnly = true,
		IconOverride = "entities/weapon_mrp_paquet_" .. c.id .. ".png",
		PaquetSkin = c.skin,
	}, "weapon_mrp_paquet_" .. c.id)
end

