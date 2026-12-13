-- oink.industries
-- lua source: addons/mrp_heist/lua/mrp_holdup/sh_settings.lua
















MRP_Holdup = MRP_Holdup or {}

MRP.Settings.Addon("mrp_holdup", "Braquage",
	"Mettre quelqu'un en joue, le désarmer et le faire taire, le temps du braquage.", "lock")

local function reg(def) MRP.Settings.Register("mrp_holdup", def) end

 
 
 

reg({ key = "enabled", type = "bool", default = true,
	label = "Activer le braquage",
	help = "Décoché, plus aucun braquage ne s'ouvre et ceux en cours sont fermés : les armes confisquées sont rendues." })

reg({ key = "rules", type = "action",
	label = "Armes et moyens de communication",
	help = "Ce qui permet de braquer, ce qui est confisqué, et ce qui coupe les communications.",
	button = "Ouvrir l'éditeur", icon = "edit", variant = "primary",
	onClick = CLIENT and function() MRP_Holdup.OpenRules() end or nil })

reg({ key = "release", type = "action",
	label = "Libérer la personne visée",
	help = "Visez la personne braquée avant d'ouvrir ce menu : le braquage prend fin et ses armes lui sont rendues.",
	button = "Libérer", icon = "lock", variant = "secondary",
	onClick = CLIENT and function()
		net.Start("mrp_holdup.Release")
		net.SendToServer()
	end or nil })

reg({ key = "surrender_class", type = "classes", kind = "weapon", single = true, default = "tbfy_surrendered", maxlen = 64,
	label = "Classe de l'arme de reddition",
	help = "L'arme que la victime doit tenir en main pour qu'un braquage soit possible. C'est elle qui dit « je me rends » ; elle n'est jamais confisquée." })

reg({ key = "aim_time", type = "number", default = 1, min = 0, max = 5, decimals = 1,
	label = "Visée maintenue avant de pouvoir braquer",
	help = "Secondes pendant lesquelles la personne doit rester en joue. 0 rend le braquage instantané, au risque des gestes involontaires." })

reg({ key = "distance", type = "number", default = 200, min = 64, max = 600, decimals = 0,
	label = "Portée du braquage",
	help = "Distance maximale entre le braqueur et sa victime à l'ouverture, en unités de jeu." })

reg({ key = "cooldown_raider", type = "number", default = 30, min = 0, max = 600, decimals = 0,
	label = "Délai entre deux braquages, par braqueur",
	help = "Secondes." })

reg({ key = "cooldown_victim", type = "number", default = 60, min = 0, max = 600, decimals = 0,
	label = "Délai avant de rebraquer la même personne",
	help = "Secondes. Sans ce délai, libérer puis rebraquer contourne le plafond d'armes emportées." })

reg({ key = "allow_multi", type = "bool", default = true,
	label = "Plusieurs braqueurs sur la même victime",
	help = "Un complice qui met en joue à son tour rejoint le braquage. Le braquage ne se termine que lorsque le dernier braqueur l'a quitté." })

 
 
 

reg({ key = "lock_weapon", type = "bool", default = true,
	label = "Verrouiller l'arme de reddition dans les mains",
	help = "La victime ne peut plus changer d'arme ni lâcher celle-ci tant que le braquage dure. C'est le réglage le plus contraignant de la page : il ne tient que parce que le braquage a toujours une fin." })

reg({ key = "mute_chat", type = "bool", default = true,
	label = "Couper le chat de jeu",
	help = "Le chat normal, le chat d'équipe et les commandes de jeu comme /advert ou /911. Les canaux d'administration, eux, restent ouverts." })

reg({ key = "chat_allow", type = "text", default = "@, //, /ooc, /report, /a", maxlen = 240,
	label = "Préfixes qui passent malgré tout",
	help = "Séparés par des virgules. Laisser au moins un canal d'administration : une personne braquée doit pouvoir appeler un administrateur, sinon la fonctionnalité devient un outil de harcèlement." })

reg({ key = "mute_voice", type = "bool", default = false,
	label = "Couper aussi le micro",
	help = "Décoché, la victime peut encore parler de vive voix : négocier avec son braqueur fait partie de la scène. Coché, plus personne ne l'entend." })

reg({ key = "notify_victim", type = "bool", default = true,
	label = "Prévenir la victime",
	help = "Elle reçoit une notification à l'ouverture, à la libération, et quand un message est retenu. Sans cela, elle croit à un bug." })

 
 
 

reg({ key = "break_distance", type = "number", default = 320, min = 96, max = 2048, decimals = 0,
	label = "Distance de rupture",
	help = "Au-delà, plus aucun braqueur ne tient la victime en joue : le compte à rebours de rupture démarre." })

reg({ key = "break_grace", type = "number", default = 6, min = 1, max = 120, decimals = 0,
	label = "Délai de grâce",
	help = "Secondes pendant lesquelles le braqueur peut se retourner ou s'éloigner sans que tout s'arrête. Passé ce délai sans personne en joue, la victime est libérée." })

reg({ key = "max_duration", type = "number", default = 600, min = 30, max = 3600, decimals = 0,
	label = "Durée maximale d'un braquage",
	help = "Secondes. C'est le filet de sécurité : quoi qu'il arrive, personne ne reste sous contrainte au-delà." })

 
 
 

reg({ key = "search_link", type = "bool", default = true,
	label = "Braquer ouvre le droit de fouiller",
	help = "La victime devient fouillable par ses braqueurs, sans menottes. Sans effet si mrp_inventory n'est pas installé ou si sa fouille est désactivée." })

reg({ key = "search_take_max", type = "number", default = 1, min = 0, max = 16, decimals = 0,
	label = "Objets emportés au maximum",
	help = "Par braquage et par victime, tous braqueurs confondus. 0 : la fouille ne fait que montrer. C'est la seule valeur qui sort vraiment d'un braquage : le reste est rendu." })

 
 
 
 
 

local function setting(key, fallback)
	if not MRP.Settings then return fallback end

	local value = MRP.Settings.Get("mrp_holdup", key)

	if value == nil then return fallback end

	return value
end

local function num(key, fallback, min, max)
	local value = tonumber(setting(key, fallback))

	 
	if not value or value ~= value then return fallback end

	return math.Clamp(value, min, max)
end

local function int(key, fallback, min, max)
	return math.floor(num(key, fallback, min, max))
end

function MRP_Holdup.Enabled()        return setting("enabled", true) == true end

 
 
 
function MRP_Holdup.SurrenderClass()
	local class = MRP_Holdup.CleanClass(setting("surrender_class", "tbfy_surrendered"))

	if class == "" then return "tbfy_surrendered" end

	return class
end


function MRP_Holdup.AimTime()        return num("aim_time", 1, 0, 5) end
function MRP_Holdup.Distance()       return num("distance", 200, 64, 600) end
function MRP_Holdup.CooldownRaider() return num("cooldown_raider", 30, 0, 600) end
function MRP_Holdup.CooldownVictim() return num("cooldown_victim", 60, 0, 600) end
function MRP_Holdup.AllowMulti()     return setting("allow_multi", true) == true end

function MRP_Holdup.LockWeapon()     return setting("lock_weapon", true) == true end
function MRP_Holdup.MuteChat()       return setting("mute_chat", true) == true end
function MRP_Holdup.MuteVoice()      return setting("mute_voice", false) == true end
function MRP_Holdup.NotifyVictim()   return setting("notify_victim", true) == true end

function MRP_Holdup.BreakDistance()  return num("break_distance", 320, 96, 2048) end
function MRP_Holdup.BreakGrace()     return num("break_grace", 6, 1, 120) end
function MRP_Holdup.MaxDuration()    return num("max_duration", 600, 30, 3600) end

function MRP_Holdup.SearchLink()     return setting("search_link", true) == true end
function MRP_Holdup.SearchTakeMax()  return int("search_take_max", 1, 0, 16) end

 
 
 
 
function MRP_Holdup.ChatAllow()
	local out = {}

	for _, piece in ipairs(string.Explode(",", tostring(setting("chat_allow", "") or ""))) do
		local prefix = string.lower(string.Trim(piece))

		if prefix ~= "" then out[#out + 1] = prefix end
	end

	table.sort(out, function(a, b) return #a > #b end)

	return out
end

 
 
 
 
 
function MRP_Holdup.JobCanRaid(ply)
	if MRP.Jobs and MRP.Jobs.Peut then return MRP.Jobs.Peut(ply, "braquer") end

	if not IsValid(ply) or (ply.isCP and ply:isCP()) or (ply.isMayor and ply:isMayor()) then return false end

	return MRP_Holdup.JobCommand(ply) ~= ""
end

