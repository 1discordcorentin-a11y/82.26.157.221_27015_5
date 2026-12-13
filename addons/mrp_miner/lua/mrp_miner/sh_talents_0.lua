-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/sh_talents.lua

























local M = MRP_Miner

M.TalentGates = { 0, 3, 7, 11 }    

M.TalentBranches = {
	{ id = "frappe",      name = "Frappe",      sub = "Miner plus vite",            icon = "melee" },
	{ id = "prospection", name = "Prospection", sub = "Tirer plus de chaque roche", icon = "search" },
	{ id = "industrie",   name = "Industrie",   sub = "Des machines plus rapides",  icon = "settings" },
	{ id = "negoce",      name = "Négoce",      sub = "Porter plus, vendre mieux",  icon = "money" },
	{ id = "energie",     name = "Énergie",     sub = "Du charbon au courant",      icon = "settings" },
}

 
M.TalentVersion = 2

local function pct(v) return (string.gsub(string.format("%.1f", v), "%.0$", "")) .. " %" end
local function sec(v) return (string.gsub(string.format("%.1f", v), "%.0$", "")) .. " s" end









M.Talents = {
	 
	{ id = "bras", branch = 1, tier = 1, max = 5, per = 2, per2 = 6, name = "Coups puissants",
		text = "Il faut moins de coups pour arracher un minerai à un gisement, et un coup sur le rocher peut compter double (il rapetisse de deux crans).",
		eff = function(r) return ("%s de coups en moins sur un gisement, %s de chance qu'un coup sur le rocher compte double"):format(pct(2 * r), pct(6 * r)) end },  
	{ id = "souffle", branch = 1, tier = 1, max = 2, per = 20, name = "Souffle",
		text = "La cadence tient plus longtemps : on peut laisser plus de temps entre deux coups sans la perdre.",
		eff = function(r) return ("cadence tenue %s entre deux coups (au lieu de %s)"):format(sec(M.Num("cadence_window") * (1 + 0.2 * r)), sec(M.Num("cadence_window"))) end },
	{ id = "elan", branch = 1, tier = 2, max = 3, per = 1, name = "Élan",  
		text = "Chaque cran de cadence donne plus de chance d'arracher un minerai de plus.",
		eff = function(r)
			local per = M.Num("cadence_bonus") + 1 * r
			return ("%s par cran (au lieu de %s), %s à la cadence maximale"):format(pct(per), pct(M.Num("cadence_bonus")), pct(per * M.Int("cadence_max")))
		end },
	{ id = "poigne", branch = 1, tier = 2, max = 3, per = 3, name = "Poigne",  
		text = "La pioche se lève et s'abat plus vite : plus de coups par minute.",
		eff = function(r) return ("pioche %s plus rapide"):format(pct(3 * r)) end },
	{ id = "precis", branch = 1, tier = 3, max = 3, per = 1.5, name = "Coup précis",  
		text = "Un coup peut terminer d'un seul coup l'extraction en cours d'un gisement, ou un filon entier.",
		eff = function(r) return ("%s de chance par coup"):format(pct(1.5 * r)) end },
	{ id = "briseur", branch = 1, tier = 3, max = 2, per = 1, name = "Briseur de filons",
		text = "Les filons du rocher cèdent plus vite.",
		eff = function(r) return ("%d coup%s de moins par filon (jamais moins d'un)"):format(r, r > 1 and "s" or "") end },
	{ id = "frenesie", branch = 1, tier = 4, max = 1, per = 50, name = "Frénésie",
		text = "Ultime. À la cadence maximale, chaque coup compte 15 % de plus : plus d'avancée sur un gisement, une chance d'un cran de plus sur le rocher.",
		eff = function() return ("chaque coup compte 15 %% de plus à %d crans de cadence"):format(M.Int("cadence_max")) end },

	 
	{ id = "oeil", branch = 2, tier = 1, max = 5, per = 3, name = "Œil du prospecteur",  
		text = "Quand vous extrayez un minerai (gisement ou filon), vous avez une chance d'en obtenir un de plus.",
		eff = function(r) return ("%s de chance d'un minerai de plus à chaque extraction"):format(pct(3 * r)) end },
	{ id = "flair", branch = 2, tier = 1, max = 3, per = 1.5, name = "Flair",
		text = "Vos coups sur le rocher découvrent plus souvent un filon.",
		eff = function(r) return ("%s de chance de filon par coup (au lieu de %s)"):format(pct(M.Num("filon_chance") + 1.5 * r), pct(M.Num("filon_chance"))) end },
	{ id = "veines", branch = 2, tier = 2, max = 3, per = 15, name = "Veines profondes",
		text = "Un gisement ou un rocher que VOUS terminez revient plus vite.",
		eff = function(r) return ("retour en %s (au lieu de %s)"):format(sec(M.Num("rock_respawn") * (1 - 0.15 * r)), sec(M.Num("rock_respawn"))) end },
	{ id = "rares", branch = 2, tier = 2, max = 3, per = 20, name = "Chercheur de métaux rares",
		text = "Les filons que vous découvrez sont plus souvent d'argent, d'or ou de cobalt (dans la limite de votre niveau).",
		eff = function(r) return ("argent, or et cobalt tirés %s plus souvent"):format(pct(20 * r)) end },
	{ id = "riche", branch = 2, tier = 3, max = 2, per = 8, name = "Veine riche",
		text = "Un gisement que vous terminez revient plus souvent en veine riche (plus de minerai par extraction).",
		eff = function(r) return ("%s de chance de veine riche (au lieu de %s)"):format(pct(M.Num("rich_chance") + 8 * r), pct(M.Num("rich_chance"))) end },
	{ id = "propre", branch = 2, tier = 3, max = 2, per = 8, name = "Extraction propre",
		text = "Un minerai extrait peut ne pas entamer la réserve du gisement : il dure plus longtemps.",
		eff = function(r) return ("%s de chance qu'une extraction ne coûte rien au gisement"):format(pct(8 * r)) end },
	{ id = "maindor", branch = 2, tier = 4, max = 1, per = 6, name = "Main d'or",
		text = "Ultime. À chaque extraction, une chance de trouver en plus un minerai du métal au-dessus (fer → cuivre → étain → argent → or → cobalt), si votre niveau le permet ; sur le cobalt, un cobalt de plus.",
		eff = function() return "6 % de chance par extraction" end },

	 
	{ id = "concasse", branch = 3, tier = 1, max = 5, per = 6, name = "Concassage rapide",
		text = "Le concasseur traite plus vite le minerai que vous y chargez.",
		eff = function(r) return ("%s par minerai (au lieu de %s)"):format(sec(M.Num("crush_time") * (1 - 0.06 * r)), sec(M.Num("crush_time"))) end },
	{ id = "machoires", branch = 3, tier = 1, max = 3, per = 5, name = "Mâchoires affûtées",
		text = "Votre minerai concassé donne plus souvent un concassé de plus.",
		eff = function(r) return ("%s de chance d'un concassé de plus (au lieu de %s)"):format(pct(M.Num("crush_bonus") + 5 * r), pct(M.Num("crush_bonus"))) end },
	{ id = "fonte", branch = 3, tier = 2, max = 3, per = 8, name = "Fonte rapide",
		text = "La fonderie fond plus vite les creusets que vous y chargez.",
		eff = function(r) return ("fonte %s plus rapide (fer : %s au lieu de %s)"):format(pct(8 * r), sec(M.OreNum("smelt", 1) * (1 - 0.08 * r)), sec(M.OreNum("smelt", 1))) end },
	{ id = "caisses", branch = 3, tier = 2, max = 2, per = 10, name = "Grandes caisses",
		text = "L'emballeur range plus de vos lingots dans chaque caisse.",
		eff = function(r) return ("%d lingots par caisse (au lieu de %d)"):format(M.Int("crate_size") + 10 * r, M.Int("crate_size")) end },
	{ id = "trempe", branch = 3, tier = 3, max = 3, per = 15, name = "Trempe",
		text = "Vos lingots refroidissent plus vite dans le moule.",
		eff = function(r) return ("refroidis en %s (au lieu de %s)"):format(sec(M.Num("ingot_cool") * (1 - 0.15 * r)), sec(M.Num("ingot_cool"))) end },
	{ id = "verins", branch = 3, tier = 3, max = 2, per = 20, name = "Vérins rapides",
		text = "Le bras de l'emballeur range vos lingots plus vite.",
		eff = function(r) return ("%s par lingot (au lieu de %s)"):format(sec(M.Num("pack_time") * (1 - 0.2 * r)), sec(M.Num("pack_time"))) end },
	{ id = "coulee", branch = 3, tier = 4, max = 1, per = 10, name = "Coulée double",
		text = "Ultime. Quand vous démoulez vos lingots, chaque moule a une chance d'en rendre un de plus.",
		eff = function() return "10 % de chance d'un lingot de plus par moule" end },

	 
	{ id = "sac", branch = 4, tier = 1, max = 5, per = 4, name = "Grand sac",
		text = "Votre sac porte plus de pièces (minerais et lingots confondus).",
		eff = function(r) return ("%d places (au lieu de %d)"):format(M.Int("bag_cap") + 4 * r, M.Int("bag_cap")) end },
	{ id = "marchand", branch = 4, tier = 1, max = 3, per = 3, name = "Marchandage",
		text = "Le négociant vous paie plus cher, sur tout ce que vous vendez.",
		eff = function(r) return ("+%s sur vos ventes"):format(pct(3 * r)) end },
	{ id = "renfort", branch = 4, tier = 2, max = 3, per = 10, name = "Sac renforcé",
		text = "À votre mort, une plus petite part de votre sac tombe.",
		eff = function(r) return ("%s du sac tombe (au lieu de %s)"):format(pct(math.max(0, M.Num("death_drop") - 10 * r)), pct(M.Num("death_drop"))) end },
	{ id = "savoir", branch = 4, tier = 2, max = 3, per = 6, per2 = 4, name = "Savoir-faire",
		text = "Vous gagnez plus d'XP de mineur, en minant comme en pressant, et vos contrats paient mieux.",
		eff = function(r) return ("+%s d'XP de mineur, +%s sur l'argent des contrats"):format(pct(6 * r), pct(4 * r)) end },
	{ id = "revente", branch = 4, tier = 3, max = 2, per = 10, name = "Revendeur",
		text = "Le minerai brut et concassé se vend plus près du prix des lingots.",
		eff = function(r) return ("brut payé %s, concassé %s de leur valeur en lingots"):format(pct(M.Num("raw_rate") + 10 * r), pct(math.min(100, M.Num("crushed_rate") + 10 * r))) end },
	{ id = "prime", branch = 4, tier = 3, max = 2, per = 6, name = "Prime de rareté",
		text = "L'argent, l'or et le cobalt vous rapportent plus.",
		eff = function(r) return ("+%s sur l'argent, l'or et le cobalt"):format(pct(6 * r)) end },
	{ id = "contrat", branch = 4, tier = 4, max = 1, per = 1, name = "Contrat d'exclusivité",
		text = "Ultime. Le cours des métaux ne descend jamais sous 100 % pour vous : vous vendez toujours au moins au prix plein.",
		eff = function() return "cours plancher à 100 %" end },

	 
	 
	 
	{ id = "houille", branch = 5, tier = 1, max = 5, per = 6, name = "Veine de houille",
		text = "Quand vous extrayez du charbon, vous avez une chance d'en tirer un de plus.",
		eff = function(r) return ("%s de chance d'un charbon de plus à chaque extraction"):format(pct(6 * r)) end },
	{ id = "chaudiere", branch = 5, tier = 1, max = 3, per = 12, name = "Foyer réglé",
		text = "Le charbon brûle plus longtemps dans la centrale que vous chargez.",
		eff = function(r) return ("chaque charbon brûle %s plus longtemps (%s à pleine charge)"):format(pct(12 * r), sec(M.Num("power_burn") * (1 + 0.12 * r))) end },
	{ id = "turbine", branch = 5, tier = 2, max = 3, per = 8, name = "Turbine poussée",
		text = "La centrale que vous chargez fournit plus de puissance : plus de machines à pleine vitesse.",
		eff = function(r) return ("%d kW (au lieu de %d)"):format(math.floor(M.Num("power_output") * (1 + 0.08 * r) + 0.5), M.Int("power_output")) end },
	{ id = "lignes", branch = 5, tier = 2, max = 3, per = 15, name = "Lignes tendues",
		text = "Les poteaux que vous posez portent plus loin : câbles plus longs, rayon d'alimentation plus large.",
		eff = function(r) return ("câbles de %d u, rayon de %d u (au lieu de %d et %d)"):format(math.floor(M.Num("power_reach") * (1 + 0.15 * r)), math.floor(M.Num("power_supply") * (1 + 0.15 * r)), M.Int("power_reach"), M.Int("power_supply")) end },
	{ id = "sobre", branch = 5, tier = 3, max = 2, per = 8, name = "Moteurs sobres",
		text = "Les machines que vous chargez ou posez demandent moins de courant.",
		eff = function(r) return ("%s de consommation en moins"):format(pct(8 * r)) end },
	{ id = "surcharge", branch = 5, tier = 3, max = 2, per = 10, name = "Surrégime",
		text = "Votre centrale encaisse une demande au-dessus de sa puissance sans ralentir les machines ; elle brûle alors son charbon d'autant plus vite.",
		eff = function(r) return ("jusqu'à %s de surcharge sans ralentissement"):format(pct(10 * r)) end },
	{ id = "survolt", branch = 5, tier = 4, max = 1, per = 15, name = "Survoltage",
		text = "Ultime. Les machines pleinement alimentées par votre centrale tournent plus vite.",
		eff = function() return "machines 15 % plus rapides à pleine puissance" end },
}

M.TalentByID = {}
for i, t in ipairs(M.Talents) do
	t.index = i
	M.TalentByID[t.id] = t
end

M.TalentTotal = 0
for _, t in ipairs(M.Talents) do M.TalentTotal = M.TalentTotal + t.max end

 
function M.TalentPoints(level, bonus)
	return math.max(0, math.floor(level or 1)) * M.Int("talent_points") + math.max(0, math.floor(bonus or 0))
end

 
function M.TalentBonus(ply)
	if SERVER then return IsValid(ply) and ply.mrpMiner and ply.mrpMiner.contracts and ply.mrpMiner.contracts.bonus or 0 end
	return M.MyBonus or 0
end

 
function M.TalentSpent(ranks, branch)
	local n = 0
	for id, r in pairs(ranks or {}) do
		local t = M.TalentByID[id]
		if t and (not branch or t.branch == branch) then n = n + r end
	end
	return n
end

 
 
function M.TalentCanBuy(ranks, level, id, bonus)
	local t = M.TalentByID[id]
	if not t then return false, "Talent inconnu." end

	local r = ranks[id] or 0
	if r >= t.max then return false, "Ce talent est au maximum." end
	if M.TalentSpent(ranks) >= M.TalentPoints(level, bonus) then return false, "Plus de point à placer : montez de niveau." end

	local gate = M.TalentGates[t.tier] or 0
	local inBranch = M.TalentSpent(ranks, t.branch)
	if inBranch < gate then
		return false, ("Palier fermé : %d point%s dans %s (encore %d)."):format(gate, gate > 1 and "s" or "", M.TalentBranches[t.branch].name, gate - inBranch)
	end

	return true
end

 
function M.TalentRanks(ply)
	if SERVER then return IsValid(ply) and ply.mrpMiner and ply.mrpMiner.talents or {} end
	return (ply == LocalPlayer() and M.MyTalents) or {}
end

 
M.FrenzyMul = 1.15  

 
function M.CrateCap(ply)
	return M.Int("crate_size") + math.floor(M.Talent(ply, "caisses"))
end

 
function M.PackTime(ply)
	return M.Num("pack_time") * (1 - M.Talent(ply, "verins") / 100)
end

 
function M.TalentRank(ply, id)
	if not IsValid(ply) or not ply:IsPlayer() or not M.Bool("talents", true) then return 0 end
	return M.TalentRanks(ply)[id] or 0
end

 
function M.Talent(ply, id, second)
	local t = M.TalentByID[id]
	if not t then return 0 end
	return M.TalentRank(ply, id) * (second and t.per2 or t.per)
end

 
function M.TalentRoll(ply, id, second)
	local v = M.Talent(ply, id, second)
	return v > 0 and math.random() * 100 < v
end

 
function M.BagCap(ply)
	return M.Int("bag_cap") + math.floor(M.Talent(ply, "sac"))
end

 
 
function M.SwingMul(ply)
	return IsValid(ply) and ply:GetNW2Float("mrpMinerSwing", 1) or 1
end

 
 
 
 
function M.SellPrice(ply, kind, index)
	local market = M.Market(index)
	if M.TalentRank(ply, "contrat") > 0 then market = math.max(1, market) end

	local price = M.OreNum("price", index) * market
	if kind ~= "ingot" then
		local rate = (kind == "crushed" and M.Num("crushed_rate") or M.Num("raw_rate")) + M.Talent(ply, "revente")
		price = price * M.Num("press_yield") / M.Num("smelt_batch") * math.min(rate, 100) / 100
	end

	local bonus = M.Talent(ply, "marchand") + (index >= 4 and M.Talent(ply, "prime") or 0)
	return price * (1 + bonus / 100)
end

