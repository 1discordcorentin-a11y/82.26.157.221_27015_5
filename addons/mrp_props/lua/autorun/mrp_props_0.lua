-- oink.industries
-- lua source: addons/mrp_props/lua/autorun/mrp_props.lua



















MRP_Props = MRP_Props or {}

MRP_Props.PRIVILEGE = "mrp_props_horsliste"

 
 
 
if MRP and MRP.RegisterPrivilege then
	MRP.RegisterPrivilege(MRP_Props.PRIVILEGE, "superadmin", "Poser des props absents des listes du serveur")
end

function MRP_Props.HorsListe(ply)
	if MRP and MRP.HasAccess then return MRP.HasAccess(ply, MRP_Props.PRIVILEGE) end

	return IsValid(ply) and ply:IsSuperAdmin()
end

AddCSLuaFile("mrp_props/cl_spawnmenu.lua")
AddCSLuaFile("mrp_props/sh_gravitygun.lua")
AddCSLuaFile("mrp_props/sh_reglages.lua")

 
 
if SERVER then
	include("mrp_props/sh_listes.lua")
	include("mrp_props/sh_interdits.lua")
	MRP_Props.DepartListes = MRP_Props.Listes
	MRP_Props.DepartInterdits = MRP_Props.Interdits
else
	MRP_Props.Listes = MRP_Props.Listes or {}
	MRP_Props.Interdits = MRP_Props.Interdits or {}
end
 
 
if SERVER or file.Exists("mrp_props/sh_gravitygun.lua", "LUA") then include("mrp_props/sh_gravitygun.lua") end

local autorises, interdits = {}, {}

 
 
local function normaliser(modele)
	modele = string.lower(modele or "")
	modele = string.Replace(modele, "\\", "/")
	modele = string.gsub(modele, "[\\/]+", "/")
	return modele
end

function MRP_Props.Reconstruire()
	autorises, interdits = {}, {}
	for _, modele in ipairs(MRP_Props.Interdits or {}) do interdits[normaliser(modele)] = true end
	local total = 0
	local function ajouter(modele)
		modele = normaliser(modele)
		if not autorises[modele] then total = total + 1 end
		autorises[modele] = true
	end
	for _, liste in ipairs(MRP_Props.Listes or {}) do
		for _, entree in ipairs(liste.contenu) do
			if isstring(entree) then ajouter(entree) end
		end
	end
	return total
end

function MRP_Props.EstAutorise(modele)
	modele = normaliser(modele)
	if modele == "" or string.find(modele, "../", 1, true) then return false end
	return autorises[modele] == true
end

 
function MRP_Props.EstInterdit(modele)
	modele = normaliser(modele)
	if string.find(modele, "../", 1, true) then return true end
	return interdits[modele] == true
end

local total = MRP_Props.Reconstruire()

if SERVER or file.Exists("mrp_props/sh_reglages.lua", "LUA") then include("mrp_props/sh_reglages.lua") end

if SERVER then
	MsgC(Color(245, 162, 125), "[MRP Props] ", color_white, total .. " modèles autorisés (fichiers de départ)\n")
	include("mrp_props/sv_whitelist.lua")
	include("mrp_props/sv_listes.lua")
else
	include("mrp_props/cl_spawnmenu.lua")
end

