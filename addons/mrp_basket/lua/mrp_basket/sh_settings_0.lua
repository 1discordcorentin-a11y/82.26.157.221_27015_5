-- oink.industries
-- lua source: addons/mrp_basket/lua/mrp_basket/sh_settings.lua










local B = MRP_Basket
local ID = "mrp_basket"

MRP.RegisterPrivilege(B.Config.Privilege, "admin", "Basket : poser, déplacer, retirer et remettre à zéro les paniers")

 
function B.TempsTir()
	local v = MRP.Settings and MRP.Settings.Get and tonumber(MRP.Settings.Get(ID, "temps_tir")) or 25
	return math.Clamp(math.floor(v), 10, 60)
end

if not (MRP.Settings and MRP.Settings.Addon) then return end

MRP.Settings.Addon(ID, "Basket", "Paniers de basket : pose et concours de tirs", "target")

local function reg(def) MRP.Settings.Register(ID, def) end

MRP.Settings.PoseButton(ID,
	"Les paniers se posent, se déplacent et se retirent dans l'éditeur de pose ({touche:@mrp_pose}). Visez le sol à l'endroit du poteau : le panneau regarde vers vous. Laissez une dizaine de mètres libres devant.")

reg({
	key = "temps_tir", type = "number", default = 25, min = 10, max = 60,
	label = "Temps pour un tir à deux (secondes)",
	help = "Passé ce temps, le tir compte comme raté et la main passe. Seul, la partie s'arrête au bout de trois minutes sans tirer.",
})

MRP.Settings.Section(ID, "staff", "Interventions du staff")

local function staff(geste)
	net.Start("mrp_basket.Staff")
		MRP.Net.WriteString(geste, 16)
	net.SendToServer()
end

reg({
	key = "reset_vise", type = "action",
	label = "Remettre le panier visé à zéro",
	help = "Le concours en cours s'arrête et les joueurs sont libérés. Visez le panier, puis cliquez.",
	button = "Remettre à zéro", icon = "refresh", variant = "secondary",
	onClick = CLIENT and function() staff("reset_vise") end or nil,
})

reg({
	key = "reset_tout", type = "action",
	label = "Remettre tous les paniers à zéro",
	help = "Arrête tous les concours de tirs en cours sur la carte.",
	button = "Tout remettre à zéro", icon = "refresh", variant = "danger",
	onClick = CLIENT and function()
		MRP.Confirm("Remettre tous les paniers à zéro ?", "Les concours en cours s'arrêtent, sans gagnant.",
			function() staff("reset_tout") end, { confirmLabel = "Tout remettre à zéro", variant = "danger" })
	end or nil,
})

