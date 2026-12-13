-- oink.industries
-- lua source: addons/mrp_npcstore/lua/mrp_npcstore/sh_catalog.lua














MRP_NPCStore = MRP_NPCStore or {}

local CFG = MRP_NPCStore.Config

 
 
 
 
 
 
 
 
 
MRP_NPCStore.Catalog = MRP_NPCStore.Catalog or { shops = {}, categories = {} }

 
 
 

 
function MRP_NPCStore.CleanText(value, max)
	return isstring(value) and MRP.CleanLine(value, max or 64) or ""
end

 
 
 
 
 
 
 
 
function MRP_NPCStore.CleanNPCHours(rawFrom, rawTo)
	local from, to = tonumber(rawFrom), tonumber(rawTo)

	 
	 
	if not from or from ~= from or from < 0 then return nil, nil end
	if not to or to ~= to or to < 0 then return nil, nil end

	if not MRP.Time or not isfunction(MRP.Time.CleanRange) then return nil, nil end

	return MRP.Time.CleanRange(from, to)
end

 
function MRP_NPCStore.CleanInt(value, min, max, fallback)
	return MRP.CleanInt(value, min, max, fallback)
end

 
 
 
function MRP_NPCStore.CleanClass(value)
	return MRP.CleanClass(value, CFG.MaxClass)
end

 
function MRP_NPCStore.IsClassDenied(class)
	if not isstring(class) then return true end

	for _, pattern in ipairs(MRP_NPCStore.ClassDeny) do
		if string.match(class, pattern) then return true end
	end

	return false
end

 
 
 
 
function MRP_NPCStore.PurchaseMax(product)
	local kind = MRP_NPCStore.KindByID[product.kind]

	if kind and kind.single then return 1 end

	local maximum = MRP_NPCStore.MaxQuantity()

	if (product.maxper or 0) > 0 then
		maximum = math.min(maximum, product.maxper)
	end

	return math.max(1, maximum)
end

 
 
 
 
 
function MRP_NPCStore.WeaponSellable(class)
	if not isstring(class) or not weapons.GetStored(class) then return false end

	return not string.find(class, "base", 1, true)
end

 
 
 
 
 
 
function MRP_NPCStore.ProductSkin(product)
	if not istable(product) or product.kind ~= "weapon" or not isstring(product.class) then return 0 end

	local w = weapons.GetStored(product.class)
	local skin = w and (w.WorldModelSkin or w.PaquetSkin)

	return isnumber(skin) and math.floor(skin) or 0
end

 
 
 
 
 
function MRP_NPCStore.CleanModel(value)
	return MRP.CleanModel(value, CFG.MaxModel, true)
end

 
function MRP_NPCStore.CleanJobs(value)
	if not istable(value) then return {} end

	return MRP.CleanJobs(value, CFG.MaxJobs)
end

 
 
 

 
 
 
 
 
 
function MRP_NPCStore.CleanProduct(raw)
	if not istable(raw) then return nil end

	local kind = MRP_NPCStore.KindByID[isstring(raw.kind) and raw.kind or ""]
	if not kind then return nil end

	local name = MRP_NPCStore.CleanText(raw.name, CFG.MaxName)
	if name == "" then return nil end

	local out = {
		id      = MRP_NPCStore.CleanInt(raw.id, 0, 2147483647, 0),
		name    = name,
		desc    = MRP_NPCStore.CleanText(raw.desc, CFG.MaxDesc),
		kind    = kind.id,
		price   = MRP_NPCStore.CleanInt(raw.price, 0, CFG.MaxPrice, 0),
		amount  = MRP_NPCStore.CleanInt(raw.amount, 1, CFG.MaxAmount, 1),
		energy  = MRP_NPCStore.CleanInt(raw.energy, 0, 100, 0),
		maxper  = MRP_NPCStore.CleanInt(raw.maxper, 0, CFG.MaxPerLimit, 0),
		model   = MRP_NPCStore.CleanModel(raw.model),
		enabled = raw.enabled ~= false,
		jobs    = MRP_NPCStore.CleanJobs(raw.jobs),
	}

	 
	 
	if kind.fields.class then
		local class = MRP_NPCStore.CleanClass(raw.class)

		if not class or MRP_NPCStore.IsClassDenied(class) then return nil end

		out.class = class
	end

	 
	 
	if kind.fields.ammotype then
		local ammo = MRP_NPCStore.CleanClass(raw.ammotype)

		if not ammo then return nil end

		out.ammotype = ammo
	end

	if not out.model then out.model = CFG.FallbackModel end

	return out
end

 
 
 
function MRP_NPCStore.CleanCategory(raw, count)
	if not istable(raw) then return nil, count end

	local name = MRP_NPCStore.CleanText(raw.name, CFG.MaxName)
	if name == "" then return nil, count end

	local icon = isstring(raw.icon) and string.match(raw.icon, "^[%w_]+$") or nil

	local out = {
		id       = MRP_NPCStore.CleanInt(raw.id, 0, 2147483647, 0),
		 
		 
		shop     = MRP_NPCStore.CleanInt(raw.shop, -1000, 2147483647, 0),
		name     = name,
		desc     = MRP_NPCStore.CleanText(raw.desc, CFG.MaxDesc),
		icon     = icon and string.sub(icon, 1, 32) or "menu",
		enabled  = raw.enabled ~= false,
		products = {},
	}

	for _, product in ipairs(istable(raw.products) and raw.products or {}) do
		if count >= CFG.MaxProducts then break end

		local clean = MRP_NPCStore.CleanProduct(product)

		if clean then
			count = count + 1
			out.products[#out.products + 1] = clean
		end
	end

	return out, count
end

 
 
 
function MRP_NPCStore.CleanShop(raw)
	if not istable(raw) then return nil end

	local name = MRP_NPCStore.CleanText(raw.name, CFG.MaxName)
	if name == "" then return nil end

	local dist, height = CFG.DropDistance, CFG.DropHeight

	return {
		id         = MRP_NPCStore.CleanInt(raw.id, -1000, 2147483647, 0),
		name       = name,
		enabled    = raw.enabled ~= false,
		dropDist   = MRP_NPCStore.CleanInt(raw.dropDist, dist.min, dist.max, dist.default),
		dropHeight = MRP_NPCStore.CleanInt(raw.dropHeight, height.min, height.max, height.default),
	}
end

 
 
function MRP_NPCStore.CleanCatalog(raw)
	local out = { shops = {}, categories = {} }

	if not istable(raw) then return out end

	local seenShop = {}

	for _, shop in ipairs(istable(raw.shops) and raw.shops or {}) do
		if #out.shops >= CFG.MaxShops then break end

		local clean = MRP_NPCStore.CleanShop(shop)

		 
		 
		if clean then
			if seenShop[clean.id] then clean.id = 0 end
			if clean.id ~= 0 then seenShop[clean.id] = true end

			out.shops[#out.shops + 1] = clean
		end
	end

	local count = 0

	for _, category in ipairs(istable(raw.categories) and raw.categories or {}) do
		if #out.categories >= CFG.MaxCategories then break end

		local clean

		clean, count = MRP_NPCStore.CleanCategory(category, count)

		if clean then out.categories[#out.categories + 1] = clean end
	end

	return out
end

 
 
 

 
function MRP_NPCStore.GetCatalog()
	if CLIENT then
		local synced = MRP.Sync and MRP.Sync.Get(MRP_NPCStore.SyncKey)

		if istable(synced) and istable(synced.categories) then
			synced.shops = synced.shops or {}

			return synced
		end

		return { shops = {}, categories = {} }
	end

	return MRP_NPCStore.Catalog
end

 
 
 
function MRP_NPCStore.FindProduct(id)
	id = tonumber(id)

	if not id then return nil end

	for _, category in ipairs(MRP_NPCStore.GetCatalog().categories) do
		for _, product in ipairs(category.products) do
			if product.id == id then return product, category end
		end
	end

	return nil
end

 
function MRP_NPCStore.ShopList()
	local shops = MRP_NPCStore.GetCatalog().shops

	return istable(shops) and shops or {}
end

 
function MRP_NPCStore.ShopOf(id)
	id = tonumber(id)

	if not id then return nil end

	for _, shop in ipairs(MRP_NPCStore.ShopList()) do
		if shop.id == id then return shop end
	end

	return nil
end

 
 
 
 
function MRP_NPCStore.ShopOfNPC(npc)
	if not IsValid(npc) then return nil end

	return MRP_NPCStore.ShopOf(npc:GetNW2Int("mrp_npcstore_shop", 0)) or MRP_NPCStore.ShopList()[1]
end

 
function MRP_NPCStore.InShop(category, shop)
	return istable(category) and istable(shop) and category.shop == shop.id
end

 
function MRP_NPCStore.FindCategory(id)
	id = tonumber(id)

	if not id then return nil end

	for _, category in ipairs(MRP_NPCStore.GetCatalog().categories) do
		if category.id == id then return category end
	end

	return nil
end

 
 
 
function MRP_NPCStore.JobAllowed(ply, product)
	if not istable(product) then return false end
	if not istable(product.jobs) or #product.jobs == 0 then return true end
	if not IsValid(ply) then return false end

	local team = RPExtraTeams and RPExtraTeams[ply:Team()]
	local command = team and team.command

	if not command then return false end

	for _, allowed in ipairs(product.jobs) do
		if allowed == command then return true end
	end

	return false
end

 
function MRP_NPCStore.JobName(command)
	for _, team in pairs(RPExtraTeams or {}) do
		if team.command == command then return team.name or command end
	end

	return command
end

 
 
 
 
 
 

 
function MRP_NPCStore.Money(amount)
	return MRP.Money(math.floor(tonumber(amount) or 0))
end

 
function MRP_NPCStore.Duration(seconds)
	return MRP.FormatDuration(math.max(0, math.floor(tonumber(seconds) or 0)))
end

