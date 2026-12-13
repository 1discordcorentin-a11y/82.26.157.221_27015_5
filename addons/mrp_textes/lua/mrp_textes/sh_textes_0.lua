-- oink.industries
-- lua source: addons/mrp_textes/lua/mrp_textes/sh_textes.lua

















local T = MRP_Textes

T.Net = {
	Lot       = "mrp_textes.Lot",        
	Retirer   = "mrp_textes.Retirer",    
	Demande   = "mrp_textes.Demande",    
	Brouillon = "mrp_textes.Brouillon",  
	Poser     = "mrp_textes.Poser",      
	Modifier  = "mrp_textes.Modifier",   
	Supprimer = "mrp_textes.Supprimer",  
	Staff     = "mrp_textes.Staff",      
	Interdits = "mrp_textes.Interdits",  
}

T.OUTIL = "mrp_textes"               
T.PRIV_POSER = "mrp_textes_poser"    
T.PRIV_STAFF = "mrp_textes_staff"    

T.LIGNES = 5           
T.CARACTERES = 40      
T.TAILLE_MIN, T.TAILLE_MAX, T.TAILLE_DEF = 10, 120, 40
T.UNITE = 0.4          
T.PORTEE = 250         
T.DECOLLE = 0.6        

T.Styles = {
	{ id = 1, nom = "Libre",    ultra = false, aide = "Les lettres seules, contournées" },
	{ id = 2, nom = "Néon",     ultra = true,  aide = "Lettres lumineuses, avec halo" },
	{ id = 3, nom = "Enseigne", ultra = false, aide = "Le texte sur une plaque" },
}

T.Effets = {
	[0] = { nom = "Aucun" },
	{ nom = "Arc-en-ciel" },
	{ nom = "Clignotement" },
	{ nom = "Pulsation" },
	{ nom = "Grésillement" },
}
T.NB_EFFETS = 4








T.Polices = {
	{ nom = "Moderne",          famille = "Sora Bold" },
	{ nom = "Arrondie",         famille = "Plus Jakarta Sans ExtraBold" },
	{ nom = "Sobre",            famille = "Inter" },
	{ nom = "Rétro",            famille = "Coolvetica" },
	{ nom = "Bande dessinée",   famille = "Akbar" },
	{ nom = "Affiche",          famille = "Impact" },
	{ nom = "Machine à écrire", famille = "Courier New", poids = 700 },
	{ nom = "Manuscrite",       famille = "Segoe Script", poids = 700 },
	{ nom = "Terminal",         famille = "Consolas", poids = 700 },
}

 
T.Nuancier = {
	Color(249, 247, 246), Color(15, 15, 20), Color(150, 150, 155), Color(245, 162, 125),
	Color(237, 107, 82),  Color(220, 35, 35), Color(140, 20, 45),  Color(250, 130, 20),
	Color(250, 215, 50),  Color(140, 220, 60), Color(30, 150, 75),  Color(30, 200, 200),
	Color(110, 180, 240), Color(25, 70, 180),  Color(130, 70, 200), Color(240, 110, 170),
}

function T.ContenuDefaut()
	return {
		st = 1, po = 1, fx = 0,
		fd = Color(15, 15, 20, 220),
		li = { { t = "Mon texte", s = T.TAILLE_DEF, c = Color(249, 247, 246, 255) } },
	}
end

 
 
 

 
 
 
 
 
 
function T.Placement(tr, yaw)
	if not tr or not tr.Hit then return nil, "Visez un mur ou le sol." end
	if tr.HitSky then return nil, "Pas dans le ciel." end
	if not tr.HitWorld then return nil, "Seulement sur un mur ou le sol de la ville." end

	local n = tr.HitNormal
	local ang

	if n.z > 0.7 then
		ang = Angle(0, (yaw or 0) - 90, 0)
	elseif n.z < -0.7 then
		return nil, "Pas au plafond."
	else
		ang = n:Angle()
		ang:RotateAroundAxis(ang:Up(), 90)
		ang:RotateAroundAxis(ang:Forward(), 90)
	end

	return tr.HitPos + n * T.DECOLLE, ang
end

 
 
 

T.MOTS_DEFAUT = table.concat({
	"nazi*", "hitler", "sieg heil", "heil", "kkk",
	"nègre*", "negre*", "negro*", "nigga*", "nigger*", "bougnoul*", "youpin*", "bicot*", "chinetoque*",
	"pédé*", "pede*", "pd", "tapette*", "tarlouze*", "gouine*", "faggot*",
	"enculé*", "encule*", "salope*", "pute*", "putain*", "connard*", "connasse*",
	"fdp", "ntm", "tg", "nique*", "niquer*", "batard*", "bâtard*", "bite*", "chatte*", "couille*",
	"porn*", "fuck*", "bitch*", "kys",
}, ", ")

local cacheListe, cacheSource

local function liste()
	local src = T.Texte and T.Texte("mots_interdits") or T.MOTS_DEFAUT
	if src == cacheSource and cacheListe then return cacheListe end

	cacheSource, cacheListe = src, {}
	for mot in string.gmatch(src, "[^,\n;]+") do
		mot = string.Trim(string.lower(mot))
		local prefixe = string.sub(mot, -1) == "*"
		if prefixe then mot = string.Trim(string.sub(mot, 1, -2)) end
		if mot ~= "" then cacheListe[#cacheListe + 1] = { mot = mot, prefixe = prefixe } end
	end

	return cacheListe
end

 
local function lettre(c)
	if c == "" then return false end
	return c:match("[%w]") ~= nil or c:byte() >= 128
end

 
 
local function abaisser(s)
	s = string.lower(s)
	return (string.gsub(s, "\195([\128-\158])", function(b)
		local n = string.byte(b)
		if n == 0x97 then return nil end  
		return "\195" .. string.char(n + 32)
	end))
end

 
 
local LEET = { ["0"] = "o", ["1"] = "i", ["3"] = "e", ["4"] = "a", ["5"] = "s", ["7"] = "t", ["@"] = "a", ["$"] = "s" }

 
local function separateur(c) return c ~= "" and c:match("[%s%.%-_%*,'/|+~]") ~= nil end

 
local function chercher(bas, masque)
	for _, m in ipairs(liste()) do
		local depart = 1
		while true do
			local a, b = string.find(bas, m.mot, depart, true)
			if not a then break end

			local avant = a > 1 and string.sub(bas, a - 1, a - 1) or ""
			local apres = string.sub(bas, b + 1, b + 1)
			local fin = b

			if m.prefixe then
				 
				while fin < #bas and lettre(string.sub(bas, fin + 1, fin + 1)) do fin = fin + 1 end
				apres = ""
			end

			if not lettre(avant) and not lettre(apres) then
				for i = a, fin do masque[i] = true end
			end

			depart = b + 1
		end
	end
end

 
 
local function chercherEspaces(bas, masque)
	local i, n = 1, #bas
	while i <= n do
		local run, j = {}, i
		while j <= n do
			local c = string.sub(bas, j, j)
			local isolee = lettre(c) and string.byte(c) < 128
				and (j == 1 or not lettre(string.sub(bas, j - 1, j - 1)))
				and not lettre(string.sub(bas, j + 1, j + 1))
			if not isolee then break end
			run[#run + 1] = j
			local k = j + 1
			while k <= n and k - j <= 3 and separateur(string.sub(bas, k, k)) do k = k + 1 end
			if k == j + 1 then break end  
			j = k
		end

		if #run >= 2 then
			local mot = {}
			for _, p in ipairs(run) do mot[#mot + 1] = string.sub(bas, p, p) end
			mot = table.concat(mot)
			for _, m in ipairs(liste()) do
				local cle = string.gsub(m.mot, "%s", "")
				if mot == cle or (m.prefixe and string.sub(mot, 1, #cle) == cle) then
					for _, p in ipairs(run) do masque[p] = true end
					break
				end
			end
			i = run[#run] + 1
		else
			i = i + 1
		end
	end
end

 
 
 
 
 
function T.Censurer(texte)
	if texte == "" then return texte end

	local bas = abaisser(texte)
	local leet = string.gsub(bas, "[013457@%$]", LEET)
	local masque = {}

	chercher(bas, masque)
	if leet ~= bas then chercher(leet, masque) end
	chercherEspaces(leet, masque)

	if not next(masque) then return texte end

	 
	 
	local out, i = {}, 1
	while i <= #texte do
		local c = texte:byte(i)
		local long = c >= 240 and 4 or c >= 224 and 3 or c >= 192 and 2 or 1
		out[#out + 1] = masque[i] and "#" or string.sub(texte, i, i + long - 1)
		i = i + long
	end

	return table.concat(out)
end

 
 
 
 
 
 
local PERMIS = {
	{ 0x20, 0x7E }, { 0xA0, 0xAC }, { 0xAE, 0x24F },
	{ 0x370, 0x3FF }, { 0x400, 0x4FF },
	{ 0x2010, 0x2027 }, { 0x2030, 0x205E }, { 0x20A0, 0x20BF },
	{ 0x2100, 0x214F }, { 0x2190, 0x22FF }, { 0x2460, 0x27BF },
}

local function permis(cp)
	for _, r in ipairs(PERMIS) do
		if cp >= r[1] and cp <= r[2] then return true end
	end
	return false
end

function T.Caracteres(texte)
	local out, i, n = {}, 1, #texte
	while i <= n do
		local c = string.byte(texte, i)
		local long, cp = 1, c
		if c >= 0xF0 and c <= 0xF4 then long, cp = 4, c - 0xF0
		elseif c >= 0xE0 then long, cp = 3, c - 0xE0
		elseif c >= 0xC2 and c < 0xE0 then long, cp = 2, c - 0xC0
		elseif c >= 0x80 then long, cp = 0, nil end  

		if long == 0 then
			i = i + 1
		else
			local ok = i + long - 1 <= n
			for k = 1, long - 1 do
				local b = ok and string.byte(texte, i + k)
				if not b or b < 0x80 or b > 0xBF then ok = false break end
				cp = cp * 64 + (b - 0x80)
			end
			if ok then
				 
				local minimum = long == 3 and 0x800 or long == 4 and 0x10000 or 0
				if cp >= minimum and permis(cp) then out[#out + 1] = string.sub(texte, i, i + long - 1) end
				i = i + long
			else
				i = i + 1
			end
		end
	end
	return table.concat(out)
end

 
 
 

local function octet(n) return math.Clamp(math.floor(tonumber(n) or 0), 0, 255) end

local function couleur(c, alphaMin)
	if not istable(c) then return Color(255, 255, 255, 255) end
	return Color(octet(c.r), octet(c.g), octet(c.b), math.max(alphaMin or 0, octet(c.a or 255)))
end

 
 
function T.Nettoyer(c)
	if not istable(c) then return nil end

	local out = {
		st = math.Clamp(math.floor(tonumber(c.st) or 1), 1, #T.Styles),
		po = math.Clamp(math.floor(tonumber(c.po) or 1), 1, #T.Polices),
		fx = math.Clamp(math.floor(tonumber(c.fx) or 0), 0, T.NB_EFFETS),
		fd = couleur(c.fd),
		li = {},
	}

	local lignes = istable(c.li) and c.li or {}
	local plein = false

	for i = 1, math.min(#lignes, T.LIGNES) do
		local l = lignes[i]
		if istable(l) then
			 
			local t = T.Caracteres(string.sub(tostring(l.t or ""), 1, T.CARACTERES * 8))
			t = MRP and MRP.CleanLine and MRP.CleanLine(t, T.CARACTERES) or string.sub(t, 1, T.CARACTERES)
			t = T.Censurer(t)
			if t ~= "" then plein = true end
			out.li[#out.li + 1] = {
				t = t,
				s = math.Clamp(math.floor(tonumber(l.s) or T.TAILLE_DEF), T.TAILLE_MIN, T.TAILLE_MAX),
				c = couleur(l.c, 40),
			}
		end
	end

	 
	while #out.li > 0 and out.li[#out.li].t == "" do out.li[#out.li] = nil end

	if not plein then return nil end
	return out
end

 
function T.DemandeUltra(c)
	return c.st == 2 or (c.fx or 0) ~= 0
end

 
 
 

function T.EcrireContenu(c)
	net.WriteUInt(c.st, 2)
	net.WriteUInt(c.po, 4)
	net.WriteUInt(c.fx, 3)
	net.WriteColor(c.fd, true)
	net.WriteUInt(#c.li, 3)
	for _, l in ipairs(c.li) do
		net.WriteString(l.t)
		net.WriteUInt(l.s, 7)
		net.WriteColor(l.c, true)
	end
end

function T.LireContenu()
	local c = { st = net.ReadUInt(2), po = net.ReadUInt(4), fx = net.ReadUInt(3), fd = net.ReadColor(true), li = {} }
	local n = math.min(net.ReadUInt(3), T.LIGNES)
	for i = 1, n do
		c.li[i] = { t = net.ReadString(), s = net.ReadUInt(7), c = net.ReadColor(true) }
	end
	return c
end

 
 
 

T.Reglages = {
	limite_autres = { defaut = 0,    min = 0,   max = 20,     label = "Textes pour les autres métiers",
		aide = "Pour un métier absent de la liste ci-dessus. 0 : ces métiers ne posent rien." },
	max_joueur    = { defaut = 1,    min = 1,   max = 20,     label = "Textes par joueur, au plus",
		aide = "Plafond pour tout le monde, Ultra compris, quel que soit le métier. Le staff n'est pas compté." },
	bonus_ultra   = { defaut = 0,    min = 0,   max = 10,     label = "Textes en plus pour les Ultra",
		aide = "S'ajoute à la limite du métier, sans dépasser le plafond par joueur." },
	prix          = { defaut = 100,  min = 0,   max = 100000, label = "Prix d'un texte ($)",
		aide = "Payé à la pose. 0 : gratuit. Modifier un texte posé est toujours gratuit." },
	max_serveur   = { defaut = 200,  min = 20,  max = 1000,   label = "Textes sur le serveur",
		aide = "Au-delà, plus personne ne pose avant qu'un texte parte. Les textes permanents du staff ne comptent pas." },
	distance      = { defaut = 1500, min = 400, max = 4000,   label = "Distance d'affichage",
		aide = "En unités (1500 ≈ 30 m). Au-delà, le texte s'efface en fondu." },
	deconnexion   = { defaut = 5,    min = 0,   max = 60,     label = "Minutes avant retrait à la déconnexion",
		aide = "Revenu à temps, le joueur retrouve ses textes. 0 : retirés tout de suite." },
}

 
T.LIMITES_DEFAUT = {
	{ key = "gun",              value = "1" },
	{ key = "employe_commerce", value = "1" },
	{ key = "cuisinier",        value = "1" },
	{ key = "mecano",           value = "1" },
	{ key = "depanneur",        value = "1" },
	{ key = "banquier",         value = "1" },
	{ key = "mayor",            value = "1" },
}

local function get(cle)
	return MRP and MRP.Settings and MRP.Settings.Get and MRP.Settings.Get("mrp_textes", cle)
end

function T.Num(cle)
	local def = T.Reglages[cle]
	local v = tonumber(get(cle))
	if not v or v ~= v then return def.defaut end
	return math.Clamp(v, def.min, def.max)
end

function T.Bool(cle, defaut)
	local v = get(cle)
	if v == nil then return defaut end
	return v == true
end

function T.Texte(cle)
	local v = get(cle)
	if not isstring(v) then return cle == "mots_interdits" and T.MOTS_DEFAUT or "" end
	return v
end

 
function T.LimiteMetier(commande)
	local liste = get("limites")
	if not istable(liste) then liste = T.LIMITES_DEFAUT end
	for _, row in ipairs(liste) do
		if row.key == commande then return math.Clamp(math.floor(tonumber(row.value) or 0), 0, 50) end
	end
	return T.Num("limite_autres")
end

function T.CommandeMetier(ply)
	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	return job and job.command or ""
end

 
function T.BonusUltra()
	return math.max(0, math.min(math.floor(T.Num("bonus_ultra")), math.floor(T.Num("max_joueur")) - 1))
end

 
function T.Limite(ply)
	local n = T.LimiteMetier(T.CommandeMetier(ply))
	if n > 0 and MRP and MRP.HasUltraAccess and MRP.HasUltraAccess(ply) then n = n + T.BonusUltra() end
	return math.min(n, math.floor(T.Num("max_joueur")))
end

function T.EstStaff(ply)
	if not IsValid(ply) then return false end
	if MRP and MRP.HasAccess then return MRP.HasAccess(ply, T.PRIV_STAFF) end
	return ply:IsAdmin()
end

function T.PeutUltra(ply)
	if not T.Bool("ultra_styles", true) then return true end
	if T.EstStaff(ply) then return true end
	return MRP and MRP.HasUltraAccess and MRP.HasUltraAccess(ply) or false
end

local declare = false

function T.DeclarerReglages()
	if declare or not (MRP and MRP.Settings and MRP.Settings.Register) then return end
	declare = true

	if MRP.RegisterPrivilege then
		MRP.RegisterPrivilege(T.PRIV_POSER, "user", "Textes : poser des textes avec l'outil (si le métier en a le droit)")
		MRP.RegisterPrivilege(T.PRIV_STAFF, "admin", "Textes : identifier, retirer, interdire, textes permanents")
	end

	MRP.Settings.Addon("mrp_textes", "Textes",
		"Les textes que les joueurs posent avec l'outil « Textes » du toolgun : enseignes, indications.", "edit")

	local function register(def) MRP.Settings.Register("mrp_textes", def) end
	local function nombre(cle)
		local d = T.Reglages[cle]
		register({ key = cle, type = "number", default = d.defaut, min = d.min, max = d.max, label = d.label, help = d.aide })
	end

	local function geste(action, confirmer)
		if not CLIENT then return nil end
		return function()
			local function envoyer()
				net.Start(T.Net.Staff)
					net.WriteUInt(action, 4)
					net.WriteString("")
				net.SendToServer()
			end
			if confirmer and MRP.Confirm then
				MRP.Confirm(confirmer[1], confirmer[2], envoyer, { danger = true })
			else
				envoyer()
			end
		end
	end

	if MRP.Settings.Section then
		MRP.Settings.Section("mrp_textes", "staff", "Gestes du staff", "Visez un texte, puis cliquez.")
	end

	register({ key = "identifier", type = "action", label = "Qui a posé le texte visé ?",
		help = "Auteur, métier, âge du texte.", button = "Identifier", icon = "search", variant = "secondary",
		onClick = geste(1) })
	register({ key = "retirer", type = "action", label = "Retirer le texte visé",
		button = "Retirer", icon = "trash", variant = "secondary", onClick = geste(2) })
	register({ key = "retirer_auteur", type = "action", label = "Retirer tous les textes de l'auteur du texte visé",
		button = "Tout son lot", icon = "trash", variant = "secondary", onClick = geste(3) })
	register({ key = "permanent", type = "action", label = "Rendre permanent / temporaire le texte visé",
		help = "Permanent : il reste après la déconnexion et le redémarrage, et ne compte dans aucune limite.",
		button = "Basculer", icon = "pin", variant = "secondary", onClick = geste(4) })
	register({ key = "interdire", type = "action", label = "Interdire de textes l'auteur du texte visé",
		help = "Ses textes partent et il ne peut plus en poser, même après reconnexion.",
		button = "Interdire", icon = "lock", variant = "danger", onClick = geste(5) })
	register({ key = "interdits", type = "action", label = "Joueurs interdits de textes",
		help = "La liste, pour rendre le droit à l'un d'eux.", button = "Voir la liste", icon = "users",
		variant = "secondary", onClick = geste(6) })
	register({ key = "tout", type = "action", label = "Retirer tous les textes des joueurs",
		help = "Les textes permanents du staff restent.", button = "Tout retirer", icon = "trash", variant = "danger",
		onClick = geste(7, { "Retirer tous les textes ?", "Tous les textes posés par les joueurs disparaissent. Les textes permanents restent." }) })

	if MRP.Settings.Section then
		MRP.Settings.Section("mrp_textes", "regles", "Qui pose quoi")
	end

	register({ key = "actif", type = "bool", default = true, label = "Pose de textes autorisée",
		help = "Coupé : l'outil ne pose plus rien. Les textes déjà posés restent." })

	nombre("max_joueur")

	register({
		key = "limites", type = "pairlist", default = T.LIMITES_DEFAUT,
		maxrows = 64, maxkey = 32, maxlen = 3, lowerkey = true,
		label = "Textes par métier",
		help = "Combien de textes chaque métier peut poser (0 : aucun), dans la limite du plafond par joueur. Un métier absent suit la ligne « autres métiers ». "
			.. "Qui a le droit d'utiliser l'outil se règle aussi par groupe dans XGUI (« " .. T.PRIV_POSER .. " »).",
		valuelabel = "Nombre",
		addlabel = "Ajouter un métier…",
		options = CLIENT and function()
			local out = {}
			for _, job in pairs(RPExtraTeams or {}) do
				if job.command then out[#out + 1] = { value = string.lower(job.command), label = job.name, suggest = "1" } end
			end
			table.SortByMember(out, "label", true)
			return out
		end or nil,
	})

	nombre("limite_autres")
	nombre("bonus_ultra")
	register({ key = "ultra_styles", type = "bool", default = true, label = "Néon et effets réservés aux Ultra",
		help = "Le style Néon et les effets animés (arc-en-ciel, clignotement…) ne sont proposés qu'aux Ultra." })
	nombre("prix")

	if MRP.Settings.Section then
		MRP.Settings.Section("mrp_textes", "serveur", "Serveur et modération")
	end

	nombre("max_serveur")
	nombre("distance")
	nombre("deconnexion")
	register({ key = "mots_interdits", type = "text", default = T.MOTS_DEFAUT, maxlen = 4000,
		label = "Mots interdits",
		help = "Séparés par des virgules, sans casse. Remplacés par des #. Un mot n'est pris qu'entier ; "
			.. "terminé par * il prend aussi ses suites (« pute* » prend « putes »)." })
end

