-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police_drone/sh_settings.lua









MRP_Drone = MRP_Drone or {}

MRP.Settings.Addon("mrp_police_drone", "Drone de police",
	"Le robot de reconnaissance de la police : portée, batterie, résistance, signalements.", "shield")

local function reg(def) MRP.Settings.Register("mrp_police_drone", def) end

 
 
 

reg({ key = "enabled", type = "bool", default = true,
	label = "Activer le drone",
	help = "Décoché, plus aucun drone ne se lance, et ceux qui roulent sont rangés : leur batterie est conservée." })

reg({ key = "jobs", type = "jobs", default = "", maxlen = 240,
	label = "Métiers autorisés",
	help = "Vide : tout métier de police (protection civile DarkRP)." })

 
 
 

reg({ key = "range", type = "number", default = 2600, min = 800, max = 8000, decimals = 0,
	label = "Portée en champ libre",
	help = "Distance entre l'opérateur et le drone, en unités de jeu, à laquelle le signal tombe à zéro sans obstacle. 2 600 unités font une cinquantaine de mètres." })

reg({ key = "wall_loss_enabled", type = "bool", default = true,
	label = "Les murs affaiblissent le signal",
	help = "Décoché, seules la distance et les brouilleurs comptent : la liaison ne saute plus en longeant une cloison." })

reg({ key = "wall_loss", type = "number", default = 0.45, min = 0.05, max = 0.95, decimals = 2,
	label = "Perte par mur traversé",
	help = "Part du signal perdue à chaque paroi entre l'opérateur et le drone, quand les murs comptent. Une paroi épaisse (dalle, mur porteur) compte pour une fois et demie." })

reg({ key = "lost_timeout", type = "number", default = 8, min = 2, max = 60, decimals = 0,
	label = "Délai avant coupure du flux",
	help = "Secondes pendant lesquelles l'opérateur garde l'écran quand la liaison est perdue, le temps qu'elle revienne. Le drone, lui, s'arrête tout de suite." })

 
 
 

reg({ key = "speed", type = "number", default = 150, min = 60, max = 320, decimals = 0,
	label = "Vitesse de croisière",
	help = "Unités par seconde. 150 font environ 10 km/h ; le sprint ajoute la moitié, la marche lente en retire la moitié." })

reg({ key = "battery_minutes", type = "number", default = 8, min = 1, max = 60, decimals = 0,
	label = "Autonomie en roulant",
	help = "Minutes de conduite continue sur une charge pleine. À l'arrêt, le drone consomme cinq fois moins." })

reg({ key = "recharge_seconds", type = "number", default = 150, min = 10, max = 1800, decimals = 0,
	label = "Recharge complète",
	help = "Secondes pour passer de 0 à 100 % une fois le drone rangé dans sa sacoche." })

reg({ key = "health", type = "number", default = 35, min = 5, max = 300, decimals = 0,
	label = "Résistance",
	help = "Points de dégâts avant destruction. 35 : deux balles de pistolet." })

reg({ key = "destroyed_cooldown", type = "number", default = 240, min = 0, max = 1800, decimals = 0,
	label = "Remplacement après destruction",
	help = "Secondes avant qu'un opérateur dont le drone a été détruit en reçoive un neuf. Suit le joueur, pas le métier." })

reg({ key = "exit_on_damage", type = "bool", default = true,
	label = "Blessé, l'opérateur lâche le flux",
	help = "Un opérateur qui prend des dégâts revient à lui. Sans cela, on pilote tranquillement pendant qu'on se fait tirer dessus." })

 
 
 

reg({ key = "mark_audience", type = "choice", default = "police",
	choices = {
		{ value = "police",   label = "Toute la police" },
		{ value = "operator", label = "L'opérateur seul" },
	},
	label = "Qui voit les signalements",
	help = "Toute la police : chaque agent voit le repère et reçoit une notification. L'opérateur seul : le repère ne s'affiche que chez lui, à lui de le transmettre à la radio." })

reg({ key = "mark_range", type = "number", default = 1800, min = 200, max = 4000, decimals = 0,
	label = "Portée du signalement",
	help = "Distance maximale, depuis la caméra du drone, à laquelle un individu ou un point peut être signalé." })

reg({ key = "mark_duration", type = "number", default = 20, min = 5, max = 120, decimals = 0,
	label = "Durée d'un signalement",
	help = "Secondes pendant lesquelles la police voit la dernière position connue. Le repère ne suit pas la cible : il marque où elle était." })

reg({ key = "mark_cooldown", type = "number", default = 3, min = 1, max = 30, decimals = 0,
	label = "Délai entre deux signalements",
	help = "Secondes, par opérateur." })

 
 
 

reg({ key = "jammer_enabled", type = "bool", default = true,
	label = "Vendre le brouilleur",
	help = "Décoché, il disparaît du menu F4 et ceux déjà posés cessent d'émettre." })

reg({ key = "jammer_ultra", type = "bool", default = true,
	label = "Réservé à l'Ultra",
	help = "Coché, seuls l'Ultra et la haute direction l'achètent ; les autres le voient grisé dans le F4 (Daykew, 26/10/2026)." })

reg({ key = "jammer_price", type = "number", default = 40000, min = 500, max = 200000, decimals = 0,
	label = "Prix",
	help = "Un consommable : sa pile ne se recharge pas. Au prix d'un fusil d'assaut, il se réserve aux gros coups (Daykew, 26/10/2026)." })

reg({ key = "jammer_radius", type = "number", default = 650, min = 150, max = 2500, decimals = 0,
	label = "Rayon de brouillage",
	help = "Unités de jeu (650 font une douzaine de mètres). Dans le tiers central, la liaison est coupée ; au-delà, elle se dégrade jusqu'au bord. Un mur entre le brouilleur et sa cible atténue l'effet." })

reg({ key = "jammer_seconds", type = "number", default = 240, min = 20, max = 1800, decimals = 0,
	label = "Autonomie",
	help = "Secondes d'émission sur une pile. Le propriétaire l'allume et l'éteint pour l'économiser ; vide, il ne sert plus à rien." })

reg({ key = "jammer_health", type = "number", default = 40, min = 5, max = 300, decimals = 0,
	label = "Résistance",
	help = "Points de dégâts avant destruction. Un policier peut aussi le saisir à la main (touche d'utilisation)." })

 
 
 
 
 

local function setting(key, fallback)
	if not MRP.Settings then return fallback end

	local value = MRP.Settings.Get("mrp_police_drone", key)

	if value == nil then return fallback end

	return value
end

local function num(key, fallback, min, max)
	local value = tonumber(setting(key, fallback))

	 
	if not value or value ~= value then return fallback end

	return math.Clamp(value, min, max)
end

function MRP_Drone.Enabled()           return setting("enabled", true) == true end
function MRP_Drone.Range()             return num("range", 2600, 800, 8000) end
function MRP_Drone.WallLossEnabled()   return setting("wall_loss_enabled", true) == true end
function MRP_Drone.WallLoss()          return num("wall_loss", 0.45, 0.05, 0.95) end
function MRP_Drone.LostTimeout()       return num("lost_timeout", 8, 2, 60) end
function MRP_Drone.Speed()             return num("speed", 150, 60, 320) end
function MRP_Drone.BatteryMinutes()    return num("battery_minutes", 8, 1, 60) end
function MRP_Drone.RechargeSeconds()   return num("recharge_seconds", 150, 10, 1800) end
function MRP_Drone.MaxHealth()         return math.floor(num("health", 35, 5, 300)) end
function MRP_Drone.DestroyedCooldown() return num("destroyed_cooldown", 240, 0, 1800) end
function MRP_Drone.ExitOnDamage()      return setting("exit_on_damage", true) == true end
function MRP_Drone.MarkRange()         return num("mark_range", 1800, 200, 4000) end
function MRP_Drone.MarkDuration()      return num("mark_duration", 20, 5, 120) end
function MRP_Drone.MarkCooldown()      return num("mark_cooldown", 3, 1, 30) end
function MRP_Drone.MarkAudience()      return setting("mark_audience", "police") == "operator" and "operator" or "police" end

function MRP_Drone.JammerEnabled()     return setting("jammer_enabled", true) == true end
function MRP_Drone.JammerPrice()       return math.floor(num("jammer_price", 40000, 500, 200000)) end
function MRP_Drone.JammerUltra()       return setting("jammer_ultra", true) == true end
function MRP_Drone.JammerRadius()      return num("jammer_radius", 650, 150, 2500) end
function MRP_Drone.JammerSeconds()     return num("jammer_seconds", 240, 20, 1800) end
function MRP_Drone.JammerHealth()      return math.floor(num("jammer_health", 40, 5, 300)) end

 
 
function MRP_Drone.JobCommand(ply) return IsValid(ply) and MRP.JobCommand(ply) or "" end

 
 
 
 
 
 
 
local function jobSet(raw) return MRP.JobSet(raw) end

 
 
 
 
function MRP_Drone.CanBuyJammer(ply)
	if not IsValid(ply) or not MRP_Drone.JammerEnabled() then return false end
	if ply.isCP and ply:isCP() then return false end
	if MRP.Jobs and MRP.Jobs.Peut then return MRP.Jobs.Peut(ply, "illegal") end

	return true
end

 
 
 
 
function MRP_Drone.JammerUltraOK(ply)
	if not MRP_Drone.JammerUltra() then return true end
	if not IsValid(ply) then return false end

	return MRP and MRP.HasUltraAccess and MRP.HasUltraAccess(ply) == true or false
end

function MRP_Drone.CanUse(ply)
	if not IsValid(ply) or not ply:Alive() then return false end
	if not MRP_Drone.Enabled() then return false end
	if ply.isArrested and ply:isArrested() then return false end

	local allowed = jobSet(setting("jobs", ""))

	if next(allowed) then
		return allowed[MRP_Drone.JobCommand(ply)] == true
	end

	return ply.isCP ~= nil and ply:isCP() == true
end

