-- oink.industries
-- lua source: addons/mrp_spawns/lua/mrp_spawns/sh_settings.lua




local S = MRP_Spawns
local ID = "mrp_spawns"

S.ID = ID
S.Privilege = "mrp_spawns_manage"
S.KindPrefix = "spawns."

MRP.Settings.Addon(ID, "Spawns des métiers", "Où apparaît chaque métier, posé depuis l'éditeur de pose ({touche:@mrp_pose})", "pin")

MRP.RegisterPrivilege(S.Privilege, "superadmin", "Poser, déplacer et retirer les spawns des métiers")

 
MRP.Settings.PoseButton(ID)

MRP.Settings.Section(ID, "general", "Général")

MRP.Settings.Register(ID, {
	key = "orient", type = "bool", default = true,
	label = "Orienter le joueur",
	help = "Le joueur apparaît tourné dans le sens de la flèche du spawn.",
})

function S.Orient()
	return MRP.Settings.Get(ID, "orient") ~= false
end

 
function S.KindOf(command)
	return S.KindPrefix .. command
end

