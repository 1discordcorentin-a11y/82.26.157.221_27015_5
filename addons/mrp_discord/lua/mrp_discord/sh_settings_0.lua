-- oink.industries
-- lua source: addons/mrp_discord/lua/mrp_discord/sh_settings.lua








local D = MRP_Discord

D.ID = "mrp_discord"
D.Privilege = "mrp_discord_manage"

D.NET_LIEN    = "mrp_discord.Lien"      
D.NET_OUVRIR  = "mrp_discord.Ouvrir"    
D.NET_CLE     = "mrp_discord.Cle"       
D.NET_TESTER  = "mrp_discord.Tester"    
D.NET_PERSOS  = "mrp_discord.Persos"    
D.NET_CHOIX   = "mrp_discord.Choix"     
D.NET_ANNONCE = "mrp_discord.Annonce"   

 
D.NW_LIE = "mrp_discord.lie"
D.NW_NOM = "mrp_discord.nom"
D.NW_BOOSTER = "mrp_discord.booster"    

MRP.RegisterPrivilege(D.Privilege, "superadmin", "Discord : clé et adresse de l'API du site")

MRP.Settings.Addon(D.ID, "Compte et Discord",
	"Le compte ModernlyRP : le joueur lie son Steam et son Discord sur le site (Échap, Mon compte). Une récompense à la première liaison.", "message")

local function reg(def) MRP.Settings.Register(D.ID, def) end

reg({ key = "enabled", type = "bool", default = true,
	label = "Activer la liaison",
	help = "Décoché, la fenêtre, l'entrée du menu Échap et les rappels disparaissent. Les comptes restent sur le site." })

MRP.Settings.Section(D.ID, "api", "Le site")

reg({ key = "api_url", type = "text", default = "", maxlen = 200,
	label = "Adresse de l'API du site",
	help = "Par exemple https://modernlyrp.fr/api. En https, vers modernlyrp.fr (un autre site se permet seulement sur le serveur, fichier data/mrp_discord/hotes.txt). Vide : tout est coupé. La clé se pose avec le bouton ci-dessous, jamais ici." })

reg({ key = "api_key", type = "action",
	label = "Clé de l'API",
	help = "La clé JEU_CLE du site. Gardée sur le serveur seul, jamais envoyée aux joueurs.",
	button = "Enregistrer la clé", icon = "key", variant = "primary",
	onClick = CLIENT and function()
		MRP.Prompt("Clé de l'API du bot", "Clé JEU_API_CLE (32 caractères au moins)", function(v)
			net.Start(D.NET_CLE)
			net.WriteString(string.sub(v or "", 1, 200))
			net.SendToServer()
		end, { placeholder = "Colle la clé ici", confirmLabel = "Enregistrer" })
	end or nil })

reg({ key = "api_test", type = "action",
	label = "Tester la connexion",
	help = "Le serveur appelle le site et dit ce qu'il répond.",
	button = "Tester", icon = "refresh",
	onClick = CLIENT and function()
		net.Start(D.NET_TESTER)
		net.SendToServer()
	end or nil })

reg({ key = "push_status", type = "bool", default = true,
	label = "Envoyer le statut au Discord",
	help = "Chaque minute : carte et nombre de joueurs, pour le salon de statut du Discord." })

MRP.Settings.Section(D.ID, "gestes", "Gestes du tableau de bord")

reg({ key = "site_gestes", type = "bool", default = true,
	label = "Appliquer les gestes du tableau de bord",
	help = "Avertir, bannir, modifier ou lever une sanction, retirer du staff, contestation acceptée : appliqués au nom du membre qui a cliqué, si son grade en jeu (XGUI) le permet. Décoché : le jeu refuse tout geste venu du site." })

reg({ key = "site_bans_heure", type = "number", default = 10, min = 0, max = 200, decimals = 0, suffix = " par heure",
	label = "Bans venus du site, au plus",
	help = "Tout le staff confondu, sur l'heure écoulée. Au-delà, le jeu refuse les suivants (le site en dit la raison). 0 : aucun ban depuis le site." })

MRP.Settings.Section(D.ID, "recompense", "La récompense")

reg({ key = "reward_money", type = "number", default = 25000, min = 0, max = 1000000, decimals = 0,
	label = "Argent à la première liaison ($)",
	help = "Versé une seule fois, sur le personnage joué au moment de la liaison. 0 : pas d'argent." })

MRP.Settings.Section(D.ID, "joueurs", "Ce que voient les joueurs")

reg({ key = "open_after_creation", type = "bool", default = true,
	label = "Fenêtre après la création du personnage",
	help = "Le premier personnage créé, la fenêtre « Mon compte » s'ouvre une fois, après la cinématique, l'écran de personnage et le tutoriel. Le joueur peut la fermer. Son rang parmi les autres fenêtres d'arrivée se règle dans mrp_config > Socle." })

reg({ key = "open_delay", type = "number", default = 3, min = 0, max = 60, decimals = 0, suffix = " s",
	label = "Délai avant ouverture",
	help = "Secondes de jeu libre (rien d'autre à l'écran) avant que la fenêtre « Mon compte » s'ouvre." })

reg({ key = "reminder", type = "bool", default = true,
	label = "Rappel à chaque connexion",
	help = "Une notification tant que le compte n'est pas lié." })

reg({ key = "booster_title", type = "bool", default = true,
	label = "Titre « Booster »",
	help = "Les joueurs liés qui boostent le serveur Discord portent « Booster » au tableau des scores et devant leurs messages, tant qu'ils boostent." })

MRP.Settings.Section(D.ID, "obligation", "Liaison obligatoire")

reg({ key = "block_enabled", type = "bool", default = false,
	label = "Rendre la liaison obligatoire",
	help = "Éteint : lier son Discord n'est qu'une récompense. Allumé : passé le délai de grâce, un joueur non lié est limité (réglages ci-dessous) jusqu'à ce qu'il lie son compte. Le staff et les bots ne sont jamais concernés ; si le site ne répond pas, personne n'est bloqué." })

reg({ key = "block_reglement", type = "bool", default = true,
	label = "Exiger aussi le règlement accepté",
	help = "Un compte lié dont le membre n'a pas accepté le règlement en vigueur sur le Discord (salon #règles) est limité comme un compte non lié, avec sa propre consigne. Changer la version du règlement dans le panneau du bot le redemande à tous." })

reg({ key = "block_grace", type = "number", default = 60, min = 0, max = 10000, decimals = 0, suffix = " min",
	label = "Délai de grâce (temps de jeu cumulé)",
	help = "Le temps de jeu total (toutes sessions) pendant lequel un nouveau joueur joue sans rien lier. Des rappels partent à 30, 10, 5 et 1 minute de la fin." })

reg({ key = "block_jobs", type = "bool", default = true,
	label = "Bloquer : métiers autres que Citoyen",
	help = "Le joueur repasse Citoyen à la fin du délai et ne peut prendre aucun autre métier." })

reg({ key = "block_gains", type = "bool", default = true,
	label = "Bloquer : salaire, XP et récompenses de quêtes" })

reg({ key = "block_ooc", type = "bool", default = true,
	label = "Bloquer : tchat HRP",
	help = "/ooc, // et /a. Le tchat RP local reste ouvert." })

MRP.Settings.Section(D.ID, "annonces", "Annonces")

reg({ key = "post_news", type = "bool", default = true,
	label = "Publier les nouveautés sur le Discord",
	help = "Chaque ligne visible du journal des nouveautés part une fois dans le salon des nouveautés du Discord." })

reg({ key = "post_restart", type = "bool", default = true,
	label = "Signaler les redémarrages sur le Discord",
	help = "Un message à chaque démarrage du serveur, qui remplace le précédent." })

reg({ key = "show_announcements", type = "bool", default = true,
	label = "Montrer en jeu les annonces du Discord",
	help = "Une annonce publiée dans #annonces s'affiche aux joueurs connectés : notification et ligne dans le tchat." })

MRP.Settings.Section(D.ID, "roles", "Rôles Discord")

reg({ key = "choice_cooldown", type = "number", default = 10, min = 0, max = 1440, decimals = 0, suffix = " min",
	label = "Délai entre deux changements de personnage montré",
	help = "Chaque changement retouche les rôles du joueur sur le Discord (niveau, organisation). 0 : pas de délai." })

reg({ key = "push_profile", type = "bool", default = true,
	label = "Faire suivre les rôles Discord",
	help = "Le jeu envoie au site le statut Ultra et le niveau du personnage que chaque joueur lié a choisi de montrer (son dernier joué par défaut) ; le site les relaie au bot. Les rôles et leurs paliers se règlent dans le panneau du bot." })

function D.Enabled() return MRP.Settings.Get(D.ID, "enabled") ~= false end
function D.OpenDelay() return math.Clamp(tonumber(MRP.Settings.Get(D.ID, "open_delay")) or 3, 0, 60) end

function D.RewardMoney()
	return math.Clamp(math.floor(tonumber(MRP.Settings.Get(D.ID, "reward_money")) or 0), 0, 1000000)
end

function D.IsLinked(ply)
	return IsValid(ply) and ply:GetNW2Bool(D.NW_LIE, false)
end

function D.ChoiceCooldown()
	return math.Clamp(math.floor(tonumber(MRP.Settings.Get(D.ID, "choice_cooldown")) or 0), 0, 1440) * 60
end

function D.IsBooster(ply)
	return IsValid(ply) and ply:GetNW2Bool(D.NW_BOOSTER, false)
end

