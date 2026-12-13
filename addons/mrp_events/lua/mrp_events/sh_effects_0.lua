-- oink.industries
-- lua source: addons/mrp_events/lua/mrp_events/sh_effects.lua


































MRP_Events = MRP_Events or {}

local CFG = MRP_Events.Config

MRP_Events.Effects = MRP_Events.Effects or {}
MRP_Events.EffectOrder = MRP_Events.EffectOrder or {}

 
 
 
 
 
 
function MRP_Events.RegisterEffect(def)
	if not istable(def) or not isstring(def.id) then return end

	if not MRP_Events.Effects[def.id] then
		MRP_Events.EffectOrder[#MRP_Events.EffectOrder + 1] = def.id
	end

	def.moments = def.moments or { spawn = true, take = true, expire = true }
	def.fields = def.fields or {}
	def.label = def.label or def.id
	def.icon = def.icon or "star"

	MRP_Events.Effects[def.id] = def
end

 
function MRP_Events.Effect(id)
	return isstring(id) and MRP_Events.Effects[id] or nil
end

 
function MRP_Events.EffectList()
	local out = {}

	for _, id in ipairs(MRP_Events.EffectOrder) do
		local def = MRP_Events.Effects[id]

		if def then out[#out + 1] = def end
	end

	return out
end

 
function MRP_Events.EffectsFor(moment)
	local out = {}

	for _, def in ipairs(MRP_Events.EffectList()) do
		if def.moments[moment] then out[#out + 1] = def end
	end

	return out
end

 
 
 

 
 
 
function MRP_Events.Audience(ctx, scope)
	if scope == "player" then
		return IsValid(ctx.player) and { ctx.player } or {}
	end

	return player.GetAll()
end

 
 
 
 
 
 
function MRP_Events.Format(text, ctx)
	if not isstring(text) then return "" end

	local player = IsValid(ctx.player) and ctx.player:Nick() or "Quelqu'un"
	local event = ctx.event and ctx.event.name or "Événement"
	local spot = ctx.spot and ctx.spot.grp or ""

	if spot == "" then spot = "quelque part" end

	 
	 
	text = string.gsub(text, "{joueur}", function() return player end)
	text = string.gsub(text, "{evenement}", function() return event end)
	text = string.gsub(text, "{événement}", function() return event end)
	text = string.gsub(text, "{lieu}", function() return spot end)

	return text
end

 
 
 
function MRP_Events.Scatter(pos, index)
	if index <= 1 then return pos + Vector(0, 0, 8) end

	local angle = (index - 1) * (360 / 8)
	local offset = Vector(math.cos(math.rad(angle)), math.sin(math.rad(angle)), 0) * 28

	return pos + offset + Vector(0, 0, 8)
end

 
 
 
 
 
 
 

local SCOPE = {
	{ id = "all", label = "Tout le serveur" },
	{ id = "player", label = "Le joueur qui l'emporte" },
}

local TONES = {
	{ id = "info", label = "Information" },
	{ id = "success", label = "Favorable" },
	{ id = "warning", label = "Avertissement" },
	{ id = "danger", label = "Danger" },
}

 
MRP_Events.RegisterEffect({
	id = "chat", label = "Message dans le chat", icon = "message",
	help = "Une ligne dans le chat. {joueur}, {evenement} et {lieu} sont " ..
		"remplacés au moment de l'envoi.",
	fields = {
		{ key = "text", type = "text", label = "Message", maxlen = CFG.MaxText,
			default = "Quelque chose vient d'apparaître.",
			placeholder = "Un coffre est apparu près de {lieu}" },
		{ key = "scope", type = "choice", label = "Destinataires",
			choices = SCOPE, default = "all" },
	},
})

 
MRP_Events.RegisterEffect({
	id = "notify", label = "Notification", icon = "bell",
	help = "La bannière de la charte, en haut à droite. Plus visible qu'une " ..
		"ligne de chat, et donc à réserver à ce qui mérite d'interrompre.",
	fields = {
		{ key = "text", type = "text", label = "Texte", maxlen = CFG.MaxText,
			default = "Un événement vient de commencer." },
		{ key = "tone", type = "choice", label = "Ton", choices = TONES,
			default = "info" },
		{ key = "scope", type = "choice", label = "Destinataires",
			choices = SCOPE, default = "all" },
	},
})

 
MRP_Events.RegisterEffect({
	id = "money", label = "Argent", icon = "wallet",
	help = "Versé au joueur qui l'emporte. Le montant est tiré entre les " ..
		"deux bornes ; les mettre à la même valeur donne une somme fixe.",
	moments = { take = true },
	fields = {
		{ key = "min", type = "number", label = "Montant minimum",
			min = 0, max = CFG.MaxMoney, default = 500, decimals = 0, suffix = " $" },
		{ key = "max", type = "number", label = "Montant maximum",
			min = 0, max = CFG.MaxMoney, default = 1500, decimals = 0, suffix = " $" },
	},
})

 
MRP_Events.RegisterEffect({
	id = "weapon", label = "Arme", icon = "shield",
	help = "Posée au sol à l'endroit de l'entité, ou donnée en main au " ..
		"joueur. Au sol, c'est une arme ramassable de DarkRP.",
	fields = {
		{ key = "class", type = "class", kind = "weapon", label = "Classe d'arme",
			default = "weapon_pistol", placeholder = "weapon_pistol" },
		{ key = "model", type = "model", label = "Modèle au sol",
			placeholder = "models/weapons/w_pistol.mdl" },
		{ key = "give", type = "bool", label = "Donner en main",
			help = "Décoché, l'arme est posée au sol et reste à ramasser.",
			default = false },
	},
})

 
MRP_Events.RegisterEffect({
	id = "entity", label = "Entité", icon = "home",
	help = "Une entité déclarée sur le serveur, posée à l'endroit de " ..
		"l'événement : imprimante, caisse, épave…",
	fields = {
		{ key = "class", type = "class", kind = "entity", label = "Classe",
			help = "Obligatoire, et vérifiée à l'enregistrement : une classe " ..
				"inconnue du serveur fait refuser l'effet plutôt que de le " ..
				"remplacer par autre chose.",
			placeholder = "money_printer" },
		{ key = "model", type = "model", label = "Modèle imposé",
			help = "Laissé vide, l'entité garde le sien." },
		{ key = "count", type = "number", label = "Nombre",
			min = 1, max = CFG.MaxCount, default = 1, decimals = 0 },
		{ key = "owner", type = "bool", label = "Appartient au joueur",
			help = "Coché, l'entité est mise au nom de celui qui l'emporte.",
			default = false },
	},
})

 
MRP_Events.RegisterEffect({
	id = "ammo", label = "Munitions", icon = "ammo",
	help = "Données directement au joueur, ou posées au sol en boîte.",
	fields = {
		{ key = "ammotype", type = "class", kind = "ammo", label = "Type de munition",
			default = "pistol", placeholder = "pistol, smg1, ar2…" },
		{ key = "amount", type = "number", label = "Quantité",
			min = 1, max = CFG.MaxAmount, default = 30, decimals = 0 },
		{ key = "give", type = "bool", label = "Donner directement",
			default = true },
	},
})

 
MRP_Events.RegisterEffect({
	id = "health", label = "Santé et armure", icon = "heart",
	help = "Rendues au joueur qui l'emporte. Une valeur négative retire : " ..
		"c'est ce qui rend un coffre piégé possible.",
	moments = { take = true },
	fields = {
		{ key = "health", type = "number", label = "Santé",
			min = -100, max = 100, default = 25, decimals = 0 },
		{ key = "armor", type = "number", label = "Armure",
			min = -100, max = 100, default = 0, decimals = 0 },
	},
})

 
MRP_Events.RegisterEffect({
	id = "sound", label = "Son", icon = "mic",
	help = "Joué à l'endroit de l'entité, ou dans l'oreille de tout le " ..
		"monde. Un chemin de son présent sur le serveur.",
	fields = {
		{ key = "path", type = "path", label = "Chemin du son",
			default = "items/ammocrate_open.wav",
			placeholder = "items/ammocrate_open.wav" },
		{ key = "scope", type = "choice", label = "Portée",
			choices = {
				{ id = "world", label = "À l'endroit de l'entité" },
				{ id = "all", label = "Pour tout le serveur" },
			}, default = "world" },
	},
})

 
 
 
 
 
 

function MRP_Events.Money(amount)
	return MRP.Money(math.floor(tonumber(amount) or 0))
end

function MRP_Events.Duration(seconds)
	return MRP.FormatDuration(math.max(0, math.floor(tonumber(seconds) or 0)))
end

