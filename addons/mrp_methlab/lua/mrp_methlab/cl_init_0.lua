-- oink.industries
-- lua source: addons/mrp_methlab/lua/mrp_methlab/cl_init.lua







include("mrp_methlab/cl_base.lua")
include("mrp_methlab/cl_menus.lua")
include("mrp_methlab/cl_ecrans.lua")
include("mrp_methlab/cl_plaques.lua")
include("mrp_methlab/cl_hud.lua")
include("mrp_methlab/cl_minijeux.lua")
include("mrp_methlab/cl_fumee.lua")

MRP_METHLAB.EtapesClient = { "Textes", "Menus", "Ecrans", "Plaques", "HUD", "Minijeux", "Prix", "Fumee" }

 
 
 
function MRP_METHLAB.ClientPret()
	if not (zmlab2 and zclib and MRP and MRP.Screen and MRP.World and MRP.Draw) then return false end
	if not vgui.GetControlTable("MRPFrame") then return false end
	if not (zmlab2.Interface and zmlab2.Interface.Create and zmlab2.Interface.Draw) then return false end
	if not (zmlab2.MiniGame and zmlab2.MiniGame.List and zmlab2.MiniGame.List.memorize
		and zmlab2.MiniGame.List.callback and zmlab2.MiniGame.List.quicktime) then return false end
	if not (zmlab2.NPC and zmlab2.NPC.Draw and zmlab2.Dropoff and zmlab2.Dropoff.DrawIndicator) then return false end
	return true
end

MRP_METHLAB.Attendre("habillage client", MRP_METHLAB.EtapesClient, MRP_METHLAB.ClientPret)

