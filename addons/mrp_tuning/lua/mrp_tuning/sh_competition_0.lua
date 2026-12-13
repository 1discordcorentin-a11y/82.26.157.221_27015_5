-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_competition.lua































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

 
 
local DEFAULT_UNLOCK_FACTOR = 1

if MRP.Settings then
	local function register(def) MRP.Settings.Register("mrp_tuning", def) end

	register({
		key = "comp_ultra_unlock", type = "number", default = 20,
		min = 0, max = 90, decimals = 0, suffix = " %",
		label = "Ultra : remise sur un déblocage Compétition",
		help = "Ce que l'Ultra paie de moins, en Gold, pour débloquer une pièce Compétition "
			.. "dans la boutique. Le déblocage reste à vie, Ultra ou non.",
	})

	register({
		key = "comp_ultra_mount", type = "number", default = 25,
		min = 0, max = 90, decimals = 0, suffix = " %",
		label = "Ultra : remise sur un montage Compétition",
		help = "Ce que l'Ultra paie de moins, en dollars, pour chaque montage Compétition "
			.. "à l'atelier, tant qu'il est Ultra.",
	})
end

local function setting(key, def)
	local v = MRP.Settings and tonumber(MRP.Settings.Get("mrp_tuning", key))
	if v == nil then return def end

	return math.Clamp(v, 0, 90)
end

 
function T.CompUltraDiscounts()
	return math.floor(setting("comp_ultra_unlock", 20)), math.floor(setting("comp_ultra_mount", 25))
end

 
function T.CompKey(slotID)
	return "comp:" .. tostring(slotID)
end

local function slotOf(slot)
	if isstring(slot) then return T.SlotByID[slot] end

	return istable(slot) and slot or nil
end

local function isVIP(who)
	if isbool(who) then return who end

	return IsValid(who) and MRP.HasUltraAccess(who) or false
end

 
 
 
function T.CompUnlockBasePrice(slot)
	slot = slotOf(slot)
	if not (slot and slot.kind == "tier") then return 0 end

	local custom = T.GradeAmount(slot, T.GOLD_GRADE, true)
	if custom then return math.max(0, math.floor(custom)) end

	return math.max(0, math.floor((slot.prices[T.GOLD_GRADE - 1] or 0) * DEFAULT_UNLOCK_FACTOR))
end

 
 
 
 
function T.CompUnlockPrice(slot)
	slot = slotOf(slot)

	local base = T.CompUnlockBasePrice(slot)
	if base <= 0 then return 0 end

	 
	if MRP_Shop and MRP_Shop.GoldPrice then return MRP_Shop.GoldPrice("competition", slot.id, base) end

	return base
end

 
 
function T.CompUnlockPriceFor(who, slot)
	local full = T.CompUnlockPrice(slot)
	if full == nil or not isVIP(who) then return full end

	local off = T.CompUltraDiscounts()

	return math.floor(full * (100 - off) / 100)
end

 
 
function T.CompMountPrice(who, slot)
	slot = slotOf(slot)
	if not slot then return 0 end

	local base = T.GradeAmount(slot, T.GOLD_GRADE - 1) or 0
	if not isVIP(who) then return math.floor(base) end

	local _, off = T.CompUltraDiscounts()

	return math.floor(base * (100 - off) / 100)
end

 
 
function T.IsCompSlot(slot)
	slot = slotOf(slot)
	if not (slot and slot.kind == "tier" and not slot.paintLayer) then return false end
	if (slot.maxGrade or T.GOLD_GRADE) < T.GOLD_GRADE then return false end
	if T.Enabled and not T.Enabled(slot.id) then return false end

	return T.CompUnlockBasePrice(slot) > 0
end

 
 
function T.CompOnSale(slot)
	return T.IsCompSlot(slot) and T.CompUnlockPrice(slot) ~= nil
end

 
function T.CompSlots()
	local out = {}

	for _, slot in ipairs(T.Slots) do
		if T.CompOnSale(slot) then out[#out + 1] = slot end
	end

	return out
end

 
function T.CompUnlocked(ply, slot)
	slot = slotOf(slot)
	if not slot then return false end

	if SERVER then return T.HasUnlock ~= nil and T.HasUnlock(ply, T.CompKey(slot.id)) == true end

	return T.ClientHasUnlock ~= nil and T.ClientHasUnlock(T.CompKey(slot.id)) == true
end

 
function T.CompWhy(slot)
	slot = slotOf(slot)

	if slot and not T.CompOnSale(slot) then
		return ("%s Compétition : plus en vente dans la Boutique."):format(slot.name or "Cette pièce")
	end

	return ("%s Compétition : à débloquer dans la Boutique (Gold), une fois pour toutes vos voitures.")
		:format(slot and slot.name or "Cette pièce")
end

