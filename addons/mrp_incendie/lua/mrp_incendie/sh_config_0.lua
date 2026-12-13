-- oink.industries
-- lua source: addons/mrp_incendie/lua/mrp_incendie/sh_config.lua







local I = MRP_Incendie

I.Privilege = "mrp_incendie_manage"

I.BorneModel = "models/props/cs_assault/firehydrant.mdl"

 
I.Burnable = {
	[MAT_DIRT] = true, [MAT_WOOD] = true, [MAT_COMPUTER] = true, [MAT_FOLIAGE] = true,
	[MAT_PLASTIC] = true, [MAT_SAND] = true, [MAT_SLOSH] = true, [MAT_TILE] = true,
	[MAT_GRASS] = true, [MAT_VENT] = true,
}

 
I.PoseKinds = { depart = "incendie.depart", borne = "incendie.borne" }

 
I.DefaultJobs = "pompier, chefrfd"
I.DefaultEngines = "mtl_firetruck2, mtl_firetruck1, mtl_firetruck_ladder, mtl_firetruck_tiller, mtl_hazmat_truck_fdlc"


















I.NatureOrder = { "ordinaire", "electrique", "gaz" }

I.DefaultCoffret = "models/props_lab/powerbox01a.mdl"
I.DefaultVanne = "models/props_junk/propane_tank001a.mdl"

I.Natures = {
	ordinaire = { label = "Feu ordinaire", poids = 50 },
	electrique = {
		label = "Feu électrique", cut = true, poids = 25, modele = I.DefaultCoffret,
		cutTitle = "Coffret électrique", cutVerb = "Couper le courant", cutDone = "Courant coupé",
		pending = "courant à couper",
		advice = "Coupez le courant au coffret avant d'arroser, ou prenez l'extincteur.",
		blocked = "Feu électrique : la lance n'y fait rien. Coupez le courant au coffret, ou prenez l'extincteur.",
		doneMsg = "Courant coupé : la lance peut attaquer.",
	},
	gaz = {
		label = "Fuite de gaz", cut = true, poids = 25, modele = I.DefaultVanne,
		cutTitle = "Vanne de gaz", cutVerb = "Fermer la vanne", cutDone = "Vanne fermée",
		pending = "vanne ouverte",
		advice = "Fermez la vanne de gaz, sinon le feu repart.",
		blocked = "Le gaz alimente le feu : fermez la vanne, sinon il repart.",
		doneMsg = "Vanne fermée : le feu ne repartira plus de lui-même.",
	},
}

 
I.NatureIndex = {}
for i, id in ipairs(I.NatureOrder) do I.NatureIndex[id] = i end

 
function I.ParseList(text)
	local set = {}
	for item in string.gmatch(string.lower(tostring(text or "")), "[^,%s]+") do set[item] = true end
	return set
end

 
 
 
local SON = "modernlyrp/incendie/"

I.Sounds = {
	ext_loop    = SON .. "extincteur_jet_loop_01.wav",
	ext_stop    = SON .. "extincteur_arret_01.ogg",
	ext_empty   = SON .. "extincteur_vide_01.ogg",
	hose_loop   = SON .. "lance_jet_loop_01.wav",
	hose_open   = SON .. "lance_ouverture_01.ogg",
	hose_close  = SON .. "lance_fermeture_01.ogg",
	axe_swing   = { SON .. "hache_air_01.ogg", SON .. "hache_air_02.ogg" },
	axe_wood    = { SON .. "hache_bois_01.ogg", SON .. "hache_bois_02.ogg" },
	axe_metal   = SON .. "hache_metal_01.ogg",
	axe_door    = SON .. "hache_porte_01.ogg",
	molo_light  = SON .. "molotov_allumage_01.ogg",
	molo_throw  = SON .. "molotov_lancer_01.ogg",
	molo_impact = SON .. "molotov_impact_01.ogg",
}

 
function I.Sound(key)
	local s = I.Sounds[key] or key
	return istable(s) and s[math.random(#s)] or s
end

