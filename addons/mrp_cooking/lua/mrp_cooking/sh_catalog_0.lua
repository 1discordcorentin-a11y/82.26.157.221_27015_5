-- oink.industries
-- lua source: addons/mrp_cooking/lua/mrp_cooking/sh_catalog.lua





















local C = MRP_Cooking
local L = C.Limits

 
 
 

C.DefaultDishes = {
	{
		id = "burger", name = "Burger maison", sort = 1, container = "planche", ordered = true,
		energy = 60, price = 120, priceMin = 40, priceMax = 400,
		parts = {
			{ food = "pain_bas" },
			{ food = "steak", cooked = true },
			{ food = "cheddar" },
			{ food = "laitue", form = "emince" },
			{ food = "tomate", form = "rondelles" },
			{ food = "pain_haut" },
		},
	},
	{
		id = "salade", name = "Salade composée", sort = 2, container = "bol", ordered = false,
		energy = 35, price = 60, priceMin = 20, priceMax = 200,
		parts = {
			{ food = "laitue", form = "emince" },
			{ food = "laitue", form = "emince" },
			{ food = "tomate", form = "rondelles" },
			{ food = "oignon", form = "emince" },
		},
	},
	{
		id = "pizza", name = "Pizza margherita", sort = 3, container = "pizza", ordered = true, baked = true,
		energy = 70, price = 150, priceMin = 50, priceMax = 450,
		parts = {
			{ food = "sauce_tomate", form = "nappe" },
			{ food = "mozzarella", form = "des" },
			{ food = "tomate", form = "rondelles" },
		},
	},
	{
		id = "bolo", name = "Pâtes bolognaise", sort = 4, container = "assiette", ordered = true,
		energy = 65, price = 130, priceMin = 45, priceMax = 400,
		parts = {
			{ food = "pates", form = "cuites", cooked = true },
			{ food = "viande_hachee", form = "bolo", cooked = true },
		},
	},
}

 
 
 

local function num(v, lo, hi, def)
	v = tonumber(v)
	if not v or v ~= v or v == math.huge or v == -math.huge then return def end
	return math.Clamp(v, lo, hi)
end

local function int(v, lo, hi, def) return math.floor(num(v, lo, hi, def)) end

local function line(v, max)
	if not isstring(v) then return "" end
	if MRP.CleanLine then return MRP.CleanLine(v, max) end
	return string.Trim(string.sub(v:gsub("%c", ""), 1, max))
end

local function long(s) return MRP.Length and MRP.Length(s) or #s end

function C.CleanID(v)
	if not isstring(v) then return nil end
	v = string.lower(v)
	if not v:match("^[a-z0-9_]+$") or #v < 2 or #v > 24 then return nil end
	return v
end

 
 
 
function C.CleanDish(t)
	if not istable(t) then return nil, "plat illisible" end

	local id = C.CleanID(t.id)
	if not id then return nil, "identifiant invalide (2 à 24 caractères : a-z, 0-9, _)" end

	local name = line(t.name, L.name)
	if long(name) < 2 then return nil, "nom trop court" end

	local container = isstring(t.container) and C.ContainerByID[t.container] and t.container
	if not container then return nil, "contenant inconnu" end

	if not istable(t.parts) or #t.parts < 1 then return nil, "un plat demande au moins une couche" end
	if #t.parts > L.parts then return nil, ("%d couches au plus"):format(L.parts) end

	local parts = {}
	for i, p in ipairs(t.parts) do
		if not istable(p) or not C.Foods[p.food] then return nil, ("couche %d : aliment inconnu"):format(i) end

		local form = isstring(p.form) and p.form ~= "" and p.form or nil
		if form and not C.FoodForm(p.food, form) then return nil, ("couche %d : forme inconnue"):format(i) end

		local cooked = p.cooked == true
		if cooked and not C.Cookable(p.food) then return nil, ("couche %d : cet aliment ne se cuit pas"):format(i) end

		parts[i] = { food = p.food, form = form, cooked = cooked or nil }
	end

	local priceMin = int(t.priceMin, 0, 100000, 0)
	local priceMax = int(t.priceMax, priceMin, 100000, math.max(priceMin, 500))

	return {
		id = id, name = name, container = container, ordered = t.ordered == true, parts = parts,
		baked = t.baked == true or nil,
		energy = int(t.energy, 1, 100, 50),
		price = int(t.price, priceMin, priceMax, priceMin),
		priceMin = priceMin, priceMax = priceMax,
		sort = int(t.sort, 0, 999, 100),
	}
end

 
 
 

 
local function fits(layer, part)
	if layer.food ~= part.food then return false end
	if (layer.form or "") ~= (part.form or "") then return false end
	if part.cooked and not layer.cooked then return false end
	return true
end

 
 
 
 
 
function C.MatchDish(container, layers, baked)
	for _, d in ipairs(C.Dishes()) do
		if d.container == container and #d.parts == #layers and (not d.baked or baked == true or baked == "any") then
			local ok = true

			if d.ordered then
				for i, part in ipairs(d.parts) do
					if not fits(layers[i], part) then ok = false break end
				end
			else
				local used = {}
				for _, part in ipairs(d.parts) do
					local found = false
					for j, layer in ipairs(layers) do
						if not used[j] and fits(layer, part) then used[j], found = true, true break end
					end
					if not found then ok = false break end
				end
			end

			if ok then return d end
		end
	end
end

 
function C.PartLabel(part)
	local label = C.FoodLabel(part.food, part.form or "", true)
	if part.cooked then label = label .. " (cuit)" end
	return label
end

 
 
 
 
 
function C.Progress(container, layers, baked)
	local out = {}

	local full = not baked and C.MatchDish(container, layers, "any")
	if full and full.baked then out[1] = { dish = full, oven = true } return out end

	for _, d in ipairs(C.Dishes()) do
		if d.container == container and #layers < #d.parts then
			if d.ordered then
				local ok = true
				for i, l in ipairs(layers) do
					if not fits(l, d.parts[i]) then ok = false break end
				end
				if ok then out[#out + 1] = { dish = d, next = d.parts[#layers + 1] } end
			else
				local used, left, ok = {}, {}, true
				for _, l in ipairs(layers) do
					local found = false
					for j, part in ipairs(d.parts) do
						if not used[j] and fits(l, part) then used[j], found = true, true break end
					end
					if not found then ok = false break end
				end
				if ok then
					for j, part in ipairs(d.parts) do
						if not used[j] then left[#left + 1] = part end
					end
					out[#out + 1] = { dish = d, left = left }
				end
			end
		end
	end

	return out
end

 
 
function C.LayersQuality(layers, extra)
	local sum, n = 0, 0
	for _, l in ipairs(layers) do sum, n = sum + (l.q or 1), n + 1 end
	for _, q in ipairs(extra or {}) do sum, n = sum + q, n + 1 end
	if n == 0 then return 0 end
	return sum / n
end

 
 
 

local fallback

local function current()
	local cat = C.CatalogData or (CLIENT and MRP.Sync.Get(C.SyncKey))
	if istable(cat) and istable(cat.dishes) then return cat end

	if not fallback then
		fallback = { dishes = {} }
		for _, d in ipairs(C.DefaultDishes) do fallback.dishes[#fallback.dishes + 1] = C.CleanDish(d) end
	end

	return fallback
end

function C.Catalog() return current() end
function C.Dishes() return current().dishes end

function C.Dish(id)
	for _, d in ipairs(current().dishes) do
		if d.id == id then return d end
	end
end

