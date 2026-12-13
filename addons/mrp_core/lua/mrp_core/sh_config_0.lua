-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/sh_config.lua












MRP = MRP or {}

local Settings = MRP.Settings

if not Settings then return end

Settings.Addon("mrp_core", "Socle", "Ce que la lib impose a tous les addons.", "layers")

Settings.Section("mrp_core", "enseignes", "Enseignes", "Le texte qui flotte au-dessus des PNJ et des entités")












Settings.Register("mrp_core", {
	key = "plate_dist", type = "number", default = 115,
	min = 40, max = 400, decimals = 0, suffix = " u",
	label = "Portée des enseignes",
	help = "À quelle distance le texte au-dessus des PNJ et des entités "
		.. "apparaît. Il disparaît 4 % plus loin, pour qu'il ne clignote pas "
		.. "quand on marche sur la limite.",
})





Settings.Section("mrp_core", "notifications", "Notifications")

Settings.Register("mrp_core", {
	key = "notify_takeover", type = "bool", default = true,
	label = "Reprendre les notifications du jeu",
	help = "Celles de DarkRP, du sandbox et des addons tiers passent par le "
		.. "style ModernlyRP au lieu du cadre gris d'origine.",
})

Settings.Register("mrp_core", {
	key = "notify_sound", type = "bool", default = true,
	label = "Son à l'apparition",
	help = "Un son court, différent selon le type. Deux notifications "
		.. "rapprochées n'en jouent qu'un.",
})

Settings.Register("mrp_core", {
	key = "notify_life", type = "number", default = 5,
	min = 2, max = 15, decimals = 0, suffix = " s",
	label = "Durée d'affichage",
	help = "Le décompte s'arrête tant que la souris est dessus.",
})

Settings.Register("mrp_core", {
	key = "notify_max", type = "number", default = 5,
	min = 2, max = 10, decimals = 0,
	label = "Notifications visibles à la fois",
	help = "Au-delà, la plus ancienne s'efface. Deux messages identiques se "
		.. "comptent au lieu de s'empiler.",
})











Settings.Section("mrp_core", "images", "Images distantes")







local HOTES_DEPART = { "modernly.fr", "imgur.com", "discordapp.com", "discordapp.net",
	"steamusercontent.com", "steamstatic.com", "akamaihd.net" }

local function hotesLignes(liste)
	local out = {}
	for _, d in ipairs(liste) do out[#out + 1] = { key = d, actif = true } end
	return out
end

for _, key in ipairs({ "img_hosts", "hints_off" }) do    
	if Settings.Defs.mrp_core then Settings.Defs.mrp_core[key] = nil end
	if Settings.Order.mrp_core then table.RemoveByValue(Settings.Order.mrp_core, key) end
end

Settings.Register("mrp_core", {
	key = "hebergeurs_images", type = "rows", default = hotesLignes(HOTES_DEPART), depart = true,
	maxrows = 48, maxkey = 64, lowerkey = true,
	label = "Hébergeurs d'images autorisés",
	help = "Un domaine par ligne ; un sous-domaine compte comme son domaine. Une image venue d'ailleurs ne "
		.. "s'affiche pas (tchat d'images, tutoriels, affiches). Aucune ligne en service : aucune image distante.",
	addlabel = "Ajouter un domaine…",
	allowfree = true,
	keylabel = "Domaine (ex. i.imgur.com), puis Entrée",
	columns = {
		{ key = "actif", label = "Autorisé", type = "bool", default = true },
	},
	migrer = function(ancien)
		local raw = ancien("img_hosts")
		if not isstring(raw) then return nil end
		local liste = {}
		for _, piece in ipairs(string.Explode(",", raw)) do
			local d = string.lower(string.Trim(piece))
			if d ~= "" then liste[#liste + 1] = d end
		end
		return hotesLignes(liste)
	end,
})

local hotesVue, hotes = false, {}

 
function MRP.ImgHosts()
	local rows = Settings.Get("mrp_core", "hebergeurs_images")

	if rows ~= hotesVue then
		hotesVue, hotes = rows, {}

		for _, r in ipairs(istable(rows) and rows or {}) do
			local d = isstring(r.key) and string.lower(string.Trim(r.key)) or ""
			if r.actif ~= false and d ~= "" and not string.find(d, "[^%w%-%.]") then hotes[#hotes + 1] = d end
		end
	end

	return hotes
end









Settings.Section("mrp_core", "corps", "Corps à terre", "Le poids et le sang des corps de joueurs")

Settings.Register("mrp_core", {
	key = "rag_weight", type = "bool", default = true,
	label = "Corps lourds",
	help = "Le corps tombe vite et s'écrase au sol au lieu de flotter et de rebondir.",
})

Settings.Register("mrp_core", {
	key = "rag_fall_gravity", type = "number", default = 1.6,
	min = 1, max = 3, decimals = 1, suffix = " ×",
	label = "Pesanteur pendant la chute",
	help = "1 : celle du jeu. Au-dessus, le corps tombe plus vite qu'un objet.",
})

Settings.Register("mrp_core", {
	key = "rag_thud_speed", type = "number", default = 260,
	min = 80, max = 1500, decimals = 0, suffix = " u/s",
	label = "Bruit de chute à partir de",
	help = "Vitesse du choc qui fait entendre le corps cogner le sol.",
})

Settings.Register("mrp_core", {
	key = "rag_blood", type = "number", default = 1,
	min = 0, max = 3, decimals = 1,
	label = "Sang",
	help = "0 : aucun, 1 : sobre, 3 : beaucoup. Gerbe et taches à chaque balle, "
		.. "éclaboussure à la chute, tache sous le corps, traînée quand on le tire.",
})

Settings.Register("mrp_core", {
	key = "rag_blood_speed", type = "number", default = 380,
	min = 80, max = 1500, decimals = 0, suffix = " u/s",
	label = "Sang à la chute à partir de",
	help = "Un corps blessé qui touche le sol plus vite que ça éclabousse.",
})










Settings.Section("mrp_core", "indications", "Indications de touches",
	"La rangée discrète en bas de l'écran qui rappelle les touches du moment")

Settings.Register("mrp_core", {
	key = "hints_on", type = "bool", default = true,
	label = "Afficher les indications de touches",
	help = "Coupé : la rangée disparaît pour tout le monde. Chaque joueur peut "
		.. "aussi la couper pour lui dans la fenêtre des touches.",
})

Settings.Register("mrp_core", {
	key = "hints_pos", type = "choice", default = "bas_centre",
	choices = {
		{ value = "bas_centre", label = "En bas au centre (sous ce qu'on vise)" },
		{ value = "bas_droite", label = "En bas à droite (au-dessus des munitions)" },
	},
	label = "Position",
	help = "En bas au centre, la rangée se range au pied des étiquettes de ce "
		.. "qu'on vise (porte, coffre, véhicule) sans les recouvrir.",
})

Settings.Register("mrp_core", {
	key = "hints_max", type = "number", default = 4,
	min = 1, max = 6, decimals = 0,
	label = "Indications à la fois",
	help = "Les plus récentes passent devant : ce qu'on vise, puis l'outil en main.",
})

Settings.Register("mrp_core", {
	key = "hints_scale", type = "number", default = 1,
	min = 0.8, max = 1.4, decimals = 2, suffix = " ×",
	label = "Taille",
	help = "1 : la taille du texte du HUD.",
})

Settings.Register("mrp_core", {
	key = "hints_alpha", type = "number", default = 0.85,
	min = 0.4, max = 1, decimals = 2,
	label = "Opacité",
	help = "Plus bas, plus discret. 1 : pleinement opaque.",
})

Settings.Register("mrp_core", {
	key = "hints_weapon", type = "bool", default = true,
	label = "Gestes de l'outil en main",
	help = "Ce que font le clic gauche, le clic droit... de l'outil ou de l'objet "
		.. "tenu (hache, pioche, colis), quand l'addon les déclare.",
})

Settings.Register("mrp_core", {
	key = "hints_world", type = "bool", default = true,
	label = "Geste de ce qu'on vise",
	help = "La touche d'usage et l'action de l'étiquette visée (PNJ, machine, "
		.. "comptoir).",
})

 
 
 
Settings.Register("mrp_core", {
	key = "indications_coupees", type = "rows", default = {}, depart = true,
	maxrows = 48, maxkey = 64,
	label = "Indications coupées",
	help = "Un addon entier, ou une seule de ses indications : elle ne s'affiche plus pour personne. "
		.. "Décocher « Coupée » la rétablit sans perdre la ligne.",
	addlabel = "Couper les indications de…",
	allowfree = true,
	keylabel = "… ou l'identifiant d'une indication (ex. mrp_livreur.colis), puis Entrée",
	options = CLIENT and function()
		local out, vu = {}, {}
		for id, a in SortedPairs(Settings.Addons or {}) do
			if isstring(id) then
				vu[id] = true
				out[#out + 1] = { value = id, label = "Tout l'addon : " .. tostring(istable(a) and a.title or id) }
			end
		end
		local H = MRP.Hints or {}
		for _, t in ipairs({ H.Providers or {}, H.Sets or {} }) do
			for id in SortedPairs(t) do
				if isstring(id) and not vu[id] then
					vu[id] = true
					out[#out + 1] = { value = id, label = id }
				end
			end
		end
		return out
	end or nil,
	columns = {
		{ key = "coupee", label = "Coupée", type = "bool", default = true },
	},
	migrer = function(ancien)
		local raw = ancien("hints_off")
		if not isstring(raw) then return nil end
		local out = {}
		for part in string.gmatch(raw, "[^,]+") do
			part = string.Trim(part)
			if part ~= "" then out[#out + 1] = { key = part, coupee = true } end
		end
		return out
	end,
})

