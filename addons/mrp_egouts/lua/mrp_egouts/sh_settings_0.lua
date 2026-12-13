-- oink.industries
-- lua source: addons/mrp_egouts/lua/mrp_egouts/sh_settings.lua







local E = MRP_Egouts
E.PRIV_MANAGE = "mrp_egouts_manage"
E.PRIV_SECOURS = "mrp_egouts_secours"

if SERVER then
	MRP.RegisterPrivilege(E.PRIV_MANAGE, "superadmin", "Égouts (prototype) : y entrer, les administrer")
	MRP.RegisterPrivilege(E.PRIV_SECOURS, "admin", "Égouts : faire remonter en ville un joueur coincé, ou tout le monde")
	util.AddNetworkString("mrp_egouts.Staff")
end

if CLIENT then
	function E.StaffAction(act, target)
		net.Start("mrp_egouts.Staff")
			net.WriteString(act)
			net.WriteEntity(IsValid(target) and target or NULL)
		net.SendToServer()
	end
end

if not MRP.Settings then return end

MRP.Settings.Addon("mrp_egouts", "Égouts",
	"Les égouts de Rockford : un réseau souterrain instancié, partagé par tous. Prototype en essai sur " ..
	"preprod : les bouches de la ville ne sont pas encore posées.", "layers")

MRP.Settings.Section("mrp_egouts", "gestes", "Gestes du staff")

local function action(key, label, help, button, icon, act, variant)
	MRP.Settings.Register("mrp_egouts", { key = key, type = "action", label = label, help = help, button = button,
		icon = icon, variant = variant or "secondary",
		onClick = CLIENT and function() if E.StaffAction then E.StaffAction(act) end end or nil })
end

action("a_enter", "Descendre dans les égouts", "Vous arrivez au pied de l'échelle de la salle des vannes, " ..
	"sous la banque. {touche:+use} sur une échelle pour remonter là d'où vous venez.", "Descendre", "arrowdown", "enter", "primary")
action("a_leave", "Remonter en ville", "Vous ramène là où vous étiez avant de descendre.", "Remonter", "arrowup", "leave")
action("a_state", "État des égouts", "Instance, emplacement, occupants.", "Voir", "info", "state")

 
 
 
MRP.Settings.Register("mrp_egouts", { key = "a_secours_un", type = "action",
	label = "Faire remonter un joueur",
	help = "Un joueur coincé dans les égouts revient en ville, là où il était avant de descendre.",
	button = "Choisir…", icon = "arrowup", variant = "secondary",
	onClick = CLIENT and function()
		local list = {}
		for _, p in ipairs(player.GetHumans()) do list[#list + 1] = p end
		if #list == 0 then return MRP.Notify("Aucun joueur connecté.", "info") end
		local function nom(p) return MRP.NomStaff(p) end
		table.sort(list, function(a, b) return string.lower(nom(a)) < string.lower(nom(b)) end)
		local choices = {}
		for i, p in ipairs(list) do choices[i] = { label = nom(p), icon = "user" } end
		MRP.Choose("Faire remonter qui ?", choices, function(i)
			if IsValid(list[i]) and E.StaffAction then E.StaffAction("secours", list[i]) end
		end)
	end or nil })

MRP.Settings.Register("mrp_egouts", { key = "a_secours_tous", type = "action",
	label = "Faire remonter tout le monde",
	help = "Évacuation : tous les joueurs des égouts reviennent en ville.",
	button = "Évacuer", icon = "warning", variant = "danger",
	onClick = CLIENT and function()
		MRP.Confirm("Faire remonter tout le monde ?", "Tous les joueurs des égouts reviennent en ville.",
			function() if E.StaffAction then E.StaffAction("secours_tous") end end,
			{ confirmLabel = "Évacuer", variant = "danger" })
	end or nil })

