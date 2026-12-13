-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/entities/gt17.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Ford GT'17"
ENT.GlideCategory = "ModernlyRP 5"
ENT.ChassisModel = "models/ford/gt17.mdl"
ENT.ExplosionGibs = { "models/ford/gt17.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/gt17.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -185, 0, 40 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -112.47,4.81363,16.8174 ), scale = 2 },
        { pos = Vector( -112.47,-4.81363,16.8174 ), scale = 2 },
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
 
        { type = "reverse", offset = Vector( -111.525,2.05401,-1.16179 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -111.525,3.35074,-1.16179 ), dir = Vector( -1, 0, 0 ), size = 5 },
		{ type = "reverse", offset = Vector( -111.525,4.6915,-1.16179 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -111.525,6.03203,-1.16179 ), dir = Vector( -1, 0, 0 ), size = 5 },
		{ type = "reverse", offset = Vector( -111.525,7.51923,-1.16179 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -111.525,9.15652,-1.16179 ), dir = Vector( -1, 0, 0 ), size = 5 },
		{ type = "reverse", offset = Vector( -111.525,10.7842,-1.16179 ), dir = Vector( -1, 0, 0 ), size = 5 },
		{ type = "reverse", offset = Vector( -111.525,-2.05401,-1.16179 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -111.525,-3.35074,-1.16179 ), dir = Vector( -1, 0, 0 ), size = 5 },
		{ type = "reverse", offset = Vector( -111.525,-4.6915,-1.16179 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -111.525,-6.03203,-1.16179 ), dir = Vector( -1, 0, 0 ), size = 5 },
		{ type = "reverse", offset = Vector( -111.525,-7.51923,-1.16179 ), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -111.525,-9.15652,-1.16179 ), dir = Vector( -1, 0, 0 ), size = 5 },
		{ type = "reverse", offset = Vector( -111.525,-10.7842,-1.16179 ), dir = Vector( -1, 0, 0 ), size = 5 },
 
	{ type = "brake", offset = Vector( -102.585,36.5154,21.2157 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,36.0745,21.1897 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,35.6393,21.1145 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,35.2151,20.9909 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,34.8073,20.8207 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,34.4214,20.6059 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,34.0621,20.3493 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,33.7336,20.054 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,33.4401,19.7238 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,33.1855,19.3627 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,32.9729,18.9754 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,32.8051,18.5669 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,32.6841,18.1422 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,32.6114,17.7066 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,32.5878,17.2654 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,32.6139,16.8243 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,32.6892,16.389 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,32.8127,15.965 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,32.9829,15.5574 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,33.1977,15.1713 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,33.4544,14.8119 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,33.7496,14.4834 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,34.0799,14.19 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,34.4409,13.9354 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,34.828,13.7229 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,35.2367,13.555 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,35.6616,13.434 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,36.0972,13.3613 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,36.5384,13.3377 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,36.9795,13.3638 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,37.4146,13.4391 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,37.8387,13.5626 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,38.2464,13.7329 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,38.6324,13.9477 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,38.9918,14.2043 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,39.3202,14.4996 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,39.6136,14.8298 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,39.8682,15.1908 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,40.0808,15.5781 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,40.2487,15.9868 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,40.3697,16.4116 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,40.4424,16.8472 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,40.4659,17.2883 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,40.4398,17.7293 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,40.3646,18.1644 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,40.2411,18.5884 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,40.0709,18.9961 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,39.856,19.3822 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,39.5993,19.7418 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,39.3039,20.0704 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,38.9738,20.3636 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,38.613,20.618 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,38.2257,20.8307 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,37.8169,20.9986 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,37.392,21.1196 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,36.9565,21.1923 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-36.5154,21.2157 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-36.0745,21.1897 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-35.6393,21.1145 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-35.2151,20.9909 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-34.8073,20.8207 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-34.4214,20.6059 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-34.0621,20.3493 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-33.7336,20.054 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-33.4401,19.7238 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-33.1855,19.3627 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-32.9729,18.9754 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-32.8051,18.5669 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-32.6841,18.1422 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-32.6114,17.7066 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-32.5878,17.2654 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-32.6139,16.8243 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-32.6892,16.389 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-32.8127,15.965 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-32.9829,15.5574 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-33.1977,15.1713 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-33.4544,14.8119 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-33.7496,14.4834 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-34.0799,14.19 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-34.4409,13.9354 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-34.828,13.7229 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-35.2367,13.555 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-35.6616,13.434 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-36.0972,13.3613 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-36.5384,13.3377 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-36.9795,13.3638 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-37.4146,13.4391 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-37.8387,13.5626 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-38.2464,13.7329 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-38.6324,13.9477 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-38.9918,14.2043 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-39.3202,14.4996 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-39.6136,14.8298 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-39.8682,15.1908 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-40.0808,15.5781 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-40.2487,15.9868 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-40.3697,16.4116 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-40.4424,16.8472 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-40.4659,17.2883 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-40.4398,17.7293 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-40.3646,18.1644 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-40.2411,18.5884 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-40.0709,18.9961 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-39.856,19.3822 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-39.5993,19.7418 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-39.3039,20.0704 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-38.9738,20.3636 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-38.613,20.618 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-38.2257,20.8307 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-37.8169,20.9986 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-37.392,21.1196 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "brake", offset = Vector( -102.585,-36.9565,21.1923 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
 
	{ type = "taillight", offset = Vector( -102.585,36.5154,21.2157 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,36.0745,21.1897 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,35.6393,21.1145 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,35.2151,20.9909 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,34.8073,20.8207 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,34.4214,20.6059 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,34.0621,20.3493 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,33.7336,20.054 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,33.4401,19.7238 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,33.1855,19.3627 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,32.9729,18.9754 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,32.8051,18.5669 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,32.6841,18.1422 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,32.6114,17.7066 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,32.5878,17.2654 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,32.6139,16.8243 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,32.6892,16.389 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,32.8127,15.965 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,32.9829,15.5574 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,33.1977,15.1713 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,33.4544,14.8119 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,33.7496,14.4834 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,34.0799,14.19 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,34.4409,13.9354 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,34.828,13.7229 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,35.2367,13.555 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,35.6616,13.434 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,36.0972,13.3613 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,36.5384,13.3377 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,36.9795,13.3638 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,37.4146,13.4391 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,37.8387,13.5626 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,38.2464,13.7329 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,38.6324,13.9477 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,38.9918,14.2043 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,39.3202,14.4996 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,39.6136,14.8298 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,39.8682,15.1908 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,40.0808,15.5781 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,40.2487,15.9868 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,40.3697,16.4116 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,40.4424,16.8472 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,40.4659,17.2883 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,40.4398,17.7293 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,40.3646,18.1644 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,40.2411,18.5884 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,40.0709,18.9961 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,39.856,19.3822 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,39.5993,19.7418 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,39.3039,20.0704 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,38.9738,20.3636 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,38.613,20.618 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,38.2257,20.8307 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,37.8169,20.9986 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,37.392,21.1196 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,36.9565,21.1923 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-36.5154,21.2157 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-36.0745,21.1897 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-35.6393,21.1145 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-35.2151,20.9909 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-34.8073,20.8207 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-34.4214,20.6059 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-34.0621,20.3493 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-33.7336,20.054 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-33.4401,19.7238 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-33.1855,19.3627 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-32.9729,18.9754 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-32.8051,18.5669 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-32.6841,18.1422 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-32.6114,17.7066 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-32.5878,17.2654 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-32.6139,16.8243 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-32.6892,16.389 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-32.8127,15.965 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-32.9829,15.5574 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-33.1977,15.1713 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-33.4544,14.8119 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-33.7496,14.4834 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-34.0799,14.19 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-34.4409,13.9354 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-34.828,13.7229 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-35.2367,13.555 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-35.6616,13.434 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-36.0972,13.3613 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-36.5384,13.3377 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-36.9795,13.3638 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-37.4146,13.4391 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-37.8387,13.5626 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-38.2464,13.7329 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-38.6324,13.9477 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-38.9918,14.2043 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-39.3202,14.4996 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-39.6136,14.8298 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-39.8682,15.1908 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-40.0808,15.5781 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-40.2487,15.9868 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-40.3697,16.4116 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-40.4424,16.8472 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-40.4659,17.2883 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-40.4398,17.7293 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-40.3646,18.1644 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-40.2411,18.5884 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-40.0709,18.9961 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-39.856,19.3822 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-39.5993,19.7418 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-39.3039,20.0704 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-38.9738,20.3636 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-38.613,20.618 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-38.2257,20.8307 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-37.8169,20.9986 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-37.392,21.1196 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
	{ type = "taillight", offset = Vector( -102.585,-36.9565,21.1923 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 5 },
 
	 
        { type = "headlight", offset = Vector(93.1041,34.1787,13.9951),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(93.1041,-34.1787,13.9951),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },
        { type = "headlight", offset = Vector(93.1041,34.1787,13.9951),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(93.1041,-34.1787,13.9951),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },	
	 
        { type = "headlight", offset = Vector(93.1041,34.1787,13.9951),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"  },
        { type = "headlight", offset = Vector(93.1041,-34.1787,13.9951),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },				
        { type = "headlight", offset = Vector(93.1041,34.1787,13.9951),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"  },
        { type = "headlight", offset = Vector(93.1041,-34.1787,13.9951),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"   },	
 
         
	{ type = "signal_left", offset = Vector( -84.6775,47.7863,10.4108 ), dir = Vector( -1, 1, 0 ), color = Color(255,0,0), size = 10 },
	{ type = "signal_left", offset = Vector( 82.056,46.895,9.12517 ), dir = Vector( 1, 1, 0 ), color = Color(255,93,0), size = 10 },
         
	{ type = "signal_right", offset = Vector( -84.6775,-47.7863,10.4108 ), dir = Vector( -1, 1, 0 ), color = Color(255,0,0), size = 10 },
	{ type = "signal_right", offset = Vector( 82.056,-46.895,9.12517 ), dir = Vector( 1, 1, 0 ), color = Color(255,93,0), size = 10 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "gt17" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1000
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 10 )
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

	self:CreateSeat( Vector( -13,13,-11), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
        self:CreateSeat( Vector( -13,-13,-11), Angle( 0, -90, 0 ), Vector( 40, -80, 0 ), true )       

        self:CreateWheel( Vector( 64.1794,38.3423,8 ), {
            model = "models/ford/wheel_gt17.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 18
        } )

        self:CreateWheel( Vector( 64.1794,-38.3423,8 ), {
            model = "models/ford/wheel_gt17.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 18
        } )

        self:CreateWheel( Vector( -66.9201,39.8663,9 ), {
            model = "models/ford/wheel_gt17.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
           useModelSize = false,
			radius = 19
        } )

        self:CreateWheel( Vector( -66.9201,-39.8663,9 ), {
            model = "models/ford/wheel_gt17.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
           useModelSize = false,
			radius = 19
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


