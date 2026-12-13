-- oink.industries
-- lua source: addons/mrp_construction/lua/mrp_construction/sh_config.lua







local C = MRP_Construction
local ID = "mrp_construction"

C.ID = ID

if not (MRP and MRP.Settings) then return end

local S = MRP.Settings

 
function C.Get(key)
	return S.Get(ID, key)
end

S.Addon(ID, "Construction", "Duplicateur, Stacker, Precision, matériaux et fading doors des joueurs. "
	.. "Le superadmin passe toutes ces limites.", "tool")

 
S.Section(ID, "outils", "Outils ouverts aux joueurs",
	"Couper un outil d'un clic, par exemple s'il pose problème en pleine soirée. Un outil absent de la liste est "
		.. "réservé à l'équipe (audit du 29/11, D3-10 : une seule liste, au lieu d'une table du code et de cinq interrupteurs).")

 
 
C.OutilsDepart = { "advdupe2", "advmat", "button", "colour", "fading_door", "material", "mrp_textes", "paint",
	"precision", "remover", "skeypad", "stacker_improved" }
C.ProprietesDepart = { "remove", "extinguish", "keepupright", "keepupright_stop", "skin", "bodygroups" }

 
local ANCIENS = { advdupe2 = "on_advdupe2", stacker_improved = "on_stacker", precision = "on_precision",
	advmat = "on_advmat", fading_door = "on_fading" }

local outilsDepart = {}
for _, o in ipairs(C.OutilsDepart) do outilsDepart[#outilsDepart + 1] = { key = o, ouvert = true } end

local proprietesDepart = {}
for _, p in ipairs(C.ProprietesDepart) do proprietesDepart[#proprietesDepart + 1] = { key = p, ouverte = true } end

S.Register(ID, {
	key = "outils_joueurs", type = "rows", default = outilsDepart, depart = true, maxrows = 64, maxkey = 48,
	label = "Outils du Tool Gun ouverts aux joueurs",
	help = "Décocher coupe l'outil pour tous les joueurs (le superadmin passe). Retirer une ligne le réserve à l'équipe.",
	addlabel = "Ouvrir un outil",
	options = CLIENT and function()
		local out = {}
		local tg = weapons.GetStored("gmod_tool")
		for mode, t in SortedPairs(tg and tg.Tool or {}) do
			local nom = istable(t) and isstring(t.Name) and language.GetPhrase(t.Name) or mode
			out[#out + 1] = { value = mode, label = nom ~= mode and (nom .. " (" .. mode .. ")") or mode }
		end
		return out
	end or nil,
	columns = { { key = "ouvert", label = "Ouvert", type = "bool", default = true } },
	migrer = function(ancien)
		local out, vu = {}, false
		for _, o in ipairs(C.OutilsDepart) do
			local v = ANCIENS[o] and ancien(ANCIENS[o])
			if v ~= nil then vu = true end
			out[#out + 1] = { key = o, ouvert = v ~= false }
		end
		return vu and out or nil
	end,
})

S.Register(ID, {
	key = "proprietes_joueurs", type = "rows", default = proprietesDepart, depart = true, maxrows = 48, maxkey = 48,
	label = "Menu contextuel : options ouvertes aux joueurs",
	help = "Sur leurs propres objets. Une option absente ou décochée est réservée à l'équipe.",
	addlabel = "Ouvrir une option",
	options = CLIENT and function()
		local out = {}
		for name, p in SortedPairs(properties and properties.List or {}) do
			out[#out + 1] = { value = name, label = (isstring(p.MenuLabel) and language.GetPhrase(p.MenuLabel) or name) .. " (" .. name .. ")" }
		end
		return out
	end or nil,
	columns = { { key = "ouverte", label = "Ouverte", type = "bool", default = true } },
})

 
S.Section(ID, "props", "Props par joueur")

S.Register(ID, {
	key = "props_max", type = "number", default = 40, min = 5, max = 200,
	label = "Props par joueur",
	help = "Tout compris : menu Q, Stacker et collages.",
})

S.Register(ID, {
	key = "props_max_ultra", type = "number", default = 50, min = 5, max = 200,
	label = "Props par joueur Ultra",
	help = "Avantage Ultra, présenté dans la boutique.",
})

 
S.Section(ID, "dupe", "Advanced Duplicator",
	"Les collages se posent comme dans AD2 d'origine : seuls les props et les keypads passent, et les soudures du collage.")

S.Register(ID, {
	key = "dupe_constraints", type = "number", default = 60, min = 0, max = 200,
	label = "Soudures par collage",
	help = "Seules les soudures et les anti-collisions passent.",
})

S.Register(ID, {
	key = "dupe_rate", type = "number", default = 8, min = 1, max = 30,
	label = "Props posés par seconde",
	help = "Plus bas, le serveur reste fluide pendant un gros collage ; plus haut, le collage va plus vite.",
})

S.Register(ID, {
	key = "dupe_size", type = "number", default = 1024, min = 64, max = 4096,
	label = "Taille d'un fichier envoyé",
	help = "En Ko. Un collage de 40 props pèse rarement plus de 100 Ko.",
})

S.Register(ID, {
	key = "dupe_contact", type = "bool", default = true,
	label = "Clic droit : toute la construction",
	help = "Les joueurs ne peuvent pas souder : un clic droit sur un de leurs props copie aussi ceux qui le touchent, de proche en proche. Alt + clic droit ajoute un seul prop.",
})

S.Register(ID, {
	key = "dupe_keypads", type = "bool", default = true,
	label = "Keypads dans les collages",
	help = "Le keypad revient avec son code et ses portes. Ses améliorations payantes ne sont pas copiées.",
})

S.Register(ID, {
	key = "dupe_fading", type = "bool", default = true,
	label = "Fading doors dans les collages",
})

 
S.Section(ID, "stacker", "Stacker", "Un prop par clic, gelé.")

S.Register(ID, {
	key = "stacker_delay", type = "number", default = 1, min = 0.5, max = 10, decimals = 1,
	label = "Délai entre deux clics",
	help = "En secondes.",
})

S.Register(ID, {
	key = "stacker_range", type = "number", default = 250, min = 50, max = 1000,
	label = "Portée",
	help = "En unités, entre les yeux du joueur et le prop posé (250 = environ 5 mètres).",
})

 
S.Section(ID, "precision", "Precision", "Sur ses propres props seulement.")

S.Register(ID, {
	key = "precision_push", type = "number", default = 50, min = 1, max = 500,
	label = "Pousser / tirer, au plus",
	help = "En unités par clic (50 = environ un mètre). Le prop ne pousse jamais un joueur.",
})

S.Register(ID, {
	key = "precision_murs", type = "bool", default = true,
	label = "Pas à travers les murs",
	help = "Refuse un déplacement qui ferait passer le prop de l'autre côté d'un mur de la carte. Les autres props et les meubles de la carte ne comptent pas : on peut les faire se chevaucher.",
})

 
S.Section(ID, "fading", "Fading Door", "La porte devient invisible quand elle s'ouvre.")

S.Register(ID, {
	key = "fading_cooldown", type = "number", default = 1, min = 0, max = 10, decimals = 1,
	label = "Délai avant de rouvrir",
	help = "En secondes, après la fermeture. Évite d'ouvrir et fermer en boucle.",
})

S.Register(ID, {
	key = "fading_range", type = "number", default = 250, min = 50, max = 1000,
	label = "Ouvrir à la touche : distance",
	help = "Le propriétaire doit être à moins de cette distance de sa porte (250 = environ 5 mètres). "
		.. "Les keypads et les boutons ne sont pas concernés.",
})

S.Register(ID, {
	key = "fading_max", type = "number", default = 3, min = 0, max = 30,
	label = "Fading doors par joueur",
	help = "Outil Fading Door et portes d'un keypad comptées ensemble. Au plafond, le joueur reçoit un refus ; "
		.. "celles déjà posées au-delà restent (bouton « Qui dépasse le plafond » dans Équipe). 0 pour ne pas limiter.",
})

 
S.Section(ID, "materiaux", "Matériaux autorisés",
	"Outil Matériau, Advanced Material et collages. Rien de transparent ni de lumineux.")

S.Register(ID, {
	key = "materiaux", type = "pairlist", default = C.MateriauxDefaut,
	maxrows = 200, maxkey = 96, maxlen = 32, lowerkey = true, allowfree = true,
	label = "Matériaux autorisés",
	valuelabel = "Nom",
	addlabel = "Ajouter un matériau…",
	keylabel = "… ou saisir un chemin, puis Entrée",
	options = CLIENT and function()
		local out = {}
		for _, m in ipairs(C.MateriauxSource or {}) do
			out[#out + 1] = { value = string.lower(m), label = m }
		end
		return out
	end or nil,
})

 
S.Section(ID, "equipe", "Équipe")

local function choisirJoueur(titre, suite)
	local liste = player.GetHumans()
	table.sort(liste, function(a, b) return string.lower(MRP.NomStaff(a)) < string.lower(MRP.NomStaff(b)) end)

	if #liste == 0 then return MRP.Notify("Aucun joueur connecté.", "info") end

	local choix = {}
	for i, p in ipairs(liste) do choix[i] = { label = MRP.NomStaff(p), icon = "user" } end

	MRP.Choose(titre, choix, function(i)
		local p = liste[i]
		if IsValid(p) then suite(p) end
	end)
end

S.Register(ID, {
	key = "staff_nettoyer", type = "action",
	label = "Retirer les props d'un joueur",
	help = "Ses props, keypads et fading doors disparaissent, et son collage en attente est annulé.",
	button = "Choisir…", icon = "trash", variant = "danger",
	onClick = CLIENT and function()
		choisirJoueur("Retirer les props", function(p)
			MRP.Confirm(("Retirer les props de %s ?"):format(MRP.NomStaff(p)),
				"Tout ce qu'il a posé disparaît, sans retour possible.",
				function()
					net.Start("mrp_construction.Staff")
						MRP.Net.WriteString("nettoyer", 16)
						net.WriteUInt(p:UserID(), 32)
					net.SendToServer()
				end,
				{ confirmLabel = "Retirer", variant = "danger" })
		end)
	end or nil,
})

 
 
local function envoyer(action)
	net.Start("mrp_construction.Staff")
		MRP.Net.WriteString(action, 16)
	net.SendToServer()
end

S.Register(ID, {
	key = "staff_liens", type = "action",
	label = "Voir les liens visés",
	help = "Visez une fading door, un keypad, un bouton ou une porte reliée, puis cliquez : pendant 20 s, "
		.. "des traits la relient à ses keypads, ses boutons et les portes qui s'ouvrent avec elle, avec "
		.. "son propriétaire et son nombre de fading doors.",
	button = "Voir", icon = "search", variant = "primary",
	onClick = CLIENT and function() envoyer("liens") end or nil,
})

S.Register(ID, {
	key = "staff_plafond", type = "action",
	label = "Qui dépasse le plafond",
	help = "Les joueurs connectés qui ont plus de fading doors que le plafond, posées avant lui. Rien n'est retiré.",
	button = "Lister", icon = "user", variant = "secondary",
	onClick = CLIENT and function() envoyer("plafond") end or nil,
})

if CLIENT then
	local LIENS_DUREE = 20
	local vue    

	net.Receive("mrp_construction.Liens", function()
		local _ = net.ReadEntity()
		local centre = net.ReadVector()
		local titre = MRP.Net.ReadString(200)
		local liens = {}

		for i = 1, net.ReadUInt(6) do
			liens[i] = { pos = net.ReadVector(), label = MRP.Net.ReadString(40) }
		end

		vue = { fin = CurTime() + LIENS_DUREE, centre = centre, titre = titre, liens = liens }
	end)

	hook.Add("PostDrawTranslucentRenderables", "MRP_Construction.Liens", function(_, skybox)
		if skybox or not vue then return end
		if CurTime() > vue.fin then vue = nil return end

		local c = MRP.Color.Accent

		cam.IgnoreZ(true)
		render.SetColorMaterial()

		for _, l in ipairs(vue.liens) do
			render.DrawBeam(vue.centre, l.pos, 1.5, 0, 1, c)
			render.DrawSphere(l.pos, 3, 10, 10, c)
		end

		render.DrawSphere(vue.centre, 5, 10, 10, MRP.Color.Primary)
		cam.IgnoreZ(false)
	end)

	local function etiquette(text, pos, col)
		local sp = pos:ToScreen()
		if not sp.visible then return end

		local font = MRP.Font.Caption
		local w, h = MRP.TextWidth(text, font) + MRP.S(MRP.Space.SM) * 2, MRP.S(26)

		MRP.Draw.RoundedBox(sp.x - w / 2, sp.y - h / 2, w, h, MRP.S(MRP.Radius.SM), MRP.Color.OverlayBg)
		MRP.Draw.Text(text, font, math.Round(sp.x), math.Round(sp.y), col or MRP.Color.OverlayText,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	hook.Add("HUDPaint", "MRP_Construction.Liens", function()
		if not vue or CurTime() > vue.fin then return end

		etiquette(vue.titre, vue.centre, MRP.Color.Accent)
		for _, l in ipairs(vue.liens) do etiquette(l.label, l.pos) end
	end)
end

