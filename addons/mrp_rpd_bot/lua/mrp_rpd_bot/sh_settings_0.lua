-- oink.industries
-- lua source: addons/mrp_rpd_bot/lua/mrp_rpd_bot/sh_settings.lua








local B = MRP_RPDBot

B.ID = "mrp_rpd_bot"
B.Privilege = "mrp_rpd_bot_manage"

B.NET_CLE     = "mrp_rpd_bot.Cle"       
B.NET_TESTER  = "mrp_rpd_bot.Tester"    
B.NET_SYNCHRO = "mrp_rpd_bot.Synchro"   

MRP.RegisterPrivilege(B.Privilege, "superadmin", "Bot RPD : clé et adresse de l'API du bot de la police")

MRP.Settings.Addon(B.ID, "Bot RPD",
	"Le pont vers le bot Discord de la police : effectif et grades, écrous, plaintes et avis de recherche.", "shield")

local function reg(def) MRP.Settings.Register(B.ID, def) end

reg({ key = "enabled", type = "bool", default = true,
	label = "Activer le pont",
	help = "Décoché, plus rien ne part vers le Discord de la police. Ce qui y est déjà reste." })

MRP.Settings.Section(B.ID, "api", "Le bot")

reg({ key = "api_url", type = "text", default = "https://rpd-api.modernlyrp.fr", maxlen = 200,
	label = "Adresse de l'API du bot RPD",
	help = "Celle du bot de la police, pas celle de Touguite. Vide : le pont est coupé. La clé se pose avec le bouton ci-dessous, jamais ici." })

reg({ key = "api_key", type = "action",
	label = "Clé de l'API",
	help = "La clé JEU_API_CLE du bot RPD. Gardée sur le serveur seul, jamais envoyée aux joueurs.",
	button = "Enregistrer la clé", icon = "key", variant = "primary",
	onClick = CLIENT and function()
		MRP.Prompt("Clé de l'API du bot RPD", "Clé JEU_API_CLE (32 caractères au moins)", function(v)
			net.Start(B.NET_CLE)
			net.WriteString(string.sub(v or "", 1, 200))
			net.SendToServer()
		end, { placeholder = "Colle la clé ici", confirmLabel = "Enregistrer" })
	end or nil })

reg({ key = "api_test", type = "action",
	label = "Tester la connexion",
	help = "Le serveur appelle le bot RPD et dit ce qu'il répond.",
	button = "Tester", icon = "refresh",
	onClick = CLIENT and function()
		net.Start(B.NET_TESTER)
		net.SendToServer()
	end or nil })

reg({ key = "api_synchro", type = "action",
	label = "Envoyer l'effectif maintenant",
	help = "Sans attendre le prochain envoi (toutes les 10 minutes) : utile après un changement de réglage.",
	button = "Envoyer", icon = "users",
	onClick = CLIENT and function()
		net.Start(B.NET_SYNCHRO)
		net.SendToServer()
	end or nil })

MRP.Settings.Section(B.ID, "envois", "Ce qui part sur le Discord")

reg({ key = "send_roster", type = "bool", default = true,
	label = "Effectif et grades",
	help = "La liste des officiers et chaque promotion, rétrogradation, entrée ou sortie. Le bot pose les rôles de grade." })

reg({ key = "send_jail", type = "bool", default = true,
	label = "Écrous",
	help = "Chaque condamnation au greffe devient un rapport d'écrou numéroté." })

reg({ key = "send_complaints", type = "bool", default = true,
	label = "Plaintes",
	help = "Un message par plainte, mis à jour à chaque étape : dépôt, prise en charge, classement, avis de recherche." })

reg({ key = "send_wanted", type = "bool", default = true,
	label = "Avis de recherche",
	help = "Chaque avis émis (par un agent ou après une évasion), marqué levé à sa fin." })

MRP.Settings.Section(B.ID, "effectif", "L'effectif")

reg({ key = "jobs", type = "jobs", default = "police, motard, chief, swat, commandantswat", maxlen = 200,
	label = "Métiers du RPD",
	help = "Les métiers cochés : leurs échelles de grades forment l'effectif. Un personnage y entre dès qu'il dépasse le grade d'entrée (une échelle d'un seul grade : dès qu'il l'a)." })

function B.Enabled() return MRP.Settings.Get(B.ID, "enabled") ~= false end

 
function B.Envoi(cle) return B.Enabled() and MRP.Settings.Get(B.ID, cle) ~= false end

