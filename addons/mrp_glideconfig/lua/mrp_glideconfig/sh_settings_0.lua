-- oink.industries
-- lua source: addons/mrp_glideconfig/lua/mrp_glideconfig/sh_settings.lua









MRP_GlideConfig = MRP_GlideConfig or {}

local GC = MRP_GlideConfig

GC.ID = "mrp_glideconfig"
GC.PRIV = "mrp_glideconfig"

MRP.Settings.Addon(GC.ID, "Réglage des véhicules",
	"Moteur, boîte, freins, suspension et tenue de route de chaque modèle Glide.", "gauge")

local function reg(def) MRP.Settings.Register(GC.ID, def) end

reg({ key = "open", type = "action",
	label = "Atelier de réglage",
	help = "Tous les modèles Glide du serveur, chacun réglable valeur par valeur, avec les performances estimées sous les yeux.",
	button = "Ouvrir l'atelier", icon = "gauge", variant = "primary",
	onClick = CLIENT and function() GC.OpenEditor() end or nil })

reg({ key = "current", type = "action",
	label = "Régler le véhicule où je suis",
	help = "Ouvre l'atelier directement sur le modèle que vous conduisez, ou à défaut celui que vous visez.",
	button = "Régler ce véhicule", icon = "target",
	onClick = CLIENT and function() GC.OpenEditor(GC.CurrentClass and GC.CurrentClass()) end or nil })

reg({ key = "enabled", type = "bool", default = true,
	label = "Appliquer les réglages",
	help = "Décoché, tous les véhicules reprennent immédiatement leurs valeurs d'origine ; les réglages restent enregistrés et reviennent quand on recoche." })

reg({ key = "power", type = "number", default = 80, min = 50, max = 150, decimals = 0, step = 5, suffix = " %",
	label = "Puissance des véhicules en vente",
	help = "Couple moteur des véhicules du concessionnaire et de la boutique Gold, en part de leur valeur d'usine. Les véhicules de métier, de service et d'admin n'y sont pas soumis. S'applique par-dessus les réglages de l'atelier et le tuning, aux véhicules déjà sortis comme aux suivants. 100 % rend la puissance d'origine." })

reg({ key = "trial_hud", type = "bool", default = true,
	label = "Télémétrie pendant un essai",
	help = "Pendant un essai depuis l'atelier, affiche au conducteur le régime, le rapport, les régimes de passage, le 0-100 km/h chronométré et la distance d'arrêt." })

function GC.Enabled()
	return MRP.Settings.Get(GC.ID, "enabled") ~= false
end

 
function GC.PowerFactor()
	local pct = tonumber(MRP.Settings.Get(GC.ID, "power")) or 100
	return math.Clamp(pct, 50, 150) / 100
end

 
 
MRP.RegisterPrivilege(GC.PRIV, "superadmin", "Régler les véhicules Glide (mrp_glideconfig)")

