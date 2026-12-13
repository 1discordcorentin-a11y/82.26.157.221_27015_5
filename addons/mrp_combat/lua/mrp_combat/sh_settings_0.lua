-- oink.industries
-- lua source: addons/mrp_combat/lua/mrp_combat/sh_settings.lua









local M = MRP_Combat
local ID = M.SettingsID

MRP.Settings.Addon(ID, "Combat", "Combat à mains nues : coups, jauge, suplex, vue", "target")
MRP.RegisterPrivilege(M.Privilege, "superadmin", "Combat : se donner les poings, remplir sa jauge, poser un adversaire d'entraînement, offrir ou retirer un finisher")

local function reg(def) MRP.Settings.Register(ID, def) end

 
 
 

local function staff(word)
	net.Start("mrp_combat.Staff")
		MRP.Net.WriteString(word, 16)
	net.SendToServer()
end

reg({ key = "act_give", type = "action",
	label = "Prendre les poings",
	help = "Les met en main tout de suite. Clic gauche : jab, double clic : crochet ou uppercut, clic droit tenu : garde, {touche:+reload} : low kicks, {touche:@combat_suplex} (jauge pleine) : suplex. {touche:+use} reste à la présentation.",
	button = "Prendre", icon = "plus", variant = "primary",
	onClick = CLIENT and function() staff("donner") end or nil })

reg({ key = "act_fill", type = "action",
	label = "Remplir ma jauge",
	help = "Pour essayer le suplex sans avoir à frapper : face à un adversaire, appuyez ensuite sur {touche:@combat_suplex} (touche réglable dans la fenêtre Touches).",
	button = "Remplir", icon = "plus", variant = "secondary",
	onClick = CLIENT and function() staff("remplir") end or nil })

reg({ key = "act_dummy", type = "action",
	label = "Poser un adversaire d'entraînement",
	help = "Un bot apparaît devant vous, vous fait face et encaisse (réactions, jambe touchée, suplex). Il reste à sa place, lève parfois sa garde, et réapparaît s'il tombe.",
	button = "Poser ici", icon = "plus", variant = "secondary",
	onClick = CLIENT and function() staff("sac") end or nil })





local function grantFlow(grant)
	local players = {}

	for _, p in ipairs(player.GetHumans()) do
		players[#players + 1] = { label = MRP.NomStaff(p), data = p }
	end

	if #players == 0 then return MRP.Notify("Aucun joueur connecté.", "warning", 3) end

	MRP.Choose(grant and "Offrir un finisher à…" or "Retirer un finisher à…", players, function(_, _, target)
		if not IsValid(target) then return end

		local supers = { { label = grant and "Tous les finishers payants" or "Tous ses finishers", data = 0 } }

		for _, sp in ipairs(M.Supers) do
			if not M.FreeSuper(sp) then
				local tier = M.TierById[M.TierOf(sp)]
				supers[#supers + 1] = { label = ("%s - %s"):format(sp.name, tier and tier.name or "?"), data = sp.index }
			end
		end

		MRP.Choose(grant and ("Offrir à %s"):format(MRP.NomStaff(target)) or ("Retirer à %s"):format(MRP.NomStaff(target)), supers, function(_, _, index)
			net.Start("mrp_combat.Grant")
				net.WriteEntity(target)
				net.WriteUInt(index, 5)
				net.WriteBool(grant)
			net.SendToServer()
		end)
	end)
end

reg({ key = "act_grant", type = "action",
	label = "Offrir un finisher à un joueur",
	help = "Les finishers payants (élite : ground and pound) s'achètent (argent ou Gold) ; offert ici, il est au compte du joueur, sur tous ses personnages.",
	button = "Offrir", icon = "plus", variant = "secondary",
	onClick = CLIENT and function() grantFlow(true) end or nil })

reg({ key = "act_revoke", type = "action",
	label = "Retirer un finisher à un joueur",
	help = "Retire un finisher acheté ou offert. S'il l'avait équipé, il retombe sur le suplex.",
	button = "Retirer", icon = "trash", variant = "danger",
	onClick = CLIENT and function() grantFlow(false) end or nil })

reg({ key = "act_undummy", type = "action",
	label = "Retirer les adversaires d'entraînement",
	help = "Tous les bots posés par ce bouton quittent le serveur.",
	button = "Retirer", icon = "trash", variant = "danger",
	onClick = CLIENT and function() staff("retirer") end or nil })

 
 
 

reg({ key = "enabled", type = "bool", default = M.BOOL.enabled,
	label = "Combat à mains nues actif",
	help = "Coupé : les poings sont retirés à tout le monde et plus personne ne les reçoit." })

reg({ key = "spawn", type = "bool", default = M.BOOL.spawn,
	label = "Donner les poings à chaque apparition",
	help = "Sinon, seul le staff les prend (bouton ci-dessus) ou un métier qui les fournit." })

reg({ key = "tp", type = "bool", default = M.BOOL.tp,
	label = "Vue à la troisième personne, poings en main",
	help = "Caméra au-dessus de l'épaule pour voir les coups. Chaque joueur peut revenir à la première personne (fenêtre Touches, section Combat). Le suplex se regarde toujours de l'extérieur." })

reg({ key = "staff_free", type = "bool", default = M.BOOL.staff_free,
	label = "Le staff a tous les finishers",
	help = "Pour essayer les finishers payants sans les acheter (privilège mrp_combat_admin)." })

reg({ key = "vehicles", type = "bool", default = M.BOOL.vehicles,
	label = "Les coups abîment les véhicules",
	help = "Coupé : un coup de poing ou de pied sur une voiture, ses roues ou ses sièges ne fait rien (pas de pneu crevé, pas de carrosserie abîmée)." })

reg({ key = "counter", type = "bool", default = M.BOOL.counter,
	label = "Contre parfait",
	help = "Double clic droit juste avant le coup adverse : le coup ne porte pas et l'attaquant est sonné. Le contre n'inflige aucun dégât ; raté, il laisse la garde ouverte." })

reg({ key = "dummy_hits", type = "bool", default = M.BOOL.dummy_hits,
	label = "L'adversaire d'entraînement riposte",
	help = "Un coup au hasard toutes les deux secondes environ, quand on est à sa portée." })

 
 
 







do
	local function depart(ids, colonnes, extra)
		local out = {}
		for _, id in ipairs(ids) do
			local row = { key = id }
			for _, c in ipairs(colonnes) do
				local def = M.NumDef[c[2]:format(id)]
				row[c[1]] = def and def.default or 0
			end
			if extra then extra(row, id) end
			out[#out + 1] = row
		end
		return out
	end

	local function migrer(ids, colonnes, extra)
		return function(ancien)
			local out = depart(ids, colonnes, extra)
			for _, row in ipairs(out) do
				for _, c in ipairs(colonnes) do
					local v = M.NumDef[c[2]:format(row.key)] and tonumber(ancien(c[2]:format(row.key)))
					if v then row[c[1]] = v end
				end
			end
			return out
		end
	end

	local finisherIds = {}
	for _, sp in ipairs(M.Supers) do finisherIds[#finisherIds + 1] = sp.id end
	local function palier(row, id) row.palier = M.SuperById[id] and M.SuperById[id].tier or "base" end

	local nomCoup = {}
	for _, mv in ipairs(M.Moves) do nomCoup[mv.id] = mv.name end

	reg({
		key = "coups", type = "rows", depart = true, maxrows = #M.ListeCoups, maxkey = 16,
		default = depart(M.ListeCoups, M.ColonnesCoups),
		label = "Coups",
		help = "Une ligne par coup. Dégâts : tirés au hasard entre le minimum et le maximum (égaux : fixes ; à pleine "
			.. "charge pour le crochet chargé et le front kick). Portée en unités, délai avant le coup suivant en "
			.. "secondes, jauge gagnée par coup touché en %. Prix : seulement pour les coups vendus au personnage "
			.. "(low kick, crochet chargé, front kick, drop kick aérien ; 0 : pas en vente). Le drop kick aérien n'a "
			.. "ni portée ni gain : il part en l'air et coûte de la jauge (réglage plus bas).",
		options = function()
			local out = {}
			for _, id in ipairs(M.ListeCoups) do out[#out + 1] = { value = id, label = nomCoup[id] or id } end
			return out
		end,
		columns = {
			{ key = "degats_min", label = "Dégâts min", type = "number", min = 0, max = 200, decimals = 0, default = 10 },
			{ key = "degats", label = "Dégâts max", type = "number", min = 0, max = 200, decimals = 0, default = 10 },
			{ key = "portee", label = "Portée", type = "number", min = 0, max = 90, decimals = 0, default = 30 },
			{ key = "delai", label = "Délai (s)", type = "number", min = 0.15, max = 5, decimals = 2, default = 0.6 },
			{ key = "gain", label = "Jauge (%)", type = "number", min = 0, max = 100, decimals = 0, default = 10 },
			{ key = "prix", label = "Prix ($)", type = "number", min = 0, max = 1000000, decimals = 0, default = 0 },
		},
		migrer = migrer(M.ListeCoups, M.ColonnesCoups),
	})

	reg({
		key = "finishers", type = "rows", depart = true, maxrows = #M.Supers, maxkey = 16,
		default = depart(finisherIds, M.ColonnesFinishers, palier),
		label = "Finishers",
		help = "Une ligne par finisher : dégâts (au hasard entre le minimum et le maximum), coût en jauge, et palier de "
			.. "la boutique (Offert : à tous ; les autres s'achètent une fois, aux prix des paliers plus bas).",
		options = function()
			local out = {}
			for _, sp in ipairs(M.Supers) do out[#out + 1] = { value = sp.id, label = sp.name } end
			return out
		end,
		columns = {
			{ key = "degats_min", label = "Dégâts min", type = "number", min = 0, max = 200, decimals = 0, default = 20 },
			{ key = "degats", label = "Dégâts max", type = "number", min = 0, max = 200, decimals = 0, default = 20 },
			{ key = "cout", label = "Jauge (%)", type = "number", min = 10, max = 100, decimals = 0, default = 100 },
			{ key = "palier", label = "Palier", type = "choice", default = "base", choices = function()
				local out = {}
				for _, t in ipairs(M.Tiers) do out[#out + 1] = { value = t.id, label = t.name } end
				return out
			end },
		},
		migrer = migrer(finisherIds, M.ColonnesFinishers, palier),
	})
end

for _, d in ipairs(M.NUM) do
	if not M.EnListe[d[1]] then
		reg({
			key = d[1], type = "number", default = d[2], min = d[3], max = d[4],
			label = d[5], help = d[6], decimals = d[7],
		})
	end
end

if SERVER then
	hook.Add("MRP.SettingChanged", "MRP_Combat.Settings", function(addon, key)
		if addon == ID and key == "enabled" then M.ApplyEnabled() end
	end)
end

