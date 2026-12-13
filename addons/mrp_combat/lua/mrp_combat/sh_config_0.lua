-- oink.industries
-- lua source: addons/mrp_combat/lua/mrp_combat/sh_config.lua














MRP_Combat = MRP_Combat or {}

local M = MRP_Combat

M.Weapon = "mrp_combat_poings"
M.SettingsID = "mrp_combat"
M.Privilege = "mrp_combat_admin"

 
 
 





















M.Moves = {
	{
		id = "jab", swing = "air_jab", hit = "visage", name = "Jab", clip = "jab", enter = 0.04, exit = 0.10,
		react = "r_tete", speed = 0.85, punch = Angle(-5, 1, 0), knock = 30,
		vm = "fists_left", pitch = 108,
	},
	{
		id = "crochet", swing = "air_crochet", hit = "crochet", name = "Crochet", clip = "crochet", enter = 0.05, exit = 0.12,
		react = "r_crochet", speed = 0.75, punch = Angle(-2, 9, 4), knock = 90, adaptive = true,
		vm = "fists_right", pitch = 92,
	},
	{
		id = "uppercut", swing = "air_crochet", hit = "crochet", name = "Uppercut", clip = "uppercut", enter = 0.05, exit = 0.12,
		react = "r_uppercut", speed = 0.75, punch = Angle(-10, 0, 2), knock = 60, adaptive = true, breaks = true,
		vm = "fists_uppercut", pitch = 88,
	},
	{
		id = "lowkick", swing = "air", hit = "jambe", name = "Low kick droit", clip = "lowkick", enter = 0.06, exit = 0.14,
		react = "r_jambe", speed = 0.7, punch = Angle(4, 0, -3), knock = 30, low = true,
		fpv = Angle(16, 6, -5), pitch = 80,
	},
	{
		id = "lowkick_g", swing = "air", hit = "jambe", name = "Low kick gauche", clip = "lowkick_g", enter = 0.06, exit = 0.14,
		react = "r_jambe", speed = 0.75, punch = Angle(4, 0, 3), knock = 25, low = true,
		fpv = Angle(16, -6, 5), pitch = 86,
	},
	 
	{
		id = "dropkick", swing = "air", hit = "corps", name = "Double drop kick", clip = "dropkick", enter = 0.05, exit = 0.2,
		react = "r_dos", speed = 0.05, punch = Angle(12, 0, 0), knock = 0, air = true,
		fpv = Angle(22, 0, 0), pitch = 70,
	},
	 
	 
	{
		id = "lourd", swing = "air_lourd", hit = "lourd", name = "Crochet chargé", clip = "crochet_lourd", enter = 0, exit = 0.14,
		react = "r_lourd", speed = 0.6, punch = Angle(-6, 16, 9), knock = 320, adaptive = true, breaks = true,
		charged = true, chargeBase = "crochet", vm = "fists_right", pitch = 70,
	},
	 
	 
	 
	 
	{
		id = "frontkick", swing = "air", hit = "lourd", name = "Front kick", clip = "frontkick", enter = 0.05, exit = 0.14,
		react = "r_dos", speed = 0.45, punch = Angle(10, 0, 0), knock = 380, kick = true, traceZ = 34,
		charged = true, chargeBase = "lowkick", fpv = Angle(20, 0, 0), pitch = 76,
	},
}









M.ChargeDelay = 0.2
M.ChargeMin = 0.2

 
 
 
 
M.ChargeClip = { "charge", false }

 
 
M.DropkickSpeed = 200
M.DropkickLaunch = Vector(520, 0, 200)
M.DropkickSpin = Vector(0, 6, 0)

 
M.Combos = { "crochet", "uppercut" }







M.InSuplexKey = IN_WEAPON2

M.MoveById = {}
for i, mv in ipairs(M.Moves) do
	mv.index = i
	M.MoveById[mv.id] = mv
end

 
M.Reactions = { "r_tete", "r_crochet", "r_jambe", "r_dos", "r_uppercut", "r_bloque", "r_lourd", "r_brise" }
M.ReactionIndex = {}
for i, name in ipairs(M.Reactions) do M.ReactionIndex[name] = i end



















M.Supers = {
	{
		id = "suplex", name = "Suplex", cost = 100, tier = "base",
		desc = "On le ceinture, on l'arrache du sol et on le projette par-dessus sa tête.",
		clipA = "suplex_a", clipV = "suplex_v", start = 34, space = "behind",
		sounds = { { 0.02, "pare", "v" }, { 0.40, "super_air", "a" }, { 0.64, "super_air", "v" } },
	},
	{
		id = "balayette", name = "Balayette et plongeon", cost = 100, tier = "base",
		desc = "On lui fauche les jambes au ras du sol, puis on lui saute dessus de tout son long.",
		clipA = "balayette_a", start = 40, space = "front", moveTo = 44,
		launch = Vector(80, 0, 150), spin = Vector(0, -9, 0), hitSound = "jambe",
		sounds = { { 0.15, "super_balai", "a" }, { 0.56, "super_air", "a" } },
	},
	{
		id = "dragon", name = "Uppercut du dragon", cost = 100, tier = "base",
		desc = "Un uppercut sauté qui l'envoie voler.",
		clipA = "dragon_a", start = 28, space = "up",
		launch = Vector(110, 0, 560), spin = Vector(0, -7, 0),
		sounds = { { 0.12, "super_monte", "a" }, { 0.30, "super_air", "v" } },
	},
	{
		id = "retourne", name = "Coup de pied retourné", cost = 80, tier = "base",
		desc = "Demi-tour et talon dans le ventre : il part à la renverse.",
		clipA = "retourne_a", start = 38,
		launch = Vector(560, 0, 170), spin = Vector(0, -3, 0),
		sounds = { { 0.06, "super_tour", "a" }, { 0.34, "super_air", "v" } },
	},
	{
		id = "groundpound", name = "Ground and pound", cost = 100, tier = "elite",
		desc = "Amenée au sol dans les hanches, puis à cheval sur lui : six coups vers le bas.",
		clipA = "groundpound_a", start = 34, space = "front", moveTo = 58,
		launch = Vector(200, 0, 40), spin = Vector(0, 7, 0), hitSound = "plaque",
		sounds = { { 0.08, "super_air", "a" } },
		 
		pinAt = 64,
	},
	{
		id = "doubledrop", name = "Double drop kick", cost = 100, tier = "base",
		desc = "Deux pas d'élan, un saut, et les deux pieds dans sa poitrine : il est projeté au sol.",
		clipA = "dropkick_a", start = 62, space = "front", moveTo = 34,
		launch = Vector(640, 0, 230), spin = Vector(0, -6, 0), hitSound = "lourd",
		sounds = { { 0.10, "air", "a" }, { 0.36, "super_air", "a" }, { 0.60, "super_air", "v" }, { 0.82, "chute", "a" } },
	},
	{
		id = "gifle", name = "La gifle", cost = 50, tier = "base",
		desc = "Une claque monumentale qui le fait tourner comme une toupie.",
		clipA = "gifle_a", start = 30,
		launch = Vector(70, 260, 120), spin = Vector(0, 0, 16), hitSound = "claque",
		sounds = { { 0.28, "super_air", "a" }, { 0.46, "super_tour", "v" } },
	},
}

M.SuperById = {}
for i, sp in ipairs(M.Supers) do
	sp.index = i
	M.SuperById[sp.id] = sp
end












M.Tiers = {
	{ id = "base", name = "Offert" },
	{ id = "avance", name = "Avancé", money = 15000, gold = 200000 },
	{ id = "elite", name = "Élite", money = 40000, gold = 300000 },
}

M.TierById = {}
for i, t in ipairs(M.Tiers) do
	t.rank = i
	M.TierById[t.id] = t
end

 
 
 





















M.Techniques = {
	{ id = "jab", name = "Jab", moves = { "jab" }, clip = "jab", key = "Clic gauche", free = true, stat = "jab",
	  desc = "Le bras avant, sec : le plus long et le plus rapide. Il tient l'adversaire à distance." },
	{ id = "crochet", name = "Crochet et uppercut", moves = { "crochet", "uppercut" }, clip = "crochet", key = "Double clic", free = true, stat = "crochet",
	  desc = "Le second clic juste après un jab : crochet, puis uppercut la fois suivante. L'uppercut ouvre la garde." },
	{ id = "lowkick", name = "Low kick", moves = { "lowkick", "lowkick_g" }, clip = "lowkick", key = "{touche:+reload}", price = 2000, stat = "lowkick",
	  desc = "Le tibia dans la cuisse. La garde haute ne l'arrête pas, et la jambe touchée boite." },
	{ id = "lourd", name = "Crochet chargé", moves = { "lourd" }, clip = "crochet_lourd", key = "Clic gauche maintenu", price = 5000, stat = "lourd",
	  desc = "On s'arme, poing à l'oreille, et on relâche. Chargé à plus de la moitié, il brise la garde." },
	{ id = "frontkick", name = "Front kick", moves = { "frontkick" }, clip = "frontkick", key = "{touche:+reload} maintenu", price = 6000, stat = "frontkick",
	  desc = "La plante du pied dans le ventre : grosse poussée. Chargé à fond, il envoie au sol." },
	{ id = "dropkick", name = "Drop kick aérien", moves = { "dropkick" }, clip = "dropkick", key = "{touche:@combat_suplex} en l'air", price = 8000, stat = "dropkick",
	  desc = "Pendant un saut pris en courant : les deux pieds dans sa poitrine. Il part au sol." },
}

M.TechById, M.TechOfMove = {}, {}
for i, t in ipairs(M.Techniques) do
	t.index = i
	M.TechById[t.id] = t
	for _, mv in ipairs(t.moves) do M.TechOfMove[mv] = t end
end

 
function M.TechPrice(tech)
	if not tech or tech.free then return nil end

	local p = M.Num("tech_" .. tech.id .. "_price")
	return p > 0 and math.floor(p) or nil
end

 
 
 
 
function M.HasTech(ply, tech)
	if isstring(tech) then tech = M.TechById[tech] or M.TechOfMove[tech] end
	if not tech or tech.free then return true end
	if not IsValid(ply) then return false end

	return bit.band(ply:GetNW2Int("mrp_combat.tech", 0), bit.lshift(1, tech.index - 1)) ~= 0
end

 
function M.FreeSuper(sup)
	return sup ~= nil and M.TierOf(sup) == "base"
end

 
function M.Price(sup, currency)
	if not sup or M.FreeSuper(sup) then return nil end

	local tier = M.TierById[M.TierOf(sup)]
	if not tier then return nil end

	if currency == "gold" then
		local g = M.Num("price_" .. tier.id .. "_gold")
		local v = g > 0 and math.floor(g * 1e6 + 0.5) or nil

		 
		if MRP_Shop and MRP_Shop.GoldPrice then return MRP_Shop.GoldPrice("finishers", sup.id, v) end

		return v
	end

	local m = M.Num("price_" .. tier.id .. "_money")
	return m > 0 and math.floor(m) or nil
end

 
function M.SuperDamage(sup)
	if sup.id == "balayette" then return M.Num("balayette_damage") + M.Num("balayette_splash") end
	if sup.id == "groundpound" then return M.Num("groundpound_damage") + 6 * M.Num("groundpound_hit") end

	return M.Num(sup.id .. "_damage")
end

 
function M.SuperDamageText(sup)
	local function range(key, n)
		local lo, hi = M.DmgRange(key)
		return lo * (n or 1), hi * (n or 1)
	end

	local lo, hi

	if sup.id == "balayette" then
		local a, b = range("balayette_damage")
		local c, d = range("balayette_splash")
		lo, hi = a + c, b + d
	elseif sup.id == "groundpound" then
		local a, b = range("groundpound_damage")
		local c, d = range("groundpound_hit", 6)
		lo, hi = a + c, b + d
	else
		lo, hi = range(sup.id .. "_damage")
	end

	if hi - lo < 0.5 then return ("%d"):format(math.Round(hi)) end

	return ("%d à %d"):format(math.Round(lo), math.Round(hi))
end

 
 
 
 
 
function M.ChosenSuper(ply)
	local id = IsValid(ply) and ply:GetInfo("mrp_combat_super") or ""
	local sup = M.SuperById[id]

	if not sup or (M.OwnsSuper and not M.OwnsSuper(ply, sup)) then return M.Supers[1] end

	return sup
end

 
M.SuplexClips = { "suplex_a", "suplex_v" }

 
M.SuplexHandoff = 1.0

 
 
 
M.SuplexStart = 34
M.SuplexLand = 74

 
 
 














local DIR = "modernlyrp/combat/"

M.Sounds = {
	 
	{ id = "air_jab", files = { "jab_air_01", "jab_air_02", "jab_air_03" }, fallback = "WeaponFrag.Throw", level = 62, vol = 0.5 },
	{ id = "air_crochet", files = { "crochet_air_01", "crochet_air_02" }, fallback = "WeaponFrag.Throw", level = 64, vol = 0.6 },
	{ id = "air_lourd", files = { "lourd_air_01", "lourd_air_02" }, fallback = "WeaponFrag.Throw", level = 68, vol = 0.75 },
	{ id = "air", files = { "air_01", "air_02" }, fallback = "WeaponFrag.Throw", level = 62, vol = 0.5 },
	 
	 
	 
	 
	 
	 
	 
	 
	{ id = "visage", files = { "impact_01", "impact_02", "impact_03" }, fallback = "Flesh.ImpactHard", level = 80, vol = 1, hit = true },
	{ id = "crochet", files = { "impact_01", "impact_02", "impact_03" }, fallback = "Flesh.ImpactHard", level = 80, vol = 1, hit = true },
	{ id = "lourd", files = { "impact_lourd_01", "impact_lourd_02", "impact_lourd_03" }, fallback = "Flesh.ImpactHard", level = 84, vol = 1, hit = true },
	{ id = "corps", files = { "impact_01", "impact_02", "impact_03" }, fallback = "Flesh.ImpactHard", level = 80, vol = 1, hit = true },
	{ id = "jambe", files = { "impact_01", "impact_02", "impact_03" }, fallback = "Flesh.ImpactHard", level = 80, vol = 1, hit = true },
	{ id = "pare", files = { "pare_01" }, fallback = "Flesh.ImpactSoft", level = 74, vol = 0.9, hit = true },
	{ id = "chute", files = { "chute_01", "chute_02" }, fallback = "physics/body/body_medium_impact_hard1.wav", level = 85, vol = 1, hit = true },
	{ id = "cloche", files = { "cloche_01" }, fallback = "buttons/bell1.wav", level = 0, vol = 1 },
	 
	{ id = "super_air", files = { "super_air_01", "super_air_02" }, fallback = "WeaponFrag.Throw", level = 78, vol = 1 },
	{ id = "super_tour", files = { "super_tour_01", "super_tour_02" }, fallback = "WeaponFrag.Throw", level = 78, vol = 1 },
	{ id = "super_monte", files = { "super_monte_01" }, fallback = "WeaponFrag.Throw", level = 78, vol = 0.75 },
	{ id = "super_balai", files = { "super_balai_01", "super_balai_02" }, fallback = "WeaponFrag.Throw", level = 75, vol = 1 },
	{ id = "claque", files = { "claque_01", "claque_02" }, fallback = "Flesh.ImpactHard", level = 85, vol = 1, hit = true },
	{ id = "plaque", files = { "plaque_01", "plaque_02" }, fallback = "physics/body/body_medium_impact_hard1.wav", level = 82, vol = 1, hit = true },
}

M.SoundIndex = {}
for i, snd in ipairs(M.Sounds) do
	snd.index = i
	for k, f in ipairs(snd.files) do snd.files[k] = DIR .. f .. ".ogg" end
	M.SoundIndex[snd.id] = snd
end

 
 
 





M.NUM = {
	{ "jab_damage", 6, 0, 100, "Jab : dégâts" },
	{ "crochet_damage", 13, 0, 100, "Crochet : dégâts" },
	{ "uppercut_damage", 15, 0, 100, "Uppercut : dégâts" },
	{ "lowkick_damage", 10, 0, 100, "Low kick droit : dégâts" },
	{ "lowkick_g_damage", 7, 0, 100, "Low kick gauche : dégâts" },
	{ "lourd_damage", 32, 0, 150, "Crochet chargé : dégâts à pleine charge", "Moins chargé, il descend vers les dégâts du crochet." },
	{ "frontkick_damage", 24, 0, 150, "Front kick : dégâts à pleine charge", "Low kick maintenu puis relâché. Moins chargé, il descend vers les dégâts du low kick." },
	{ "frontkick_knockdown", 90, 50, 101, "Front kick : charge qui envoie au sol (%)", "Au-delà, l'adversaire part en ragdoll (101 : jamais)." },
	{ "doubledrop_damage", 26, 0, 200, "Double drop kick (finisher) : dégâts" },
	{ "doubledrop_cost", 100, 10, 100, "Double drop kick (finisher) : prix en jauge (%)" },
	{ "suplex_damage", 28, 0, 200, "Suplex : dégâts", "Infligés à l'atterrissage. Un suplex sonne, il ne tue pas : il laisse au moins 1 PV." },

	{ "jab_range", 46, 15, 90, "Jab : portée (unités)", "Depuis les yeux, plus l'épaisseur du poing (8). Le coup le plus long : il tient l'adversaire à distance et le repousse." },
	{ "crochet_range", 26, 15, 90, "Crochet : portée (unités)", "Court : il faut être entré dans la garde de l'autre." },
	{ "uppercut_range", 24, 15, 90, "Uppercut : portée (unités)", "Le plus court des coups de poing." },
	{ "lowkick_range", 22, 10, 90, "Low kick droit : portée (unités)", "Depuis la hanche, à plat, plus l'épaisseur du tibia (12). Court : les coups de pied font mal, mais il faut être collé (Daykew, 10/10/2026 : on privilégie les poings)." },
	{ "lowkick_g_range", 18, 10, 90, "Low kick gauche (jambe avant) : portée (unités)", "Plus court que le jab." },
	{ "lourd_range", 30, 15, 90, "Crochet chargé : portée (unités)" },
	{ "frontkick_range", 28, 10, 90, "Front kick : portée (unités)", "Depuis le ventre, à plat, plus l'épaisseur du pied (12). Plus court que le jab : il faut être au contact." },

	{ "jab_cooldown", 0.34, 0.15, 3, "Jab : délai avant le coup suivant (s)", nil, 2 },
	{ "crochet_cooldown", 0.6, 0.15, 3, "Crochet : délai avant le coup suivant (s)", nil, 2 },
	{ "uppercut_cooldown", 0.6, 0.15, 3, "Uppercut : délai avant le coup suivant (s)", nil, 2 },
	{ "lowkick_cooldown", 0.8, 0.15, 3, "Low kick droit : délai avant le coup suivant (s)", nil, 2 },
	{ "lowkick_g_cooldown", 0.7, 0.15, 3, "Low kick gauche : délai avant le coup suivant (s)", nil, 2 },
	{ "lourd_cooldown", 0.8, 0.15, 3, "Crochet chargé : délai avant le coup suivant (s)", nil, 2 },
	{ "frontkick_cooldown", 0.9, 0.15, 3, "Front kick : délai avant le coup suivant (s)", nil, 2 },
	{ "dropkick_cooldown", 1.2, 0.15, 5, "Drop kick aérien : délai avant le coup suivant (s)", "Sans ce réglage, G en l'air levait une erreur et le drop kick ne partait pas (11/10/2026).", 2 },
	{ "frontkick_recharge", 6, 0, 30, "Front kick : recharge (s)", "Temps avant de pouvoir armer un autre front kick. Il envoie au sol : pas à la chaîne. Pendant la recharge, {touche:+reload} tenu donne un simple low kick.", 1 },
	{ "combo_window", 0.3, 0.1, 0.8, "Double clic : délai maximal entre les deux clics (s)", "Un second clic gauche dans ce délai après un jab lance le crochet (puis l'uppercut la fois suivante).", 2 },

	{ "jab_gain", 6, 0, 100, "Jauge : gain par jab touché (%)", "Le jab est rapide et se répète : il remplit peu (Daykew, 10/10/2026)." },
	{ "crochet_gain", 20, 0, 100, "Jauge : gain par crochet touché (%)" },
	{ "uppercut_gain", 22, 0, 100, "Jauge : gain par uppercut touché (%)" },
	{ "lowkick_gain", 16, 0, 100, "Jauge : gain par low kick droit touché (%)" },
	{ "lowkick_g_gain", 14, 0, 100, "Jauge : gain par low kick gauche touché (%)" },
	{ "lourd_gain", 30, 0, 100, "Jauge : gain par crochet chargé touché (%)", "À pleine charge ; moins chargé, moins de gain." },
	{ "frontkick_gain", 26, 0, 100, "Jauge : gain par front kick touché (%)", "À pleine charge." },
	{ "guard_gain", 50, 0, 100, "Jauge : part gagnée sur un coup paré (%)", "Un coup qui touche la garde rapporte cette part de son gain normal." },
	{ "meter_hold", 6, 0, 60, "Jauge : tenue sans toucher (s)", "Passé ce délai sans toucher personne, la jauge redescend." },
	{ "meter_decay", 8, 0, 100, "Jauge : perte par seconde ensuite (%)" },

	{ "jab_guard", 80, 0, 100, "Garde : part d'un jab arrêtée (%)", "De face seulement. Les low kicks passent toujours : la garde est haute." },
	{ "crochet_guard", 50, 0, 100, "Garde : part d'un crochet arrêtée (%)", "Le crochet arrive de côté et contourne la garde." },
	{ "uppercut_guard", 60, 0, 100, "Garde : part d'un uppercut arrêtée (%)", "Il passe entre les avant-bras, et ouvre la garde (voir plus bas)." },
	{ "lourd_guard", 30, 0, 100, "Garde : part d'un crochet chargé arrêtée (%)", "Chargé à fond, il brise en plus la garde." },
	{ "guard_melee", 75, 0, 100, "Garde : dégâts des autres armes de mêlée évités (%)", "Matraque, batte, couteau… de face." },
	{ "guard_speed", 70, 20, 100, "Garde : vitesse de déplacement (%)" },
	{ "uppercut_break", 0.6, 0, 3, "Uppercut paré : garde ouverte pendant (s)", "La garde retombe : les coups suivants passent en entier.", 2 },
	{ "lourd_break", 1.2, 0, 4, "Crochet chargé paré : garde brisée pendant (s)", "À pleine charge ; moins chargé, moins longtemps (rien sous la moitié).", 2 },
	{ "charge_time", 1.0, 0.3, 4, "Coup chargé : temps pour charger à fond (s)", "Clic gauche maintenu. La jauge de puissance se remplit pendant ce temps.", 2 },
	{ "charge_hold", 2.5, 0.5, 6, "Coup chargé : on tient la charge au plus (s)", "Au-delà, le coup part tout seul.", 1 },
	{ "charge_speed", 55, 20, 100, "Coup chargé : vitesse en chargeant (%)" },

	{ "slow_time", 2.5, 0, 10, "Low kick : jambe touchée pendant (s)", nil, 1 },
	{ "slow_factor", 65, 20, 100, "Low kick : vitesse de la victime (%)", "Deux low kicks d'affilée la ralentissent davantage (au carré)." },

	{ "suplex_reach", 56, 30, 100, "Supers : distance de saisie (unités)", "L'adversaire doit être devant soi, à cette distance au plus." },
	{ "balayette_damage", 10, 0, 200, "Balayette : dégâts du fauchage" },
	{ "balayette_splash", 20, 0, 200, "Balayette : dégâts du plongeon", "S'il atterrit sur lui (à moins de 70 unités de son corps)." },
	{ "dragon_damage", 24, 0, 200, "Uppercut du dragon : dégâts" },
	{ "retourne_damage", 22, 0, 200, "Coup de pied retourné : dégâts" },
	{ "gifle_damage", 10, 0, 200, "La gifle : dégâts" },
	{ "groundpound_damage", 6, 0, 200, "Ground and pound : dégâts de l'amenée au sol" },
	{ "groundpound_hit", 5, 0, 100, "Ground and pound : dégâts par coup au sol (six coups)" },
	{ "groundpound_cost", 100, 10, 100, "Ground and pound : prix en jauge (%)" },
	{ "suplex_cost", 100, 10, 100, "Suplex : prix en jauge (%)" },
	{ "balayette_cost", 100, 10, 100, "Balayette et plongeon : prix en jauge (%)" },
	{ "dragon_cost", 100, 10, 100, "Uppercut du dragon : prix en jauge (%)" },
	{ "retourne_cost", 80, 10, 100, "Coup de pied retourné : prix en jauge (%)" },
	{ "gifle_cost", 50, 10, 100, "La gifle : prix en jauge (%)" },
	{ "dropkick_damage", 25, 0, 200, "Double drop kick : dégâts", "Uniquement en l'air, après un saut pris en courant ; la victime part en ragdoll." },
	{ "dropkick_cost", 60, 0, 100, "Double drop kick : prix en jauge (%)" },
	{ "parry_window", 0.22, 0.05, 0.6, "Contre parfait : fenêtre (s)", "Le double clic droit doit tomber dans ce délai avant l'arrivée du coup adverse.", 2 },
	{ "parry_whiff", 0.5, 0, 2, "Contre parfait raté : garde ouverte pendant (s)", "Un contre tenté dans le vide laisse la garde ouverte : spammer le clic droit coûte des coups.", 2 },
	{ "parry_lockout", 1.0, 0.2, 3, "Contre parfait : délai entre deux tentatives (s)", nil, 2 },
	{ "parry_stun", 1.2, 0, 4, "Contre parfait : l'attaquant est sonné (s)", "Ni coup ni garde, à demi-vitesse : c'est le moment de frapper. Le contre lui-même n'inflige aucun dégât.", 1 },
	{ "parry_gain", 25, 0, 100, "Contre parfait : gain de jauge (%)" },
	{ "gcounter_hits", 4, 0, 12, "Contre de garde : coups parés qui déclenchent le contre", "Au bout de ce nombre de coups de poing pris dans la garde, le défenseur contre tout seul : l'attaquant est sonné et ne peut plus frapper un instant, à lui de réengager. 0 : jamais." },
	{ "gcounter_window", 3, 0.5, 10, "Contre de garde : délai entre deux coups parés (s)", "Plus long sans rien parer, le compte repart de zéro.", 1 },
	{ "gcounter_stun", 0.8, 0, 3, "Contre de garde : l'attaquant est sonné (s)", "Ni coup ni garde, à demi-vitesse. Plus court que le contre parfait.", 1 },
	{ "gcounter_gain", 10, 0, 100, "Contre de garde : gain de jauge (%)" },
	{ "suplex_ko", 2.5, 1, 15, "Finishers : la victime reste au sol (s)", "En ragdoll, puis elle se relève là où son corps a fini (jamais dans un autre joueur). Pas en plein vol : elle attend que le corps se pose. Les coups et les balles sur son corps la blessent, d'où un délai court.", 1 },
	{ "rag_launch", 60, 10, 150, "Ragdoll des finishers : élan donné (%)", "Part de l'élan de chaque super donnée au corps projeté. Plus bas, il retombe plus près." },
	{ "rag_weight", 3, 1, 10, "Ragdoll des finishers : poids (×)", "Le corps pèse plus lourd : il rebondit moins, se laisse moins pousser et s'arrête plus vite.", 1 },
	{ "rag_gravity", 60, 0, 200, "Ragdoll des finishers : pesanteur en plus (%)", "Il retombe plus vite : la cloche du vol est plus courte." },

	{ "tech_lowkick_price", 2000, 0, 1000000, "Boutique : low kick, prix en $", "Coups achetés au personnage. 0 : pas en vente." },
	{ "tech_lourd_price", 5000, 0, 1000000, "Boutique : crochet chargé, prix en $", "0 : pas en vente." },
	{ "tech_frontkick_price", 6000, 0, 1000000, "Boutique : front kick, prix en $", "0 : pas en vente." },
	{ "tech_dropkick_price", 8000, 0, 1000000, "Boutique : drop kick aérien, prix en $", "0 : pas en vente." },

	{ "price_avance_money", 15000, 0, 10000000, "Boutique : finisher avancé, prix en $", "Aucun finisher dans ce palier depuis le 12/10/2026 (tous offerts). 0 : pas en vente en argent." },
	{ "price_avance_gold", 0.2, 0, 100, "Boutique : finisher avancé, prix en Gold", "0 : pas en vente en Gold.", 4 },
	{ "price_elite_money", 40000, 0, 10000000, "Boutique : finisher élite, prix en $", "Ground and pound. 0 : pas en vente en argent." },
	{ "price_elite_gold", 0.3, 0, 100, "Boutique : finisher élite, prix en Gold", "0 : pas en vente en Gold.", 4 },
}









do
	local out = {}

	for _, d in ipairs(M.NUM) do
		local key = d[1]
		local isDmg = key:sub(-7) == "_damage" or key == "balayette_splash" or key == "groundpound_hit"

		if isDmg then
			local label = d[5]:gsub(" : dégâts", " : dégâts maximum", 1)
			if label == d[5] then label = d[5] .. " (maximum)" end

			out[#out + 1] = { key, d[2], d[3], d[4], label, d[6], d[7] }
			out[#out + 1] = { key .. "_min", d[2], d[3], d[4], label:gsub("maximum", "minimum"),
				"Chaque coup tire ses dégâts au hasard entre le minimum et le maximum. Égaux : dégâts fixes.", d[7] }
		else
			out[#out + 1] = d
		end
	end

	M.NUM = out
end

M.NumDef = {}
for _, d in ipairs(M.NUM) do
	M.NumDef[d[1]] = { default = d[2], min = d[3], max = d[4] }
end










M.ListeCoups = { "jab", "crochet", "uppercut", "lowkick", "lowkick_g", "lourd", "frontkick", "dropkick" }
M.ColonnesCoups = {
	{ "degats_min", "%s_damage_min" }, { "degats", "%s_damage" }, { "portee", "%s_range" },
	{ "delai", "%s_cooldown" }, { "gain", "%s_gain" }, { "prix", "tech_%s_price" },
}
M.ColonnesFinishers = { { "degats_min", "%s_damage_min" }, { "degats", "%s_damage" }, { "cout", "%s_cost" } }

M.EnListe = {}    

for _, id in ipairs(M.ListeCoups) do
	for _, c in ipairs(M.ColonnesCoups) do
		local key = c[2]:format(id)
		if M.NumDef[key] then M.EnListe[key] = { "coups", id, c[1] } end
	end
end

for _, sp in ipairs(M.Supers) do
	for _, c in ipairs(M.ColonnesFinishers) do
		local key = c[2]:format(sp.id)
		if M.NumDef[key] then M.EnListe[key] = { "finishers", sp.id, c[1] } end
	end
end

local lignes = {}    

 
function M.Ligne(reglage, id)
	local list = MRP and MRP.Settings and MRP.Settings.Get(M.SettingsID, reglage)
	local c = lignes[reglage]

	if not c or c.src ~= list then
		c = { src = list, map = {} }
		for _, r in ipairs(istable(list) and list or {}) do
			if istable(r) and isstring(r.key) then c.map[r.key] = r end
		end
		lignes[reglage] = c
	end

	return c.map[id]
end

 
function M.TierOf(sup)
	if not sup then return "base" end

	local r = M.Ligne("finishers", sup.id)
	if r and M.TierById[r.palier] then return r.palier end

	return sup.tier or "base"
end

M.BOOL = {
	enabled = true,    
	spawn = true,      
	tp = true,         
	dummy_hits = true,  
	counter = true,    
	staff_free = false,  
	vehicles = false,  
}

 
 
 
 
function M.Dmg(key)
	local hi = M.Num(key)
	local lo = M.NumDef[key .. "_min"] and M.Num(key .. "_min") or hi

	if lo > hi then lo, hi = hi, lo end
	if hi - lo < 0.01 then return hi end

	return math.Round(lo + (hi - lo) * math.random())
end

 
function M.DmgRange(key)
	local hi = M.Num(key)
	local lo = M.NumDef[key .. "_min"] and M.Num(key .. "_min") or hi

	if lo > hi then lo, hi = hi, lo end

	return lo, hi
end

function M.Num(key)
	local def = M.NumDef[key]
	if not def then error("[mrp_combat] reglage inconnu : " .. tostring(key)) end

	local v
	local l = M.EnListe and M.EnListe[key]

	if l then
		local r = M.Ligne(l[1], l[2])
		v = r and tonumber(r[l[3]])
	else
		v = MRP and MRP.Settings and tonumber(MRP.Settings.Get(M.SettingsID, key))
	end

	if not v or v ~= v then return def.default end

	return math.Clamp(v, def.min, def.max)
end

 
function M.Bool(key)
	local v = MRP and MRP.Settings and MRP.Settings.Get(M.SettingsID, key)
	if v == nil then return M.BOOL[key] == true end

	return v == true
end

