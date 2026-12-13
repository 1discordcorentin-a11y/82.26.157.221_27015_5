-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_cctv/sh_public.lua

















local C = MRP_CCTV

C.PublicClass = "mrp_cctv_public"
C.SetupPrivilege = "mrp_cctv_setup"

MRP.RegisterPrivilege(C.SetupPrivilege, "superadmin", "Poser, renommer et retirer les caméras des bâtiments publics")

C.Net.PubList = "mrp_cctv.PubList"      
C.Net.PubWatch = "mrp_cctv.PubWatch"    
C.Net.PubAdmin = "mrp_cctv.PubAdmin"    

C.PubMax = 24         
C.PubPoseReach = 300  

C.Batiments = C.Batiments or {}
C.BatimentOrder = C.BatimentOrder or {}

 
 
 
function C.Batiment(id, def)
	if not isstring(id) or not id:match("^[%w_]+$") then return end

	if not C.Batiments[id] then C.BatimentOrder[#C.BatimentOrder + 1] = id end

	C.Batiments[id] = { id = id, label = def.label or id, icon = def.icon or "camera" }
end

C.Batiment("police", { label = "Commissariat", icon = "shield" })
C.Batiment("mairie", { label = "Mairie", icon = "home" })

 
function C.PublicFeedState(cam)
	if cam.GetBroken and cam:GetBroken() then return C.FEED_BROKEN end
	if cam.GetJammed and cam:GetJammed() then return C.FEED_JAMMED end
	return C.FEED_LIVE
end







local function action(key, def)
	def.key, def.type = key, "action"
	MRP.Settings.Register("mrp_cctv", def)
end

action("public_list", {
	label = "Caméras des bâtiments",
	help = "Toutes les caméras posées sur cette carte, par bâtiment, avec leur état.",
	button = "Voir la liste", icon = "menu", variant = "secondary",
	onClick = CLIENT and function() C.AdminList() end or nil,
})

