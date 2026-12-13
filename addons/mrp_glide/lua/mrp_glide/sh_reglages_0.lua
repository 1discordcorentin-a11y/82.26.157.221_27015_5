-- oink.industries
-- lua source: addons/mrp_glide/lua/mrp_glide/sh_reglages.lua
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

local GL = MRP_Glide

if not ( MRP and MRP.Settings and MRP.Settings.Register ) then return end

local S = MRP.Settings
local ID = "mrp_glide"

local KEYS = {}

local function register( def )
	KEYS[def.key] = true
	S.Register( ID, def )
end

local function get( key, def )
	local v = S.Get( ID, key )
	if v == nil then return def end
	return v
end

 
 
 

S.Section( ID, "types", "Permis, ceinture et eau",
	"Une ligne par type de véhicule de Glide. Un type sans ligne ne demande pas de permis, n'a pas de ceinture "
	.. "et flotte comme Glide le prévoit (les bateaux, les avions)." )

register( {
	key = "types", type = "rows", depart = true, maxrows = 16, maxkey = 24,
	default = {
		{ key = "CAR",        permis = true,  ceinture = true,  eau = true, delai = 4, remplissage = 4,  vidange = 5 },
		{ key = "MOTORCYCLE", permis = true,  ceinture = false, eau = true, delai = 2, remplissage = 6,  vidange = 6 },
		{ key = "TANK",       permis = false, ceinture = false, eau = true, delai = 0, remplissage = 10, vidange = 5 },
		{ key = "UNDEFINED",  permis = false, ceinture = false, eau = true, delai = 4, remplissage = 4,  vidange = 5 },
	},
	label = "Types de véhicule",
	help = "Permis : seule la place du conducteur le demande ; quand l'auto-école est installée, c'est elle qui "
		.. "décide, par catégorie de permis et par véhicule (onglet Auto-école), et cette colonne ne sert plus. Ceinture : détachée, un choc assez rapide éjecte "
		.. "(la moto éjecte déjà d'elle-même). Prend l'eau : le véhicule flotte le délai indiqué, puis se "
		.. "remplit (part de la cabine par seconde), noie son moteur et coule ; il se vide une fois sorti.",
	addlabel = "Ajouter un type…",
	options = function()
		local out = {}
		for name in SortedPairs( Glide and Glide.VEHICLE_TYPE or {} ) do out[#out + 1] = { value = name, label = name } end
		return out
	end,
	columns = {
		{ key = "permis", label = "Permis (sans auto-école)", type = "bool", default = false },
		{ key = "ceinture", label = "Ceinture", type = "bool", default = false },
		{ key = "eau", label = "Prend l'eau", type = "bool", default = true },
		{ key = "delai", label = "Flotte (s)", type = "number", min = 0, max = 60, decimals = 0, default = 4 },
		{ key = "remplissage", label = "Remplissage (%/s)", type = "number", min = 1, max = 50, decimals = 1, default = 4 },
		{ key = "vidange", label = "Vidange (%/s)", type = "number", min = 1, max = 50, decimals = 1, default = 5 },
	},
} )

 
 
 

S.Section( ID, "ceinture_eau", "Ceinture et noyade" )

register( {
	key = "belt_enabled", type = "bool", default = true,
	label = "Ceinture et éjection au choc",
	help = "Décoché : plus de ceinture, plus d'éjection au choc (sauf celle de la moto, propre à Glide).",
} )

register( {
	key = "belt_min_kmh", type = "number", default = 40, min = 10, max = 200, decimals = 0, suffix = " km/h",
	label = "Éjection à partir de",
	help = "En dessous, personne n'est éjecté, ceinture ou pas. Le choc doit en plus être un vrai accident.",
} )

register( {
	key = "belt_chime_kmh", type = "number", default = 10, min = 0, max = 100, decimals = 0, suffix = " km/h",
	label = "Carillon de rappel à partir de",
	help = "Moteur allumé, ceinture détachée : le carillon sonne au-delà de cette vitesse. Seul le conducteur l'entend.",
} )

register( {
	key = "water_enabled", type = "bool", default = true,
	label = "Les véhicules prennent l'eau",
	help = "Décoché : tous les véhicules gardent la flottaison de Glide.",
} )

register( {
	key = "water_drown", type = "number", default = 15, min = 1, max = 100, decimals = 0, suffix = " %",
	label = "Moteur noyé à",
	help = "Remplie à ce point, la cabine noie le moteur : il s'éteint et ne repart pas avant d'être vidé.",
} )

register( {
	key = "water_fx_dist", type = "number", default = 2000, min = 300, max = 6000, decimals = 0, suffix = " u",
	label = "Bruits et bulles jusqu'à",
	help = "Les joueurs plus loin ne voient ni n'entendent un véhicule qui coule.",
} )

 
 
 

S.Section( ID, "plafonds", "Pompes et bornes : plafonds",
	"Le crédit appartient à la pompe : ce qui reste après un plein sert au suivant. Le plafond l'empêche de "
	.. "devenir un coffre-fort." )

register( {
	key = "pump_credit", type = "number", default = 200, min = 20, max = 2000, decimals = 0, suffix = " L",
	label = "Crédit d'une pompe",
	help = "Ce qu'une pompe peut retenir de carburant payé d'avance.",
} )

register( {
	key = "pump_purchase", type = "number", default = 100, min = 10, max = 1000, decimals = 0, suffix = " L",
	label = "Achat en une fois (pompe)",
} )

register( {
	key = "charger_credit", type = "number", default = 250, min = 20, max = 2000, decimals = 0, suffix = " kWh",
	label = "Crédit d'une borne",
} )

register( {
	key = "charger_purchase", type = "number", default = 125, min = 10, max = 1000, decimals = 0, suffix = " kWh",
	label = "Achat en une fois (borne)",
} )

 
 
 

function GL.AppliquerReglages()
	local cfg = GL.CFG
	if not cfg then return end

	local license, belt, water = {}, {}, {}
	local physique = cfg.Water.Physique or {}

	for _, r in ipairs( istable( get( "types" ) ) and get( "types" ) or {} ) do
		if isstring( r.key ) then
			if r.permis then license[r.key] = true end
			if r.ceinture then belt[r.key] = true end

			if r.eau ~= false then
				local p = table.Copy( physique[r.key] or {} )
				p.Delay = tonumber( r.delai ) or 4
				p.FillRate = ( tonumber( r.remplissage ) or 4 ) / 100
				p.DrainRate = ( tonumber( r.vidange ) or 5 ) / 100
				water[r.key] = p
			end
		end
	end

	cfg.LicenseTypes = license
	cfg.Belt.Types = belt
	cfg.Belt.Enabled = get( "belt_enabled", true ) ~= false
	cfg.Belt.MinEjectKmh = tonumber( get( "belt_min_kmh", 40 ) ) or 40
	cfg.Belt.ChimeKmh = tonumber( get( "belt_chime_kmh", 10 ) ) or 10
	cfg.Water.Types = water
	cfg.Water.Enabled = get( "water_enabled", true ) ~= false
	cfg.Water.EngineDrownFill = ( tonumber( get( "water_drown", 15 ) ) or 15 ) / 100
	cfg.Water.EffectsDistance = tonumber( get( "water_fx_dist", 2000 ) ) or 2000

	local Fuel = GL.Fuel
	if Fuel then
		Fuel.MaxCredit = tonumber( get( "pump_credit", 200 ) ) or 200
		Fuel.MaxPurchase = tonumber( get( "pump_purchase", 100 ) ) or 100
		Fuel.MaxCreditKWh = tonumber( get( "charger_credit", 250 ) ) or 250
		Fuel.MaxPurchaseKWh = tonumber( get( "charger_purchase", 125 ) ) or 125
	end

	if SERVER and Glide then
		if GL.License and GL.License.ResolveTypes then GL.License.ResolveTypes() end
		if GL.Water and GL.Water.Refresh then GL.Water.Refresh() end
		if GL.Belt and GL.Belt.Refresh then GL.Belt.Refresh() end
	end
end

hook.Add( "MRP.SettingChanged", "MRP_Glide.Reglages", function( addon, key )
	if addon == ID and KEYS[key] then GL.AppliquerReglages() end
end )

GL.AppliquerReglages()

