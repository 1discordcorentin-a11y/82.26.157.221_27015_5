-- oink.industries
-- lua source: addons/mrp_deratiseur/lua/mrp_deratiseur/sh_config.lua








local B = MRP_Deratiseur

B.Privilege = "mrp_deratiseur_manage"
B.JobCommand = "deratiseur"
B.MetierID = "deratiseur"            
B.QuestVerb = "deratiseur.intervention"
B.Company = "Rockford Pest Control"

B.Classes = {
	bureau = "mrp_deratiseur_bureau",
	pest = "mrp_deratiseur_nuisible",
	trap = "mrp_deratiseur_piege",
	sprayer = "mrp_deratiseur_pulve",
}

 
 
 
 
 
 
 

B.Models = {
	bureau  = { final = "models/mrp/character/corps/homme_v1.mdl", placeholder = "models/mrp/character/corps/femme_v2.mdl" },
	 
	sprayer = { final = "models/modernlyrp/metiers/deratiseur/v2/pulverisateur.mdl", placeholder = "models/weapons/w_bugbait.mdl" },
	trap    = { final = "models/modernlyrp/metiers/deratiseur/v2/tapette.mdl", placeholder = "models/props_lab/box01a.mdl" },
}

 
 
 
B.HandsViewModel = { model = "models/weapons/cstrike/c_pist_p228.mdl", bone = "v_weapon.p228_Parent" }

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

B.RatModel = "models/vermin/rat.mdl"
B.RoachModel = "models/vermin/cockroach.mdl"

B.Sounds = {
	idle = { "vermin/rat_idle1.mp3", "vermin/rat_idle2.mp3", "vermin/rat_idle3.mp3" },
	hurt = { "vermin/rat_injured1.mp3" },
	eat = "vermin/eating.mp3",
}

B.Species = {
	{
		id = "cafard", nom = "Cafard américain", rarete = 1, prime = 30, chance = 35,
		hp = 0.6, speed = 230, wander = 80, size = { 3, 5 },
		model = B.RoachModel, skins = { 0 }, scale = 0.8, cri = false, prise = "jet",
		desc = "Il survit à tout, sauf à vous.",
	},
	{
		id = "rat", nom = "Rat d'égout", rarete = 1, prime = 45, chance = 50,
		hp = 1.0, speed = 190, wander = 60, size = { 18, 26 },
		model = B.RatModel, skins = { 0, 1, 3 }, scale = 1, cri = true, prise = "piege",
		desc = "Le grand classique des sous-sols de Rockford.",
	},
	{
		id = "rat_noir", nom = "Rat noir", rarete = 2, prime = 80, chance = 10,
		hp = 1.2, speed = 220, wander = 70, size = { 16, 22 },
		model = B.RatModel, skins = { 2 }, scale = 0.9, cri = true, prise = "piege",
		desc = "Le rat des greniers : grimpeur, méfiant, et plus vif que son cousin.",
	},
	{
		id = "rat_labo", nom = "Rat blanc de laboratoire", rarete = 3, prime = 220, chance = 2,  
		hp = 1.6, speed = 210, wander = 55, size = { 20, 25 },
		model = B.RatModel, skins = { 4 }, scale = 1, cri = true, prise = "piege",
		desc = "Échappé d'un labo du campus ? Personne ne veut en parler.",
	},
	{
		id = "albinos", nom = "Rat albinos", rarete = 4, prime = 600, chance = 1,
		hp = 1.4, speed = 300, wander = 90, size = { 20, 28 },
		model = B.RatModel, skins = { 5 }, scale = 1, cri = true, prise = "piege",
		desc = "Les yeux rouges, un sur cent. Les collectionneurs en parlent à voix basse.",
	},
}

B.SpeciesByID = {}
for i, s in ipairs(B.Species) do
	s.index = i
	B.SpeciesByID[s.id] = s
end

 
 
 
 
 
 
 
 
 
 
 

B.Kinds = {
	{ id = "classique",  nom = "Intervention",         poids = 40 },
	{ id = "inspection", nom = "Inspection sanitaire", poids = 15 },
	{ id = "nid",        nom = "Le nid",               poids = 15 },
	{ id = "tournee",    nom = "La tournée",           poids = 15 },
	{ id = "cachette",   nom = "Rats planqués",        poids = 15 },
}

B.KindsByID = {}
for i, k in ipairs(B.Kinds) do
	k.index = i
	B.KindsByID[k.id] = k
end

 
 
 

function B.IsExterminator(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	return job ~= nil and job.command == B.JobCommand
end

 
function B.TakenBy(sp, how)
	if isstring(sp) then sp = B.SpeciesByID[sp] end
	return sp ~= nil and (sp.prise or "jet") == how
end

 
function B.PickModel(final, placeholder)
	if final and final ~= "" and util.IsValidModel(final) then return final end
	return placeholder
end

