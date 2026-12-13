-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_nitro.lua














































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

T.NW_NITRO = "mrp_tuning.nitro"
T.NW_NITRO_ON = "mrp_tuning.nitro_on"
T.NW_NITRO_AMT = "mrp_tuning.nitro_amt"
T.NW_NITRO_T = "mrp_tuning.nitro_t"

 
T.NITRO_ACTION = "mrp_nitro"

 
T.NITRO_SOURCE = "nitro"

 
 
 

if MRP.Settings then
	local function register(def) MRP.Settings.Register("mrp_tuning", def) end

	register({
		key = "nitro_enabled", type = "bool", default = true,
		label = "Nitro (Ultra)",
		help = "Réservée à l'Ultra : débloquée une fois en Gold dans la Boutique, puis posée à l'atelier "
			.. "sur chaque voiture pour la main-d'œuvre. Éteint : plus aucune voiture n'en a, et elle n'est plus vendue.",
	})

	register({
		key = "nitro_gold", type = "number", default = 1,
		min = 0.1, max = 10, decimals = 2, suffix = " G",
		label = "Nitro : prix du déblocage",
		help = "En Gold, une fois pour toutes les voitures du joueur. La boutique admin peut ensuite le régler "
			.. "ou le mettre en promotion (rayon Nitro).",
	})

	register({
		key = "nitro_power", type = "number", default = 1.4,
		min = 1, max = 2.5, decimals = 2, suffix = " ×",
		label = "Couple sous nitro",
		help = "Multiplie le couple et l'adhérence en accélération pendant la poussée. "
			.. "Le module d'origine doublait : beaucoup trop pour une ville.",
	})

	register({
		key = "nitro_duration", type = "number", default = 6,
		min = 1, max = 30, decimals = 1, suffix = " s",
		label = "Durée d'une charge pleine",
	})

	register({
		key = "nitro_recharge", type = "number", default = 25,
		min = 2, max = 180, decimals = 0, suffix = " s",
		label = "Recharge complète",
		help = "Temps pour remplir une bouteille vide.",
	})

	register({
		key = "nitro_delay", type = "number", default = 2,
		min = 0, max = 15, decimals = 1, suffix = " s",
		label = "Attente avant la recharge",
		help = "Après chaque utilisation.",
	})
end

local function setting(key, fallback, min, max)
	local v = MRP.Settings and tonumber(MRP.Settings.Get("mrp_tuning", key))

	if not v or v ~= v then return fallback end

	return math.Clamp(v, min, max)
end

function T.NitroEnabled()
	if not MRP.Settings then return true end

	return MRP.Settings.Get("mrp_tuning", "nitro_enabled") ~= false
end

function T.NitroPower()    return setting("nitro_power", 1.4, 1, 2.5) end











local NITRO_SLOT = {
	id = "nitro", family = "utility", kind = "choice",
	name = "Nitro", icon = "gauge", view = "rear",
	help = "Une bouteille de protoxyde d'azote : un appui, et le moteur pousse plus fort quelques secondes. "
		.. "Réservée à l'Ultra, débloquée une fois dans la Boutique pour toutes vos voitures.",
	unlock = true, ultraKey = "nitro", noEditor = true,
	options = {
		{ id = "kit", name = "Bouteille de nitro", price = 0, effects = {},
			help = "Se recharge seule. La pose ne coûte que la main-d'œuvre ; la touche se règle dans Touches ({touche:gm_showspare2}), "
				.. "section Véhicules." },
	},
}

if T.Slots and T.SlotByID then
	local slot = T.SlotByID.nitro

	if not slot then
		slot = {}
		T.Slots[#T.Slots + 1] = slot
		T.SlotByID.nitro = slot
		slot.order = #T.Slots
	end

	for k, v in pairs(NITRO_SLOT) do slot[k] = v end

	slot.maxGrade = slot.maxGrade or T.GOLD_GRADE
	slot.optionByID = {}
	for _, opt in ipairs(slot.options) do slot.optionByID[opt.id] = opt end
end

 
T.NITRO_KEY = "nitro"

local UG = (MRP_Gold and MRP_Gold.UG) or 1000000

 
function T.NitroUnlockBasePrice()
	return math.floor(setting("nitro_gold", 1, 0.1, 10) * UG + 0.5)
end

 
 
function T.NitroUnlockPrice()
	local base = T.NitroUnlockBasePrice()

	if MRP_Shop and MRP_Shop.GoldPrice then return MRP_Shop.GoldPrice("nitro", "nitro", base) end

	return base
end

 
function T.UltraName()
	return (MRP.UltraName and MRP.UltraName()) or "Ultra"
end

 
 
 
 
function T.NitroAllowed(ply)
	if not T.NitroEnabled() then return false, "La nitro est désactivée sur le serveur", "off" end

	if not MRP.HasUltraAccess(ply) then
		return false, ("La nitro est réservée à l'%s"):format(T.UltraName()), "ultra"
	end

	if T.UnlocksReady and not T.UnlocksReady(ply) then
		return false, "Vos déblocages se chargent, réessayez dans un instant", "loading"
	end

	if not (T.HasUnlock and T.HasUnlock(ply, T.NITRO_KEY)) then
		return false, ("Nitro à débloquer dans la Boutique (Échap > Boutique en jeu, catégorie %s)"):format(T.UltraName()), "locked"
	end

	return true
end
function T.NitroDuration() return setting("nitro_duration", 6, 1, 30) end
function T.NitroRecharge() return setting("nitro_recharge", 25, 2, 180) end
function T.NitroDelay()    return setting("nitro_delay", 2, 0, 15) end

 
 
 

 
 
 
function T.NitroCharge(amt, t0, active, now)
	local dt = math.max(0, now - t0)

	if active then return math.Clamp(amt - dt / T.NitroDuration(), 0, 1) end

	dt = dt - T.NitroDelay()
	if dt <= 0 then return math.Clamp(amt, 0, 1) end

	return math.Clamp(amt + dt / T.NitroRecharge(), 0, 1)
end

 
function T.HasNitro(ent)
	return IsValid(ent) and ent:GetNW2Bool(T.NW_NITRO, false) == true
end

 
 
 
function T.NitroRead(ent)
	if not T.HasNitro(ent) then return nil end

	local active = ent:GetNW2Bool(T.NW_NITRO_ON, false)

	return {
		fraction = T.NitroCharge(ent:GetNW2Float(T.NW_NITRO_AMT, 1),
			ent:GetNW2Float(T.NW_NITRO_T, 0), active, CurTime()),
		active = active,
	}
end

