-- oink.industries
-- lua source: addons/mrp_weapons/lua/mrp_permaweapons/sh_settings.lua










MRP_Perma = MRP_Perma or {}

local P = MRP_Perma







P.ArmorMax = 200
P.ArmorTierMax = { light = 100, heavy = 200 }

local function get(key, fallback)
	local v = MRP.Settings and MRP.Settings.Get("mrp_permaweapons", key)
	if v == nil then return fallback end
	return v
end

 
 
 
 
 
 
function P.ArmorTiers()
	local out = {}

	for _, t in ipairs({
		{ id = "light", name = "Gilet léger", armor = "armor_light", price = "price_armor_light", a = 25, g = 0.75 },
		{ id = "heavy", name = "Gilet lourd", armor = "armor_heavy", price = "price_armor_heavy", a = 50, g = 1.5 },
	}) do
		local armor = math.Clamp(math.floor(tonumber(get(t.armor, t.a)) or 0), 0, P.ArmorTierMax[t.id] or P.ArmorMax)
		local price = math.floor((tonumber(get(t.price, t.g)) or 0) * 1000000 + 0.5)

		if armor > 0 and price > 0 then
			local base = price

			if MRP_Shop and MRP_Shop.GoldPrice then price = MRP_Shop.GoldPrice("armor", t.id, base) end

			if price then
				out[#out + 1] = { id = t.id, name = t.name, armor = armor, price = price, base = base }
			end
		end
	end

	table.sort(out, function(a, b) return a.armor < b.armor end)

	return out
end












P.DefaultBlockedJobs = "police, motard, acu, swat, commandantswat, chief"

local blockedCache = { raw = nil, set = {} }

 
function P.BlockedJobs()
	local raw = get("blocked_jobs", P.DefaultBlockedJobs)

	if not isstring(raw) then raw = "" end
	if blockedCache.raw == raw then return blockedCache.set end

	local set = {}

	for part in string.gmatch(raw, "[^,;]+") do
		local cmd = string.lower(string.Trim(part))

		if cmd ~= "" then set[cmd] = true end
	end

	blockedCache.raw, blockedCache.set = raw, set

	return set
end

 
function P.BlockCP()
	return get("blocked_cp", true) == true
end

 
function P.JobBlocked(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	if P.BlockCP() and ply.isCP and ply:isCP() then return true end

	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	if not job or not isstring(job.command) then return false end

	return P.BlockedJobs()[string.lower(job.command)] == true
end

 
 
function P.TeamBlocked(team)
	team = tonumber(team)
	if not team then return false end

	if P.BlockCP() and GAMEMODE and GAMEMODE.CivilProtection and GAMEMODE.CivilProtection[team] then return true end

	local job = RPExtraTeams and RPExtraTeams[team]
	if not job or not isstring(job.command) then return false end

	return P.BlockedJobs()[string.lower(job.command)] == true
end













P.OrgDefaults = { enabled = true, max = 1, age = 3, members = 3 }

 
function P.OrgEnabled()
	return get("org_enabled", P.OrgDefaults.enabled) == true
end

 
function P.OrgMax()
	return math.Clamp(math.floor(tonumber(get("org_max", P.OrgDefaults.max)) or 1), 1, 10)
end

 
function P.OrgMinAge()
	return math.Clamp(tonumber(get("org_min_age", P.OrgDefaults.age)) or 0, 0, 90)
end

 
function P.OrgMinMembers()
	return math.Clamp(math.floor(tonumber(get("org_min_members", P.OrgDefaults.members)) or 1), 1, 64)
end

if not MRP.Settings then return end

MRP.Settings.Addon("mrp_permaweapons", "Armes permanentes",
	"Les packs vendus sur la boutique, à qui ils appartiennent, le gilet à vie et les armes d'organisation.",
	"weapon")

MRP.Settings.Register("mrp_permaweapons", {
	key = "manage", type = "action",
	label = "Gestionnaire des armes permanentes",
	help = "Créer les packs (armes et accessoires figés), les attribuer à un "
		.. "SteamID ou les retirer, et relire le journal.",
	button = "Ouvrir le gestionnaire", icon = "weapon", variant = "primary",
	onClick = CLIENT and function() P.OpenAdmin() end or nil,
})

MRP.Settings.Register("mrp_permaweapons", {
	key = "tebex", type = "action",
	label = "Commandes Tebex",
	help = "Dans le paquet Tebex, commande serveur : "
		.. "mrp_perma_give {id} <pack>. Au remboursement ou à l'annulation : "
		.. "mrp_perma_take {id} <pack>. {id} est le SteamID64 ; cocher "
		.. "« exécuter même si le joueur est hors ligne ».",
	button = "Copier la commande d'attribution", icon = "edit", variant = "secondary",
	onClick = CLIENT and function()
		SetClipboardText("mrp_perma_give {id} <pack>")
		MRP.Notify("Commande copiée. Remplacez <pack> par l'identifiant du pack.", "success")
	end or nil,
})

MRP.Settings.Register("mrp_permaweapons", {
	key = "takeclass", type = "action",
	label = "Retirer une arme achetée en Gold",
	help = "Après un remboursement : l'arme achetée à l'armurier ou à la boutique quitte le compte, avec ses options "
		.. "(même geste que mrp_perma_takeclass). Les packs se retirent dans le gestionnaire.",
	button = "Choisir…", icon = "trash", variant = "danger",
	onClick = CLIENT and function()
		MRP.Prompt("Retirer une arme achetée", "SteamID ou SteamID64 du joueur", function(text)
			net.Start("mrp_perma.Purchases")
				MRP.Net.WriteString(text, 40)
			net.SendToServer()
		end, { placeholder = "STEAM_0:1:... ou 7656119...", confirmLabel = "Chercher" })
	end or nil,
})

if CLIENT then
	 
	net.Receive("mrp_perma.Purchases", function()
		local data = MRP.Net.ReadTable() or {}
		local list = istable(data.list) and data.list or {}

		if #list == 0 then return MRP.Notify("Ce joueur n'a acheté aucune arme en Gold.", "info") end

		local choices = {}

		for i, r in ipairs(list) do
			local w = weapons.GetStored(r.class)
			local name = w and isstring(w.PrintName) and w.PrintName ~= "" and string.sub(w.PrintName, 1, 1) ~= "#"
				and w.PrintName or r.class

			choices[i] = { label = ("%s - %d option(s), %s"):format(name, r.atts or 0, os.date("%d/%m/%Y", r.ts or 0)),
				icon = "weapon" }
		end

		MRP.Choose("Armes achetées en Gold", choices, function(index)
			local r = list[index]
			if not r then return end

			MRP.Confirm("Retirer cette arme ?",
				"L'arme et ses options quittent le compte, sans remboursement automatique.",
				function()
					net.Start("mrp_perma.RevokeClass")
						MRP.Net.WriteString(data.sid or "", 40)
						MRP.Net.WriteString(r.class, 64)
					net.SendToServer()
				end,
				{ confirmLabel = "Retirer", variant = "danger" })
		end)
	end)
end

MRP.Settings.Register("mrp_permaweapons", {
	key = "blocked_jobs", type = "jobs", default = P.DefaultBlockedJobs, maxlen = 240,
	label = "Métiers sans équipement à vie",
	help = "Dans ces métiers, les armes et le gilet à vie restent au vestiaire : ils ne sont pas "
		.. "donnés, et reviennent au changement de métier. Par défaut, toute la police.",
})

MRP.Settings.Register("mrp_permaweapons", {
	key = "blocked_cp", type = "bool", default = true,
	label = "Toujours pour les forces de l'ordre",
	help = "Coché : tout métier de police de DarkRP est concerné, même absent de la liste ci-dessus. "
		.. "Un métier de police ajouté plus tard est ainsi couvert sans retouche.",
})

MRP.Settings.Register("mrp_permaweapons", {
	key = "org_enabled", type = "bool", default = P.OrgDefaults.enabled,
	label = "Armes d'organisation en vente",
	help = "Les lignes à vie marquées « organisation » dans l'éditeur de l'armurier. Décoché : elles ne se "
		.. "vendent plus ; celles déjà achetées restent à leurs propriétaires, avec les mêmes règles.",
})

MRP.Settings.Register("mrp_permaweapons", {
	key = "org_max", type = "number", default = P.OrgDefaults.max, min = 1, max = 10, decimals = 0, step = 1,
	label = "Armes d'organisation portées à la fois",
	help = "Un membre qui en possède davantage choisit à l'armurier celle qui le suit. Une arme saisie "
		.. "garde sa place jusqu'à la réapparition.",
})

MRP.Settings.Register("mrp_permaweapons", {
	key = "org_min_age", type = "number", default = P.OrgDefaults.age, min = 0, max = 90, decimals = 0, step = 1,
	suffix = " j",
	label = "Ancienneté de l'organisation pour acheter",
	help = "En jours depuis sa fondation. Contre l'organisation fondée le jour même pour payer moins cher. 0 : aucune.",
})

MRP.Settings.Register("mrp_permaweapons", {
	key = "org_min_members", type = "number", default = P.OrgDefaults.members, min = 1, max = 64, decimals = 0,
	step = 1,
	label = "Effectif minimum pour acheter",
	help = "Membres de l'organisation, connectés ou non. 1 : aucun minimum.",
})

MRP.Settings.Register("mrp_permaweapons", {
	key = "armor_light", type = "number", default = 25, min = 0, max = 100, decimals = 0, step = 5,
	label = "Gilet léger à vie : armure",
	help = "L'armure rendue à chaque apparition. 100 au plus. 0 : ce gilet n'est pas vendu.",
})

MRP.Settings.Register("mrp_permaweapons", {
	key = "price_armor_light", type = "number", default = 0.75, min = 0, max = 100, decimals = 4, step = 0.1,
	suffix = " G",
	label = "Gilet léger à vie : prix",
	help = "En Gold, dans la boutique en jeu (Armes). 0 : pas vendu.",
})

MRP.Settings.Register("mrp_permaweapons", {
	key = "armor_heavy", type = "number", default = 50, min = 0, max = 200, decimals = 0, step = 5,
	label = "Gilet lourd à vie : armure",
	help = "L'armure rendue à chaque apparition. 200 au plus. 0 : ce gilet n'est pas vendu.",
})

MRP.Settings.Register("mrp_permaweapons", {
	key = "price_armor_heavy", type = "number", default = 1.5, min = 0, max = 100, decimals = 4, step = 0.1,
	suffix = " G",
	label = "Gilet lourd à vie : prix",
	help = "En Gold. Qui a déjà le gilet léger ne paie que la différence.",
})

