-- oink.industries
-- lua source: addons/mrp_gps/lua/mrp_gps/sh_config.lua








MRP_GPS.Net = {
	Edit  = "mrp_gps.Edit",    
	Reply = "mrp_gps.Reply",   
}

 
MRP_GPS.SyncName = "mrp_gps.map"

MRP_GPS.Priv = "mrp_gps_edit"

if MRP.RegisterPrivilege then
	MRP.RegisterPrivilege(MRP_GPS.Priv, "superadmin",
		"Tracer les quartiers et les rues de la carte (mrp_gps)")
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
MRP_GPS.Kinds = {
	zone   = { label = "Quartier", plural = "Quartiers", icon = "layers", minPts = 3, maxPts = 96 },
	street = { label = "Rue",      plural = "Rues",      icon = "pin",    minPts = 2, maxPts = 64 },
	poi    = { label = "Lieu",     plural = "Lieux",     icon = "flag",   minPts = 1, maxPts = 1 },
}

MRP_GPS.KindOrder = { "zone", "street", "poi" }

 
 
 
 
 
 
 
MRP_GPS.POITypes = MRP_GPS.POITypes or {}
MRP_GPS.POIOrder = MRP_GPS.POIOrder or {}

function MRP_GPS.RegisterPOIType(id, def)
	if not isstring(id) or not id:match("^[%w_]+$") or #id > 24 then return end

	def.id = id
	def.label = def.label or id
	def.icon = def.icon or "flag"
	def.accent = MRP_GPS.AccentSet and MRP_GPS.AccentSet[def.accent] and def.accent or "graphite"
	def.order = def.order or 100

	if not MRP_GPS.POITypes[id] then MRP_GPS.POIOrder[#MRP_GPS.POIOrder + 1] = id end

	MRP_GPS.POITypes[id] = def

	table.sort(MRP_GPS.POIOrder, function(a, b)
		local da, db = MRP_GPS.POITypes[a], MRP_GPS.POITypes[b]

		if da.order ~= db.order then return da.order < db.order end
		return a < b
	end)
end

MRP_GPS.Limits = {
	NameMin   = 2,
	NameMax   = 40,
	Coord     = 32768,    
	ZSpan     = 32768,
	WidthMin  = 48,
	WidthMax  = 2048,
	WidthDef  = 320,
	PrioMin   = 0,
	PrioMax   = 9,
	PerMap    = 400,      
	MsgBytes  = 24000,    
	SnapDist  = 64,       
}

 
 
 
 
MRP_GPS.Accents = {
	"aurora", "azur", "lagon", "menthe", "citron", "soleil",
	"corail", "framboise", "lilas", "indigo", "graphite",
}

MRP_GPS.AccentSet = {}
for _, id in ipairs(MRP_GPS.Accents) do MRP_GPS.AccentSet[id] = true end

MRP_GPS.AccentDefault = { zone = "azur", street = "graphite", poi = "graphite" }

 
local DEFAULT_POI = {
	 
	{ "metier",   { label = "Mon métier",       icon = "briefcase", accent = "citron", order = 5 } },
	{ "public",   { label = "Services publics", icon = "shield", accent = "azur",      order = 10 } },
	{ "sante",    { label = "Santé",            icon = "heart",  accent = "framboise", order = 20 } },
	{ "banque",   { label = "Banque",           icon = "bank",   accent = "soleil",    order = 30 } },
	{ "commerce", { label = "Commerces",        icon = "bag",    accent = "corail",    order = 40 } },
	{ "vehicule", { label = "Véhicules",        icon = "key",    accent = "graphite",  order = 50 } },
	{ "emploi",   { label = "Emplois",          icon = "briefcase", accent = "menthe", order = 60 } },
	{ "loisirs",  { label = "Loisirs",          icon = "star",   accent = "lilas",     order = 70 } },
	 
	{ "illegal",  { label = "Illégal",          icon = "eye",    accent = "indigo",    order = 80 } },
	{ "autre",    { label = "Autres lieux",     icon = "flag",   accent = "graphite",  order = 90 } },
}

for _, t in ipairs(DEFAULT_POI) do MRP_GPS.RegisterPOIType(t[1], t[2]) end

