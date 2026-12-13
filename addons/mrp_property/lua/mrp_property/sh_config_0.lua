-- oink.industries
-- lua source: addons/mrp_property/lua/mrp_property/sh_config.lua








MRP_Property.Net = {
	Act     = "mrp_property.Act",       
	Detail  = "mrp_property.Detail",    
	Invite  = "mrp_property.Invite",    
	Alert   = "mrp_property.Alert",     
	Admin   = "mrp_property.Admin",     
	Catalog = "mrp_property.Catalog",   
	Draft   = "mrp_property.Draft",     
}

 
MRP_Property.SyncName = "mrp_property.public"

MRP_Property.Limits = {
	NameMin   = 3,
	NameMax   = 32,       
	PriceMax  = 50000000,
	DoorsMax  = 24,       
	UseDist   = 160,      
	DoorPick  = 200,      
	GroupMax  = 40,       
	BatchMax  = 64,       

	 
	 
	ZoneBoxes  = 12,      
	ZonePick   = 1500,    
	ZoneSide   = 3000,    
	ZoneHeight = 128,     
	ZoneHMin   = 16,
	ZoneHMax   = 1024,
	ZoneStep   = 16,      
	ZoneMargin = 8,       
}

 
MRP_Property.NoZone = "Hors quartier"













MRP_Property.CategoriesDepart = {
	{ key = "studio",   nom = "Studio",           prix = 500,   actif = true },
	{ key = "appart",   nom = "Appartement",      prix = 2300,  actif = true },
	{ key = "maison",   nom = "Maison",           prix = 10500, actif = true },
	{ key = "villa",    nom = "Villa",            prix = 23500, actif = true },
	{ key = "commerce", nom = "Local commercial", prix = 4200,  actif = true },
	{ key = "entrepot", nom = "Entrepôt",         prix = 14000, actif = true },
}

local function lignesCategories()
	local v = MRP.Settings and MRP.Settings.Get and MRP.Settings.Get("mrp_property", "categories")

	return istable(v) and #v > 0 and v or MRP_Property.CategoriesDepart
end

local function categorie(r)
	return {
		key = r.key,
		label = isstring(r.nom) and string.Trim(r.nom) ~= "" and r.nom or r.key,
		price = math.max(0, math.floor(tonumber(r.prix) or 0)),
		actif = r.actif ~= false,
	}
end

 
function MRP_Property.Categorie(key)
	if not isstring(key) then return nil end

	for _, r in ipairs(lignesCategories()) do
		if r.key == key then return categorie(r) end
	end
end

 
function MRP_Property.CategoriesActives()
	local out = {}

	for _, r in ipairs(lignesCategories()) do
		if isstring(r.key) and r.key ~= "" and r.actif ~= false then out[#out + 1] = categorie(r) end
	end

	return out
end

 
function MRP_Property.CategorieParDefaut()
	local cat = MRP_Property.Categorie("maison")
	if cat and cat.actif then return cat.key end

	local actives = MRP_Property.CategoriesActives()

	return actives[1] and actives[1].key or "maison"
end

function MRP_Property.CategoryLabel(key)
	local cat = MRP_Property.Categorie(key)

	return cat and cat.label or "Propriété"
end

 
MRP_Property.DoorClasses = {
	func_door = true,
	func_door_rotating = true,
	prop_door_rotating = true,
}

function MRP_Property.IsDoor(ent)
	return IsValid(ent) and MRP_Property.DoorClasses[ent:GetClass()] == true
end

 
 
 
function MRP_Property.CheckName(name)
	local L = MRP_Property.Limits

	name = MRP.CleanLine(tostring(name or ""), L.NameMax + 64)

	 
	if MRP.Length(name) > L.NameMax then
		return nil, ("Le nom fait %d caractères au plus, pour tenir en entier sur le panneau."):format(L.NameMax)
	end

	if MRP.Length(name) < L.NameMin then
		return nil, ("Le nom doit faire au moins %d caractères."):format(L.NameMin)
	end

	return name
end

 
 
 
function MRP_Property.CheckGroup(name)
	return MRP.CleanLine(tostring(name or ""), MRP_Property.Limits.GroupMax)
end

 
 
 
 
 
function MRP_Property.SuggestName(category, names)
	local prefix = MRP_Property.CategoryLabel(category)

	local top = 0
	local pattern = "^" .. string.PatternSafe(prefix) .. " #(%d+)$"

	for _, name in ipairs(names or {}) do
		local n = tonumber(string.match(name, pattern))

		if n and n > top then top = n end
	end

	 
	local suffix = (" #%d"):format(top + 1)

	return MRP.CleanLine(prefix, MRP_Property.Limits.NameMax - #suffix) .. suffix
end

function MRP_Property.CheckPrice(price)
	price = math.floor(tonumber(price) or -1)

	if price < 0 or price > MRP_Property.Limits.PriceMax then return nil, "Prix invalide." end

	return price
end

 
 
 
 
 
function MRP_Property.SignAngle(normal)
	local right = (-normal):Cross(Vector(0, 0, 1))

	if right:LengthSqr() < 0.01 then return nil end

	right:Normalize()

	return right:AngleEx(normal)
end

