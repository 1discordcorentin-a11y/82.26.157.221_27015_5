-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/chiron.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Bugatti Chiron"
ENT.GlideCategory = "ModernlyRP 5"
ENT.ChassisModel = "models/bugatti/chiron.mdl"
ENT.ExplosionGibs = { "models/bugatti/chiron.mdl" }
ENT.Author = "CSR 2"
ENT.IconOverride = "materials/entities/chiron.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -185, 0, 45 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-95.6965,7.49242,-0.76063), scale = 2 },
        { pos = Vector(-95.9496,2.92721,-0.483652), scale = 2 },
        { pos = Vector(-95.6965,-7.49242,-0.76063), scale = 2 },
        { pos = Vector(-95.9496,-2.92721,-0.483652), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -51, 0, 16 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -51, 0, 16 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 100,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 100,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
 
        { type = "reverse", offset = Vector(-97.4193,32.3613,16.1107), dir = Vector( -1, 0, 0 ), size = 5,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-97.4193,-32.3613,16.1107), dir = Vector( -1, 0, 0 ), size = 5,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-98.397,32.4484,17.825), dir = Vector( -1, 0, 0 ), size = 5,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-98.397,-32.4484,17.825), dir = Vector( -1, 0, 0 ), size = 5,color = Color(255,255,255,255) },	
 
	{ type = "brake", offset = Vector(-101.84,24.1998,19.1254), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-101.625,24.8579,19.1006), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-101.411,25.5087,19.092), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-101.162,26.1682,19.0399), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-100.894,26.7747,19.0399), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-100.621,27.3645,19.0299), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-100.317,27.9272,19.0251), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-100.058,28.578,19.0028), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-99.7813,29.1971,18.9867), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-99.5195,29.8647,18.9681), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-99.2081,30.4299,18.9631), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-98.8866,31.088,18.9483), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-98.6123,31.7388,18.9111), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-98.3121,32.3983,18.8752), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.9599,33.0049,18.8393), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.6257,33.5946,18.8145), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.3334,34.1573,18.7699), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.0112,34.8081,18.7266), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.6294,35.4676,18.6696), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.1879,36.0948,18.6411), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-95.9053,36.59,18.606), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-95.5057,37.3252,18.5783), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-95.187,37.9507,18.5338), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-94.4754,38.9591,17.854), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-94.2299,39.1641,17.3163), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-94.1191,39.238,16.763), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-94.1515,39.0867,16.182), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-94.2873,38.6611,15.713), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-94.5426,38.0754,15.5502), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-94.8465,37.4586,15.5478), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-95.4886,36.6458,15.5809), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-95.6576,36.1398,15.604), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.0398,35.555,15.616), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.3465,34.981,15.6271), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.6706,34.4115,15.6487), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.0446,33.8387,15.6719), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.3279,33.2505,15.6926), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.5636,32.6085,15.7165), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.9548,32.0835,15.7375), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-98.2021,31.514,15.759), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-98.4188,30.9412,15.7739), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-98.7817,30.353,15.7959), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-99.1241,29.711,15.824), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-99.4328,29.1623,15.846), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-99.7723,28.5929,15.871), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-99.9656,28.02,15.8887), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-100.276,27.4318,15.9227), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-100.598,26.8544,15.948), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-100.872,26.273,15.9766), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-101.062,25.7036,15.996), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-101.351,25.1349,16.0172), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-101.639,24.5425,16.0308), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-101.883,23.9006,16.0562), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-101.84,-24.1998,19.1254), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-101.625,-24.8579,19.1006), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-101.411,-25.5087,19.092), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-101.162,-26.1682,19.0399), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-100.894,-26.7747,19.0399), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-100.621,-27.3645,19.0299), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-100.317,-27.9272,19.0251), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-100.058,-28.578,19.0028), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-99.7813,-29.1971,18.9867), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-99.5195,-29.8647,18.9681), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-99.2081,-30.4299,18.9631), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-98.8866,-31.088,18.9483), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-98.6123,-31.7388,18.9111), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-98.3121,-32.3983,18.8752), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.9599,-33.0049,18.8393), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.6257,-33.5946,18.8145), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.3334,-34.1573,18.7699), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.0112,-34.8081,18.7266), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.6294,-35.4676,18.6696), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.1879,-36.0948,18.6411), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-95.9053,-36.59,18.606), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-95.5057,-37.3252,18.5783), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-95.187,-37.9507,18.5338), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-94.4754,-38.9591,17.854), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-94.2299,-39.1641,17.3163), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-94.1191,-39.238,16.763), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-94.1515,-39.0867,16.182), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-94.2873,-38.6611,15.713), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-94.5426,-38.0754,15.5502), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-94.8465,-37.4586,15.5478), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-95.4886,-36.6458,15.5809), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-95.6576,-36.1398,15.604), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.0398,-35.555,15.616), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.3465,-34.981,15.6271), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-96.6706,-34.4115,15.6487), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.0446,-33.8387,15.6719), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.3279,-33.2505,15.6926), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.5636,-32.6085,15.7165), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-97.9548,-32.0835,15.7375), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-98.2021,-31.514,15.759), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-98.4188,-30.9412,15.7739), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-98.7817,-30.353,15.7959), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-99.1241,-29.711,15.824), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-99.4328,-29.1623,15.846), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-99.7723,-28.5929,15.871), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-99.9656,-28.02,15.8887), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-100.276,-27.4318,15.9227), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-100.598,-26.8544,15.948), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-100.872,-26.273,15.9766), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-101.062,-25.7036,15.996), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-101.351,-25.1349,16.0172), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-101.639,-24.5425,16.0308), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "brake", offset = Vector(-101.883,-23.9006,16.0562), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
 
	{ type = "taillight", offset = Vector(-101.84,24.1998,19.1254), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-101.625,24.8579,19.1006), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-101.411,25.5087,19.092), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-101.162,26.1682,19.0399), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-100.894,26.7747,19.0399), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-100.621,27.3645,19.0299), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-100.317,27.9272,19.0251), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-100.058,28.578,19.0028), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-99.7813,29.1971,18.9867), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-99.5195,29.8647,18.9681), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-99.2081,30.4299,18.9631), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-98.8866,31.088,18.9483), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-98.6123,31.7388,18.9111), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-98.3121,32.3983,18.8752), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.9599,33.0049,18.8393), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.6257,33.5946,18.8145), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.3334,34.1573,18.7699), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.0112,34.8081,18.7266), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.6294,35.4676,18.6696), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.1879,36.0948,18.6411), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-95.9053,36.59,18.606), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-95.5057,37.3252,18.5783), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-95.187,37.9507,18.5338), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-94.4754,38.9591,17.854), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-94.2299,39.1641,17.3163), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-94.1191,39.238,16.763), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-94.1515,39.0867,16.182), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-94.2873,38.6611,15.713), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-94.5426,38.0754,15.5502), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-94.8465,37.4586,15.5478), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-95.4886,36.6458,15.5809), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-95.6576,36.1398,15.604), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.0398,35.555,15.616), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.3465,34.981,15.6271), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.6706,34.4115,15.6487), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.0446,33.8387,15.6719), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.3279,33.2505,15.6926), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.5636,32.6085,15.7165), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.9548,32.0835,15.7375), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-98.2021,31.514,15.759), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-98.4188,30.9412,15.7739), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-98.7817,30.353,15.7959), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-99.1241,29.711,15.824), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-99.4328,29.1623,15.846), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-99.7723,28.5929,15.871), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-99.9656,28.02,15.8887), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-100.276,27.4318,15.9227), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-100.598,26.8544,15.948), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-100.872,26.273,15.9766), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-101.062,25.7036,15.996), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-101.351,25.1349,16.0172), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-101.639,24.5425,16.0308), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-101.883,23.9006,16.0562), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-101.84,-24.1998,19.1254), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-101.625,-24.8579,19.1006), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-101.411,-25.5087,19.092), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-101.162,-26.1682,19.0399), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-100.894,-26.7747,19.0399), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-100.621,-27.3645,19.0299), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-100.317,-27.9272,19.0251), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-100.058,-28.578,19.0028), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-99.7813,-29.1971,18.9867), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-99.5195,-29.8647,18.9681), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-99.2081,-30.4299,18.9631), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-98.8866,-31.088,18.9483), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-98.6123,-31.7388,18.9111), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-98.3121,-32.3983,18.8752), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.9599,-33.0049,18.8393), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.6257,-33.5946,18.8145), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.3334,-34.1573,18.7699), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.0112,-34.8081,18.7266), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.6294,-35.4676,18.6696), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.1879,-36.0948,18.6411), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-95.9053,-36.59,18.606), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-95.5057,-37.3252,18.5783), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-95.187,-37.9507,18.5338), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-94.4754,-38.9591,17.854), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-94.2299,-39.1641,17.3163), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-94.1191,-39.238,16.763), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-94.1515,-39.0867,16.182), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-94.2873,-38.6611,15.713), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-94.5426,-38.0754,15.5502), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-94.8465,-37.4586,15.5478), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-95.4886,-36.6458,15.5809), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-95.6576,-36.1398,15.604), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.0398,-35.555,15.616), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.3465,-34.981,15.6271), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-96.6706,-34.4115,15.6487), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.0446,-33.8387,15.6719), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.3279,-33.2505,15.6926), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.5636,-32.6085,15.7165), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-97.9548,-32.0835,15.7375), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-98.2021,-31.514,15.759), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-98.4188,-30.9412,15.7739), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-98.7817,-30.353,15.7959), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-99.1241,-29.711,15.824), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-99.4328,-29.1623,15.846), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-99.7723,-28.5929,15.871), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-99.9656,-28.02,15.8887), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-100.276,-27.4318,15.9227), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-100.598,-26.8544,15.948), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-100.872,-26.273,15.9766), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-101.062,-25.7036,15.996), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-101.351,-25.1349,16.0172), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-101.639,-24.5425,16.0308), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
	{ type = "taillight", offset = Vector(-101.883,-23.9006,16.0562), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 5},
 
	 
        { type = "headlight", offset = Vector(94.0663,27.1808,13.9511),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(92.0956,31.4171,14.2685),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },	
        { type = "headlight", offset = Vector(89.9658,35.6671,14.5932),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(87.7463,39.9172,14.8882),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },
        { type = "headlight", offset = Vector(94.0663,-27.1808,13.9511),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(92.0956,-31.4171,14.2685),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },	
        { type = "headlight", offset = Vector(89.9658,-35.6671,14.5932),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(87.7463,-39.9172,14.8882),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },
	 
        { type = "headlight", offset = Vector(94.0663,27.1808,13.9511),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"    },
        { type = "headlight", offset = Vector(92.0956,31.4171,14.2685),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"     },	
        { type = "headlight", offset = Vector(89.9658,35.6671,14.5932),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"    },
        { type = "headlight", offset = Vector(87.7463,39.9172,14.8882),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"     },
        { type = "headlight", offset = Vector(94.0663,-27.1808,13.9511),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"    },
        { type = "headlight", offset = Vector(92.0956,-31.4171,14.2685),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"     },	
        { type = "headlight", offset = Vector(89.9658,-35.6671,14.5932),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"    },
        { type = "headlight", offset = Vector(87.7463,-39.9172,14.8882),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"     },
 
	{ type = "signal_left", offset = Vector( 33.288,50.7655,26.7812 ), dir = Vector( 1, 1, 0 ), color = Color(255,93,0), size = 10 },
        { type = "signal_right", offset = Vector( 33.288,-50.7655,26.7812 ), dir = Vector( 1, -1, 0 ), color = Color(255,93,0), size = 10 },			
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "veronss" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 700
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 2000 )

        self:SetDifferentialRatio( 0.55 )
        self:SetTransmissionEfficiency( 1 )
        self:SetPowerDistribution( -0.25 )
        self:SetBrakePower( 4000 )

        self:SetMinRPM( 700 ) 
        self:SetMaxRPM( 15000 ) 
        self:SetMinRPMTorque( 5200 )
        self:SetMaxRPMTorque( 6300 )

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 8 )
        self:SetSteerConeMaxSpeed( 1800 )
        self:SetSteerConeMaxAngle( 0.20 )
		self:SetCounterSteer ( 0.8 )

        self:SetForwardTractionMax( 5500 )
        self:SetForwardTractionBias( 0 )
        self:SetSideTractionMultiplier( 40 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 4500 ) 
        self:SetSideTractionMin( 1500 )

		self:SetTurboCharged( true )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -8,20,-6 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 4,-20,-6 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       

        self:CreateWheel( Vector(66.0662,38.1748,8 ), {
            model = "models/bugatti/wheel_veron.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 18
        } )

        self:CreateWheel( Vector(66.0662,-38.1748,8 ), {
            model = "models/bugatti/wheel_veron.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 18
        } )

        self:CreateWheel( Vector(-63.7277,39.26,8 ), {
            model = "models/bugatti/wheel_veron.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
            radius = 19
        } )

        self:CreateWheel( Vector(-63.7277,-39.26,8 ), {
            model = "models/bugatti/wheel_veron.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
            radius = 19
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


