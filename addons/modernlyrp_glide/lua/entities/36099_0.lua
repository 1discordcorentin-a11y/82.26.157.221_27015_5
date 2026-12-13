-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/36099.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Ferrari 360 Modena"
ENT.GlideCategory = "ModernlyRP 5"
ENT.ChassisModel = "models/ferrari/36099.mdl"
ENT.ExplosionGibs = { "models/ferrari/36099.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/36099.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 45 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -104.287,31.2176,2.19848 ), scale = 2 },
        { pos = Vector( -104.287,34.7981,2.19848 ), scale = 2 },
        { pos = Vector( -104.287,-31.2176,2.19848 ), scale = 2 },
        { pos = Vector( -104.287,-34.7981,2.19848 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -52.0816,0,23.3391 ), angle = Angle( 20, 0, 0 ), width = 20 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -52.0816,0,23.3391 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 95,29.2,20) },
        { offset = Vector( 95,-29.2,20) },
    }

    ENT.LightSprites = {
 
        { type = "reverse", offset = Vector( -102.807,35.1651,18.9611 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "reverse", offset = Vector( -102.807,-35.1651,18.9611 ), dir = Vector( -1, 0, 0 ), size = 15 },
 
	{ type = "brake", offset = Vector( -102.745,35.1649,21.9985 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,34.489,21.9223 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,33.8469,21.6977 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,33.271,21.3358 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,32.79,20.8549 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,32.4282,20.279 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,32.2035,19.637 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,32.1273,18.9611 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,32.2035,18.2852 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,32.4281,17.6432 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,32.79,17.0673 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,33.271,16.5864 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,33.8469,16.2245 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,34.489,15.9999 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,35.1648,15.9238 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,35.8408,15.9999 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,36.4829,16.2245 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,37.0588,16.5863 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,37.5397,17.0674 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,37.9016,17.6432 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,38.1263,18.2852 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,38.2025,18.9611 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,38.1263,19.637 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,37.9016,20.279 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,37.5397,20.8549 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,37.0587,21.3358 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,36.4828,21.6976 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,35.8408,21.9223 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,26.3075,21.9985 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,25.6315,21.9223 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,24.9893,21.6977 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,24.4133,21.3358 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,23.9323,20.8549 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,23.5704,20.279 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,23.3456,19.637 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,23.2695,18.9611 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,23.3456,18.2852 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,23.5704,17.6432 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,23.9323,17.0673 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,24.4133,16.5864 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,24.9893,16.2245 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,25.6315,15.9999 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,26.3075,15.9238 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,26.9835,15.9999 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,27.6256,16.2245 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,28.2016,16.5863 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,28.6827,17.0674 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,29.0446,17.6432 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,29.2693,18.2852 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,29.3455,18.9611 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,29.2693,19.637 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,29.0446,20.279 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,28.6827,20.8549 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,28.2016,21.3358 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,27.6256,21.6976 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,26.9835,21.9223 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-35.1649,21.9985 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-34.489,21.9223 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-33.8469,21.6977 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-33.271,21.3358 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-32.79,20.8549 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-32.4282,20.279 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-32.2035,19.637 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-32.1273,18.9611 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-32.2035,18.2852 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-32.4281,17.6432 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-32.79,17.0673 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-33.271,16.5864 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-33.8469,16.2245 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-34.489,15.9999 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-35.1648,15.9238 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-35.8408,15.9999 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-36.4829,16.2245 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-37.0588,16.5863 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-37.5397,17.0674 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-37.9016,17.6432 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-38.1263,18.2852 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-38.2025,18.9611 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-38.1263,19.637 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-37.9016,20.279 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-37.5397,20.8549 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-37.0587,21.3358 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-36.4828,21.6976 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -102.745,-35.8408,21.9223 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-26.3075,21.9985 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-25.6315,21.9223 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-24.9893,21.6977 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-24.4133,21.3358 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-23.9323,20.8549 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-23.5704,20.279 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-23.3456,19.637 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-23.2695,18.9611 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-23.3456,18.2852 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-23.5704,17.6432 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-23.9323,17.0673 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-24.4133,16.5864 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-24.9893,16.2245 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-25.6315,15.9999 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-26.3075,15.9238 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-26.9835,15.9999 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-27.6256,16.2245 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-28.2016,16.5863 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-28.6827,17.0674 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-29.0446,17.6432 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-29.2693,18.2852 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-29.3455,18.9611 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-29.2693,19.637 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-29.0446,20.279 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-28.6827,20.8549 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-28.2016,21.3358 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-27.6256,21.6976 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -105.747,-26.9835,21.9223 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
 
	{ type = "taillight", offset = Vector( -102.745,35.1649,21.9985 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,34.489,21.9223 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,33.8469,21.6977 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,33.271,21.3358 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,32.79,20.8549 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,32.4282,20.279 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,32.2035,19.637 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,32.1273,18.9611 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,32.2035,18.2852 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,32.4281,17.6432 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,32.79,17.0673 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,33.271,16.5864 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,33.8469,16.2245 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,34.489,15.9999 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,35.1648,15.9238 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,35.8408,15.9999 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,36.4829,16.2245 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,37.0588,16.5863 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,37.5397,17.0674 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,37.9016,17.6432 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,38.1263,18.2852 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,38.2025,18.9611 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,38.1263,19.637 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,37.9016,20.279 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,37.5397,20.8549 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,37.0587,21.3358 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,36.4828,21.6976 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,35.8408,21.9223 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,26.3075,21.9985 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,25.6315,21.9223 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,24.9893,21.6977 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,24.4133,21.3358 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,23.9323,20.8549 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,23.5704,20.279 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,23.3456,19.637 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,23.2695,18.9611 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,23.3456,18.2852 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,23.5704,17.6432 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,23.9323,17.0673 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,24.4133,16.5864 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,24.9893,16.2245 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,25.6315,15.9999 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,26.3075,15.9238 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,26.9835,15.9999 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,27.6256,16.2245 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,28.2016,16.5863 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,28.6827,17.0674 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,29.0446,17.6432 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,29.2693,18.2852 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,29.3455,18.9611 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,29.2693,19.637 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,29.0446,20.279 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,28.6827,20.8549 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,28.2016,21.3358 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,27.6256,21.6976 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,26.9835,21.9223 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-35.1649,21.9985 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-34.489,21.9223 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-33.8469,21.6977 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-33.271,21.3358 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-32.79,20.8549 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-32.4282,20.279 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-32.2035,19.637 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-32.1273,18.9611 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-32.2035,18.2852 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-32.4281,17.6432 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-32.79,17.0673 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-33.271,16.5864 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-33.8469,16.2245 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-34.489,15.9999 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-35.1648,15.9238 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-35.8408,15.9999 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-36.4829,16.2245 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-37.0588,16.5863 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-37.5397,17.0674 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-37.9016,17.6432 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-38.1263,18.2852 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-38.2025,18.9611 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-38.1263,19.637 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-37.9016,20.279 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-37.5397,20.8549 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-37.0587,21.3358 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-36.4828,21.6976 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -102.745,-35.8408,21.9223 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-26.3075,21.9985 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-25.6315,21.9223 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-24.9893,21.6977 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-24.4133,21.3358 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-23.9323,20.8549 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-23.5704,20.279 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-23.3456,19.637 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-23.2695,18.9611 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-23.3456,18.2852 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-23.5704,17.6432 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-23.9323,17.0673 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-24.4133,16.5864 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-24.9893,16.2245 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-25.6315,15.9999 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-26.3075,15.9238 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-26.9835,15.9999 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-27.6256,16.2245 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-28.2016,16.5863 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-28.6827,17.0674 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-29.0446,17.6432 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-29.2693,18.2852 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-29.3455,18.9611 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-29.2693,19.637 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-29.0446,20.279 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-28.6827,20.8549 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-28.2016,21.3358 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-27.6256,21.6976 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -105.747,-26.9835,21.9223 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
 
	 
        { type = "headlight", offset = Vector(87.5134,29.001,12.6668), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(87.5134,-29.001,12.6668), dir = Vector( 1, 0, 0 ), size = 15  },
        { type = "headlight", offset = Vector(87.5134,29.001,12.6668), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(87.5134,-29.001,12.6668), dir = Vector( 1, 0, 0 ), size = 15  },	
	 
        { type = "headlight", offset = Vector(87.5134,29.001,12.6668), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"  },
        { type = "headlight", offset = Vector(87.5134,-29.001,12.6668), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },				
        { type = "headlight", offset = Vector(87.5134,29.001,12.6668), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"  },
        { type = "headlight", offset = Vector(87.5134,-29.001,12.6668), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },	
 
         
	{ type = "signal_left", offset = Vector( -105.813,26.3075,18.9438 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_left", offset = Vector( 83.1326,40.1628,13.5341 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 10 },
	{ type = "signal_left", offset = Vector( 83.1326,40.1628,13.5341 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 10 },
	{ type = "signal_left", offset = Vector( 83.1326,40.1628,13.5341 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 10 },
	{ type = "signal_left", offset = Vector( 83.1326,40.1628,13.5341 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 10 },
         
	{ type = "signal_right", offset = Vector( -105.813,-26.3075,18.9438 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
	{ type = "signal_right", offset = Vector( 83.1326,-40.1628,13.5341 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 10 },
	{ type = "signal_right", offset = Vector( 83.1326,-40.1628,13.5341 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 10 },
	{ type = "signal_right", offset = Vector( 83.1326,-40.1628,13.5341 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 10 },
	{ type = "signal_right", offset = Vector( 83.1326,-40.1628,13.5341 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 10 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "california09" )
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
		
        self:SetSuspensionLength( 15 )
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

	self:CreateSeat( Vector( -13,20,-8), Angle( 0, -95, 0 ), Vector( 40, 80, 0 ), true )
        self:CreateSeat( Vector( -13,-17,-8), Angle( 0, -90, 0 ), Vector( 40, -80, 0 ), true )       

        self:CreateWheel( Vector( 58.789,41.3124,7 ), {
            model = "models/ferrari/wheel_36099.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 18.5
        } )

        self:CreateWheel( Vector( 58.789,-41.3124,7 ), {
            model = "models/ferrari/wheel_36099.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 18.5
        } )

        self:CreateWheel( Vector( -72.7608,40.3124,8 ), {
            model = "models/ferrari/wheel_36099.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
			radius = 18.5
        } )

        self:CreateWheel( Vector( -72.7608,-40.3124,8 ), {
            model = "models/ferrari/wheel_36099.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
			radius = 18.5
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


