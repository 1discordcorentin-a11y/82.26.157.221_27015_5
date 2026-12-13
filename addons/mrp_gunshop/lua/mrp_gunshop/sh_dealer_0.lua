-- oink.industries
-- lua source: addons/mrp_gunshop/lua/mrp_gunshop/sh_dealer.lua



















MRP_GunShop = MRP_GunShop or {}

local CFG = MRP_GunShop.Config

local function setting(key, fallback)
	if not MRP.Settings then return fallback end

	local value = MRP.Settings.Get("mrp_gunshop", key)

	if value == nil then return fallback end

	return value
end

local function num(key, fallback, min, max)
	local value = tonumber(setting(key, fallback))

	if not value or value ~= value then return fallback end

	return math.Clamp(value, min, max)
end

 
 
 

function MRP_GunShop.CloseWhenDealer() return setting("dealer_close", true) == true end
function MRP_GunShop.CaseCost()        return num("case_cost", 0.7, 0.1, 1) end

 
function MRP_GunShop.UndergroundShop()
	return MRP_GunShop.CleanShopKey(setting("underground_shop", "marche_noir"))
end

 
function MRP_GunShop.IsUnderground(shop)
	local key = MRP_GunShop.UndergroundShop()

	return key ~= nil and MRP_GunShop.CleanShopKey(shop) == key
end

 
 
 
 
 
function MRP_GunShop.DealerJobs()
	local raw = setting("dealer_jobs", "gun")

	if not isstring(raw) then return {} end

	local out = {}

	for _, part in ipairs(string.Explode(",", raw)) do
		local name = string.lower(string.Trim(part))

		if name ~= "" then out[#out + 1] = name end
	end

	return out
end

 
 
 

 
function MRP_GunShop.IsDealer(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end

	local jobs = MRP_GunShop.DealerJobs()
	if #jobs == 0 then return false end

	local teamName = string.lower(team.GetName(ply:Team() or 0) or "")
	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	local command = job and isstring(job.command) and string.lower(job.command) or ""

	for _, name in ipairs(jobs) do
		if name == teamName or (command ~= "" and name == command) then return true end
	end

	return false
end

 
 
 
 
 
function MRP_GunShop.Dealers()
	local out = {}

	for _, ply in ipairs(player.GetAll()) do
		if MRP_GunShop.IsDealer(ply) and ply:Alive()
			and not (ply.isArrested and ply:isArrested()) then
			out[#out + 1] = ply
		end
	end

	return out
end

 
function MRP_GunShop.HasDealer()
	return #MRP_GunShop.Dealers() > 0
end

 
 
 












local LONG = {
	["Pistolets-mitrailleurs"] = true,
	["Fusils d'assaut"] = true,
	["Fusils à pompe"] = true,
	["Fusils de tireur d'élite"] = true,
	["Fusils de précision"] = true,
	["Mitrailleuses légères"] = true,
	["Lance-roquettes"] = true,
}

local HL2_LONG = {
	weapon_smg1 = true, weapon_ar2 = true, weapon_shotgun = true,
	weapon_crossbow = true, weapon_rpg = true, weapon_annabelle = true,
}

 
 
local longCache = {}

 
function MRP_GunShop.IsLongGun(class)
	if not isstring(class) or class == "" then return false end

	local hit = longCache[class]
	if hit ~= nil then return hit end

	local long = HL2_LONG[class] == true
	local swep = not long and weapons.Get(class)

	if swep and swep.IsTFAWeapon and MRP_GunShop.WeaponFamily then
		local family = MRP_GunShop.WeaponFamily(class)

		 
		if family == "Boucliers" then
			long = (tonumber(swep.Slot) or 0) >= 2
		else
			long = LONG[family] == true
		end
	end

	longCache[class] = long

	return long
end








MRP.RegisterPrivilege("mrp_gunshop_staff_achat", "superadmin",
	"Acheter à l'armurerie et au F4 même quand un armurier joueur est en ville")

function MRP_GunShop.PasseLeVendeur(ply)
	return IsValid(ply) and ply:IsPlayer() and MRP.HasAccess(ply, "mrp_gunshop_staff_achat") == true
end

function MRP_GunShop.DealerPistolsOnly() return setting("dealer_pistols", true) == true end

 
function MRP_GunShop.MayCarry(ply, class)
	if not MRP_GunShop.DealerPistolsOnly() then return true end

	return not (MRP_GunShop.IsDealer(ply) and MRP_GunShop.IsLongGun(class))
end

 
 
 

























MRP_GunShop.CaseCrateClass = "mrp_gunshop_case"

local function caseLine(weapon)
	return istable(weapon) and weapon.enabled and not weapon.perma
		and not MRP_GunShop.IsArmor(weapon)
		and not MRP_GunShop.IsUnderground(weapon.shop)
end

 
function MRP_GunShop.CaseStock()  return math.floor(num("att_stock", 10, 1, 100)) end
 
function MRP_GunShop.CaseCrates() return math.floor(num("att_max", 2, 1, 10)) end

 
function MRP_GunShop.DealerShare(price)
	price = math.floor(tonumber(price) or 0)

	return math.max(0, price - math.floor(price * MRP_GunShop.CaseCost() + 0.5))
end

 
 
 
 
 
 
 
 
 
 
 
function MRP_GunShop.CaseOffers(wep)
	if not IsValid(wep) then return nil, "Sortez l'arme à équiper." end

	if not wep.IsTFAWeapon then
		return nil, "Cette caisse ne sert que les armes de l'armurerie."
	end

	local class = wep:GetClass()
	local best, name = {}, nil

	for _, weapon in ipairs((MRP_GunShop.Catalog or {}).weapons or {}) do
		if weapon.class == class and caseLine(weapon) then
			name = name or MRP_GunShop.DisplayName(weapon)

			for _, line in ipairs(weapon.atts or {}) do
				local price = tonumber(line.price) or 0
				local att = line.att

				if price > 0 and not line.base and isstring(att)
					and not MRP_GunShop.AttGoldOnly(att)
					and (not best[att] or price > best[att].price) then
					best[att] = { att = att, name = MRP_GunShop.AttName(weapon, att),
						price = price, access = line.access }
				end
			end
		end
	end

	if not name then
		return nil, "L'armurerie ne vend pas d'accessoires pour cette arme."
	end

	local out = {}

	for _, slot in ipairs(MRP.Weapon.Slots(class)) do
		for _, id in ipairs(slot.atts) do
			local offer = best[id]

			if offer then
				best[id] = nil
				offer.slot = slot
				out[#out + 1] = offer
			end
		end
	end

	if #out == 0 then return nil, "Aucun accessoire en vente pour " .. name .. "." end

	return out, name
end

 
function MRP_GunShop.CaseOffer(wep, att)
	local offers = MRP_GunShop.CaseOffers(wep)

	for _, offer in ipairs(offers or {}) do
		if offer.att == att then return offer end
	end

	return nil
end

 
 
 























MRP_GunShop.AmmoCrateClass = "mrp_gunshop_ammo"

 
function MRP_GunShop.AmmoStock()   return math.floor(num("ammo_stock", 20, 1, 200)) end
 
function MRP_GunShop.AmmoReserve() return math.floor(num("ammo_reserve", 5, 1, 50)) end
 
function MRP_GunShop.AmmoCrates()  return math.floor(num("ammo_max", 2, 1, 10)) end

local function ammoLine(weapon)
	return istable(weapon) and weapon.enabled
		and not MRP_GunShop.IsArmor(weapon)
		and not MRP_GunShop.IsUnderground(weapon.shop)
		and (weapon.ammo or 0) > 0 and (weapon.ammoPrice or 0) > 0
end

 
 
 
 
 
 
 
function MRP_GunShop.AmmoLine(class)
	if not isstring(class) or class == "" then return nil end

	local best

	for _, weapon in ipairs((MRP_GunShop.Catalog or {}).weapons or {}) do
		if weapon.class == class and ammoLine(weapon)
			and (not best or weapon.ammoPrice > best.ammoPrice) then
			best = weapon
		end
	end

	if not best then return nil end

	return { ammo = best.ammo, price = best.ammoPrice, name = MRP_GunShop.DisplayName(best) }
end

 
 
 
 
 
 
 
function MRP_GunShop.AmmoFor(wep)
	if not IsValid(wep) then return nil, "Sortez l'arme à recharger." end

	if not wep.IsTFAWeapon then
		return nil, "Cette caisse ne sert que les armes de l'armurerie."
	end

	local line = MRP_GunShop.AmmoLine(wep:GetClass())

	if not line then
		return nil, "L'armurerie ne vend pas de munitions pour cette arme."
	end

	local ammoType = MRP_GunShop.AmmoTypeOf(wep)

	if not ammoType then return nil, "Cette arme ne tire pas de munitions." end

	return line, ammoType
end

 
 
 
 
 
 
 
function MRP_GunShop.AmmoServe(line, have)
	local cap = line.ammo * MRP_GunShop.AmmoReserve()
	local rounds = math.Clamp(cap - (tonumber(have) or 0), 0, line.ammo)

	if rounds <= 0 then return 0, 0, cap end

	return rounds, math.max(1, math.ceil(line.price * rounds / line.ammo)), cap
end


 
MRP_GunShop.CrateKinds = { "accessoires", "munitions" }

 
function MRP_GunShop.RequestCrate(kind)
	if not CLIENT then return end

	net.Start("mrp_gunshop.Crate")
		net.WriteString(kind)
	net.SendToServer()
end

 
 
 













local function declareBureau()
	if MRP_GunShop.BureauDeclared then return true end
	if not (MRP and MRP.Metiers and MRP.Metiers.Bureau) then return false end

	MRP.Metiers.Bureau("armurier", {
		titre = "Armurier", icone = "weapon", sousTitre = "Comptoir de gros",
		equipe = function(ply) return MRP_GunShop.IsDealer(ply) end,
		actions = {
			{ id = "accessoires", label = "Poser une caisse d'accessoires", icon = "weapon", tone = "success",
			  client = function() MRP_GunShop.RequestCrate("accessoires") end },
			{ id = "munitions", label = "Poser une caisse de munitions", icon = "ammo", tone = "success",
			  client = function() MRP_GunShop.RequestCrate("munitions") end },
		},
		onglets = {
			{ id = "caisses", label = "Caisses", icon = "bag",
			  build = function(body)
				local panel = vgui.Create("MRPGunShopCases", body)
				panel:Dock(FILL)
			  end },
		},
	})

	MRP_GunShop.BureauDeclared = true
	return true
end

if not declareBureau() then
	hook.Add("Initialize", "MRP_GunShop.Bureau", function() declareBureau() end)
	hook.Add("InitPostEntity", "MRP_GunShop.Bureau", function() declareBureau() end)
end

