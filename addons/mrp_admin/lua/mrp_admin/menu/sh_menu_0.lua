-- oink.industries
-- lua source: addons/mrp_admin/lua/mrp_admin/menu/sh_menu.lua


































local A = MRP_Admin

A.Menu = A.Menu or {}

local Menu = A.Menu

Menu.NET_REQ  = "mrp_admin.menu.req"    
Menu.NET_REP  = "mrp_admin.menu.rep"    
Menu.NET_OPEN = "mrp_admin.menu.open"   

 
Menu.PRIV = "mrp_admin_menu"








Menu.Acces = {
	{ nom = "mrp_admin_menu", depart = "sanction_groups",
		desc = "Modernly Menu : l'ouvrir (accueil, joueurs en ligne, tickets, outils)" },
	{ nom = "mrp_admin_menu_absents", depart = { "moderateur_test" },
		desc = "Modernly Menu : chercher et ouvrir la fiche d'un joueur déconnecté" },
	{ nom = "mrp_admin_menu_dossier", depart = { "moderateur_test" },
		desc = "Modernly Menu : historique partagé avec le site, contestations et notes de l'équipe" },
	{ nom = "mrp_admin_menu_personnages", depart = { "moderateur" },
		desc = "Modernly Menu : onglet Personnages de la fiche (lecture)" },
	{ nom = "mrp_admin_menu_bans", depart = { "moderateur" },
		desc = "Modernly Menu : page Sanctions, bans en cours" },
	{ nom = "mrp_admin_menu_equipe", depart = { "admin" },
		desc = "Modernly Menu : page Équipe (membres du staff, heures, rangs)" },
	{ nom = "mrp_admin_menu_serveur", depart = { "admin" },
		desc = "Modernly Menu : page Serveur (état, annonce, portes)" },
	{ nom = "mrp_admin_menu_droits", depart = { "superadmin" },
		desc = "Modernly Menu : page Droits (cocher = ulx groupallow, revu par ULX)" },
}

 
 
 

local function upsert(list, def)
	for i, d in ipairs(list) do
		if d.id == def.id then
			list[i] = def
			return def
		end
	end

	list[#list + 1] = def

	return def
end

local function byOrder(a, b)
	if (a.ordre or 50) ~= (b.ordre or 50) then return (a.ordre or 50) < (b.ordre or 50) end

	return a.id < b.id
end

Menu.Pages = Menu.Pages or {}
Menu.Onglets = Menu.Onglets or {}
Menu.Chiffres = Menu.Chiffres or {}

 
Menu.Builders = Menu.Builders or {}

 
 
 
 
function Menu.Page(def)
	if not istable(def) or not isstring(def.id) then return end

	upsert(Menu.Pages, def)
	table.sort(Menu.Pages, byOrder)

	return def
end

 
function Menu.FicheTab(def)
	if not istable(def) or not isstring(def.id) then return end

	upsert(Menu.Onglets, def)
	table.sort(Menu.Onglets, byOrder)

	return def
end

 
function Menu.Chiffre(def)
	if not istable(def) or not isstring(def.id) then return end

	upsert(Menu.Chiffres, def)
	table.sort(Menu.Chiffres, byOrder)

	return def
end

function Menu.PageDef(id)
	for _, d in ipairs(Menu.Pages) do if d.id == id then return d end end
end

function Menu.OngletDef(id)
	for _, d in ipairs(Menu.Onglets) do if d.id == id then return d end end
end

 
 
 

Menu.Page{ id = "accueil", titre = "Accueil", icone = "home", ordre = 10,
	aide = "Chiffres du serveur, actions rapides, mes heures de poste" }
Menu.Page{ id = "joueurs", titre = "Joueurs", icone = "users", ordre = 20,
	aide = "Joueurs en ligne et absents, leur fiche, les gestes du staff" }
Menu.Page{ id = "sanctions", titre = "Sanctions", icone = "shield", ordre = 30, acces = "mrp_admin_menu_bans",
	aide = "Les bans en cours, et ce que le site garde : dernières sanctions, contestations en attente" }
Menu.Page{ id = "tickets", titre = "Tickets", icone = "bell", ordre = 40,
	aide = "Les tickets et entretiens de sReport, et ses fenêtres" }
Menu.Page{ id = "equipe", titre = "Équipe", icone = "users", ordre = 50, acces = "mrp_admin_menu_equipe",
	aide = "Les membres du staff, connectés ou non : grade, poste, heures, sanctions données ; changer un grade" }
Menu.Page{ id = "serveur", titre = "Serveur", icone = "settings", ordre = 60, acces = "mrp_admin_menu_serveur",
	aide = "L'état du serveur, l'annonce, les portes, la sécurité sous la carte, les performances" }
Menu.Page{ id = "droits", titre = "Droits", icone = "lock", ordre = 70, acces = "mrp_admin_menu_droits",
	aide = "Les accès de chaque groupe du staff, cochés et décochés par ULX (ulx groupallow, ulx groupdeny)" }
Menu.Page{ id = "outils", titre = "Outils", icone = "menu", ordre = 90,
	aide = "mrp_config, XGUI, Billy's Logs, sReport, eProtect, gProtect, statistiques" }

Menu.FicheTab{ id = "sanctions", titre = "Sanctions", icone = "shield", ordre = 10 }
Menu.FicheTab{ id = "dossier", titre = "Dossier", icone = "info", ordre = 15, acces = "mrp_admin_menu_dossier" }
Menu.FicheTab{ id = "assistance", titre = "Assistance", icone = "medkit", ordre = 20 }
Menu.FicheTab{ id = "personnages", titre = "Personnages", icone = "user", ordre = 30, acces = "mrp_admin_menu_personnages" }
Menu.FicheTab{ id = "economie", titre = "Économie", icone = "money", ordre = 35,
	acces = { "mrp_admin_soldes", "mrp_bank_view", "mrp_gold_view" } }
Menu.FicheTab{ id = "progression", titre = "Progression", icone = "star", ordre = 40, acces = "mrp_admin_menu_personnages" }
Menu.FicheTab{ id = "biens", titre = "Véhicules et biens", icone = "key", ordre = 45, acces = "mrp_admin_menu_personnages" }
Menu.FicheTab{ id = "journal", titre = "Journal", icone = "clock", ordre = 90 }

Menu.Chiffre{ id = "joueurs", label = "Joueurs en ligne", icone = "users", ordre = 10 }
Menu.Chiffre{ id = "pic", label = "Pic du jour", icone = "users", ordre = 20 }
Menu.Chiffre{ id = "poste", label = "Staff en poste", icone = "shield", ordre = 30 }
Menu.Chiffre{ id = "tickets", label = "Tickets ouverts", icone = "bell", ordre = 40 }
Menu.Chiffre{ id = "adecider", label = "Avertissements à décider", icone = "warning", ordre = 50,
	acces = "mrp_admin_warn_decide" }
Menu.Chiffre{ id = "contestations", label = "Contestations en attente", icone = "message", ordre = 52,
	acces = "mrp_admin_menu_dossier" }
Menu.Chiffre{ id = "sanctions24", label = "Sanctions sur 24 h", icone = "shield", ordre = 54,
	acces = "mrp_admin_menu_dossier" }
Menu.Chiffre{ id = "afk", label = "En AFK Farm", icone = "moon", ordre = 60 }
Menu.Chiffre{ id = "mesheures", label = "Mes heures de poste (7 j)", icone = "clock", ordre = 70 }
Menu.Chiffre{ id = "tick", label = "Tick du serveur", icone = "clock", ordre = 80 }
Menu.Chiffre{ id = "uptime", label = "En ligne depuis", icone = "clock", ordre = 90 }
Menu.Chiffre{ id = "entites", label = "Entités", icone = "bag", ordre = 100 }

 
 
 
 
 
 

 
 
Menu.ActionsDepart = {
	{ key = "poste", actif = true, ordre = 1 },
	{ key = "annonce", actif = true, ordre = 2 },
	{ key = "tickets", actif = true, ordre = 3 },
	{ key = "warns", actif = true, ordre = 4 },
	{ key = "logs", actif = true, ordre = 5 },
}

 
 
 
Menu.RoueDepart = {
	{ key = "logs", actif = true, ordre = 1 },
	{ key = "tickets", actif = true, ordre = 2 },
	{ key = "warns", actif = true, ordre = 3 },
}

 
 
Menu.HorsRoue = { xgui = true, sanctions = true }

 
local function rowsOf(key)
	local raw = MRP.Settings and MRP.Settings.Get("mrp_admin", key)
	local out = {}

	for _, r in ipairs(istable(raw) and raw or {}) do
		if isstring(r.key) then out[r.key] = r end
	end

	return out
end

 
 
 
function Menu.Arrange(defs, key)
	local rows = rowsOf(key)
	local out = {}

	for _, d in ipairs(defs) do
		local r = rows[d.id]

		if not r or r.actif ~= false then
			out[#out + 1] = { def = d, ordre = r and tonumber(r.ordre) or d.ordre or 50 }
		end
	end

	table.sort(out, function(a, b)
		if a.ordre ~= b.ordre then return a.ordre < b.ordre end

		return a.def.id < b.def.id
	end)

	for i, x in ipairs(out) do out[i] = x.def end

	return out
end

 
local function raccourcis(key, depart)
	local raw = MRP.Settings and MRP.Settings.Get("mrp_admin", key)

	if not istable(raw) then raw = depart end

	local rows = {}

	for _, r in ipairs(raw) do
		if isstring(r.key) and r.actif ~= false then rows[#rows + 1] = r end
	end

	table.sort(rows, function(a, b) return (tonumber(a.ordre) or 50) < (tonumber(b.ordre) or 50) end)

	local out = {}

	for _, r in ipairs(rows) do out[#out + 1] = r.key end

	return out
end

 
function Menu.ActionsRapides() return raccourcis("menu_actions", Menu.ActionsDepart) end

 
function Menu.RaccourcisRoue()
	local out = {}

	for _, id in ipairs(raccourcis("roue_raccourcis", Menu.RoueDepart)) do
		if not Menu.HorsRoue[id] then out[#out + 1] = id end
	end

	return out
end

function Menu.Setting(key, fallback)
	local v = MRP.Settings and MRP.Settings.Get("mrp_admin", key)

	if v == nil then return fallback end

	return v
end

if not MRP.Settings then return end

local function choicesOf(list, label)
	return function()
		local out = {}

		for _, d in ipairs(list) do out[#out + 1] = { value = d.id, label = d[label] or d.id } end

		return out
	end
end

local ORDER_COLUMNS = {
	{ key = "actif", label = "Montré", type = "bool", default = true },
	{ key = "ordre", label = "Ordre", type = "number", min = 1, max = 999, decimals = 0, default = 50 },
}

MRP.Settings.Section("mrp_admin", "menu", "Modernly Menu",
	"Le menu du staff : pages, fiche des joueurs, accueil. Chaque page et chaque bouton n'apparaît qu'à qui en a le droit " ..
	"(XGUI, catégorie ModernlyRP, accès mrp_admin_menu*). Ouvert par la roue ({touche:+menu_context}) > Administration, " ..
	"!menu, !admin, ou la console : mrp_menu.")

MRP.Settings.Register("mrp_admin", {
	key = "menu_ouvrir", type = "action",
	label = "Modernly Menu",
	help = "Ouvre le menu tel que ton grade le voit.",
	button = "Ouvrir le menu", icon = "shield", variant = "primary",
	onClick = CLIENT and function() if Menu.Open then Menu.Open() end end or nil,
})

MRP.Settings.Register("mrp_admin", {
	key = "menu_pages", type = "rows", default = {}, maxrows = 32, maxkey = 32,
	label = "Pages du menu",
	help = "Une ligne par page qui ne suit pas son réglage de départ : décochée, elle disparaît pour tout le monde ; " ..
		"sinon, son ordre dans la colonne. Une page absente de la liste est montrée à sa place. Le droit de la voir reste celui de XGUI.",
	addlabel = "Choisir une page…",
	options = CLIENT and choicesOf(Menu.Pages, "titre") or nil,
	columns = ORDER_COLUMNS,
})

MRP.Settings.Register("mrp_admin", {
	key = "menu_ouverture", type = "choice", default = "accueil", maxlen = 32,
	label = "Page d'ouverture",
	help = "La page sur laquelle le menu s'ouvre. Une page que le grade ne voit pas laisse la place à la première qu'il voit.",
	choices = choicesOf(Menu.Pages, "titre"),
})

MRP.Settings.Register("mrp_admin", {
	key = "menu_fiche", type = "rows", default = {}, maxrows = 32, maxkey = 32,
	label = "Onglets de la fiche",
	help = "Les onglets de la fiche d'un joueur : décoché, l'onglet disparaît ; sinon, son ordre. Un onglet absent de la liste garde sa place.",
	addlabel = "Choisir un onglet…",
	options = CLIENT and choicesOf(Menu.Onglets, "titre") or nil,
	columns = ORDER_COLUMNS,
})

MRP.Settings.Register("mrp_admin", {
	key = "menu_chiffres", type = "rows", default = {}, maxrows = 48, maxkey = 32,
	label = "Chiffres de l'accueil",
	help = "Les tuiles de l'accueil : décochée, la tuile disparaît ; sinon, son ordre. Un chiffre que le grade n'a pas le droit de voir ne s'affiche pas.",
	addlabel = "Choisir un chiffre…",
	options = CLIENT and choicesOf(Menu.Chiffres, "label") or nil,
	columns = ORDER_COLUMNS,
})

 
 
local function choixRaccourcis(pourRoue)
	return function()
		local out = {}

		if not pourRoue then out[#out + 1] = { value = "poste", label = "Prendre ou quitter mon poste" } end

		out[#out + 1] = { value = "annonce", label = "Annonce à tout le serveur" }
		out[#out + 1] = { value = "config", label = "mrp_config" }

		for _, l in ipairs(A.Links or {}) do
			if l.id ~= "sanctions" and not (pourRoue and Menu.HorsRoue[l.id]) then
				out[#out + 1] = { value = l.id, label = l.label }
			end
		end

		return out
	end
end

MRP.Settings.Register("mrp_admin", {
	key = "menu_actions", type = "rows", default = Menu.ActionsDepart, depart = true, maxrows = 24, maxkey = 32,
	label = "Actions rapides de l'accueil",
	help = "Les boutons en tête de l'accueil. Chacun n'apparaît qu'à qui peut s'en servir (le poste, l'annonce, les tickets, les journaux…).",
	addlabel = "Choisir une action…",
	options = CLIENT and choixRaccourcis(false) or nil,
	columns = ORDER_COLUMNS,
})

MRP.Settings.Register("mrp_admin", {
	key = "roue_raccourcis", type = "rows", default = Menu.RoueDepart, depart = true, maxrows = 12, maxkey = 32,
	label = "Raccourcis de la roue",
	help = "Les pastilles qui sortent quand on vise Administration dans la roue ({touche:+menu_context}) : on relâche dessus, " ..
		"l'outil s'ouvre sans passer par le menu. Chacune n'apparaît qu'à qui peut s'en servir. Au-delà de 5, les pastilles rapetissent.",
	addlabel = "Choisir un raccourci…",
	options = CLIENT and choixRaccourcis(true) or nil,
	columns = ORDER_COLUMNS,
})

MRP.Settings.Register("mrp_admin", {
	key = "menu_rafraichir", type = "number", default = 3, min = 1, max = 30, decimals = 0,
	label = "Rafraîchir toutes les (secondes)",
	help = "La liste des joueurs en ligne et la fiche ouverte se remettent à jour à ce rythme, tant que le menu est ouvert.",
})

 
 
function Menu.Depuis(t)
	if not t or t <= 0 then return "jamais vu" end

	local d = os.time() - t

	if d < 120 then return "à l'instant" end
	if d < 3600 then return ("il y a %d min"):format(math.floor(d / 60)) end
	if d < 86400 then return ("il y a %d h"):format(math.floor(d / 3600)) end

	local j = math.floor(d / 86400)

	return ("il y a %d jour%s"):format(j, j > 1 and "s" or "")
end


