-- oink.industries
-- lua source: addons/mrp_tagsteam/lua/mrp_tagsteam/sh_settings.lua





local T = MRP_TagSteam

T.ID = "mrp_tagsteam"

MRP.Settings.Addon(T.ID, "Tag Steam",
	"Les joueurs qui portent le tag du serveur dans leur pseudo Steam reçoivent une prime de bienvenue, puis une prime régulière tant qu'ils le gardent.", "star")

local function reg(def) MRP.Settings.Register(T.ID, def) end

reg({ key = "enabled", type = "bool", default = true,
	label = "Activer les primes du tag",
	help = "Décoché : plus aucune prime ni rappel, et le badge disparaît du tableau des scores. Les primes de bienvenue déjà versées restent notées." })

MRP.Settings.Section(T.ID, "tags", "Tags acceptés")

reg({
	key = "tags", type = "rows", default = { { key = "ModernlyRP", actif = true } }, depart = true, maxrows = 16, maxkey = 32,
	label = "Tags reconnus dans le pseudo Steam",
	help = "Un pseudo Steam qui contient un de ces textes porte le tag, n'importe où dans le pseudo, majuscules ou non. "
		.. "« ModernlyRP » ne reconnaît pas « Modernly RP » : ajoute les deux pour accepter les deux. Évite les tags trop courts, "
		.. "qu'on retrouve dans des pseudos sans rapport. Le premier tag actif est celui qu'on cite aux joueurs.",
	addlabel = "Ajouter un tag…",
	allowfree = true,
	keylabel = "… ou saisir un autre tag, puis Entrée",
	options = CLIENT and function()
		return {
			{ value = "ModernlyRP", label = "ModernlyRP" },
			{ value = "Modernly RP", label = "Modernly RP" },
			{ value = "Modernly", label = "Modernly" },
		}
	end or nil,
	columns = {
		{ key = "actif", label = "Actif", type = "bool", default = true },
	},
})

MRP.Settings.Section(T.ID, "bienvenue", "Prime de bienvenue")

reg({ key = "welcome_money", type = "number", default = 10000, min = 0, max = 1000000, decimals = 0, suffix = " $",
	label = "Argent la première fois",
	help = "Versé une seule fois par compte Steam, au personnage joué, dès que le tag est vu dans son pseudo. 0 : pas de prime de bienvenue." })

MRP.Settings.Section(T.ID, "reguliere", "Prime régulière",
	"Tant que le joueur garde le tag, chaque tranche de jeu actif (hors absence) lui rapporte la prime. Le compte repart de zéro à chaque connexion.")

reg({ key = "interval_minutes", type = "number", default = 30, min = 5, max = 240, decimals = 0, suffix = " min",
	label = "Toutes les",
	help = "Minutes de jeu actif avec le tag pour toucher une prime. Retirer le tag met le compte en pause, sans le remettre à zéro." })

reg({ key = "periodic_money", type = "number", default = 500, min = 0, max = 100000, decimals = 0, suffix = " $",
	label = "Argent à chaque prime",
	help = "0 : pas d'argent." })

reg({ key = "periodic_xp", type = "number", default = 0, min = 0, max = 100000, decimals = 0, suffix = " XP",
	label = "XP à chaque prime",
	help = "Ajoutée au niveau du personnage joué. 0 : pas d'XP." })

MRP.Settings.Section(T.ID, "joueurs", "Ce que voient les joueurs")

reg({ key = "reminder", type = "bool", default = true,
	label = "Rappel à chaque connexion",
	help = "Une notification, une fois par connexion, aux joueurs qui ne portent pas le tag : ce qu'il faut ajouter et ce que ça rapporte." })

reg({ key = "badge", type = "bool", default = true,
	label = "Badge au tableau des scores",
	help = "Les joueurs qui portent le tag ont un badge à leur nom dans le tableau des scores (TAB)." })

 
 
 

function T.Enabled() return MRP.Settings.Get(T.ID, "enabled") ~= false end

local function nombre(key)
	return math.max(0, math.floor(tonumber(MRP.Settings.Get(T.ID, key)) or 0))
end

function T.WelcomeMoney() return nombre("welcome_money") end
function T.PeriodicMoney() return nombre("periodic_money") end
function T.PeriodicXP() return nombre("periodic_xp") end
function T.IntervalSeconds() return math.max(5, nombre("interval_minutes")) * 60 end

 
function T.Tags()
	local out = {}
	local rows = MRP.Settings.Get(T.ID, "tags")

	for _, row in ipairs(istable(rows) and rows or {}) do
		if istable(row) and row.actif ~= false and isstring(row.key) then
			local tag = string.Trim(row.key)
			if tag ~= "" then out[#out + 1] = tag end
		end
	end

	return out
end

 
function T.TagAffiche()
	return T.Tags()[1]
end

 
function T.SteamName(ply)
	if not IsValid(ply) then return "" end
	return tostring(ply.SteamName and ply:SteamName() or ply:Nick() or "")
end

 
function T.Porte(ply)
	if not IsValid(ply) or ply:IsBot() then return false end

	local nom = string.lower(T.SteamName(ply))
	if nom == "" then return false end

	for _, tag in ipairs(T.Tags()) do
		if string.find(nom, string.lower(tag), 1, true) then return true, tag end
	end

	return false
end

