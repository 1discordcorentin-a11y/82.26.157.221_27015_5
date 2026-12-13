-- oink.industries
-- lua source: addons/mrp_combat/lua/mrp_octogone/sh_settings.lua










MRP_Octogone = MRP_Octogone or {}

local O = MRP_Octogone

O.Actions = { doors = 3, lock = 4 }    

 
function O.AnyoneOpens()
	if not MRP.Settings then return true end

	local value = MRP.Settings.Get("mrp_octogone", "anyone_opens")

	if value == nil then return true end

	return value == true
end

if not MRP.Settings then return end

MRP.Settings.Addon("mrp_octogone", "Octogone",
	"L'octogone de MMA des soirées événement : ses portes. Il se pose avec l'éditeur de pose (F7).", "fist")

local function register(def) MRP.Settings.Register("mrp_octogone", def) end

local function send(action)
	return function()
		net.Start("mrp_octogone.Action")
			net.WriteUInt(action, 3)
		net.SendToServer()
	end
end

register({
	key = "doors", type = "action",
	label = "Ouvrir ou fermer les portes",
	help = "Les deux portes de l'octogone visé : ouvertes si l'une est fermée, " ..
		"fermées sinon. Le staff peut aussi les ouvrir à la main, même verrouillées.",
	button = "Ouvrir / fermer", icon = "fist", variant = "secondary",
	onClick = CLIENT and send(O.Actions.doors) or nil,
})

register({
	key = "lock", type = "action",
	label = "Verrouiller les portes",
	help = "Pendant un combat : les joueurs ne peuvent plus ouvrir les portes de " ..
		"l'octogone visé. Un second clic les déverrouille.",
	button = "Verrouiller / déverrouiller", icon = "lock", variant = "secondary",
	onClick = CLIENT and send(O.Actions.lock) or nil,
})

register({
	key = "anyone_opens", type = "bool", default = true,
	label = "Les joueurs ouvrent les portes",
	help = "Décoché, seul le staff ouvre et ferme les portes, même déverrouillées.",
})

