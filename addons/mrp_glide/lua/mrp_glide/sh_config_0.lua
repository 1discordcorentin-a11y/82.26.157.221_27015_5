-- oink.industries
-- lua source: addons/mrp_glide/lua/mrp_glide/sh_config.lua
 
 
 
 
 
 
 
 
 

MRP_Glide = MRP_Glide or {}
local GL = MRP_Glide

GL.CFG = {
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	LicenseTypes = {},

	 
	 
	 
	 
	DriverSeat = 1,

	 
	 
	 
	 
	 
	NagDelay = 3,
}

 
 
 
 
 
 
 
 
 
 
 

GL.CFG.Water = {
	Enabled = true,

	 
	Default = {
		 
		Delay = 4,
		 
		 
		 
		FloodDepth = 0.3,
		 
		FillRate = 0.04,
		 
		DrainRate = 0.05,
		 
		 
		FloatLine = 0.35,
		 
		FloatOffset = 0,
		 
		NoseBias = 0.6,
		 
		 
		AirPocket = 0.6,
		 
		 
		VerticalDrag = 4,
		 
		HorizontalDrag = 1.5,
		 
		AngularDrag = 3,
	},

	 
	 
	 
	Physique = {
		CAR        = {},
		MOTORCYCLE = { NoseBias = 0.1, AirPocket = 0, FloatLine = 0.5 },
		TANK       = { FloatOffset = -15, NoseBias = 0.1, AirPocket = 0.1 },
		UNDEFINED  = { NoseBias = 0.2, AirPocket = 0.3 },
		 
	},

	 
	Types = {},

	 
	 
	EngineDrownFill = 0.15,

	 
	Sounds = true,
	Particles = true,
	EffectsDistance = 2000,
}

 
 
 
 
 
 
 
 
 

GL.CFG.Belt = {
	Enabled = true,

	 
	 
	 
	Types = {},

	 
	 
	 
	MinEjectKmh = 40,

	 
	 
	ChimeKmh = 10,

	 
	Cooldown = 0.5,

	 
	 
	 
	TakeOverRCD = true,
}

 
GL.CFG.Assets = {
	WaterSink   = "modernlyrp/glide/water_sink.wav",
	WaterDrain  = "modernlyrp/glide/water_drain.wav",
	 
	 
	BeltFasten  = "modernlyrp/glide/ceinture_bouclage.ogg",
	BeltRelease = "modernlyrp/glide/ceinture_retrait.ogg",
	BeltChime   = "modernlyrp/glide/belt_chime.wav",
	BeltIcon    = "vehicle_seatbelt.png",
}

 
 
function GL.KmhToUnits( kmh )
	return kmh / ( 3600 * 0.0000254 * 0.75 )
end

 
function GL.VehicleTypeName( veh )
	if not ( Glide and Glide.VEHICLE_TYPE ) then return nil end

	local id = veh.VehicleType or 0

	for name, value in pairs( Glide.VEHICLE_TYPE ) do
		if value == id then return name end
	end
end

