-- oink.industries
-- lua source: addons/mrp_delits/lua/mrp_delits/sh_config.lua













local D = MRP_Delits

D.Addon = "mrp_delits"
D.Privilege = "mrp_delits"
D.Tag = "[mrp_delits]"

 
D.SPEC = "tire"

D.Net = {
	Receleur = "mrp_delits.Receleur",    
	Action = "mrp_delits.Action",        
	Vol = "mrp_delits.Vol",              
	Admin = "mrp_delits.Admin",          
}

 
D.NWSpec = "mrp_delits_spec"            

 
 
MRP.Receleur = MRP.Receleur or {}
MRP.Receleur.Affaires = MRP.Receleur.Affaires or {}
MRP.Receleur.Affaires.delits = MRP.Receleur.Affaires.delits or {}
MRP.Receleur.Affaires.delits.label = "Vol à la tire"
MRP.Receleur.Affaires.delits.desc = "Apprendre à faire les poches des passants."
MRP.Receleur.Affaires.delits.icon = "eye"
MRP.Receleur.Affaires.delits.bouton = "Voir"

D.ACT_APPRENDRE = 1

 
D.VOL_DEBUT = 1
D.VOL_ARRET = 2
D.VOL_REUSSI = 3
D.VOL_VIDE = 4

if SERVER then
	MRP.RegisterPrivilege(D.Privilege, "superadmin",
		"Délits : régler le vol à la tire, retirer la capacité à un personnage")
end

 
 
D.MAINS = "mrp_combat_main"

 
function D.ArmeOk(ply)
	local wep = IsValid(ply) and ply:GetActiveWeapon()
	if not IsValid(wep) then return false end
	return wep:GetClass() ~= ((MRP_ID and MRP_ID.HANDS) or D.MAINS)
end

 
 
 

D.Defaults = D.Defaults or {}

 
function D.Get(key)
	local v = MRP.Settings and MRP.Settings.Get(D.Addon, key)
	if v == nil then return D.Defaults[key] end
	return v
end

 
function D.Num(key)
	local v = tonumber(D.Get(key)) or tonumber(D.Defaults[key]) or 0
	if v ~= v then return 0 end
	return v
end

local function register(def)
	D.Defaults[def.key] = def.default
	if MRP.Settings then MRP.Settings.Register(D.Addon, def) end
end

local function section(id, label, help)
	if MRP.Settings then MRP.Settings.Section(D.Addon, id, label, help) end
end

 
 
 

if MRP.Settings then
	MRP.Settings.Addon(D.Addon, "Délits",
		"Le vol à la tire : appris chez le receleur, dans le dos d'un joueur", "eye")
end

section("capacite", "La capacité", "S'apprend chez Le Receleur, une fois pour toutes, par personnage.")

register({ key = "actif", type = "bool", default = true,
	label = "Vol à la tire ouvert", help = "Décoché : plus personne ne peut voler ni l'apprendre." })
register({ key = "prix", type = "number", default = 80000, min = 0, max = 10000000,
	label = "Prix d'apprentissage ($)", help = "Payé au receleur." })
register({ key = "niveau", type = "number", default = 5, min = 0, max = 200,
	label = "Niveau minimum", help = "Pour l'apprendre et pour voler." })

section("geste", "Le geste", "Dans le dos d'un joueur, maintenir E pendant la jauge sans le lâcher.")

register({ key = "duree", type = "number", default = 4, min = 0.5, max = 30, decimals = 1,
	label = "Durée de la jauge (s)", help = "S'il se retourne, s'éloigne ou qu'on lâche E, c'est raté." })
register({ key = "portee", type = "number", default = 70, min = 40, max = 200,
	label = "Portée (unités)", help = "Distance maximale à la victime pendant le geste." })
register({ key = "angle", type = "number", default = 120, min = 90, max = 180,
	label = "Angle « par derrière » (degrés)",
	help = "180 : pile dans son dos. 120 : on tolère d'être un peu de côté. Jamais de face." })
register({ key = "delai", type = "number", default = 60, min = 0, max = 3600,
	label = "Délai entre deux vols (s)", help = "Pour le voleur, réussi ou non." })
register({ key = "victime_delai", type = "number", default = 300, min = 0, max = 7200,
	label = "Une même victime, pas avant (s)" })

section("cibles", "Qui ne se vole pas", "Les joueurs qu'on ne peut pas voler, cochés un par un.")

register({ key = "proteger_menotte", type = "bool", default = true,
	label = "Menottés et escortés", help = "Un joueur aux menottes, escorté ou non, garde ses poches." })
register({ key = "proteger_detenu", type = "bool", default = true,
	label = "Détenus", help = "Un joueur en prison ou en cellule." })
register({ key = "proteger_staff", type = "bool", default = true,
	label = "Staff en poste", help = "Un membre de l'équipe en service." })

section("somme", "La somme", "Tirée au hasard entre les deux bornes, jamais plus que ce qu'il a sur lui.")

register({ key = "gain_min", type = "number", default = 500, min = 0, max = 10000000,
	label = "Somme prise, au moins ($)" })
register({ key = "gain_max", type = "number", default = 2000, min = 0, max = 10000000,
	label = "Somme prise, au plus ($)" })
register({ key = "prevenir", type = "bool", default = true,
	label = "Prévenir la victime",
	help = "Elle voit qu'on vient de lui faire les poches, et combien, sans savoir qui." })

 
 
 

D.ADMIN_LISTE = 1       
D.ADMIN_RETIRER = 2     

local function geste(n)
	return function()
		net.Start(D.Net.Admin)
			net.WriteUInt(n, 4)
		net.SendToServer()
	end
end

section("staff", "Équipe", "Gestes du staff. Le personnage visé l'est au réticule.")

if MRP.Settings then
	MRP.Settings.Register(D.Addon, { key = "staff_liste", type = "action",
		label = "Voleurs connectés", help = "Qui sait faire les poches parmi les connectés.",
		button = "Voir la liste", icon = "users", variant = "secondary", onClick = geste(D.ADMIN_LISTE) })
	MRP.Settings.Register(D.Addon, { key = "staff_retirer", type = "action",
		label = "Retirer la capacité au personnage visé", help = "Rien n'est remboursé.",
		button = "Retirer", icon = "trash", variant = "danger", onClick = geste(D.ADMIN_RETIRER) })
end

