-- oink.industries
-- lua source: addons/mrp_gunshop/lua/mrp_gunshop/sh_catalog.lua



















MRP_GunShop = MRP_GunShop or {}

local CFG = MRP_GunShop.Config

 
 
 

 
function MRP_GunShop.CleanInt(raw, min, max, fallback)
	return MRP.CleanInt(raw, min, max, fallback)
end













function MRP_GunShop.CleanShopKey(raw)
	return MRP.CleanID(raw)
end

 
function MRP_GunShop.ShopOf(entry)
	 
	 
	 
	if istable(entry) and entry.type and entry.type ~= MRP_GunShop.VendorType then
		return MRP_GunShop.CleanShopKey(hook.Run("MRP_GunShop.ShopFor", entry))
	end

	local data = istable(entry) and entry.data

	return (istable(data) and MRP_GunShop.CleanShopKey(data.shop)) or "default"
end

 
function MRP_GunShop.CleanName(raw)
	if MRP.CleanLine then return MRP.CleanLine(raw, CFG.MaxName) end

	return isstring(raw) and string.sub(string.Trim(raw), 1, CFG.MaxName) or ""
end

 
 
 

 
 
 
 
 
 
 
 
function MRP_GunShop.CleanWeapon(raw)
	if not istable(raw) then return nil end

	 
	if raw.kind == "armor" then return MRP_GunShop.CleanArmor(raw) end

	










	local perma = raw.perma == true or raw.perma == 1
	local maxPrice = perma and CFG.MaxGold or CFG.MaxPrice

	local class = raw.class

	if not isstring(class) then return nil end

	class = string.lower(string.Trim(class))

	 
	 
	if class == "" or #class > 64 then return nil end
	if not string.match(class, "^[%w_]+$") then return nil end

	local atts = {}
	local seen = {}

	for _, rawAtt in ipairs(istable(raw.atts) and raw.atts or {}) do
		local att = MRP_GunShop.CleanAtt(rawAtt, maxPrice)

		if att and not seen[att.att] and #atts < CFG.MaxAttsPerWeapon then
			seen[att.att] = true

			 
			 
			if not perma then att.base = nil end

			atts[#atts + 1] = att
		end
	end

	return {
		id = MRP_GunShop.CleanInt(raw.id, 0, 2147483647, 0),
		shop = MRP_GunShop.CleanShopKey(raw.shop) or "default",
		class = class,
		name = MRP_GunShop.CleanName(raw.name),
		perma = perma,
		price = MRP_GunShop.CleanInt(raw.price, 0, maxPrice, 0),
		ammo = MRP_GunShop.CleanInt(raw.ammo, 0, CFG.MaxAmmo, 0),

		 
		 
		ammoPrice = MRP_GunShop.CleanInt(raw.ammoPrice, 0, CFG.MaxPrice, 0),
		pos = MRP_GunShop.CleanInt(raw.pos, 0, 9999, 0),
		enabled = raw.enabled ~= false,
		access = MRP.Vendor.CleanAccess(raw.access),

		 
		 
		level = perma and MRP_GunShop.CleanInt(raw.level, 0, CFG.MaxLevel, 0) or 0,

		 
		org = perma and (raw.org == true or raw.org == 1) or false,
		atts = atts,
	}
end

 
 
 

















 
function MRP_GunShop.IsOrgLine(line)
	return istable(line) and line.perma == true and line.org == true
end

 
 
 
 
function MRP_GunShop.OrgLineVisible(ply, line)
	if not MRP_GunShop.IsOrgLine(line) then return true end
	if MRP_GunShop.PermaOwns(ply, line.class) then return true end

	local P = MRP_Perma

	if P and isfunction(P.OrgEnabled) and not P.OrgEnabled() then return false end

	return MRP_GunShop.ActiveOrgMember(ply)
end










 
 
 
 
 
function MRP_GunShop.OrgShort(ply, line)
	if CLIENT == nil or SERVER then return nil end
	if not MRP_GunShop.IsOrgLine(line) or MRP_GunShop.PermaOwns(ply, line.class) then return nil end
	if not MRP_GunShop.ActiveOrgMember(ply) then return "Réservée aux membres" end

	local P, state = MRP_Perma, MRP_Gang and MRP_Gang.Mine and MRP_Gang.Mine()

	if not (P and state) then return nil end

	local days = isfunction(P.OrgMinAge) and P.OrgMinAge() or 0
	local age = os.time() - (tonumber(state.created) or 0)

	if days > 0 and age < days * 86400 then return "Organisation trop récente" end

	local need = isfunction(P.OrgMinMembers) and P.OrgMinMembers() or 0
	local count = istable(state.members) and table.Count(state.members) or 0

	if count < need then return ("%d membres requis"):format(need) end

	return nil
end

function MRP_GunShop.ActiveOrgMember(ply)
	if not IsValid(ply) then return false end

	local G = MRP_Gang

	if SERVER then
		return G ~= nil and G.Server ~= nil and isfunction(G.Server.Of) and G.Server.Of(ply) ~= nil
	end

	if ply ~= LocalPlayer() then return ply:GetNWInt("mrp_gang_id", 0) > 0 end
	if not (G and isfunction(G.Mine) and G.Mine()) then return false end

	return not (isfunction(G.Asleep) and G.Asleep())
end

 
 
 





















 
function MRP_GunShop.LineLevel(line)
	if not istable(line) or not line.perma then return 0 end

	return tonumber(line.level) or 0
end

 
 
 
 
function MRP_GunShop.PlayerLevel(ply)
	if not IsValid(ply) then return nil end

	if SERVER then
		if MRP_Level and isfunction(MRP_Level.Get) then return MRP_Level.Get(ply) end

		return nil
	end

	local n = ply:GetNWInt("mrp_level", 0)

	return n > 0 and n or nil
end

 
 
 
 
function MRP_GunShop.LevelShort(ply, line)
	local need = MRP_GunShop.LineLevel(line)
	if need <= 0 then return nil end

	local have = MRP_GunShop.PlayerLevel(ply)

	if have == nil or have >= need then return nil end

	return need
end

 
 
 
function MRP_GunShop.PermaLevel(class)
	local best

	for _, w in ipairs((MRP_GunShop.Catalog or {}).weapons or {}) do
		if w.perma and w.class == class then
			local n = tonumber(w.level) or 0

			best = best and math.min(best, n) or n
		end
	end

	return best or 0
end

 
 
 














 
function MRP_GunShop.IsArmor(line)
	return istable(line) and line.kind == "armor"
end

 
function MRP_GunShop.CleanModel(raw)
	return MRP.CleanModel(raw, CFG.MaxModel)
end

 
function MRP_GunShop.CleanArmor(raw)
	if not istable(raw) then return nil end

	return {
		id = MRP_GunShop.CleanInt(raw.id, 0, 2147483647, 0),
		shop = MRP_GunShop.CleanShopKey(raw.shop) or "default",
		kind = "armor",
		class = MRP_GunShop.ArmorClass,
		name = MRP_GunShop.CleanName(raw.name),
		model = MRP_GunShop.CleanModel(raw.model) or MRP_GunShop.ArmorModel,
		armor = MRP_GunShop.CleanInt(raw.armor, 1, CFG.MaxArmor, 50),
		perma = false,
		level = 0,
		org = false,
		price = MRP_GunShop.CleanInt(raw.price, 0, CFG.MaxPrice, 0),
		ammo = 0,
		ammoPrice = 0,
		pos = MRP_GunShop.CleanInt(raw.pos, 0, 9999, 0),
		enabled = raw.enabled ~= false,
		access = MRP.Vendor.CleanAccess(raw.access),
		atts = {},
	}
end

 
 
 
function MRP_GunShop.ArmorCap()
	local value = MRP.Settings and MRP.Settings.Get and MRP.Settings.Get("mrp_gunshop", "armor_cap")

	return MRP_GunShop.CleanInt(value, 1, CFG.MaxArmor, 100)
end

 
 
 
 
 
function MRP_GunShop.ArmorGain(ply, line)
	local cap = MRP_GunShop.ArmorCap()
	local current = IsValid(ply) and ply:Armor() or 0
	local points = istable(line) and tonumber(line.armor) or 0

	return math.max(0, math.min(cap, current + points) - current), current, cap
end

 
 
 
function MRP_GunShop.LineAvailable(line)
	if MRP_GunShop.IsArmor(line) then return isstring(line.model) and line.model ~= "" end

	return istable(line) and MRP.Weapon.Exists(line.class) or false
end

 
 
 
function MRP_GunShop.ModelKey(line)
	if not istable(line) then return nil end
	if MRP_GunShop.IsArmor(line) then return "armor:" .. tostring(line.model) end

	return line.class
end

 
 
 
 
 
function MRP_GunShop.CleanAtt(raw, maxPrice)
	if not istable(raw) then return nil end

	local att = raw.att

	if not isstring(att) then return nil end

	att = string.lower(string.Trim(att))

	if att == "" or #att > 64 then return nil end
	if not string.match(att, "^[%w_]+$") then return nil end

	return {
		att = att,
		name = MRP_GunShop.CleanName(raw.name),
		price = MRP_GunShop.CleanInt(raw.price, 0, maxPrice or CFG.MaxPrice, 0),

		 
		 
		 
		base = (raw.base == true or raw.base == 1) or nil,

		 
		 
		 
		 
		custom = raw.custom ~= false and raw.custom ~= 0,
		pos = MRP_GunShop.CleanInt(raw.pos, 0, 9999, 0),
		access = MRP.Vendor.CleanAccess(raw.access),
	}
end

 
 
 

 
function MRP_GunShop.CleanCatalog(raw)
	local out = { weapons = {}, shops = {} }

	local seenShop = {}

	for _, shop in ipairs(istable(raw) and raw.shops or {}) do
		local key = MRP_GunShop.CleanShopKey(istable(shop) and shop.key)

		if key and not seenShop[key] and #out.shops < 32 then
			seenShop[key] = true

			out.shops[#out.shops + 1] = {
				key = key,
				label = MRP_GunShop.CleanName(istable(shop) and shop.label),
				panel = istable(shop) and shop.panel == true,
			}
		end
	end

	 
	 
	 
	for _, rawWeapon in ipairs(istable(raw) and raw.weapons or {}) do
		local weapon = MRP_GunShop.CleanWeapon(rawWeapon)

		if weapon then
			if #out.weapons >= CFG.MaxWeapons then
				out.trop = (out.trop or 0) + 1
			else
				out.weapons[#out.weapons + 1] = weapon
			end
		end
	end

	table.sort(out.weapons, function(a, b)
		if a.pos ~= b.pos then return a.pos < b.pos end

		return a.id < b.id
	end)

	 
	 
	 
	if istable(raw) and istable(raw.attdefs) then
		out.attdefs = MRP_GunShop.CleanAttDefs(raw.attdefs)
	end

	if istable(raw) and istable(raw.families) then
		out.families = MRP_GunShop.CleanFamilies(raw.families)
	end

	return out
end

 
 
 

 
 
 
 
 
 
 
function MRP_GunShop.WeaponsOf(shop)
	shop = MRP_GunShop.CleanShopKey(shop) or "default"

	local out = {}

	for _, weapon in ipairs((MRP_GunShop.Catalog or {}).weapons or {}) do
		if weapon.shop == shop then out[#out + 1] = weapon end
	end

	return out
end

 
function MRP_GunShop.ShopList()
	local out = {}
	local seen = {}

	for _, shop in ipairs((MRP_GunShop.Catalog or {}).shops or {}) do
		local key = MRP_GunShop.CleanShopKey(shop.key)

		if key and not seen[key] then
			seen[key] = true

			out[#out + 1] = { key = key, label = MRP_GunShop.CleanName(shop.label),
				panel = shop.panel == true }
		end
	end

	 
	 
	if not seen["default"] then
		table.insert(out, 1, { key = "default", label = "Armurerie" })
	end

	table.sort(out, function(a, b) return a.label < b.label end)

	return out
end

 
function MRP_GunShop.ShopPanel(key)
	for _, shop in ipairs(MRP_GunShop.ShopList()) do
		if shop.key == key then return shop.panel == true end
	end

	return false
end

 
function MRP_GunShop.ShopLabel(key)
	for _, shop in ipairs(MRP_GunShop.ShopList()) do
		if shop.key == key then
			return shop.label ~= "" and shop.label or shop.key
		end
	end

	return tostring(key)
end

 
function MRP_GunShop.WeaponByID(id)
	id = tonumber(id)
	if not id then return nil end

	for _, weapon in ipairs((MRP_GunShop.Catalog or {}).weapons or {}) do
		if weapon.id == id then return weapon end
	end

	return nil
end

 
function MRP_GunShop.AttOf(weapon, att)
	if not istable(weapon) or not isstring(att) then return nil end

	for _, line in ipairs(weapon.atts or {}) do
		if line.att == att then return line end
	end

	return nil
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
function MRP_GunShop.Quote(held, weapon, atts, packs, ply)
	 
	 
	if MRP_GunShop.IsArmor(weapon) then
		return MRP_GunShop.WeaponPrice(weapon) or 0, {}, 0, nil
	end

	local perma = weapon.perma == true
	local ownsWeapon, ownsAtt

	if perma then
		ownsWeapon = MRP_GunShop.PermaOwns(ply, weapon.class)
		ownsAtt = function(att) return MRP_GunShop.PermaOwnsAtt(ply, weapon.class, att) end
	else
		ownsWeapon = IsValid(held)
		ownsAtt = function(att)
			return ownsWeapon and MRP_Weapons and MRP_Weapons.Allows(held, att) or false
		end
	end

	 
	 
	 
	local wprice = MRP_GunShop.WeaponPrice(weapon, true)
	local retired = wprice == nil and not ownsWeapon

	local total = (ownsWeapon or retired) and 0 or wprice
	local detail = {}
	local cash = 0

	for _, att in ipairs(istable(atts) and atts or {}) do
		local line = MRP_GunShop.AttOf(weapon, att)

		if line then
			local owned = ownsAtt(att) == true

			 
			local cost = (perma and line.base) and 0 or line.price

			if not owned then total = total + cost end

			detail[#detail + 1] = {
				att = att, price = cost, owned = owned,
				base = (perma and line.base) or nil,
			}
		end
	end

	








	packs = MRP_GunShop.AmmoPacks(weapon, packs)

	if packs > 0 then
		local price = weapon.ammoPrice * packs

		if perma then
			cash = cash + price
		else
			total = total + price
		end

		detail[#detail + 1] = {
			ammo = true,
			cash = perma or nil,
			packs = packs,
			rounds = weapon.ammo * packs,
			price = price,
		}
	end

	return total, detail, cash, retired or nil
end

 
 
 
 
 
 
function MRP_GunShop.AmmoPacks(weapon, packs)
	if not istable(weapon) then return 0 end
	if (weapon.ammoPrice or 0) <= 0 or (weapon.ammo or 0) <= 0 then return 0 end

	return MRP_GunShop.CleanInt(packs, 0, CFG.MaxAmmoPacks, 0)
end

 
 
 
 
 
function MRP_GunShop.HeldWeapon(ply, weapon)
	if not IsValid(ply) or not istable(weapon) then return nil end
	if not isfunction(ply.GetWeapon) then return nil end
	if MRP_GunShop.IsArmor(weapon) then return nil end

	local wep = ply:GetWeapon(weapon.class)

	if not IsValid(wep) then return nil end

	 
	 
	 
	if weapon.perma and not wep:GetNW2Bool("MRPPerma", false) then return nil end

	return wep
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
function MRP_GunShop.AttName(weapon, att, short)
	local line = MRP_GunShop.AttOf(weapon, att)

	if line and isstring(line.name) and line.name ~= "" then return line.name end

	local info = MRP.Weapon.AttInfo(att)

	if not info then return att end

	if short then return info.short or info.name end

	return info.name
end

function MRP_GunShop.DisplayName(weapon)
	if not istable(weapon) then return "?" end
	if isstring(weapon.name) and weapon.name ~= "" then return weapon.name end
	if MRP_GunShop.IsArmor(weapon) then return MRP_GunShop.ArmorName end

	local info = MRP.Weapon.Info(weapon.class)

	return info and info.name or weapon.class
end

 
 
 

local function usableAmmo(name)
	if isstring(name) and name ~= "" and string.lower(name) ~= "none" then return name end
end

 
 
 
 
 
 
 
 
 
 
 
 
function MRP_GunShop.AmmoTypeOf(wep, class)
	if IsValid(wep) then
		if wep.IsTFAWeapon and isfunction(wep.GetStatL) then
			local ok, name = pcall(wep.GetStatL, wep, "Primary.Ammo")

			if ok and usableAmmo(name) then return name end
		end

		 
		local id = wep:GetPrimaryAmmoType()

		if isstring(id) and usableAmmo(id) then return id end

		if isnumber(id) and id >= 0 then
			local name = game.GetAmmoName(id)

			if usableAmmo(name) then return name end
		end

		class = class or wep:GetClass()
	end

	local stored = class and weapons.GetStored(class)

	return usableAmmo(stored and stored.Primary and stored.Primary.Ammo)
end

 
 
 

 
function MRP_GunShop.PermaOwns(ply, class)
	local P = MRP_Perma

	return P ~= nil and isfunction(P.OwnsClass) and P.OwnsClass(ply, class) == true
end

 
function MRP_GunShop.PermaOwnsAtt(ply, class, att)
	local P = MRP_Perma

	return P ~= nil and isfunction(P.OwnsAtt) and P.OwnsAtt(ply, class, att) == true
end

 
 
 
function MRP_GunShop.BaseAtts(weapon)
	local out = {}

	if not istable(weapon) or not weapon.perma then return out end

	for _, line in ipairs(weapon.atts or {}) do
		if line.base then out[#out + 1] = line.att end
	end

	return out
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
function MRP_GunShop.WeaponPrice(weapon, counter)
	if not istable(weapon) then return 0 end
	if weapon.perma and weapon.org == true and counter ~= true then return nil end

	local base = tonumber(weapon.price) or 0

	if weapon.perma and base > 0 and MRP_Shop and MRP_Shop.GoldPrice then
		 
		 
		 
		if weapon.org == true then
			return MRP_Shop.GoldPrice("org_weapons", "arme_org_" .. tostring(weapon.id), base)
		end

		return MRP_Shop.GoldPrice("weapons", tostring(weapon.id), base)
	end

	return base
end

 
function MRP_GunShop.PriceText(weapon, value)
	if istable(weapon) and weapon.perma then
		if MRP_Gold and MRP_Gold.Format then return MRP_Gold.Format(value) end

		return ("%.4f G"):format((tonumber(value) or 0) / 1000000)
	end

	return MRP.Money(value)
end

 
 
 
















 
 
 
MRP_GunShop.Families = MRP_GunShop.Families or {}

do
	local list = {
		{ key = "viseur",           label = "Viseurs",              part = 0.06, floor = 200 },
		{ key = "optique",          label = "Optiques",             part = 0.10, floor = 200 },
		{ key = "thermique",        label = "Thermiques",           part = 0.15, floor = 200 },
		{ key = "bouche",           label = "Bouche",               part = 0.05, floor = 200 },
		{ key = "silencieux",       label = "Silencieux",           part = 0.12, floor = 200 },
		{ key = "canon",            label = "Canons",               part = 0.08, floor = 200 },
		{ key = "canon_silencieux", label = "Canons silencieux",    part = 0.14, floor = 200 },
		{ key = "piece",            label = "Pièces",               part = 0.04, floor = 200 },
		{ key = "chargeur",         label = "Chargeurs",            part = 0.06, floor = 200 },
		{ key = "chargeur_grand",   label = "Grands chargeurs",     part = 0.10, floor = 200 },
		{ key = "atout",            label = "Atouts",               part = 0.06, floor = 200 },
		{ key = "munition",         label = "Munitions spéciales",  part = 0.15, floor = 200 },
		{ key = "apparence",        label = "Apparences",           part = 0.10, floor = 2500 },
		{ key = "retrait",          label = "Retraits",             part = 0,    floor = 0 },
	}

	local F = MRP_GunShop.Families

	for k in pairs(F) do F[k] = nil end

	for index, family in ipairs(list) do
		F[index] = family
		F[family.key] = family
	end
end

 
MRP_GunShop.DefaultFamily = "piece"

 
local MAX_PART = 1











local GUESS = {
	{ "apparence",        { "skin", "camo" } },
	{ "munition",         { "ammo", "_am_", "^am_", "calcust", "loader" } },
	{ "atout",            { "perk", "_soh$" } },
	{ "retrait",          { "_no$", "stockno", "stock_no", "_none$", "no_rail", "nostock" } },
	{ "thermique",        { "thermal", "nvg" } },
	{ "canon_silencieux", { "suppressorbarrel", "barrel_supp", "integral_supp" } },
	{ "silencieux",       { "silencer", "suppress", "monolith" } },
	{ "bouche",           { "compensator", "flashhider", "flash_hider", "muzzle", "brake",
	                        "breacher", "choke", "bayonet", "_comp$" } },
	{ "optique",          { "scope", "_2x", "_3x", "_4x", "hybrid", "optic", "_vz" } },
	{ "viseur",           { "holo", "reddot", "reflex", "sight" } },
	{ "chargeur_grand",   { "drum", "xmags2", "lrg", "60mag", "belt", "mag_ext", "_ext$", "100r" } },
	{ "chargeur",         { "mag", "_%d+r$", "rnd" } },
	{ "canon",            { "barrel", "_bar", "slide" } },
}

function MRP_GunShop.GuessFamily(att)
	att = string.lower(tostring(att or ""))

	for _, rule in ipairs(GUESS) do
		for _, pattern in ipairs(rule[2]) do
			if string.find(att, pattern) then return rule[1] end
		end
	end

	return MRP_GunShop.DefaultFamily
end

 
function MRP_GunShop.CleanFamilyKey(raw)
	if not isstring(raw) then return nil end

	return MRP_GunShop.Families[raw] and raw or nil
end

 
 
 
 
function MRP_GunShop.CleanAttDefs(raw)
	local out, count = {}, 0

	for att, def in pairs(istable(raw) and raw or {}) do
		if count >= 4096 then break end

		if isstring(att) and istable(def) then
			att = string.lower(string.Trim(att))

			if att ~= "" and #att <= 64 and string.match(att, "^[%w_]+$") then
				local name = MRP_GunShop.CleanName(def.name)
				local family = MRP_GunShop.CleanFamilyKey(def.family)
				local off = (def.off == true or def.off == 1) or nil

				if name ~= "" or family or off then
					out[att] = { name = name, family = family, off = off }
					count = count + 1
				end
			end
		end
	end

	return out
end

 
 
 
function MRP_GunShop.CleanFamilies(raw)
	local out = {}

	for _, family in ipairs(MRP_GunShop.Families) do
		local entry = istable(raw) and raw[family.key]

		if istable(entry) then
			out[family.key] = {
				part = math.Clamp(tonumber(entry.part) or family.part, 0, MAX_PART),
				floor = MRP_GunShop.CleanInt(entry.floor, 0, CFG.MaxPrice, family.floor),
			}
		end
	end

	return out
end

 
function MRP_GunShop.FamilyOf(att, catalog)
	local defs = (catalog or MRP_GunShop.Catalog or {}).attdefs
	local def = istable(defs) and defs[att]

	return (istable(def) and MRP_GunShop.CleanFamilyKey(def.family))
		or MRP_GunShop.GuessFamily(att)
end

 
function MRP_GunShop.FamilyRule(key, catalog)
	local family = MRP_GunShop.Families[key] or MRP_GunShop.Families[MRP_GunShop.DefaultFamily]
	local set = (catalog or MRP_GunShop.Catalog or {}).families
	local entry = istable(set) and set[family.key]

	if istable(entry) then
		return { part = entry.part or family.part, floor = entry.floor or family.floor }
	end

	return { part = family.part, floor = family.floor }
end

 
 
 
function MRP_GunShop.AttOff(att, catalog)
	local defs = (catalog or MRP_GunShop.Catalog or {}).attdefs
	local def = istable(defs) and defs[att]

	return istable(def) and def.off == true
end

 
 
 
 
 
function MRP_GunShop.AttGoldOnly(att)
	local S = MRP_Weapons and MRP_Weapons.Skins

	return istable(S) and isfunction(S.IsSkin) and S.IsSkin(att) == true
end

 
function MRP_GunShop.CentralName(att, catalog)
	local defs = (catalog or MRP_GunShop.Catalog or {}).attdefs
	local def = istable(defs) and defs[att]

	return istable(def) and def.name or ""
end

 
local function roundPrice(x)
	if x < 1000 then return math.Round(x / 50) * 50 end
	if x < 10000 then return math.Round(x / 100) * 100 end

	return math.Round(x / 500) * 500
end

 
 
 
 
 
 
 
function MRP_GunShop.RulePrice(weapon, att, catalog)
	local rule = MRP_GunShop.FamilyRule(MRP_GunShop.FamilyOf(att, catalog), catalog)

	if rule.part <= 0 then return 0 end

	local base = math.max(0, tonumber(istable(weapon) and weapon.price) or 0)

	if istable(weapon) and weapon.perma then
		return math.Clamp(math.Round(base * rule.part / 10000) * 10000, 0, CFG.MaxGold)
	end

	return math.Clamp(math.max(rule.floor, roundPrice(base * rule.part)), 0, CFG.MaxPrice)
end

 
function MRP_GunShop.LinePrice(weapon, line, catalog)
	if istable(line) and line.custom then return tonumber(line.price) or 0 end

	return MRP_GunShop.RulePrice(weapon, istable(line) and line.att, catalog)
end

