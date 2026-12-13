-- oink.industries
-- lua source: addons/mrp_quests/lua/mrp_quests/sh_rewards.lua






















MRP_Quests = MRP_Quests or {}

local CFG = MRP_Quests.Config

MRP_Quests.RewardTypes = {}
MRP_Quests.RewardOrder = {}

 
 
 
 
 
 
 
local function rtype(id, def)
	def.id = id

	if not MRP_Quests.RewardTypes[id] then
		MRP_Quests.RewardOrder[#MRP_Quests.RewardOrder + 1] = id
	end

	MRP_Quests.RewardTypes[id] = def
end

MRP_Quests.RewardType = rtype

rtype("bank", {
	label = "Argent en banque", icon = "bank", streak = true,
	amount = { label = "Montant", min = 1, max = CFG.MaxMoney, suffix = " $" },
	text = function(x) return MRP.Money and MRP.Money(x.n) .. " en banque" or (x.n .. " $ en banque") end,
})

 
 
 
 
 
 
rtype("gangvault", {
	label = "Coffre de l'organisation", icon = "bank", streak = false, gang = true,
	hint = ("Versé au coffre de l'organisation du joueur quand la quête est rendue, dans la limite du " ..
		"plafond du coffre et de %s $ par jour et par organisation. Un joueur qui n'est plus membre actif " ..
		"(sans organisation, ou en uniforme) ne verse rien ; une quête qui paie le coffre n'est proposée " ..
		"qu'aux membres."):format(CFG.CycleVaultCap),
	amount = { label = "Montant", min = 1, max = CFG.MaxVault, suffix = " $" },
	text = function(x)
		return (MRP.Money and MRP.Money(x.n) or (x.n .. " $")) .. " au coffre de l'organisation"
	end,
})

rtype("jobxp", {
	label = "XP de métier", icon = "license", streak = true,
	value = { label = "Métier", choices = {
		{ value = "miner", label = "Mineur (XP de mine)" },
		{ value = "datacenter", label = "Datacenter (XP de l'IA)" },
		{ value = "rank", label = "Grade (secondes de service)" },
	} },
	amount = { label = "Quantité", min = 1, max = CFG.MaxXP },
	text = function(x)
		if x.v == "rank" then return MRP.Number(x.n) .. " s de service" end
		return MRP.Number(x.n) .. " XP de métier"
	end,
})

rtype("pass", {
	label = "Points du Pass", icon = "sparkle", streak = false,
	amount = { label = "Points", min = 1, max = 5000 },
	text = function(x) return MRP.Number(x.n) .. " points de Pass" end,
})

rtype("voucher", {
	label = "Bon de boutique", icon = "gold", streak = false,
	value = { label = "Bon", choices = {
		{ value = "skin", label = "Skin d'arme au choix" },
		{ value = "half", label = "Article à 0,5 G au choix" },
	} },
	amount = { label = "Nombre", min = 1, max = 3 },
	text = function(x) return (x.n > 1 and (x.n .. " bons") or "1 bon") .. " de boutique" end,
})

rtype("accessory", {
	label = "Accessoire", icon = "hat", streak = false,
	value = { label = "Accessoire", options = "accessory" },
	text = function() return "un accessoire" end,
})

rtype("dance", {
	label = "Danse ou émote", icon = "smiley", streak = false,
	value = { label = "Danse", options = "dance" },
	text = function() return "une danse" end,
})

rtype("weaponskin", {
	label = "Skin d'arme", icon = "weapon", streak = false,
	value = { label = "Skin (identifiant)", placeholder = "ex. skin_camo_desert" },
	text = function() return "un skin d'arme" end,
})

rtype("tattoo", {
	label = "Motif de tatouage", icon = "palette", streak = false,
	value = { label = "Motif", options = "tattoo" },
	text = function() return "un motif de tatouage" end,
})

rtype("title", {
	label = "Titre", icon = "star", streak = false,
	value = { label = "Titre affiché", placeholder = "Bûcheron confirmé", max = CFG.MaxTitleLen },
	text = function(x) return "le titre « " .. tostring(x.v) .. " »" end,
})

rtype("boost", {
	label = "Bonus temporaire", icon = "clock", streak = false,
	value = { label = "Sur", choices = {
		{ value = "xp", label = "Expérience gagnée" },
		{ value = "salary", label = "Salaire" },
	} },
	amount = { label = "Bonus", min = 1, max = CFG.MaxBoostPct, suffix = " %" },
	minutes = { label = "Durée", min = 5, max = CFG.MaxBoostMinutes, suffix = " min" },
	text = function(x)
		return ("+%d %% %s pendant %d min"):format(x.n, x.v == "salary" and "de salaire" or "d'XP", x.d)
	end,
})

rtype("unlock", {
	label = "Accès débloqué", icon = "unlock", streak = false,
	hint = "Ce que la quête débloque devient INACCESSIBLE à qui ne l'a pas terminée : " ..
		"un métier ne se prend plus, un véhicule ne s'achète plus à la concession.",
	value = { label = "Accès", options = "unlock" },
	text = function(x) return "un accès : " .. MRP_Quests.UnlockLabel(x.v) end,
})

 
 
 
 
 
 
 

MRP_Quests.UnlockKinds = {
	job = "Métier",
	vehicle = "Véhicule",
}

function MRP_Quests.UnlockLabel(key)
	key = tostring(key or "")

	local kind, what = string.match(key, "^(%w+):(.+)$")

	if not kind then return key end

	if kind == "job" then
		for _, team in pairs(RPExtraTeams or {}) do
			if team.command == what then return "métier " .. team.name end
		end
	end

	return string.lower(MRP_Quests.UnlockKinds[kind] or kind) .. " " .. what
end

 
 
 

local function cleanKey(v, max)
	v = string.lower(string.Trim(tostring(v or "")))
	v = string.gsub(v, "[^%w_%-%.:]", "")

	return string.sub(v, 1, max or 64)
end

 
 
function MRP_Quests.CleanExtra(raw)
	if not istable(raw) then return nil end

	local def = MRP_Quests.RewardTypes[raw.t]

	if not def then return nil end

	local out = { t = def.id }

	if def.value then
		if def.id == "title" then
			out.v = MRP.CleanLine(tostring(raw.v or ""), CFG.MaxTitleLen)
		else
			out.v = cleanKey(raw.v)
		end

		if out.v == "" then return nil end

		if def.value.choices then
			local ok = false

			for _, c in ipairs(def.value.choices) do
				if c.value == out.v then ok = true break end
			end

			if not ok then return nil end
		end

		if def.id == "unlock" and not string.match(out.v, "^%w+:.+$") then return nil end
	end

	if def.amount then
		out.n = MRP_Quests.Int(raw.n, def.amount.min, def.amount.max, def.amount.min)
	end

	if def.minutes then
		out.d = MRP_Quests.Int(raw.d, def.minutes.min, def.minutes.max, def.minutes.min)
	end

	return out
end

 
function MRP_Quests.ExtraText(x)
	local def = istable(x) and MRP_Quests.RewardTypes[x.t]

	if not def then return "" end

	local ok, txt = pcall(def.text, x)

	return ok and tostring(txt) or def.label
end

