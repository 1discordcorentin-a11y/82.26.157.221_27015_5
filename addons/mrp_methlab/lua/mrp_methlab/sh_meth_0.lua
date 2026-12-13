-- oink.industries
-- lua source: addons/mrp_methlab/lua/mrp_methlab/sh_meth.lua

















MRP_METHLAB.PRIV_ULTRA = "mrp_methlab_ultra"

 
 
local DESC_ULTRA = "Methlab 2 : cuisiner l'Aurum (recette de l'Ultra) sans être Ultra, pour les essais du staff"

if MRP and MRP.RegisterPrivilege then
	MRP.RegisterPrivilege(MRP_METHLAB.PRIV_ULTRA, "superadmin", DESC_ULTRA)
end

 
 
 
 
 
function MRP_METHLAB.AccesUltra(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	if MRP and MRP.HasUltraAccess and MRP.HasUltraAccess(ply) then return true end
	if MRP and MRP.IsVIP and MRP.IsVIP(ply) then return true end
	if MRP and MRP.HasAccess then return MRP.HasAccess(ply, MRP_METHLAB.PRIV_ULTRA) == true end

	return false
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 

local T = {
	achats = 6, acides = 12, pompes = 18, boutons = 8,
	ingredient = 4.5, tuyau = 6, jeu = 10, plaque = 15, caisse = 6, lox = 6,
	majoration = 1.15,
}
MRP_METHLAB.TempsFournee = T

 
local function prixDepot(classe)
	for _, it in pairs(zmlab2.config.Storage and zmlab2.config.Storage.Shop or {}) do
		if it.class == classe then return it.price or 0 end
	end

	return 0
end

 
 
 
 
 
function MRP_METHLAB.Estimation(id)
	local d = zmlab2.config.MethTypes[id]
	if not d then return end

	local cfg = zmlab2.config
	local diff = zmlab2.Meth.GetDifficulty(id) or 1
	local p = math.min(1, (15 + 8 * diff) / 100)

	local plaques = math.ceil(d.batch_size / ((cfg.Frezzer and cfg.Frezzer.Tray_Capacity) or 250))
	local tours = math.ceil(plaques / 6)
	local caisses = math.ceil(d.batch_size / ((cfg.Crate and cfg.Crate.Capacity) or 2500))
	local lox = (cfg.Frezzer and cfg.Frezzer.Lox_Usage) or 5

	local ft = d.filter_time or 60
	local cycleFiltre = math.ceil(1 / p) + 0.9 * ft / 3
	local jeux = 1 + 3 * p + math.floor((ft - 1) / cycleFiltre)

	local chauffe = (cfg.Furnace and cfg.Furnace.HeatingCylce_Duration) or 60
	local congel = (cfg.Frezzer and cfg.Frezzer.Time) or 60

	local duree = T.achats + T.acides + chauffe + T.pompes + T.boutons
		+ T.ingredient * ((d.recipe_barrel or 0) + (d.recipe_alu or 0))
		+ 2 * (d.mix_time or 60) + (d.vent_time or 60) + T.tuyau + ft
		+ T.plaque * plaques + congel * tours + T.caisse * caisses + T.lox * tours / lox
		+ T.jeu * jeux

	local matieres = 3 * prixDepot("zmlab2_item_acid")
		+ (d.recipe_barrel or 0) * prixDepot("zmlab2_item_methylamine")
		+ (d.recipe_alu or 0) * prixDepot("zmlab2_item_aluminium")
		+ tours / lox * prixDepot("zmlab2_item_lox")
		+ caisses * prixDepot("zmlab2_item_crate")

	local P = cfg.MiniGame and cfg.MiniGame.Punishment or {}
	local risque = 0
	if diff >= (P.Pollu_Difficulty or 1) then risque = 1 end
	if diff >= (P.Fire_Difficulty or 3) then risque = 2 end
	if diff >= (P.Explo_Difficulty or 7) then risque = 3 end

	return {
		duree = duree * T.majoration,
		jeux = jeux,
		plaques = plaques,
		tours = tours,
		caisses = caisses,
		matieres = matieres,
		valeur = (d.price or 0) * d.batch_size,
		risque = risque,
	}
end

 
 
 

local function typeDe(Machine)
	if not IsValid(Machine) or not Machine.GetMethType then return end
	return zmlab2.config.MethTypes[Machine:GetMethType()]
end

 
function MRP_METHLAB.Penalite(Machine)
	local d = typeDe(Machine)
	return math.Round(d and d.quality_penalty or zmlab2.config.MiniGame.Quality_Penalty)
end

 
function MRP_METHLAB.Bonus(Machine)
	local d = typeDe(Machine)
	return math.Round(d and d.quality_reward or zmlab2.config.MiniGame.Quality_Reward)
end

function MRP_METHLAB.PoserQualite()
	MRP_METHLAB.Remplacer("MiniGame.GetPenalty", zmlab2.MiniGame, "GetPenalty", MRP_METHLAB.Penalite)
	MRP_METHLAB.Remplacer("MiniGame.GetReward", zmlab2.MiniGame, "GetReward", MRP_METHLAB.Bonus)
end

 
 
 
 
 
 
 
 
 
 
 

MRP_METHLAB.PrixOrigine = MRP_METHLAB.PrixOrigine or {}

local function cleDuType(id) return "prix_" .. id end

function MRP_METHLAB.AppliquerPrix()
	if not (zmlab2 and zmlab2.config and zmlab2.config.MethTypes and MRP and MRP.Settings) then return end
	for id, d in pairs(zmlab2.config.MethTypes) do
		local v = tonumber(MRP.Settings.Get("mrp_methlab", cleDuType(id)))
		if v and istable(d) then d.price = v end
	end
end

 
 
 
 
 
 
 
 
 

MRP_METHLAB.BONUS_ULTRA_DEFAUT = 10

 
function MRP_METHLAB.BonusUltraVente()
	local pct = MRP and MRP.Settings and tonumber(MRP.Settings.Get("mrp_methlab", "ultra_bonus_vente"))
	return math.Clamp(math.floor(pct or MRP_METHLAB.BONUS_ULTRA_DEFAUT), 0, 30)
end

 
function MRP_METHLAB.MultiplicateurVente(ply)
	if not (MRP and MRP.HasUltraAccess and IsValid(ply) and MRP.HasUltraAccess(ply)) then return 1 end
	return 1 + MRP_METHLAB.BonusUltraVente() / 100
end

 
local function neutraliserRangs()
	local rangs = zmlab2.config.NPC and zmlab2.config.NPC.SellRanks
	if not istable(rangs) then return end

	for k in pairs(rangs) do rangs[k] = nil end
	rangs["default"] = 1
end

function MRP_METHLAB.PoserPrix()
	if not (MRP and MRP.Settings and MRP.Settings.Register) then return end
	if not (zmlab2 and zmlab2.config and zmlab2.config.MethTypes) then return end

	neutraliserRangs()

	if MRP.Settings.Section then
		MRP.Settings.Section("mrp_methlab", "ultra", "Ultra",
			"Ce que le statut Ultra apporte au labo, en plus de sa recette réservée.")
	end

	MRP.Settings.Register("mrp_methlab", {
		key = "ultra_bonus_vente", type = "number", default = MRP_METHLAB.BONUS_ULTRA_DEFAUT,
		min = 0, max = 30, decimals = 0, suffix = " %",
		label = "Bonus Ultra à la vente",
		help = "Ce que l'Ultra touche en plus à chaque vente de meth, toutes recettes. 0 : pas de bonus. "
			.. "Présenté sur la page Ultra de la boutique.",
	})

	if MRP.Settings.Section then
		MRP.Settings.Section("mrp_methlab", "prix", "Prix de la meth",
			"Prix d'un gramme à 100 % de qualité, payé au revendeur, au point de dépôt et aux marchés (au cours de la ville).")
	end

	for id, d in ipairs(zmlab2.config.MethTypes) do
		if MRP_METHLAB.PrixOrigine[id] == nil then MRP_METHLAB.PrixOrigine[id] = tonumber(d.price) or 0 end
		MRP.Settings.Register("mrp_methlab", {
			key = cleDuType(id), type = "number", default = MRP_METHLAB.PrixOrigine[id],
			min = 0, max = 1000, decimals = 2, suffix = " $/g",
			label = "Prix au gramme : " .. tostring(d.name or ("type " .. id)),
			help = "Fournée de " .. tostring(d.batch_size or "?") .. " g.",
		})
	end

	MRP_METHLAB.AppliquerPrix()
end

hook.Add("MRP.SettingChanged", "MRP_METHLAB.Prix", function(addon)
	if addon == "mrp_methlab" and MRP_METHLAB.AppliquerPrix then MRP_METHLAB.AppliquerPrix() end
end)

