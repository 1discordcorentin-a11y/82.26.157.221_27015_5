-- oink.industries
-- lua source: addons/mrp_keypad/lua/mrp_keypad/sh_textes.lua



















MRP_Keypad.Textes = {
	title = "Clavier",
	granted = "Accès autorisé",
	denied = "Accès refusé",
	awaiting = "En attente",
	undone_keypad = "Clavier retiré",
	tool_name = "Clavier à code",
	tool_usage = "Cet outil crée une porte qui s'efface et la relie à un clavier.\n" ..
		"1. Cliquez sur un prop pour désigner la porte.\n" ..
		"2. Cliquez ailleurs pour poser le clavier.\n" ..
		"3. Appuyez sur {touche:gm_showteam} face au clavier pour le régler.",
	tool_desc = "Une porte qui s'efface et son clavier, posés d'un seul outil.",
	hold_length = "Durée d'ouverture",
	start_faded = "Porte effacée au repos",
	start_faded_help = "La porte est ouverte par défaut, et le clavier la referme.",
	toggle = "Bascule",
	toggle_help = "Un accès ouvre, le suivant referme.",
	auth_cansettings = "Les personnes autorisées peuvent régler",
	auth_cansettings_help = "Elles changent le code, la durée et la liste.",
	tooltip = "Changez le code par défaut !",
	hide_passcode = "Masquer le code",
	hide_passcode_help = "Le code tapé s'affiche en points.",
	fading_material_help = "L'aspect de la porte quand elle s'efface.",
	access_code = "Code d'accès",
	["4digit_passcode"] = "4 chiffres au plus",
	max_4digit = "Le code fait 4 chiffres au plus.",
	triggered_alarm = "Quelqu'un a déclenché l'alarme de votre clavier !",
	cannot_afford = "Vous n'avez pas de quoi payer cette amélioration.",
	purchased_upgrade = "Amélioration du clavier achetée pour %s $.",
	auth_list = "Personnes autorisées",
	no_entries = "Personne pour l'instant.",
	auth_party = "Membres de mon groupe",
	auth_gang = "Membres de mon gang",
	auth_faction = "Membres de ma faction",
	auth_fpp_buddy = "Mes amis (FPP)",
	upgrades = "Améliorations",
	modes = "Mode d'ouverture",
	exploit_attempt = "Clavier : tentative de manipulation des données",
	insufficient_rank = "Votre rang ne permet pas cette amélioration.",
	access_granted = "Accès autorisé",
	access_denied = "Accès refusé",
	log_granted = "{1} a ouvert {2}.",
	log_denied = "{1} n'a pas réussi à ouvrir {2}.",
	select_option = "Choisir",
	players = "Joueurs",
	darkrp_jobs = "Métiers",
	cracking = "Décodage",
	keycard_busy = "Le lecteur de carte est occupé.",
	add_perma = "Rendre ce clavier permanent",
	remove_perma = "Retirer des claviers permanents",
	updated_permalist = "Liste des claviers permanents mise à jour.",
	code = "Code : ",
	timer = "Durée : ",
	inverted = "Inversé : ",
}

 
MRP_Keypad.Ameliorations = {
	shock = { nom = "Décharge", aide = "Électrocute qui se trompe de code." },
	alarm = { nom = "Alarme", aide = "Sonne et vous prévient quand on force le clavier." },
	emp = { nom = "Protection IEM", aide = "Résiste aux grenades IEM." },
	armor = { nom = "Blindage", aide = "Le clavier encaisse trois fois mieux les coups." },
}

 
 
 
 
function MRP_Keypad.PoserTextes()
	if not (slib and slib.setLang and sKeypad and sKeypad.config) then return end

	MRP_Keypad.PoserReglages()

	for cle, texte in pairs(MRP_Keypad.Textes) do
		 
		 
		if CLIENT and string.find(texte, "{touche:", 1, true) then
			texte = (MRP and MRP.Keys and MRP.Keys.Fill) and MRP.Keys.Fill(texte)
				or string.gsub(texte, "{touche:gm_showteam}", "F2")
		end
		slib.setLang("skeypad", "fr", cle, texte)
	end

	sKeypad.config.Language = "fr"
	sKeypad.config.Prefix = ""

	if CLIENT and language and language.Add then
		language.Add("undone_s_keypad", MRP_Keypad.Textes.undone_keypad)
		language.Add("tool.skeypad.name", MRP_Keypad.Textes.tool_name)
		language.Add("tool.skeypad.desc", MRP_Keypad.Textes.tool_desc)
		language.Add("tool.skeypad.0", MRP_Keypad.Textes.tooltip)
	end
end

 
 
 
 
 
 
 
 

MRP_Keypad.PRIV_METIERS = "mrp_keypad_metiers"










MRP_Keypad.Tiers = MRP_Keypad.Tiers or {}

local function releverTiers()
	local ups = sKeypad and sKeypad.config and sKeypad.config.Upgrades
	if not istable(ups) then return end

	for cle, u in pairs(ups) do
		if MRP_Keypad.Tiers[cle] == nil and istable(u) then
			MRP_Keypad.Tiers[cle] = { prix = tonumber(u.price) or -1, ordre = tonumber(u.sortOrder) or 99 }
		end
	end
end

 
local function clesTiers()
	local out = {}
	for cle in pairs(MRP_Keypad.Tiers) do out[#out + 1] = cle end
	table.sort(out, function(a, b)
		local oa, ob = MRP_Keypad.Tiers[a].ordre, MRP_Keypad.Tiers[b].ordre
		if oa ~= ob then return oa < ob end
		return a < b
	end)
	return out
end

 
function MRP_Keypad.PeutMetiers(ply)
	if not IsValid(ply) then return false end
	if MRP and MRP.HasAccess then return MRP.HasAccess(ply, MRP_Keypad.PRIV_METIERS) end

	return ply:IsSuperAdmin()
end

 
 
 
function MRP_Keypad.AppliquerPrix()
	local ups = sKeypad and sKeypad.config and sKeypad.config.Upgrades
	if not (istable(ups) and MRP and MRP.Settings) then return end

	releverTiers()

	local lignes = {}
	local rows = MRP.Settings.Get("mrp_keypad", "ameliorations")

	for _, r in ipairs(istable(rows) and rows or {}) do
		if istable(r) and isstring(r.key) then lignes[r.key] = r end
	end

	for cle, u in pairs(ups) do
		if istable(u) then
			local r = lignes[cle]

			if r then
				u.price = r.actif == false and -1 or math.floor(math.Clamp(tonumber(r.prix) or 0, 0, 1000000))
			elseif MRP_Keypad.Tiers[cle] then
				u.price = MRP_Keypad.Tiers[cle].prix
			end
		end
	end
end

 
function MRP_Keypad.PoserReglages()
	if not (MRP and MRP.Settings and MRP.Settings.Register) then return end

	local S = MRP.Settings

	if MRP.RegisterPrivilege then
		MRP.RegisterPrivilege(MRP_Keypad.PRIV_METIERS, "superadmin", "Clavier : ouvrir un clavier à des métiers entiers")
	end

	S.Addon("mrp_keypad", "Claviers", "Prix des améliorations, dans la fenêtre de réglage du clavier.", "key")

	releverTiers()

	local depart, aides = {}, {}

	for _, cle in ipairs(clesTiers()) do
		local t = MRP_Keypad.Tiers[cle]
		local a = MRP_Keypad.Ameliorations[cle]

		depart[#depart + 1] = { key = cle, actif = t.prix > -1, prix = math.max(0, math.floor(t.prix)) }
		if a then
			local aide = string.gsub(a.aide, "^É", "é")
			aides[#aides + 1] = a.nom .. " : " .. string.lower(string.sub(aide, 1, 1)) .. string.sub(aide, 2)
		end
	end

	S.Register("mrp_keypad", {
		key = "ameliorations", type = "rows", default = depart, depart = true, maxrows = 16, maxkey = 32,
		label = "Améliorations du clavier",
		help = table.concat(aides, " ") .. " Prix en $, payé une fois par clavier. Décochée, l'amélioration n'est plus "
			.. "proposée. Une amélioration absente de la liste garde le prix de sKeypad.",
		addlabel = "Choisir une amélioration…",
		options = CLIENT and function()
			local out = {}
			for _, cle in ipairs(clesTiers()) do
				local a = MRP_Keypad.Ameliorations[cle]
				out[#out + 1] = { value = cle, label = a and a.nom or cle }
			end
			return out
		end or nil,
		columns = {
			{ key = "actif", label = "Proposée", type = "bool", default = true },
			{ key = "prix", label = "Prix", type = "number", min = 0, max = 1000000, decimals = 0, default = 0, suffix = " $" },
		},
		 
		 
		migrer = function(ancien)
			local out, vu = {}, false

			for _, r in ipairs(depart) do
				local v = tonumber(ancien("prix_" .. r.key))

				if v ~= nil then
					vu = true
					out[#out + 1] = { key = r.key, actif = v > -1, prix = v > -1 and math.floor(v) or r.prix }
				else
					out[#out + 1] = { key = r.key, actif = r.actif, prix = r.prix }
				end
			end

			return vu and out or nil
		end,
	})

	S.Register("mrp_keypad", {
		key = "copro_passent", type = "bool", default = true,
		label = "Les copropriétaires passent",
		help = "Un clavier posé dans une propriété laisse passer tous ceux qui en ont les clés (propriétaire et "
			.. "copropriétaires), sans les ajouter un par un à sa liste. Valable en mode empreinte et carte ; "
			.. "en mode code, il faut toujours taper le code.",
	})

	if not MRP_Keypad.ReglagesPoses then
		MRP_Keypad.ReglagesPoses = true
		hook.Add("MRP.SettingChanged", "MRP_Keypad.Prix", function(addon)
			if addon == "mrp_keypad" then MRP_Keypad.AppliquerPrix() end
		end)
	end

	MRP_Keypad.AppliquerPrix()
end

 
if MRP and MRP.Settings and sKeypad then MRP_Keypad.PoserReglages() end

