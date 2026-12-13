-- oink.industries
-- lua source: addons/mrp_gunshop/lua/mrp_gunshop/sh_f4.lua




































MRP_GunShop = MRP_GunShop or {}







local FALLBACK = "Armes"

local ORDER = {
	["Pistolets"] = 11,
	["Pistolets-mitrailleurs"] = 12,
	["Fusils d'assaut"] = 13,
	["Fusils à pompe"] = 14,
	["Fusils de tireur d'élite"] = 15,
	["Fusils de précision"] = 16,
	["Mitrailleuses légères"] = 17,
}

local TYPES = {
	{ "pistol", "Pistolets" }, { "revolver", "Pistolets" },
	{ "submachine", "Pistolets-mitrailleurs" }, { "smg", "Pistolets-mitrailleurs" },
	{ "pdw", "Pistolets-mitrailleurs" },
	{ "shotgun", "Fusils à pompe" },
	{ "sniper", "Fusils de précision" }, { "marksman", "Fusils de tireur d'élite" },
	{ "machine gun", "Mitrailleuses légères" }, { "lmg", "Mitrailleuses légères" },
	{ "rifle", "Fusils d'assaut" }, { "carbine", "Fusils d'assaut" },
}

 
function MRP_GunShop.WeaponFamily(class)
	local swep = weapons.Get(class)
	if not swep then return FALLBACK end

	local sub = swep.SubCategory

	if isstring(sub) and sub ~= "" then return sub end

	local raw = string.lower(tostring(swep.Type or ""))

	for _, t in ipairs(TYPES) do
		if string.find(raw, t[1], 1, true) then return t[2] end
	end

	return FALLBACK
end

local function setting(key, fallback)
	if not MRP.Settings then return fallback end

	local value = MRP.Settings.Get("mrp_gunshop", key)

	if value == nil then return fallback end

	return value
end

 
function MRP_GunShop.F4Ratio()
	local value = tonumber(setting("f4_ratio", 0.7))

	if not value or value ~= value then return 0.7 end

	return math.Clamp(value, 0.1, 1.5)
end

 
function MRP_GunShop.F4Price(weapon)
	local base = MRP_GunShop.WeaponPrice(weapon) or 0

	return math.max(10, math.floor(base * MRP_GunShop.F4Ratio() / 10 + 0.5) * 10)
end

 
 
 
 
 
 
function MRP_GunShop.F4Weapons()
	local byClass, order = {}, {}

	for _, weapon in ipairs((MRP_GunShop.Catalog or {}).weapons or {}) do
		 
		 
		if weapon.enabled and not weapon.perma and not MRP_GunShop.IsArmor(weapon)
			and (tonumber(weapon.price) or 0) > 0
			and not MRP_GunShop.IsUnderground(weapon.shop)
			and weapons.GetStored(weapon.class) then
			local seen = byClass[weapon.class]

			if not seen then
				byClass[weapon.class] = weapon
				order[#order + 1] = weapon.class
			elseif weapon.price > seen.price then
				byClass[weapon.class] = weapon
			end
		end
	end

	local out = {}

	for i, class in ipairs(order) do out[i] = byClass[class] end

	 
	table.sort(out, function(a, b)
		if a.pos ~= b.pos then return a.pos < b.pos end

		return a.price < b.price
	end)

	return out
end

local function ensureCategory(name)
	local cats = DarkRP.getCategories and DarkRP.getCategories()
	if not cats or not cats.weapons then return false end

	for _, c in ipairs(cats.weapons) do
		if c.name == name then return true end
	end

	DarkRP.createCategory({
		name = name,
		categorises = "weapons",
		startExpanded = true,
		color = Color(245, 162, 125),
		canSee = function() return true end,
		sortOrder = ORDER[name] or 19,
	})

	return true
end

local function modelOf(class)
	local stored = weapons.GetStored(class)
	local model = stored and stored.WorldModel

	if isstring(model) and model ~= "" then return model end

	return "models/weapons/w_pistol.mdl"
end

 
 
 
local function freeName(name, class)
	local found = DarkRP.getShipmentByName(name)

	if not found or found.mrpGunShopF4 == class then return name end

	return name .. " (armurier)"
end

 
local function descriptionOf(class)
	if MRP_GunShop.DealerPistolsOnly and MRP_GunShop.DealerPistolsOnly()
		and MRP_GunShop.IsLongGun and MRP_GunShop.IsLongGun(class) then
		return "Marchandise : un vendeur d'armes ne porte que des pistolets. "
			.. "Posez-la, un autre joueur la ramasse."
	end

	return nil
end

local function create(weapon, name)
	local category = MRP_GunShop.WeaponFamily(weapon.class)
	if not ensureCategory(category) then return end

	local ok, err = pcall(DarkRP.createShipment, name, {
		model = modelOf(weapon.class),
		entity = weapon.class,
		price = 0,
		amount = 1,
		separate = true,
		pricesep = MRP_GunShop.F4Price(weapon),
		noship = true,
		allowed = {},
		category = category,
		spareammo = weapon.ammo > 0 and weapon.ammo or nil,
		description = descriptionOf(weapon.class),
		mrpGunShopF4 = weapon.class,
	})

	if not ok then
		MsgC(Color(255, 160, 0), "[mrp_gunshop] F4 : " .. weapon.class .. " refusee (" .. tostring(err) .. ")\n")
	end
end

 
 
 
 
 
 
function MRP_GunShop.SyncF4()
	if not MRP_GunShop.F4Ready then return end
	if not DarkRP or not DarkRP.createShipment or not CustomShipments then return end
	if not DarkRP.getCategories or not DarkRP.getCategories() then return end

	 
	 
	if CLIENT and MRP_GunShop.PullCatalog then MRP_GunShop.PullCatalog() end

	local wanted = {}

	for _, weapon in ipairs(MRP_GunShop.F4Weapons()) do wanted[weapon.class] = weapon end

	local kept, changed = {}, false

	for i, item in pairs(CustomShipments) do
		local class = istable(item) and item.mrpGunShopF4

		if class then
			local weapon = wanted[class]

			if not weapon or kept[class]
				or item.name ~= freeName(MRP_GunShop.DisplayName(weapon), class)
				or item.category ~= MRP_GunShop.WeaponFamily(class) then
				 
				 
				 
				DarkRP.removeFromCategory(item, "weapons")
				DarkRP.removeShipment(i)
				changed = true
			else
				kept[class] = true

				local price = MRP_GunShop.F4Price(weapon)
				local ammo = weapon.ammo > 0 and weapon.ammo or nil

				local desc = descriptionOf(class)

				if item.pricesep ~= price or item.spareammo ~= ammo or item.description ~= desc then
					item.pricesep = price
					item.spareammo = ammo
					item.description = desc
					changed = true
				end
			end
		end
	end

	 
	 
	local alive = {}

	for _, item in pairs(CustomShipments) do alive[item] = true end

	for _, cat in ipairs(DarkRP.getCategories().weapons or {}) do
		for j = #cat.members, 1, -1 do
			local member = cat.members[j]

			if istable(member) and member.mrpGunShopF4 and not alive[member] then
				table.remove(cat.members, j)
				changed = true
			end
		end
	end

	for _, weapon in ipairs(MRP_GunShop.F4Weapons()) do
		if not kept[weapon.class] then
			create(weapon, freeName(MRP_GunShop.DisplayName(weapon), weapon.class))
			changed = true
		end
	end

	if MRP_GunShop.SyncF4Armors() then changed = true end

	 
	 
	if changed and CLIENT and DarkRP.getF4MenuPanel and IsValid(DarkRP.getF4MenuPanel()) then
		DarkRP.getF4MenuPanel():Remove()
	end
end

 
 
 

MRP_GunShop.ArmorEntClass = "mrp_gunshop_armor"

local ARMOR_CATEGORY = "Armures"

 
function MRP_GunShop.F4Armors()
	local byKey, order = {}, {}

	for _, line in ipairs((MRP_GunShop.Catalog or {}).weapons or {}) do
		if line.enabled and MRP_GunShop.IsArmor(line)
			and (tonumber(line.price) or 0) > 0
			and not MRP_GunShop.IsUnderground(line.shop) then
			 
			 
			local key = tostring(line.model) .. "|" .. tostring(line.armor)
			local seen = byKey[key]

			if not seen then
				byKey[key] = line
				order[#order + 1] = key
			elseif line.price > seen.price then
				byKey[key] = line
			end
		end
	end

	local out = {}

	for i, key in ipairs(order) do out[i] = byKey[key] end

	table.sort(out, function(a, b)
		if a.pos ~= b.pos then return a.pos < b.pos end

		return a.price < b.price
	end)

	return out
end

 
local function armorCmd(line)
	return "mrpgilet" .. util.CRC(tostring(line.model) .. "|" .. tostring(line.armor))
end

local function armorName(line)
	local name = MRP_GunShop.DisplayName(line)
	local found = DarkRP.getEntityByName and DarkRP.getEntityByName(name)

	if found and found.mrpGunShopArmor ~= armorCmd(line) then
		name = ("%s (%d)"):format(name, line.armor)
	end

	return name
end

local function ensureArmorCategory()
	local cats = DarkRP.getCategories and DarkRP.getCategories()
	if not cats or not cats.entities then return false end

	for _, c in ipairs(cats.entities) do
		if c.name == ARMOR_CATEGORY then return true end
	end

	DarkRP.createCategory({
		name = ARMOR_CATEGORY,
		categorises = "entities",
		startExpanded = true,
		color = Color(245, 162, 125),
		canSee = function() return true end,
		sortOrder = 30,
	})

	return true
end

 
 
local function spawnArmor(ply, tr, item)
	local ent = ents.Create(MRP_GunShop.ArmorEntClass)

	ent:SetPos(tr.HitPos)
	ent.SID = ply.SID
	ent.allowed = item.allowed
	ent.DarkRPItem = item
	ent:SetModel(item.model)
	ent:SetPoints(item.mrpArmorPoints or 0)
	ent:SetArmorName(item.name or MRP_GunShop.ArmorName)
	ent:Setowning_ent(ply)
	ent:Spawn()
	ent:Activate()

	DarkRP.placeEntity(ent, tr, ply)

	local phys = ent:GetPhysicsObject()
	if IsValid(phys) then phys:Wake() end

	return ent
end

local function fillArmor(item, line)
	item.model = line.model
	item.price = MRP_GunShop.F4Price(line)
	item.max = math.floor(tonumber(setting("f4_armor_max", 3)) or 3)
	item.mrpArmorPoints = line.armor
	item.description = ("+%d d'armure à qui l'enfile."):format(line.armor)
	item.spawn = spawnArmor
	item.sortOrder = 100 + (tonumber(line.pos) or 0)
end

 
function MRP_GunShop.SyncF4Armors()
	if not DarkRP.createEntity or not DarkRPEntities then return false end
	if not ensureArmorCategory() then return false end

	local wanted = {}

	for _, line in ipairs(MRP_GunShop.F4Armors()) do wanted[armorCmd(line)] = line end

	local done, changed = {}, false

	 
	for i, item in pairs(DarkRPEntities) do
		local cmd = istable(item) and item.mrpGunShopArmor

		if cmd then
			local line = wanted[cmd]

			if not line or done[cmd] or item.name ~= armorName(line) then
				DarkRP.removeEntity(i)
				changed = true
			else
				local before = item.price .. "|" .. item.max .. "|" .. tostring(item.sortOrder)

				fillArmor(item, line)
				done[cmd] = true
				changed = changed or before ~= (item.price .. "|" .. item.max .. "|" .. tostring(item.sortOrder))
			end
		end
	end

	 
	 
	if not scripted_ents.GetStored(MRP_GunShop.ArmorEntClass) then return changed end

	for _, line in ipairs(MRP_GunShop.F4Armors()) do
		local cmd = armorCmd(line)

		if not done[cmd] then
			local item = {
				ent = MRP_GunShop.ArmorEntClass,
				cmd = cmd,
				category = ARMOR_CATEGORY,
				allowTools = false,
				mrpGunShopArmor = cmd,
			}

			fillArmor(item, line)

			local ok, err = pcall(DarkRP.createEntity, armorName(line), item)

			if not ok then
				MsgC(Color(255, 160, 0), "[mrp_gunshop] F4 : gilet refuse (" .. tostring(err) .. ")\n")
			end

			changed = true
		end
	end

	return changed
end

 
 
 
hook.Add("canBuyPistol", "mrp_gunshop.f4", function(ply, item)
	if not istable(item) or not item.mrpGunShopF4 then return end
	if MRP_GunShop.IsDealer(ply) then return end
	if MRP_GunShop.PasseLeVendeur and MRP_GunShop.PasseLeVendeur(ply) then return end

	return false, true, "Réservé à l'armurier."
end)

hook.Add("canBuyCustomEntity", "mrp_gunshop.f4", function(ply, item)
	if not istable(item) or not item.mrpGunShopArmor then return end
	if MRP_GunShop.IsDealer(ply) then return end
	if MRP_GunShop.PasseLeVendeur and MRP_GunShop.PasseLeVendeur(ply) then return end

	return false, true, "Réservé à l'armurier."
end)

 
 
 

local function later() timer.Simple(0, MRP_GunShop.SyncF4) end

hook.Add("loadCustomDarkRPItems", "mrp_gunshop.f4", function()
	MRP_GunShop.F4Ready = true
	later()
end)

if not table.IsEmpty(RPExtraTeams or {}) then
	MRP_GunShop.F4Ready = true
	later()
end

hook.Add("InitPostEntity", "mrp_gunshop.f4", later)

hook.Add("MRP.SettingChanged", "mrp_gunshop.f4", function(addon, key)
	if addon ~= "mrp_gunshop" then return end

	if key == "f4_ratio" or key == "underground_shop" or key == "dealer_jobs"
		or key == "dealer_pistols" or key == "f4_armor_max" then later() end
end)

 
 
if CLIENT then
	MRP.Sync.OnChange(MRP_GunShop.SyncKey, "mrp_gunshop.f4", function() MRP_GunShop.SyncF4() end)
end

