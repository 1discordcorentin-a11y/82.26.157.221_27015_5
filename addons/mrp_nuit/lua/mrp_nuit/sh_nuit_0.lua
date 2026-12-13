-- oink.industries
-- lua source: addons/mrp_nuit/lua/mrp_nuit/sh_nuit.lua








local N = MRP_Nuit
local ID = "mrp_nuit"

N.Privilege = "mrp_nuit_admin"

MRP.RegisterPrivilege(N.Privilege, "superadmin", "Nuit : lancer un événement de nuit, voir l'état de la nuit")

MRP.Settings.Addon(ID, "Nuit", "Ce que la nuit change : revente, primes, casino, événements", "moon")

local function reg(def) MRP.Settings.Register(ID, def) end

local function get(key, def)
	local v = MRP.Settings.Get(ID, key)
	if v == nil then return def end
	return v
end

 
 
 

MRP.Settings.Section(ID, "staff", "Interventions du staff")

local function staff(action)
	net.Start("mrp_nuit.Staff")
		MRP.Net.WriteString(action, 12)
	net.SendToServer()
end

reg({
	key = "status", type = "action",
	label = "État de la nuit",
	help = "L'heure, les bonus en cours et les événements de nuit prévus.",
	button = "Afficher", icon = "moon", variant = "primary",
	onClick = CLIENT and function() staff("status") end or nil,
})

reg({
	key = "fire", type = "action",
	label = "Lancer un événement de nuit",
	help = "Fait sortir tout de suite un des événements réservés à la nuit (coffre de nuit, fourgon). Utile pour tester ; ne compte pas dans le quota de la nuit.",
	button = "Lancer", icon = "star",
	onClick = CLIENT and function() staff("fire") end or nil,
})

 
 
 

MRP.Settings.Section(ID, "general", "Général",
	"La nuit est celle du cycle : du coucher au lever réglés dans l'onglet « Heure et cycle jour / nuit ».")

reg({
	key = "enabled", type = "bool", default = true,
	label = "Avantages de nuit",
	help = "Coupé, la nuit ne change plus rien : prix, paies et casino reviennent au tarif de jour, plus aucun événement de nuit.",
})

reg({
	key = "announce", type = "bool", default = true,
	label = "Annonces",
	help = "Prévient tout le serveur avant la nuit, à la tombée de la nuit et au lever du jour.",
})

reg({
	key = "warn_minutes", type = "number", default = 2, min = 0, max = 10, decimals = 1,
	label = "Prévenir avant la nuit (minutes réelles)",
	help = "0 : pas de rappel avant le crépuscule.",
})

 
 
 

MRP.Settings.Section(ID, "revente", "Revente de drogue",
	"S'ajoute au cours de chaque ville : un cours à 110 % avec +20 % de nuit paie 132 %.")

 
 
 
 
 
N.ProduitsConnus = {
	{ key = "herbe",    nom = "Herbe",    bonus = 20, aide = "bocaux et blocs, aux marchés et au revendeur" },
	{ key = "meth",     nom = "Meth",     bonus = 25 },
	{ key = "fentanyl", nom = "Fentanyl", bonus = 30, aide = "cachets vendus à l'acheteur du laboratoire" },
}

local produitsDepart = {}
for _, p in ipairs(N.ProduitsConnus) do produitsDepart[#produitsDepart + 1] = { key = p.key, actif = true, bonus = p.bonus } end

reg({
	key = "produits", type = "rows", default = produitsDepart, depart = true, maxrows = 16, maxkey = 24, lowerkey = true,
	label = "Bonus de nuit par produit",
	help = "En % du prix de revente, la nuit. Herbe : bocaux et blocs, aux marchés et au revendeur. Fentanyl : cachets vendus "
		.. "à l'acheteur du laboratoire. Un produit absent, décoché ou à 0 n'a pas de bonus.",
	addlabel = "Ajouter un produit…",
	allowfree = true,
	keylabel = "… ou saisir la clé d'un autre produit (celle que son addon demande), puis Entrée",
	options = CLIENT and function()
		local out = {}
		for _, p in ipairs(N.ProduitsConnus) do out[#out + 1] = { value = p.key, label = p.nom } end
		return out
	end or nil,
	columns = {
		{ key = "actif", label = "Actif", type = "bool", default = true },
		{ key = "bonus", label = "Bonus", type = "number", min = 0, max = 200, decimals = 0, default = 20, suffix = " %" },
	},
	migrer = function(ancien)
		local out, vu = {}, false
		for _, r in ipairs(produitsDepart) do
			local v = tonumber(ancien("rate_" .. r.key))
			if v then vu = true end
			out[#out + 1] = { key = r.key, actif = true, bonus = v or r.bonus }
		end
		return vu and out or nil
	end,
})

 
 
 

MRP.Settings.Section(ID, "primes", "Primes de nuit",
	"En pourcentage du salaire du métier. La paie arrive déjà majorée, en un seul chiffre.")

 
 
 
 
local primesDepart = {
	{ key = "police", actif = true, prime = 30 }, { key = "motard", actif = true, prime = 30 },
	{ key = "acu", actif = true, prime = 30 }, { key = "chief", actif = true, prime = 30 },
	{ key = "swat", actif = true, prime = 30 }, { key = "commandantswat", actif = true, prime = 30 },
	{ key = "medic", actif = true, prime = 40 }, { key = "pompier", actif = true, prime = 40 },
}

 
local ANCIENNES_EQUIPES = {
	"TEAM_POLICE", "TEAM_MOTARD", "TEAM_ACU", "TEAM_CHIEF", "TEAM_SWAT", "TEAM_COMMANDANT_SWAT", "TEAM_MEDIC", "TEAM_POMPIER",
}

reg({
	key = "primes_metiers", type = "rows", default = primesDepart, depart = true, maxrows = 64, maxkey = 32, lowerkey = true,
	label = "Prime de nuit par métier",
	help = "En % du salaire du métier. Un métier absent ou décoché touche la prime commune (réglage suivant).",
	addlabel = "Ajouter des métiers…",
	options = CLIENT and function()
		local out = {}
		 
		 
		for _, job in SortedPairs(RPExtraTeams or {}) do
			if istable(job) and isstring(job.command) then out[#out + 1] = { value = string.lower(job.command), label = job.name or job.command } end
		end
		return out
	end or nil,
	columns = {
		{ key = "actif", label = "Actif", type = "bool", default = true },
		{ key = "prime", label = "Prime", type = "number", min = 0, max = 200, decimals = 0, default = 30, suffix = " %" },
	},
	migrer = function(ancien)
		local out, vu = {}, false
		local fait = {}

		for _, team in ipairs(ANCIENNES_EQUIPES) do
			local idx = _G[team]
			local job = idx and RPExtraTeams and RPExtraTeams[idx]
			local cmd = job and isstring(job.command) and string.lower(job.command)
			local v = tonumber(ancien("prime_" .. team))

			if v then vu = true end
			if cmd and not fait[cmd] then
				fait[cmd] = true
				local depart = 30
				for _, r in ipairs(primesDepart) do if r.key == cmd then depart = r.prime end end
				out[#out + 1] = { key = cmd, actif = true, prime = v or depart }
			end
		end

		return vu and out or nil
	end,
})

reg({
	key = "prime_defaut", type = "number", default = 0, min = 0, max = 200,
	label = "Prime commune (%)",
	help = "Pour les métiers absents de la liste. 0 : pas de prime de nuit.",
})

 
 
 

MRP.Settings.Section(ID, "casino", "Casino")

reg({
	key = "jackpot_mult", type = "number", default = 1.5, min = 1, max = 5, decimals = 1,
	label = "Jackpot des machines : vitesse de nuit (×)",
	help = "1,5 : chaque mise nourrit le pot une fois et demie plus que le jour. Le plafond du jackpot ne change pas.",
})

reg({
	key = "change_bonus", type = "number", default = 5, min = 0, max = 25,
	label = "Change : jetons offerts la nuit (%)",
	help = "Sur chaque achat de jetons. Les jetons offerts ne se rendent qu'une fois le montant acheté remisé en jeu : acheter puis revendre aussitôt ne rapporte rien.",
})

 
 
 

MRP.Settings.Section(ID, "evenements", "Événements de nuit",
	"Ceux que l'éditeur de mrp_events marque « Réservé à la nuit ». Ils ne suivent plus leur intervalle : c'est la nuit qui les tire.")

reg({
	key = "ev_enabled", type = "bool", default = true,
	label = "Événements de nuit",
})

reg({
	key = "ev_guaranteed", type = "number", default = 1, min = 0, max = 4,
	label = "Événements garantis par nuit",
})

reg({
	key = "ev_extra_chance", type = "number", default = 35, min = 0, max = 100,
	label = "Chance d'un événement de plus (%)",
})

reg({
	key = "ev_minplayers", type = "number", default = 8, min = 0, max = 128,
	label = "Joueurs connectés requis",
	help = "En dessous, l'événement attend que du monde arrive, tant que la nuit dure.",
})

 
 
 

local function num(key, def, lo, hi)
	return math.Clamp(tonumber(get(key, def)) or def, lo, hi)
end

function N.Enabled() return get("enabled", true) == true end
function N.Announces() return get("announce", true) == true end
function N.WarnSeconds() return num("warn_minutes", 2, 0, 10) * 60 end

 
function N.Active()
	if not N.Enabled() then return false end

	local T = MRP.Time

	return T ~= nil and isfunction(T.IsNight) and T.IsNight() == true
end

local TAUX = {
	jackpot  = function() return num("jackpot_mult", 1.5, 1, 5) end,
	change   = function() return 1 + num("change_bonus", 5, 0, 25) / 100 end,
}

 
local function indexeur(key, depart)
	 
	local source, index = false, {}

	return function()
		local rows = MRP.Settings.Get(ID, key)
		if rows ~= source then
			source, index = rows, {}
			for _, r in ipairs(istable(rows) and rows or depart) do
				if istable(r) and isstring(r.key) then index[string.lower(r.key)] = r end
			end
		end
		return index
	end
end

local produits = indexeur("produits", produitsDepart)
local primes = indexeur("primes_metiers", primesDepart)

 
 
 
 
 
function N.Taux(cle)
	if not isstring(cle) or not N.Active() then return 1 end

	local f = TAUX[cle]
	if f then return f() end

	local r = produits()[string.lower(cle)]
	if not r or r.actif == false then return 1 end

	return 1 + math.Clamp(tonumber(r.bonus) or 0, 0, 200) / 100
end

 
 
function N.PrimePct(teamID)
	local job = RPExtraTeams and RPExtraTeams[teamID]
	local cmd = job and isstring(job.command) and string.lower(job.command)
	local r = cmd and primes()[cmd]

	if r then
		if r.actif == false then return num("prime_defaut", 0, 0, 200) end
		return math.Clamp(tonumber(r.prime) or 0, 0, 200)
	end

	return num("prime_defaut", 0, 0, 200)
end

function N.EventsEnabled() return get("ev_enabled", true) == true end
function N.EventsGuaranteed() return math.floor(num("ev_guaranteed", 1, 0, 4)) end
function N.EventsExtraChance() return num("ev_extra_chance", 35, 0, 100) end
function N.EventsMinPlayers() return math.floor(num("ev_minplayers", 8, 0, 128)) end

