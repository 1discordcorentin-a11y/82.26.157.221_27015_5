-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_cctv/sh_config.lua








local C = MRP_CCTV

C.CameraClass = "mrp_cctv_camera"
C.MonitorClass = "mrp_cctv_monitor"
C.KitClass = "mrp_cctv_kit"

 
C.CameraCmd = "buycctvcamera"
C.MonitorCmd = "buycctvmonitor"







C.CameraModel = "models/modernlyrp/gtav/electrical/cctv_cam_06a.mdl"
C.Eye = Vector(6.11, 0, -3.31)
C.Look = Angle(29.5, 0, 0)
C.LedPos = Vector(5.7, 0, -1)
C.PlateTop = 11









C.MonitorModel = "models/unconid/pc_models/monitors/lcd_acer_16x9.mdl"
C.MonitorSurface = {
	origin = Vector(1.622, -14.138, 20.722),
	right = Vector(0, 1, 0),
	down = Vector(0, 0, -1),
	width = 28.276,
	height = 15.901,
}

 
 
 
C.FeedW, C.FeedH = 512, 288
C.FOV = 80

 
C.Ceiling = 0.7       
C.WallGap = 8         
C.ReachUp = 300       
C.KitReach = 220      
C.LensClear = 14      
C.Spacing = 28        
C.TurnStep = 15       
C.TurnFine = 1        

 
 
 
C.PropertyReach = 1024

 
C.WatchNear = 400     
C.WatchHold = 4       

C.Net = {
	Menu = "mrp_cctv.Menu",        
	Act = "mrp_cctv.Act",          
}

C.NameMax = 24

 
C.FEED_NONE, C.FEED_LIVE, C.FEED_JAMMED, C.FEED_BROKEN = 0, 1, 2, 3






C.Scorched = Color(72, 68, 64)
C.CrackleMin, C.CrackleMax = 5, 12

C.BreakSounds = {
	blast = { "ambient/levels/labs/electric_explosion1.wav", "ambient/levels/labs/electric_explosion2.wav",
		"ambient/levels/labs/electric_explosion4.wav", "ambient/levels/labs/electric_explosion5.wav" },
	metal = { "physics/metal/metal_box_break1.wav", "physics/metal/metal_box_break2.wav",
		"physics/metal/metal_sheet_impact_hard2.wav" },
	zap = { "ambient/energy/zap1.wav", "ambient/energy/zap2.wav", "ambient/energy/zap3.wav",
		"ambient/energy/zap5.wav", "ambient/energy/zap7.wav", "ambient/energy/zap9.wav" },
	spark = { "ambient/energy/spark1.wav", "ambient/energy/spark2.wav", "ambient/energy/spark3.wav",
		"ambient/energy/spark4.wav", "ambient/energy/spark5.wav", "ambient/energy/spark6.wav" },
}

