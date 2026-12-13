-- oink.industries
-- lua source: addons/mrp_driveby/lua/mrp_driveby/sh_config.lua











MRP_DriveBy = MRP_DriveBy or {}

local C = {}
MRP_DriveBy.Config = C

C.NetToggle = "mrp_driveby.toggle"

C.NW_On = "mrp_driveby.on"       
C.NW_At = "mrp_driveby.at"       
C.NW_Aim = "mrp_driveby.aim"     
C.NW_Smoke = "mrp_driveby.fume"  

 
C.AimNetStep = 1

 
C.MinInterval = 0.35

 
C.TypeCar = 1
C.TypeMotorcycle = 2

 













C.EyeAboveSeat = 33           
C.SillProbeAbove = 29         
C.SillInset = 11              
C.SillAboveEye = -3           
C.SillFallbackOut = 26        







C.WindowProbeAbove = 6        
C.WindowScan = 90
C.WindowMaxLength = 110
C.WindowMargin = 13

 
 
C.LeanBackComp = 1

 
C.TorsoLength = 22            
C.HeadAboveNeck = 5           
C.EyesForward = 4             
C.TorsoTiltOut = 32           
C.TorsoTiltPerPitch = 0.35    
C.TorsoLeanToAim = 0.45       
C.ChestFollow = 0.6           
C.ChestMax = 70               

 
C.AimYawMax = 105             
C.AimPitchUp = -55
C.AimPitchDown = 50

 
C.ThighDown = 38              
C.ThighIn = 28                










C.ThighDownRear = 75
C.ThighTurnMax = 140






C.OpenChestFollow = 0.75
C.OpenChestMax = 110
C.OpenLegFollow = 0.6

 

C.BikeAimYawLeft = 60         
C.BikeAimYawRight = 165       
C.BikeAimPitchUp = -50
C.BikeAimPitchDown = 45
C.BikeSpineFollow = 0.45      
C.BikeSpineMax = 65           
C.BikeSideHysteresis = 40     
C.BikeHeadMax = 75            
C.BikeHeadDown = 25           
C.BikeHeadUp = 35             
C.BikeGunCant = 0             

 







C.HeadRadius = 6.5
C.TorsoRadius = 8.5

 
C.WallHull = 3

 





C.AimYawSign = 1
C.AimPitchSign = 1

 
C.HandAxis = Vector(1, 0, 0)

 
C.CamBack = 62
C.CamSide = 16
C.CamUp = 7
C.CamRoll = 3
C.CamFovKick = 6
C.CinemaBars = true

 
 
C.PoseIterations = 2

 
C.AimFixGain = 0.5
C.AimFixMax = 60

 
C.RecoilSpeedBonus = 0.5

 
 
C.RecoilScale = 1
C.RecoilMinUp = 0.8

 
C.HiddenArmDown = 60
C.HiddenArmBack = 40

