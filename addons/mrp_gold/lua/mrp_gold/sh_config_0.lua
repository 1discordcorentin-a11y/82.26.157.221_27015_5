-- oink.industries
-- lua source: addons/mrp_gold/lua/mrp_gold/sh_config.lua










MRP_Gold = MRP_Gold or {}

 
 
 
MRP_Gold.UG = 1000000

 
 
 
 
 
 
 
 
 
 
 
MRP_Gold.DECIMALES = 4

 
 
 
MRP_Gold.MAX_UG    = 9000000000

MRP_Gold.Privileges = {
	Voir  = "mrp_gold_view",     
	Donner = "mrp_gold_grant",    
	Rembourser = "mrp_gold_refund",  
}

 
 
 
 
 
 
function MRP_Gold.EstID(id)
	return isstring(id) and #id == 17 and id:match("^7656119%d%d%d%d%d%d%d%d%d%d$") ~= nil
end

 
function MRP_Gold.ID(ply)
	if isstring(ply) then return MRP_Gold.EstID(ply) and ply or nil end
	if not IsValid(ply) or not ply:IsPlayer() or ply:IsBot() then return nil end

	local id = ply.SteamID64 and ply:SteamID64()

	return MRP_Gold.EstID(id) and id or nil
end

 
function MRP_Gold.Montant(v)
	v = tonumber(v)

	if not v or v ~= v or v == math.huge or v == -math.huge then return nil end

	v = math.floor(v)

	if v <= 0 or v > MRP_Gold.MAX_UG then return nil end

	return v
end

 
 
 
 
 
 
 
 
 
function MRP_Gold.Parse(texte)
	if isnumber(texte) then texte = string.format("%.6f", texte) end
	if not isstring(texte) then return nil end

	local propre = texte:gsub("%s", ""):gsub(",", ".")

	 
	 
	 
	local entier, frac = propre:match("^(%d*)%.?(%d*)$")

	if not entier or entier .. frac == "" then return nil end

	return MRP_Gold.Montant((tonumber(entier) or 0) * MRP_Gold.UG + tonumber((frac .. "000000"):sub(1, 6)))
end

 
 
 
 
 
 
 
function MRP_Gold.Format(ug)
	ug = math.floor(tonumber(ug) or 0)

	local texte = string.format("%." .. MRP_Gold.DECIMALES .. "f", ug / MRP_Gold.UG)

	return (texte:gsub("%.", ",")) .. " G"
end

 
 
 
 
 
 
 
 
 

if not MRP.Settings then return end

local ADDON = "mrp_gold"

MRP.Settings.Addon(ADDON, "Gold",
	"Consulter un compte et le bilan de la monnaie, compenser ou annuler un paiement.", "gold")

local function envoyer(action, compte, montant, motif)
	net.Start(MRP_Gold.Net.Admin)
		MRP.Net.WriteString(action, 16)
		MRP.Net.WriteString(compte or "", 17)
		MRP.Net.WriteString(montant or "", 32)
		MRP.Net.WriteString(motif or "", 160)
	net.SendToServer()
end

 
 
local function choisirCompte(titre, suite)
	local joueurs = player.GetHumans()
	table.sort(joueurs, function(a, b) return string.lower(MRP.NomStaff(a)) < string.lower(MRP.NomStaff(b)) end)

	local choix = { { label = "Saisir un SteamID64", icon = "edit" } }
	for _, p in ipairs(joueurs) do choix[#choix + 1] = { label = MRP.NomStaff(p), icon = "user" } end

	MRP.Choose(titre, choix, function(index)
		if index == 1 then
			return MRP.Prompt(titre, "SteamID64 du joueur : 17 chiffres, commence par 7656119.", function(id)
				id = string.Trim(id)

				if not MRP_Gold.EstID(id) then return MRP.Notify("Ce n'est pas un SteamID64.", "warning") end

				suite(id, id)
			end, { placeholder = "76561198..." })
		end

		local p = joueurs[index - 1]
		local id = IsValid(p) and p:SteamID64()

		if not MRP_Gold.EstID(id) then return MRP.Notify("Ce joueur n'a pas de compte Gold.", "warning") end

		suite(id, MRP.VraiNom(p))
	end)
end

local function corriger(retirer)
	local titre = retirer and "Annuler un paiement" or "Compenser en Gold"

	choisirCompte(titre, function(id, nom)
		MRP.Prompt(titre, ("Montant en Gold, pour %s."):format(nom), function(texte)
			local ug = MRP_Gold.Parse(texte)

			if not ug then return MRP.Notify("Montant invalide.", "warning") end

			MRP.Prompt(titre, "Motif : il est écrit au journal, avec votre nom.", function(motif)
				MRP.Confirm(("%s %s à %s ?"):format(retirer and "Retirer" or "Créditer", MRP_Gold.Format(ug), nom),
					retirer and "Le solde peut passer sous zéro : le joueur reste en dette jusqu'à régularisation. "
							.. "Les superadmins connectés sont prévenus."
						or "Le Gold arrive au coffre et compte dans le quota de compensation du jour. "
							.. "Les superadmins connectés sont prévenus.",
					function()
						 
						 
						envoyer(retirer and "annuler" or "compenser", id,
							("%d.%06d"):format(math.floor(ug / MRP_Gold.UG), ug % MRP_Gold.UG), motif)
					end,
					{ confirmLabel = retirer and "Retirer" or "Créditer", variant = retirer and "danger" or "primary" })
			end, { placeholder = "Ex. achat débité sans l'objet" })
		end, { placeholder = "0,5" })
	end)
end

MRP.Settings.Register(ADDON, {
	key = "voir", type = "action",
	label = "Consulter un compte",
	help = "Coffre, poche et Gold échangeable d'un joueur, connecté ou non.",
	button = "Choisir…", icon = "user", variant = "secondary",
	onClick = CLIENT and function()
		choisirCompte("Consulter un compte", function(id) envoyer("voir", id) end)
	end or nil,
})

MRP.Settings.Register(ADDON, {
	key = "bilan", type = "action",
	label = "Bilan de la monnaie",
	help = "Gold en circulation, détruit et émis, l'écart (toujours 0) et l'émission du jour par source.",
	button = "Afficher", icon = "gold", variant = "secondary",
	onClick = CLIENT and function() envoyer("bilan") end or nil,
})

MRP.Settings.Register(ADDON, {
	key = "journal", type = "action",
	label = "Journal des opérations",
	help = "Les 30 dernières, de tout le monde ou d'un joueur, écrites dans votre console (touche ²).",
	button = "Choisir…", icon = "menu", variant = "secondary",
	onClick = CLIENT and function()
		MRP.Choose("Journal du Gold", {
			{ label = "Les 30 dernières opérations", icon = "menu" },
			{ label = "Celles d'un joueur", icon = "user" },
		}, function(index)
			if index == 1 then return envoyer("journal", "", "30") end

			choisirCompte("Journal d'un joueur", function(id) envoyer("journal", id, "30") end)
		end)
	end or nil,
})

 
 
MRP.Settings.Register(ADDON, {
	key = "achats", type = "action",
	label = "Achats des joueurs",
	help = "Le registre des achats en Gold : par joueur, par article et par jour, les achats pas encore livrés. "
		.. "Relivrer un achat, ou le rembourser (superadmin, l'objet est retiré), d'un clic sur sa ligne.",
	button = "Ouvrir le registre", icon = "bag", variant = "secondary",
	onClick = CLIENT and function()
		if MRP_Shop and MRP_Shop.OpenLedger then return MRP_Shop.OpenLedger() end

		MRP.Notify("Le registre s'ouvre depuis la boutique, absente de ce serveur.", "warning")
	end or nil,
})

MRP.Settings.Register(ADDON, {
	key = "tebex", type = "action",
	label = "Livraisons Tebex",
	help = "Les achats de la boutique en ligne pas encore arrivés au coffre, les annulations en cours "
		.. "et les commandes illisibles. Tout se reprend seul toutes les 30 secondes ; ce bouton relance aussi.",
	button = "Afficher", icon = "bag", variant = "secondary",
	onClick = CLIENT and function() envoyer("tebex") end or nil,
})

MRP.Settings.Register(ADDON, {
	key = "compenser", type = "action",
	label = "Compenser en Gold",
	help = "Crédite un joueur au coffre, avec un motif obligatoire. Plafonné par la base et compté "
		.. "dans le quota du jour ; réservé aux superadmins.",
	button = "Choisir…", icon = "plus", variant = "secondary",
	onClick = CLIENT and function() corriger(false) end or nil,
})

MRP.Settings.Register(ADDON, {
	key = "annuler", type = "action",
	label = "Annuler un paiement",
	help = "Retire du Gold à un joueur, quitte à le mettre en dette, avec un motif obligatoire ; "
		.. "réservé aux superadmins.",
	button = "Choisir…", icon = "trash", variant = "danger",
	onClick = CLIENT and function() corriger(true) end or nil,
})

 
 
 
 
 
 
 
 

MRP.Settings.Section(ADDON, "mort", "À la mort")

 
 
 
 
MRP.Settings.Register(ADDON, {
	key = "mort_actif", type = "bool", default = true,
	label = "Faire tomber du Gold à la mort",
	help = "Allumé (depuis le 23/11/2026) : une mort infligée par un joueur fait tomber une part de la "
		.. "poche au sol, ramassable. Le coffre de la banque n'est jamais touché. Coupé, personne ne perd "
		.. "de Gold en mourant. L'écran Gold des joueurs suit.",
})

MRP.Settings.Register(ADDON, {
	key = "mort_part", type = "number", default = 65,
	min = 0, max = 65, decimals = 0, suffix = " %",
	label = "Part de la poche qui tombe",
	help = "Le coffre de la banque n'est jamais touché. 65 % au plus : la base n'applique pas davantage.",
})

MRP.Settings.Register(ADDON, {
	key = "mort_duree", type = "number", default = 5,
	min = 0.5, max = 5, decimals = 1, suffix = " min",
	label = "Durée du tas au sol",
	help = "Après quoi un tas que personne n'a ramassé disparaît. 5 minutes au plus.",
})

 
 
 
 
 
 
 

MRP.Settings.Section(ADDON, "collection", "Collections des métiers")

MRP.Settings.Register(ADDON, {
	key = "collection_poche", type = "bool", default = true,
	label = "Le Gold des trouvailles arrive sur le joueur",
	help = "Allumé, le Gold d'une pièce de collection arrive en poche et se met à l'abri en le déposant "
		.. "à la banque. Coupé, il arrive directement au coffre. Les plafonds du jour sont tenus par la base.",
})

 
 
 
 
 
 
 
 
 
 
 

MRP.Settings.Section(ADDON, "obtenir", "Obtenir du Gold")

MRP.Settings.Register(ADDON, {
	key = "obtenir_url", type = "text", default = "https://modernlyrp.fr/boutique/#recharger", maxlen = 200,
	label = "Page des packs de Gold",
	help = "Où mènent les boutons « Obtenir du Gold » et les « + » à côté des soldes. Vide : les boutons "
		.. "disparaissent et les refus ne proposent plus rien.",
})

 
 
local PACKS_DEPART = {
	{ key = "1", actif = true, euros = 5 }, { key = "2", actif = true, euros = 10 },
	{ key = "5", actif = true, euros = 23 }, { key = "10", actif = true, euros = 44 },
}

MRP.Settings.Register(ADDON, {
	key = "packs_repli", type = "rows", default = PACKS_DEPART, depart = true, maxrows = 16, maxkey = 8,
	label = "Packs en vente (repli)",
	help = "Lus directement chez Tebex quand le serveur a sa clé (la production) : cette liste ne sert alors "
		.. "plus. Sans clé, un pack par ligne : son nombre de Gold et son prix en euros.",
	addlabel = "Ajouter un pack…",
	allowfree = true,
	keylabel = "… ou saisir un autre nombre de Gold, puis Entrée",
	options = function()
		local out = {}
		for _, g in ipairs({ 1, 2, 3, 5, 10, 15, 20, 25, 50, 100 }) do out[#out + 1] = { value = tostring(g), label = g .. " G" } end
		return out
	end,
	columns = {
		{ key = "actif", label = "Actif", type = "bool", default = true },
		{ key = "euros", label = "Prix", type = "number", min = 0, max = 10000, decimals = 2, default = 5, suffix = " €" },
	},
	migrer = function(ancien)
		local texte = ancien("obtenir_packs")
		if not isstring(texte) then return nil end
		local out = {}
		for g, e in string.gmatch(texte, "([%d,%.]+)%s*=%s*([%d,%.]+)") do
			local euros = tonumber((e:gsub(",", ".")))
			if euros and euros > 0 then out[#out + 1] = { key = g, actif = true, euros = euros } end
		end
		return #out > 0 and out or nil
	end,
})

MRP.Settings.Register(ADDON, {
	key = "obtenir_carte", type = "bool", default = true,
	label = "Proposer d'obtenir du Gold après un refus",
	help = "Un achat refusé faute de Gold ouvre une petite fenêtre : ce qui manque, le pack qui suffit, "
		.. "et le bouton vers la boutique en ligne.",
})

MRP.Settings.Register(ADDON, {
	key = "obtenir_delai", type = "number", default = 5,
	min = 0, max = 60, decimals = 0, suffix = " min",
	label = "Délai entre deux propositions",
	help = "Après une proposition, le joueur n'en revoit pas avant ce délai : seul le refus du vendeur reste.",
})

MRP.Settings.Register(ADDON, {
	key = "obtenir_reprise", type = "number", default = 60,
	min = 0, max = 240, decimals = 0, suffix = " min",
	label = "Reprendre l'achat après une recharge",
	help = "Quand du Gold acheté arrive dans ce délai après un refus, le joueur se voit proposer de finir "
		.. "l'achat refusé ; un clic sur « Obtenir du Gold » dans ce délai compte aussi comme une conversion "
		.. "dans les statistiques. 0 : jamais.",
})

 
function MRP_Gold.ObtenirURL()
	local url = string.Trim(tostring(MRP.Settings.Get(ADDON, "obtenir_url") or ""))

	 
	if url == "" or not url:match("^https://") or not MRP.ValidURL(url, 200) then return nil end

	return url
end

 
 
function MRP_Gold.Packs()
	local out = {}
	local publies = GetGlobal2String("mrp_gold_packs", "")

	if publies ~= "" then
		for g, e in string.gmatch(publies, "([%d,%.]+)%s*=%s*([%d,%.]+)") do
			local ug = MRP_Gold.Parse(g)
			local euros = tonumber((e:gsub(",", ".")))

			if ug and euros and euros > 0 then out[#out + 1] = { ug = ug, euros = euros } end
		end
	else
		local rows = MRP.Settings.Get(ADDON, "packs_repli")

		for _, r in ipairs(istable(rows) and rows or {}) do
			local ug = r.actif ~= false and MRP_Gold.Parse(tostring(r.key or ""))
			local euros = tonumber(r.euros)

			if ug and euros and euros > 0 then out[#out + 1] = { ug = ug, euros = euros } end
		end
	end

	table.sort(out, function(a, b) return a.ug < b.ug end)

	return out
end

local function euros(n)
	return (n == math.floor(n) and tostring(n) or string.format("%.2f", n):gsub("%.", ",")) .. " €"
end

MRP_Gold.Euros = euros







function MRP_Gold.ConseilPack(manque)
	local packs = MRP_Gold.Packs()
	if #packs == 0 or not manque or manque <= 0 then return nil end

	local i = #packs

	for k, p in ipairs(packs) do
		if p.ug >= manque then i = k break end
	end

	local p, suivant = packs[i], packs[i + 1]
	local nom = MRP_Gold.FormatCourt(p.ug)
	local texte = p.ug >= manque and ("Le pack de %s suffit (%s)."):format(nom, euros(p.euros))
		or ("Le pack de %s est le plus gros (%s)."):format(nom, euros(p.euros))

	if suivant and p.ug >= manque and suivant.euros / suivant.ug < p.euros / p.ug - 1e-9 then
		local gagne = suivant.ug / MRP_Gold.UG * (p.euros / (p.ug / MRP_Gold.UG)) - suivant.euros

		texte = texte .. (" Celui de %s fait économiser %s."):format(MRP_Gold.FormatCourt(suivant.ug), euros(math.floor(gagne + 0.5)))
	end

	return texte, p
end

 
function MRP_Gold.FormatCourt(ug)
	local g = (tonumber(ug) or 0) / MRP_Gold.UG
	local texte = (g == math.floor(g)) and tostring(math.floor(g)) or (string.format("%.2f", g):gsub("0+$", ""):gsub("%.", ","))

	return texte .. " G"
end








MRP_Gold.Origines = {
	refus          = "après un refus",
	panier         = "panier de la Boutique",
	fiche          = "fiche de la Boutique",
	ultra          = "Ultra",
	concession     = "concessionnaire",
	armurier       = "armurier",
	vestiaire      = "vestiaire",
	tatoueur       = "tatoueur",
	tuning         = "atelier de tuning",
	orga           = "organisation",
	hangar         = "hangar",
	solde_f4       = "solde du F4",
	solde_banque   = "coffre de la banque",
	solde_echap    = "solde du menu Échap",
	solde_boutique = "solde de la Boutique",
	solde_tel      = "solde du téléphone",
	echap          = "boutique en ligne du menu Échap",
}

 
 
function MRP_Gold.LienDirect()
	return GetGlobal2Bool("mrp_gold_lien", false) == true
end

local function libellesStats()
	local L = MRP_Stats and MRP_Stats.CountLabels
	if not istable(L) then return end

	L["gold.manque"] = "Achats refusés faute de Gold"

	for k, v in pairs(MRP_Gold.Origines) do
		L["gold.obtenir." .. k]   = "Obtenir du Gold : clics, " .. v
		L["gold.converti." .. k]  = "Obtenir du Gold : achats, " .. v
		L["gold.achete_g." .. k]  = "Obtenir du Gold : Gold acheté, " .. v
	end
end

libellesStats()
hook.Add("Initialize", "mrp_gold.obtenir_stats", libellesStats)

