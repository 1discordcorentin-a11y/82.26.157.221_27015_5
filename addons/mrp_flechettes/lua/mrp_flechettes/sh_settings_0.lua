-- oink.industries
-- lua source: addons/mrp_flechettes/lua/mrp_flechettes/sh_settings.lua










local F = MRP_Flechettes
local ID = "mrp_flechettes"

MRP.RegisterPrivilege(F.Config.Privilege, "admin", "Fléchettes : poser, déplacer, retirer et remettre à zéro les cibles")

 
function F.TempsVolee()
	local v = MRP.Settings and MRP.Settings.Get and tonumber(MRP.Settings.Get(ID, "temps_volee")) or 45
	return math.Clamp(math.floor(v), 20, 120)
end

 
function F.DoubleFin()
	return MRP.Settings and MRP.Settings.Get and MRP.Settings.Get(ID, "double_fin") == true or false
end

 
function F.PorteeSpectateurs()
	local v = MRP.Settings and MRP.Settings.Get and tonumber(MRP.Settings.Get(ID, "portee_spectateurs")) or 400
	return math.Clamp(math.floor(v), 0, 1500)
end

if not (MRP.Settings and MRP.Settings.Addon) then return end

MRP.Settings.Addon(ID, "Fléchettes", "Cibles de fléchettes : pose et parties", "target")

local function reg(def) MRP.Settings.Register(ID, def) end

MRP.Settings.PoseButton(ID,
	"Les cibles de fléchettes se posent, se déplacent et se retirent dans l'éditeur de pose ({touche:@mrp_pose}). Visez le sol au pied d'un mur : le cabinet s'accroche au mur, le tapis et la ligne de tir se posent devant.")

reg({
	key = "temps_volee", type = "number", default = 45, min = 20, max = 120,
	label = "Temps pour une volée (secondes)",
	help = "Passé ce temps, les fléchettes qui restent comptent pour rien et la main passe. Seul, la partie s'arrête au bout de quatre minutes sans lancer.",
})

reg({
	key = "double_fin", type = "bool", default = false,
	label = "501 : finir sur un double",
	help = "Désactivé, il suffit d'arriver pile à zéro. Activé, la dernière fléchette doit être un double (le taureau compte), comme en compétition.",
})

reg({
	key = "portee_spectateurs", type = "number", default = 400, min = 0, max = 1500,
	label = "Tableau des scores pour les spectateurs (distance)",
	help = "Les deux joueurs d'une partie voient toujours le tableau des scores, où qu'ils soient. Un joueur qui regarde sans jouer le voit aussi tant qu'il est à moins de cette distance de la cible (400 : la salle autour de la cible ; 0 : jamais).",
})

MRP.Settings.Section(ID, "staff", "Interventions du staff")

local function staff(geste)
	net.Start("mrp_flechettes.Staff")
		MRP.Net.WriteString(geste, 16)
	net.SendToServer()
end

reg({
	key = "reset_vise", type = "action",
	label = "Remettre la cible visée à zéro",
	help = "La partie en cours s'arrête, les joueurs sont libérés et les fléchettes retirées. Visez la cible, puis cliquez.",
	button = "Remettre à zéro", icon = "refresh", variant = "secondary",
	onClick = CLIENT and function() staff("reset_vise") end or nil,
})

reg({
	key = "reset_tout", type = "action",
	label = "Remettre toutes les cibles à zéro",
	help = "Arrête toutes les parties de fléchettes en cours sur la carte.",
	button = "Tout remettre à zéro", icon = "refresh", variant = "danger",
	onClick = CLIENT and function()
		MRP.Confirm("Remettre toutes les cibles à zéro ?", "Les parties en cours s'arrêtent, sans gagnant.",
			function() staff("reset_tout") end, { confirmLabel = "Tout remettre à zéro", variant = "danger" })
	end or nil,
})

