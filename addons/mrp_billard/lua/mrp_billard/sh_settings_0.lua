-- oink.industries
-- lua source: addons/mrp_billard/lua/mrp_billard/sh_settings.lua









local B = MRP_Billard
local ID = "mrp_billard"

MRP.RegisterPrivilege(B.Config.Privilege, "admin", "Billard : poser, déplacer, retirer et remettre à zéro les tables")

 
function B.TempsCoup()
	local v = MRP.Settings and MRP.Settings.Get and tonumber(MRP.Settings.Get(ID, "temps_coup")) or 60
	return math.Clamp(math.floor(v), 20, 180)
end

if not (MRP.Settings and MRP.Settings.Addon) then return end

MRP.Settings.Addon(ID, "Billard", "Tables de billard américain : pose et parties", "star")

local function reg(def) MRP.Settings.Register(ID, def) end

MRP.Settings.PoseButton(ID,
	"Les tables de billard se posent, se déplacent et se retirent dans l'éditeur de pose ({touche:@mrp_pose}). Elles restent d'un redémarrage à l'autre.")

reg({
	key = "temps_coup", type = "number", default = 60, min = 20, max = 180,
	label = "Temps pour jouer (secondes)",
	help = "Passé ce temps sans tirer, la main passe à l'adversaire, blanche en main. Seul, la partie s'arrête au bout de quatre minutes sans coup.",
})

MRP.Settings.Section(ID, "staff", "Interventions du staff")

local function staff(geste)
	net.Start("mrp_billard.Staff")
		MRP.Net.WriteString(geste, 16)
	net.SendToServer()
end

reg({
	key = "reset_vise", type = "action",
	label = "Remettre la table visée à zéro",
	help = "La partie en cours s'arrête, les joueurs sont libérés et le triangle revient. Visez la table, puis cliquez.",
	button = "Remettre à zéro", icon = "refresh", variant = "secondary",
	onClick = CLIENT and function() staff("reset_vise") end or nil,
})

reg({
	key = "reset_tout", type = "action",
	label = "Remettre toutes les tables à zéro",
	help = "Arrête toutes les parties en cours sur la carte.",
	button = "Tout remettre à zéro", icon = "refresh", variant = "danger",
	onClick = CLIENT and function()
		MRP.Confirm("Remettre toutes les tables à zéro ?", "Les parties en cours s'arrêtent, sans gagnant.",
			function() staff("reset_tout") end, { confirmLabel = "Tout remettre à zéro", variant = "danger" })
	end or nil,
})

