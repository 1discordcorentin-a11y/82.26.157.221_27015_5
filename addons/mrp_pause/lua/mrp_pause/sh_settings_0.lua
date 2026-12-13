-- oink.industries
-- lua source: addons/mrp_pause/lua/mrp_pause/sh_settings.lua








MRP_Pause = MRP_Pause or {}

local ADDON = "mrp_pause"

MRP_Pause.Styles = {
	{ value = "plein",   label = "Plein écran" },
	{ value = "colonne", label = "Colonne" },
	{ value = "carte",   label = "Carte" },
}







MRP_Pause.NetworkKinds = {
	{ id = "discord",   label = "Discord",   icon = "net_discord" },
	{ id = "youtube",   label = "YouTube",   icon = "net_youtube" },
	{ id = "tiktok",    label = "TikTok",    icon = "net_tiktok" },
	{ id = "instagram", label = "Instagram", icon = "net_instagram" },
	{ id = "x",         label = "X",         icon = "net_x" },
	{ id = "twitch",    label = "Twitch",    icon = "net_twitch" },
	{ id = "kick",      label = "Kick",      icon = "net_kick" },
	{ id = "facebook",  label = "Facebook",  icon = "net_facebook" },
	{ id = "threads",   label = "Threads",   icon = "net_threads" },
	{ id = "snapchat",  label = "Snapchat",  icon = "net_snapchat" },
	{ id = "reddit",    label = "Reddit",    icon = "net_reddit" },
	{ id = "steam",     label = "Groupe Steam", icon = "net_steam" },
	{ id = "telegram",  label = "Telegram",  icon = "net_telegram" },
	{ id = "whatsapp",  label = "WhatsApp",  icon = "net_whatsapp" },
	{ id = "site",      label = "Site",      icon = "net_site" },
}

if not (MRP and MRP.Settings) then return end

local S = MRP.Settings

S.Addon(ADDON, "Menu Échap", "Le menu qui s'ouvre à la touche Échap", "menu")

S.Register(ADDON, {
	key = "enabled", type = "bool", default = true,
	label = "Remplacer le menu du jeu",
	help = "Coupé : Échap rouvre le menu de Garry's Mod pour tout le monde, sans redémarrer.",
})

S.Register(ADDON, {
	key = "default_style", type = "choice", default = "plein",
	choices = MRP_Pause.Styles,
	label = "Style proposé par défaut",
	help = "Celui que voit un joueur qui n'a rien choisi. Chacun garde le sien dans Options.",
})

S.Register(ADDON, {
	key = "tebex_url", type = "text", default = "https://modernlyrp.fr/boutique/", maxlen = 200,
	label = "Boutique en ligne",
	help = "Adresse https de la boutique du site (modernlyrp.fr/boutique). Vide : l'entrée reste visible, grisée et marquée « Bientôt ».",
})

S.Register(ADDON, {
	key = "networks", type = "rows", default = {},
	maxrows = 16, maxkey = 32, lowerkey = true, allowfree = true,
	label = "Réseaux (petits boutons du menu)",
	help = "Discord, YouTube, TikTok... : une ligne par réseau, affichée en petit bouton à icône sous « Quitter », "
		.. "dans les trois styles du menu. Un réseau sans adresse https ou décoché n'apparaît pas. Un nom saisi à la main "
		.. "prend l'icône du site. Le lien Discord sert aussi à l'écran « Connexion perdue ».",
	columns = {
		{ key = "url", label = "Adresse https", type = "text", default = "", maxlen = 200, placeholder = "https://…" },
		{ key = "nom", label = "Nom au survol (vide : celui du réseau)", type = "text", default = "", maxlen = 32 },
		{ key = "ordre", label = "Ordre", type = "number", min = 0, max = 999, default = 50 },
		{ key = "visible", label = "Visible", type = "bool", default = true },
	},
	addlabel = "Ajouter un réseau…",
	emptylabel = "Tous les réseaux connus sont ajoutés",
	keylabel = "… ou saisir un autre nom, puis Entrée",
	options = CLIENT and function()
		local out = {}

		for _, n in ipairs(MRP_Pause.NetworkKinds) do out[#out + 1] = { value = n.id, label = n.label } end

		return out
	end or nil,
	 
	seed = function(key)
		for i, n in ipairs(MRP_Pause.NetworkKinds) do
			if n.id == key then return { ordre = i * 10 } end
		end
	end,
})

S.Register(ADDON, {
	key = "rules_url", type = "text", default = "", maxlen = 200,
	label = "Lien du règlement",
	help = "Page https du règlement. Vide : le raccourci n'apparaît pas.",
})

S.Register(ADDON, {
	key = "announce", type = "text", default = "", maxlen = 160,
	label = "Annonce de l'accueil",
	help = "Une phrase affichée en tête de l'accueil du menu (événement, mise à jour). Vide : rien.",
})

S.Register(ADDON, {
	key = "lost_enabled", type = "bool", default = true,
	label = "Écran « Connexion perdue »",
	help = "Quand le serveur ne répond plus (crash, redémarrage), un écran explique ce qui se passe et propose de se reconnecter. Coupé : seul l'avertissement du jeu reste.",
})

S.Register(ADDON, {
	key = "site_url", type = "text", default = "", maxlen = 200,
	label = "Lien du site (écran « Connexion perdue »)",
	help = "Page https où suivre l'état du serveur. Vide : le bouton n'apparaît pas. Le Discord de la liste « Réseaux » y est aussi proposé.",
})

S.Register(ADDON, {
	key = "lost_preview", type = "action",
	label = "Voir l'écran « Connexion perdue »",
	help = "L'écran tel qu'un joueur le voit quand le serveur ne répond plus, avec une horloge simulée. Les boutons n'y font rien.",
	button = "Voir l'écran", icon = "eye", variant = "secondary",
	onClick = CLIENT and function()
		if MRP_Pause.Lost and MRP_Pause.Lost.Preview then MRP_Pause.Lost.Preview() end
	end or nil,
})

S.Register(ADDON, {
	key = "preview", type = "action",
	label = "Voir le menu",
	help = "Ouvre le menu Échap tel que les joueurs le voient, dans votre style.",
	button = "Ouvrir le menu", icon = "eye", variant = "secondary",
	onClick = CLIENT and function()
		if MRP_Pause.Open then MRP_Pause.Open() end
	end or nil,
})

