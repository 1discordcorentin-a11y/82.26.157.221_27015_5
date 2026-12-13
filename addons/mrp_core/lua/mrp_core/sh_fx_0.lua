-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/sh_fx.lua
















MRP = MRP or {}
MRP.Fx = MRP.Fx or {}

local Fx = MRP.Fx

Fx.NET = "mrp_core.Fx"

 
 
Fx.Names = {
	Money = 2,       
	Stamp = 2,       
	Confetti = 2,    
	Tag = 2,         
	FloatText = 3,   
	Combo = 2,       
	Stars = 2,       
	Card = 1,        
	Burst = 3,       
	Shake = 2,       
	Ecran = 2,       
}

 
Fx.Tons = { ok = true, ko = true, record = true, rare = true }

 
Fx.Genres = {
	"eclats", "etincelles", "poussiere", "eau", "copeaux", "feuilles", "billets", "fumee", "neige",
}

 
Fx.GenresEcran = { "neige" }

 
Fx.Raretes = { "Commun", "Peu commun", "Rare", "Très rare", "Légendaire" }

 
 
 

local Settings = MRP.Settings

if Settings then
	Settings.Addon("mrp_metiers", "Métiers",
		"Effets, clients PNJ, collections, améliorations d'outil et paie des métiers", "briefcase")

	Settings.Section("mrp_metiers", "fx", "Effets",
		"Ce que les métiers montrent à l'écran : billets, tampons, particules.")

	Settings.Register("mrp_metiers", {
		key = "fx_particules", type = "number", default = 400, min = 0, max = 2000, decimals = 0,
		label = "Budget de particules",
		help = "Nombre maximum de particules cartoon vivantes à la fois chez un joueur. "
			.. "Le réglage joueur « effets réduits » le divise par trois.",
	})

	Settings.Register("mrp_metiers", {
		key = "fx_par_seconde", type = "number", default = 12, min = 1, max = 60, decimals = 0,
		label = "Effets envoyés par seconde",
		help = "Au-delà, le serveur n'envoie plus d'effet à ce joueur pendant la seconde en cours "
			.. "(protège le réseau d'un métier qui en déclencherait trop).",
	})

	Settings.Register("mrp_metiers", {
		key = "fx_secousse", type = "bool", default = true,
		label = "Secousses de la vue",
		help = "Les métiers peuvent faire trembler légèrement la vue (impact, prise rare). "
			.. "Chaque joueur peut aussi les couper avec les effets réduits.",
	})
end

 
 
 
function Fx.AnglesModele(v)
	local p, y, r
	if isangle(v) then
		p, y, r = v.p, v.y, v.r
	elseif istable(v) then
		p, y, r = tonumber(v.p or v[1]), tonumber(v.y or v[2]), tonumber(v.r or v[3])
	end
	if not (p and y and r) or p ~= p or y ~= y or r ~= r then return nil end
	return { math.Clamp(p, -360, 360), math.Clamp(y, -360, 360), math.Clamp(r, -360, 360) }
end

 
Fx.Vues = { profil = true }
function Fx.VueModele(v) return isstring(v) and Fx.Vues[v] and v or nil end

 
function Fx.Num(key, default)
	local v = Settings and Settings.Get("mrp_metiers", key)

	return tonumber(v) or default
end

