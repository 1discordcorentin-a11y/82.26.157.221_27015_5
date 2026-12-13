-- oink.industries
-- lua source: addons/mrp_classement/lua/mrp_classement/sh_settings.lua








local C = MRP_Classement
local ID = "mrp_classement"

C.Privilege = "mrp_classement_manage"

local function setting(key, fallback)
	local value = MRP.Settings.Get(ID, key)

	if value == nil then return fallback end

	return value
end

local function int(key, fallback, min, max)
	local value = tonumber(setting(key, fallback))

	if not value or value ~= value then return fallback end

	return math.floor(math.Clamp(value, min, max))
end

 
 
 

 
function C.Defilement() return int("defilement", 10, 4, 60) end

 
function C.Rafraichir() return int("rafraichir", 300, 60, 3600) end

 
function C.Plancher() return int("plancher", 100000, 0, 1000000000) end

 
function C.Portee() return int("portee", 2400, 500, 6000) end

 
function C.PorteeAnim() return int("portee_anim", 900, 0, 6000) end

 
 
 

MRP.Settings.Addon(ID, "Tableau d'honneur", "Classement Gold de la mairie : dépensiers et fortunes", "star")

MRP.RegisterPrivilege(C.Privilege, "superadmin", "Poser, déplacer et retirer le tableau d'honneur de la mairie")

local function reg(def) MRP.Settings.Register(ID, def) end

MRP.Settings.PoseButton(ID, "Les tableaux d'honneur se posent au mur, se déplacent et se retirent " ..
	"dans l'éditeur de pose ({touche:@mrp_pose}).")

MRP.Settings.Section(ID, "classement", "Classements")

reg({ key = "plancher", type = "number", default = 100000, min = 0, max = 1000000000,
	label = "Plancher pour être classé (µG)",
	help = "En microgold : 100000 = 0,1 G. En dessous, un joueur n'apparaît pas." })
reg({ key = "rafraichir", type = "number", default = 300, min = 60, max = 3600,
	label = "Recalcul des chiffres (s)",
	help = "Chaque recalcul lit la base Gold une fois pour tout le serveur." })

MRP.Settings.Section(ID, "ecran", "Écran")

reg({ key = "defilement", type = "number", default = 10, min = 4, max = 60,
	label = "Changement de période (s)",
	help = "Toujours, ce mois-ci, cette semaine, cette saison : les dépensiers défilent, les fortunes restent." })
reg({ key = "portee", type = "number", default = 2400, min = 500, max = 6000,
	label = "Distance d'affichage (unités)",
	help = "Au-delà, l'écran reste noir." })
reg({ key = "portee_anim", type = "number", default = 900, min = 0, max = 6000,
	label = "Distance des animations (unités)",
	help = "Comètes, projecteurs et reflets seulement en deçà ; plus loin, le tableau est une image fixe. 0 : jamais animé." })

