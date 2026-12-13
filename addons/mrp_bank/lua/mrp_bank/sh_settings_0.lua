-- oink.industries
-- lua source: addons/mrp_bank/lua/mrp_bank/sh_settings.lua









local DEFAULTS = {
	start_balance     = 0,
	fee_pct           = 1,
	fee_cap           = 500,

	 
	 
	 
	savings_enabled   = false,     
	loans_enabled     = false,     

	savings_rate      = 0.06,      
	savings_cap       = 500000,    
	savings_delay     = 30,        

	contactless_max   = 500,       
	stolen_max        = 5000,      

	hack_police       = 2,
	hack_players      = 5,
	hack_duration     = 40,
	hack_atm_cooldown = 1200,
	hack_ply_cooldown = 1800,
	hack_loot_min     = 8000,      
	hack_loot_max     = 12000,
	hack_wanted       = true,

	 
	cassette_amount   = 10000,     
	cassette_max      = 2,         
	cassette_ttl      = 15,        
	convoy_pay        = 400,       
	crew_bonus        = 15,        
	rank_bonus        = 5,         
	crew_range        = 1300,      
	crew_window       = 180,       

	 
	vault_interval    = 30,        
	vault_timer       = 10,        
	vault_bags        = 4,         
	vault_mult        = 8,         
	bag_amount        = 20000,     
	bag_slow          = 65,        
	badge_time        = 60,        
	badge_exit        = 10,        
	badge_depot       = true,      

	 
	mission_max          = 2,      
	mult_atm             = 1,      
	mult_ravit_casino    = 6,      
	mult_ravit_mairie    = 6,      
	mult_collecte_casino = 8,      
	mult_collecte_mairie = 8,      
	point_reach          = 220,    
	collect_time         = 2,      

	 
	pay_timeout          = 60,     
	crack_time        = 20,        
	crack_pct         = 30,        
	convoy_interval   = 3,         
	convoy_requests   = 3,         
	van_classes       = "brute_stockade_gruppe6",    
	van_capacity      = 6,         

	 
	loan_max          = 25000,     
	loan_rate_max     = 25,        
	loan_installments = 10,        
	loan_period       = 60,        
	loan_commission   = 20,        
	card_fee          = 250,       

	give_card         = true,
	legacy_api        = true,

	 
	remote_transfer   = true,      

	 
	 
	gold_packs_on     = true,
}

MRP_Bank.Defaults = DEFAULTS

local function setting(key)
	if not MRP.Settings then return DEFAULTS[key] end

	local value = MRP.Settings.Get("mrp_bank", key)

	if value == nil then return DEFAULTS[key] end

	return value
end

local function int(key, min)
	return math.max(min or 0, math.floor(tonumber(setting(key)) or 0))
end

function MRP_Bank.StartBalance()   return int("start_balance") end

 
 
 
 
local quickCache

hook.Add("MRP.SettingChanged", "mrp_bank.QuickList", function(addon) if addon == "mrp_bank" then quickCache = nil end end)
hook.Add("MRP.SettingsSynced", "mrp_bank.QuickList", function() quickCache = nil end)

function MRP_Bank.QuickList()
	if quickCache then return quickCache end

	local rows = MRP.Settings and MRP.Settings.Get("mrp_bank", "quick_amounts")
	local out = {}

	if istable(rows) then
		for _, row in ipairs(rows) do
			local n = row.actif ~= false and math.floor(tonumber(row.key) or 0) or 0
			if n > 0 then out[#out + 1] = n end
		end
	else
		for i, n in ipairs(MRP_Bank.QuickAmounts) do out[i] = n end
	end

	table.sort(out)
	while #out > 6 do table.remove(out) end

	quickCache = out

	return out
end
function MRP_Bank.FeePct()         return math.max(0, tonumber(setting("fee_pct")) or 0) end
function MRP_Bank.FeeCap()         return int("fee_cap") end
function MRP_Bank.SavingsEnabled() return setting("savings_enabled") == true end
function MRP_Bank.LoansEnabled()   return setting("loans_enabled") == true end
function MRP_Bank.SavingsRate()    return math.max(0, tonumber(setting("savings_rate")) or 0) end
function MRP_Bank.SavingsCap()     return int("savings_cap") end
function MRP_Bank.SavingsDelay()   return int("savings_delay") * 60 end
function MRP_Bank.ContactlessMax() return int("contactless_max") end
function MRP_Bank.StolenMax()      return int("stolen_max") end
function MRP_Bank.HackPolice()     return int("hack_police") end
function MRP_Bank.HackPlayers()    return int("hack_players") end
function MRP_Bank.HackDuration()   return int("hack_duration", 10) end
function MRP_Bank.HackAtmCooldown() return int("hack_atm_cooldown") end
function MRP_Bank.HackPlyCooldown() return int("hack_ply_cooldown") end
function MRP_Bank.HackLootMin()    return int("hack_loot_min") end
function MRP_Bank.HackLootMax()    return math.max(int("hack_loot_max"), MRP_Bank.HackLootMin()) end
function MRP_Bank.HackWanted()     return setting("hack_wanted") == true end
function MRP_Bank.CassetteAmount() return int("cassette_amount", 1) end
function MRP_Bank.CassetteMax()    return int("cassette_max", 1) end
function MRP_Bank.CassetteTTL()    return int("cassette_ttl", 1) * 60 end
function MRP_Bank.ConvoyPay()      return int("convoy_pay") end
function MRP_Bank.CrewBonus()      return int("crew_bonus") end
function MRP_Bank.RankBonus()      return int("rank_bonus") end
function MRP_Bank.CrewRange()      return int("crew_range", 100) end
function MRP_Bank.CrewWindow()     return int("crew_window", 10) end
function MRP_Bank.VaultInterval()  return int("vault_interval", 1) * 60 end
function MRP_Bank.VaultTimer()     return int("vault_timer", 1) * 60 end
function MRP_Bank.VaultBags()      return math.Clamp(int("vault_bags", 1), 1, 12) end
function MRP_Bank.VaultMult()      return math.max(0, tonumber(setting("vault_mult")) or 0) end
function MRP_Bank.BagAmount()      return int("bag_amount", 1) end
function MRP_Bank.BagSlow()        return math.Clamp(int("bag_slow", 10), 10, 100) / 100 end
function MRP_Bank.BadgeTime()      return int("badge_time", 10) end
function MRP_Bank.BadgeExit()      return int("badge_exit") * 60 end
function MRP_Bank.BadgeDepot()     return setting("badge_depot") ~= false end
function MRP_Bank.CrackTime()      return int("crack_time", 3) end
function MRP_Bank.CrackPct()       return math.Clamp(int("crack_pct"), 0, 100) end
function MRP_Bank.ConvoyInterval() return int("convoy_interval", 1) * 60 end
function MRP_Bank.ConvoyRequests() return int("convoy_requests", 1) end
function MRP_Bank.VanCapacity()    return int("van_capacity", 1) end
function MRP_Bank.MissionMax()     return math.Clamp(int("mission_max", 1), 1, 6) end
function MRP_Bank.PointReach()     return math.Clamp(int("point_reach", 60), 60, 1000) end
function MRP_Bank.CollectTime()    return math.Clamp(tonumber(setting("collect_time")) or 2, 0, 30) end
function MRP_Bank.PayTimeout()     return math.Clamp(int("pay_timeout", 10), 10, 300) end

 
MRP_Bank.MultKey = {
	["atm"] = "mult_atm",
	["ravitaillement:banque"] = "vault_mult",
	["ravitaillement:casino"] = "mult_ravit_casino",
	["ravitaillement:mairie"] = "mult_ravit_mairie",
	["collecte:casino"] = "mult_collecte_casino",
	["collecte:mairie"] = "mult_collecte_mairie",
}

 
function MRP_Bank.MissionMult(key)
	local name = MRP_Bank.MultKey[key]
	if not name then return 0 end

	return math.max(0, tonumber(setting(name)) or 0)
end

 
function MRP_Bank.VehicleOf(ent)
	if not IsValid(ent) then return nil end
	if ent.IsGlideVehicle then return ent end

	local parent = ent:GetParent()

	return IsValid(parent) and parent.IsGlideVehicle and parent or nil
end

 
function MRP_Bank.IsVan(ent)
	if not IsValid(ent) then return false end

	local class = string.lower(ent:GetClass())

	for name in string.gmatch(string.lower(tostring(setting("van_classes") or "")), "[^,%s]+") do
		if name == class then return true end
	end

	return false
end
function MRP_Bank.LoanMax()        return int("loan_max") end
function MRP_Bank.LoanRateMax()    return math.max(0, tonumber(setting("loan_rate_max")) or 0) end
function MRP_Bank.LoanInstallments() return int("loan_installments", 1) end
function MRP_Bank.LoanPeriod()     return int("loan_period", 1) * 60 end
function MRP_Bank.LoanCommission() return math.max(0, tonumber(setting("loan_commission")) or 0) end
function MRP_Bank.CardFee()        return int("card_fee") end
function MRP_Bank.GiveCard()       return setting("give_card") == true end
function MRP_Bank.LegacyApi()      return setting("legacy_api") == true end
function MRP_Bank.RemoteTransfer() return setting("remote_transfer") == true end
function MRP_Bank.GoldPacksOn()    return setting("gold_packs_on") == true end

 
 
 
function MRP_Bank.TransferFee(amount)
	local fee = math.floor(amount * MRP_Bank.FeePct() / 100)
	local cap = MRP_Bank.FeeCap()

	if cap > 0 then fee = math.min(fee, cap) end

	return math.max(0, fee)
end

 
 
 

if not MRP.Settings then return end

local S = MRP.Settings

S.Addon("mrp_bank", "Banque",
	"Frais, livret d'épargne, convoyeur de fonds et piratage. Pose des machines et administration des comptes.", "bank")

local function num(key, min, max, suffix, label, help, decimals)
	S.Register("mrp_bank", {
		key = key, type = "number", default = DEFAULTS[key],
		min = min, max = max, decimals = decimals or 0, suffix = suffix,
		label = label, help = help,
	})
end

local function bool(key, label, help)
	S.Register("mrp_bank", { key = key, type = "bool", default = DEFAULTS[key], label = label, help = help })
end






local function action(key, def)
	def.key, def.type = key, "action"
	S.Register("mrp_bank", def)
end

local function ui(name)
	return CLIENT and function() MRP_Bank.AdminUI[name]() end or nil
end

 
 
S.PoseButton("mrp_bank")

S.Section("mrp_bank", "administration", "Administration")

action("admin_open", {
	label = "Administration bancaire",
	help = "Chercher un compte, lire son journal, corriger un solde, geler, débloquer une carte ; " ..
		"et la liste des distributeurs de la carte, avec leur stock, pour les recharger, les fermer ou s'y rendre.",
	button = "Ouvrir", icon = "bank", variant = "primary",
	onClick = ui("Open"),
})

action("atm_reload", {
	label = "Reposer depuis la base",
	help = "Retire puis repose toutes les machines et tous les guichets enregistrés pour cette carte. " ..
		"Utile si l'un d'eux a disparu ou a été déplacé.",
	button = "Reposer", icon = "refresh", variant = "secondary",
	onClick = ui("Reload"),
})

S.Section("mrp_bank", "comptes", "Comptes et virements")

num("start_balance", 0, 1000000, " $", "Solde d'ouverture",
	"Versé une fois, à l'ouverture du compte d'un nouveau personnage. Chaque personnage " ..
	"en reçoit un : au-delà de zéro, créer des personnages devient une façon de gagner de l'argent.")

num("fee_pct", 0, 20, " %", "Frais de virement",
	"Prélevés en plus du montant, à celui qui envoie. Ils tombent dans le compte des " ..
	"frais et n'en ressortent pas : c'est une sortie d'argent de l'économie.", 1)

num("fee_cap", 0, 1000000, " $", "Plafond des frais",
	"Frais maximum d'un virement. 0 : pas de plafond.")

bool("remote_transfer", "Virements depuis le téléphone",
	"L'application Banque de mrp_phone peut virer, avec les mêmes frais et les mêmes droits qu'au " ..
	"distributeur. Consulter reste toujours possible ; retirer et déposer se font au distributeur.")

num("contactless_max", 0, 1000000, " $", "Paiement sans code",
	"Au terminal de paiement, un achat jusqu'à ce montant ne demande pas le code.")

num("stolen_max", 0, 100000000, " $", "Plafond d'une carte volée",
	"Ce qu'on peut sortir en 24 heures du compte de quelqu'un d'autre avec sa carte, " ..
	"retraits et virements confondus, tous voleurs réunis. 0 : aucun plafond.")

num("card_fee", 0, 1000000, " $", "Nouvelle carte au guichet",
	"Payée par le client, versée au banquier.")

S.Register("mrp_bank", {
	key = "quick_amounts", type = "rows", depart = true, maxrows = 6, maxkey = 9,
	default = (function()
		local rows = {}
		for i, n in ipairs(MRP_Bank.QuickAmounts) do rows[i] = { key = tostring(n), actif = true } end
		return rows
	end)(),
	label = "Retraits d'un clic",
	help = "Les montants proposés au distributeur, rangés du plus petit au plus grand (six cases ; le dépôt "
		.. "montre les cinq premiers, plus « Tout »). Décocher Actif retire la case sans perdre la ligne.",
	addlabel = "Ajouter un montant",
	keylabel = "Montant en dollars, puis Entrée",
	columns = {
		{ key = "actif", label = "Actif", type = "bool", default = true },
	},
})

bool("give_card", "Carte à l'apparition",
	"Chaque joueur reçoit sa carte bancaire à l'apparition. Elle peut être donnée, jetée et volée.")

S.Section("mrp_bank", "livret", "Livret d'épargne")

bool("savings_enabled", "Livret d'épargne ouvert",
	"Fermé, le livret disparaît du distributeur et du téléphone, ne rapporte plus rien et ne reçoit plus d'argent. " ..
	"Un livret qui contient encore de l'argent reste visible pour être vidé.")

num("savings_rate", 0, 2, " %", "Intérêt du livret",
	"Par heure de jeu du titulaire, versé toutes les dix minutes au prorata. " ..
	"Un personnage hors ligne ne touche rien.", 3)

num("savings_cap", 0, 100000000, " $", "Plafond rémunéré du livret",
	"La part du livret au-delà de ce montant ne rapporte rien. 0 : pas de plafond.")

num("savings_delay", 0, 1440, " min", "Délai de retrait du livret",
	"Temps entre la demande de retrait et l'arrivée de l'argent sur le compte courant. " ..
	"C'est ce qui empêche de se servir du livret comme d'un compte courant.")

S.Section("mrp_bank", "convoyeur", "Convoyeur de fonds")

num("convoy_interval", 1, 120, " min", "Demande de cassette",
	"Toutes les combien de minutes un distributeur demande une cassette, qu'il soit vide ou non. " ..
	"Les retraits ne sont jamais limités : la cassette ne sert qu'au métier de convoyeur.")

num("convoy_requests", 1, 50, "", "Demandes en attente",
	"Distributeurs qui peuvent attendre une cassette en même temps. Sans convoyeur en ligne, " ..
	"les demandes restent en attente, sans rien bloquer.")

S.Register("mrp_bank", {
	key = "van_classes", type = "classes", kind = "vehicle", default = DEFAULTS.van_classes, maxlen = 400,
	label = "Fourgons de convoyeur",
	help = "Les véhicules Glide qui font un fourgon. " ..
		"Le convoyeur y range ses cassettes et en ressort (plaque du fourgon, {touche:+use} aux portes).",
})

num("van_capacity", 1, 20, "", "Cassettes dans un fourgon",
	"Ce que contient un fourgon. Quand son fourgon est près de lui, le convoyeur peut sortir " ..
	"autant de cassettes au guichet ; sans fourgon, il garde le plafond « Cassettes par convoyeur ».")

num("cassette_amount", 1, 10000000, " $", "Contenu d'une cassette",
	"Montant affiché sur la cassette. Un voleur qui la force en récupère une part (ci-dessous).")

num("cassette_max", 1, 10, "", "Cassettes par convoyeur",
	"Cassettes qu'un convoyeur de fonds peut avoir sorties en même temps sans son fourgon.")

num("cassette_ttl", 1, 120, " min", "Durée d'une cassette",
	"Une cassette non livrée rentre seule à la banque après ce délai.")

num("convoy_pay", 0, 1000000, " $", "Prime de livraison",
	"Pour chaque cassette livrée dans une machine qui en demandait une. Partagée à parts égales entre " ..
	"les équipiers de la tournée (voir ci-dessous), versée sur leur compte.")

num("crew_bonus", 0, 100, " %", "Bonus d'équipe",
	"La prime grossit de ce pourcentage par équipier en plus du premier, avant d'être partagée. " ..
	"À 15 % : seul 400 $, à deux 460 $ (230 $ chacun), à trois 520 $.")

num("rank_bonus", 0, 50, " %", "Bonus de grade",
	"Chaque grade du convoyeur au-delà du premier ajoute ce pourcentage à SA part.")

num("crew_range", 100, 5000, " u", "Portée de l'équipe",
	"Un convoyeur actif à cette distance du fourgon ou d'une cassette en circulation fait partie de la " ..
	"tournée. Conduire le fourgon ou porter une cassette compte aussi. 1300 u : environ 25 m.")

num("crew_window", 10, 1800, " s", "Mémoire de l'équipe",
	"Un convoyeur reste équipier ce temps après sa dernière participation. Un joueur inactif (AFK) n'en fait jamais partie.")

S.Section("mrp_bank", "coffre", "Missions du dépôt Brinks")

action("mission_start", {
	label = "Lancer une mission",
	help = "Tire tout de suite la mission choisie (ravitaillement ou collecte), si son coffre est en place et " ..
		"qu'elle n'est pas déjà en cours.",
	button = "Choisir", icon = "play", variant = "secondary",
	onClick = ui("MissionStart"),
})

action("mission_stop", {
	label = "Clore les missions en cours",
	help = "Annule toutes les missions en cours ; leurs sacs encore dehors rentrent au dépôt.",
	button = "Clore", icon = "close", variant = "secondary",
	onClick = ui("MissionStop"),
})

num("vault_interval", 5, 240, " min", "Intervalle des missions",
	"Toutes les combien de minutes une nouvelle mission est tirée au sort : ravitailler le coffre de la banque, " ..
	"du casino ou de la mairie (sacs pris au dépôt Brinks), ou collecter les recettes du casino ou de la mairie " ..
	"pour la banque. Il faut un dépôt posé dans l'éditeur de pose ({touche:@mrp_pose}) et les coffres en place ; rien n'est tiré sans convoyeur en ligne.")

num("mission_max", 1, 6, "", "Missions en même temps",
	"Missions qui peuvent être en cours ensemble, toujours de types différents.")

num("vault_timer", 1, 60, " min", "Délai indiqué",
	"Le temps affiché aux convoyeurs pour livrer. Indicatif : le dépasser ne coûte rien.")

num("vault_bags", 1, 12, "", "Sacs par mission",
	"Sacs de fonds à porter. Ils ralentissent celui qui les porte et tiennent dans le fourgon.")

num("vault_mult", 0, 50, " ×", "Ravitaillement de la banque",
	"Prime de la mission = prime de livraison × ce coefficient (8 : 3 200 $), répartie sac par sac et partagée " ..
	"en équipe. 0 : mission désactivée.", 1)

num("mult_ravit_casino", 0, 50, " ×", "Ravitaillement du casino",
	"Sacs pris au dépôt, posés près du coffre du casino. 0 : mission désactivée.", 1)

num("mult_ravit_mairie", 0, 50, " ×", "Ravitaillement de la mairie",
	"Sacs pris au dépôt, posés près du coffre de la ville. 0 : mission désactivée.", 1)

num("mult_collecte_casino", 0, 50, " ×", "Collecte au casino",
	"Recettes prises au coffre du casino ({touche:+use} sur le coffre), portées au coffre de la banque. 0 : mission désactivée.", 1)

num("mult_collecte_mairie", 0, 50, " ×", "Collecte à la mairie",
	"Recettes prises au coffre de la ville ({touche:+use} sur le coffre), portées au coffre de la banque. 0 : mission désactivée.", 1)

num("mult_atm", 0, 10, " ×", "Cassette de distributeur",
	"Coefficient de la prime de livraison pour une cassette posée dans un distributeur.", 1)

num("point_reach", 60, 1000, " u", "Portée d'un coffre",
	"Un sac posé à cette distance du coffre du casino ou de la mairie y est livré. Le coffre de la banque " ..
	"se juge à ses étagères, ou derrière sa porte.")

num("collect_time", 0, 30, " s", "Prendre les recettes",
	"Temps à tenir {touche:+use} sur le coffre du casino ou de la mairie pour en sortir un sac de recettes, " ..
	"pendant une collecte.")

num("bag_amount", 1, 10000000, " $", "Contenu d'un sac",
	"Montant d'un sac de fonds. Un voleur qui le force en récupère la même part qu'une cassette.")

num("bag_slow", 10, 100, " %", "Vitesse avec un sac",
	"Vitesse de marche de celui qui porte un sac de fonds, en pourcentage de la normale.")

num("badge_time", 10, 300, " s", "Ouverture à la carte",
	"Pendant une mission, la carte Brinks du convoyeur (clic gauche sur un digicode du site, ou sur la porte du " ..
	"coffre de la banque) ouvre pour ce temps. Seulement sur un site de la mission, jamais pendant un braquage.")

num("badge_exit", 0, 60, " min", "Sortie après une mission",
	"Une fois la mission terminée, la carte ouvre encore les digicodes de ses sites pendant ce temps, pour " ..
	"ressortir par où l'on est entré. Jamais pendant un braquage. 0 : la carte s'arrête avec la mission.")

bool("badge_depot", "Dépôt Brinks toujours ouvert",
	"La carte ouvre les digicodes du dépôt Brinks à tout convoyeur en service, même sans mission en cours.")

num("pay_timeout", 10, 300, " s", "Délai d'un paiement par carte",
	"Temps laissé au client pour valider un paiement demandé par une caisse (carte et code). Au-delà, il est annulé.")

num("crack_time", 3, 300, " s", "Forçage d'une cassette",
	"Temps pour forcer une cassette volée au boîtier de piratage. La police est prévenue dès le début.")

num("crack_pct", 0, 100, " %", "Part récupérée en forçant",
	"Le reste est détruit par le système d'encrage de la cassette.")

S.Section("mrp_bank", "piratage", "Piratage")

num("hack_police", 0, 20, "", "Policiers requis",
	"Policiers en service nécessaires pour pirater un distributeur (le maire ne compte pas).")

num("hack_players", 0, 100, "", "Joueurs requis",
	"Joueurs connectés nécessaires pour pirater un distributeur.")

num("hack_duration", 10, 600, " s", "Durée de l'intrusion",
	"Temps pendant lequel le pirate doit rester près de la machine avant le déchiffrement.")

num("hack_atm_cooldown", 0, 86400, " s", "Repos d'un distributeur piraté",
	"Temps pendant lequel la machine reste hors service après un piratage, réussi ou non.")

num("hack_ply_cooldown", 0, 86400, " s", "Repos du pirate",
	"Temps avant qu'un même joueur puisse tenter un nouveau piratage.")

num("hack_loot_min", 0, 10000000, " $", "Butin minimum",
	"Le butin d'un piratage réussi est tiré entre ce minimum et le maximum. " ..
	"Il ne sort d'aucun compte de joueur.")

num("hack_loot_max", 0, 10000000, " $", "Butin maximum",
	"Borne haute du butin d'un piratage réussi.")

bool("hack_wanted", "Avis de recherche",
	"Le pirate est automatiquement recherché dès le début de l'intrusion.")

S.Section("mrp_bank", "prets", "Prêts")

bool("loans_enabled", "Prêts ouverts",
	"Fermés, les banquiers ne proposent plus de prêt et le guichet n'en parle plus. " ..
	"Un prêt déjà signé continue de se rembourser normalement.")

num("loan_max", 0, 100000000, " $", "Prêt maximum",
	"Montant le plus élevé qu'un banquier peut accorder.")

num("loan_rate_max", 0, 200, " %", "Taux maximum",
	"Intérêt total le plus élevé qu'un banquier peut fixer, sur toute la durée du prêt.", 1)

num("loan_installments", 1, 100, "", "Échéances maximum",
	"Nombre d'échéances le plus élevé d'un prêt.")

num("loan_period", 1, 1440, " min", "Période entre deux échéances",
	"Temps réel entre deux prélèvements. Un emprunteur hors ligne est prélevé à son retour.")

num("loan_commission", 0, 50, " %", "Commission du banquier (% des intérêts)",
	"Part des intérêts du prêt (total remboursé moins montant prêté) versée au banquier qui signe le prêt.", 1)

S.Section("mrp_bank", "packs_gold", "Packs d'argent (boutique Gold)")

bool("gold_packs_on", "Packs d'argent en vente",
	"Le rayon Argent de la boutique Gold : des dollars achetés en Gold, versés sur le compte en banque " ..
	"du personnage joué. Décoché, le rayon disparaît ; ce qui a été acheté reste acquis.")

action("gold_packs", {
	label = "Packs d'argent",
	help = "Ajouter, modifier ou retirer un pack : son nom, l'argent versé et son prix de base en Gold. " ..
		"Promotion, retrait temporaire et mise à la une se font comme pour tout article, dans la boutique en mode admin.",
	button = "Gérer les packs", icon = "money", variant = "primary",
	onClick = CLIENT and function() MRP_Bank.AdminUI.Open("packs") end or nil,
})

S.Section("mrp_bank", "compat", "Compatibilité")

bool("legacy_api", "Compatibilité ch_atm",
	"Expose les fonctions CH_ATM aux addons tiers qui les appellent (amendes, imprimantes).")

