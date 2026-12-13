-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/laferrari.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Ferrari LaFerrari"
ENT.GlideCategory = "ModernlyRP 5"
ENT.ChassisModel = "models/ferrari/laferrari.mdl"
ENT.ExplosionGibs = { "models/ferrari/laferrari.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/laferrari.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 45 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -102.568,37.9382,0.004285 ), scale = 2 },
        { pos = Vector( -103.752,32.4223,0.004285 ), scale = 2 },
        { pos = Vector( -102.568,-37.9382,0.004285 ), scale = 2 },
        { pos = Vector( -103.752,-32.4223,0.004285 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -52.0816,0,23.3391 ), angle = Angle( 20, 0, 0 ), width = 20 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -52.0816,0,23.3391 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 110.5,29.2,20),color = Color(208,249,255) },
        { offset = Vector( 110.5,-29.2,20),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
 
        { type = "reverse", offset = Vector( -98.2522,38.3817,21.2429 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,37.6968,21.151 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,37.0992,20.804 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,36.6799,20.2548 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,36.5028,19.5868 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,36.5946,18.9019 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,36.9417,18.3044 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,37.4909,17.8851 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,38.1589,17.7079 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,38.8437,17.7998 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,39.4413,18.1468 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,39.8606,18.6961 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,40.0378,19.364 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,39.9459,20.0489 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,39.5989,20.6465 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,39.0496,21.0658 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,-38.3817,21.2429 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,-37.6968,21.151 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,-37.0992,20.804 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,-36.6799,20.2548 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,-36.5028,19.5868 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,-36.5946,18.9019 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,-36.9417,18.3044 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,-37.4909,17.8851 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,-38.1589,17.7079 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,-38.8437,17.7998 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,-39.4413,18.1468 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,-39.8606,18.6961 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,-40.0378,19.364 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,-39.9459,20.0489 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,-39.5989,20.6465 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -98.2522,-39.0496,21.0658 ), dir = Vector( -1, 0, 0 ), size = 5 },
 
	{ type = "brake", offset = Vector( -99.2751,38.2736,22.5626 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,37.4744,22.4582 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,36.7295,22.1506 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,36.0897,21.6607 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,35.5984,21.0218 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,35.2892,20.2776 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,35.1831,19.4787 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,35.2875,18.6796 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,35.5951,17.9347 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,36.085,17.2948 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,36.7238,16.8035 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,37.4681,16.4943 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,38.267,16.3882 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,39.0661,16.4926 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,39.811,16.8002 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,40.4508,17.2901 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,40.9422,17.929 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,41.2513,18.6732 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,41.3574,19.4721 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,41.253,20.2712 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,40.9455,21.0161 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,40.4555,21.656 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,39.8167,22.1473 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,39.0725,22.4565 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-38.2736,22.5626 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-37.4744,22.4582 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-36.7295,22.1506 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-36.0897,21.6607 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-35.5984,21.0218 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-35.2892,20.2776 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-35.1831,19.4787 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-35.2875,18.6796 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-35.5951,17.9347 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-36.085,17.2948 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-36.7238,16.8035 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-37.4681,16.4943 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-38.267,16.3882 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-39.0661,16.4926 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-39.811,16.8002 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-40.4508,17.2901 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-40.9422,17.929 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-41.2513,18.6732 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-41.3574,19.4721 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-41.253,20.2712 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-40.9455,21.0161 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-40.4555,21.656 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-39.8167,22.1473 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -99.2751,-39.0725,22.4565 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
 
	{ type = "taillight", offset = Vector( -99.2751,38.2736,22.5626 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,37.4744,22.4582 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,36.7295,22.1506 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,36.0897,21.6607 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,35.5984,21.0218 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,35.2892,20.2776 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,35.1831,19.4787 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,35.2875,18.6796 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,35.5951,17.9347 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,36.085,17.2948 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,36.7238,16.8035 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,37.4681,16.4943 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,38.267,16.3882 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,39.0661,16.4926 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,39.811,16.8002 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,40.4508,17.2901 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,40.9422,17.929 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,41.2513,18.6732 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,41.3574,19.4721 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,41.253,20.2712 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,40.9455,21.0161 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,40.4555,21.656 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,39.8167,22.1473 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,39.0725,22.4565 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-38.2736,22.5626 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-37.4744,22.4582 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-36.7295,22.1506 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-36.0897,21.6607 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-35.5984,21.0218 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-35.2892,20.2776 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-35.1831,19.4787 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-35.2875,18.6796 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-35.5951,17.9347 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-36.085,17.2948 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-36.7238,16.8035 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-37.4681,16.4943 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-38.267,16.3882 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-39.0661,16.4926 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-39.811,16.8002 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-40.4508,17.2901 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-40.9422,17.929 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-41.2513,18.6732 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-41.3574,19.4721 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-41.253,20.2712 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-40.9455,21.0161 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-40.4555,21.656 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-39.8167,22.1473 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -99.2751,-39.0725,22.4565 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
 
	 
        { type = "headlight", offset = Vector(95.6866,37.7403,12.3017),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(95.6866,-37.7403,12.3017),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },
        { type = "headlight", offset = Vector(95.6866,37.7403,12.3017),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(95.6866,-37.7403,12.3017),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },	
	 
        { type = "headlight", offset = Vector(95.6866,37.7403,12.3017),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"  },
        { type = "headlight", offset = Vector(95.6866,-37.7403,12.3017),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },				
        { type = "headlight", offset = Vector(95.6866,37.7403,12.3017),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"  },
        { type = "headlight", offset = Vector(95.6866,-37.7403,12.3017),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },	
 
         
	{ type = "signal_left", offset = Vector( -98.9684,38.2691,19.4782 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 20 },
	{ type = "signal_left", offset = Vector( 91.0187,40.7067,15.4016 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_left", offset = Vector( 91.0187,40.7067,15.4016 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
         
	{ type = "signal_right", offset = Vector( -98.9684,-38.2691,19.4782 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 20 },
	{ type = "signal_right", offset = Vector( 91.0187,-40.7067,15.4016 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_right", offset = Vector( 91.0187,-40.7067,15.4016 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "laferrari" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1700
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 10 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.2 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 10000 )
        self:SetMaxRPMTorque( 12800 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
	self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 5500 )
        self:SetSideTractionMultiplier( 55 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 5800 )
        self:SetSideTractionMin( 1000 )
		
	self:SetTurboCharged( false )
	self:SetFastTransmission( false )

	self:CreateSeat( Vector( -10,17,-10), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
        self:CreateSeat( Vector( -10,-17,-10), Angle( 0, -90, 0 ), Vector( 40, -80, 0 ), true )       

        self:CreateWheel( Vector( 67.0035,41.7937,4 ), {
            model = "models/ferrari/wheel_laferrari.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 17
        } )

        self:CreateWheel( Vector( 67.0035,-41.7937,4 ), {
            model = "models/ferrari/wheel_laferrari.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 17
        } )

        self:CreateWheel( Vector( -66.7482,41.7937,3 ), {
            model = "models/ferrari/wheel_laferrari.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.5, 1.1 ),
           useModelSize = false,
			radius = 19.5
        } )

        self:CreateWheel( Vector( -66.7482,-41.7937,3 ), {
            model = "models/ferrari/wheel_laferrari.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
			radius = 19.5
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


