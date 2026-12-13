-- oink.industries
-- lua source: addons/mrp_glide/lua/mrp_glide/cl_water.lua
 
 
 
 
 
 
 
 
 
 
 
 

MRP_Glide = MRP_Glide or {}
local GL = MRP_Glide

local NW_FILL = "MRPWaterFill"
local INTERVAL = 0.2

local IsValid = IsValid

local vehicles = {}    

hook.Add( "OnEntityCreated", "MRP_Glide.WaterFX", function( ent )
	timer.Simple( 0, function()
		if IsValid( ent ) and ent.IsGlideVehicle then vehicles[ent] = vehicles[ent] or {} end
	end )
end )

local function stop( fx, key )
	if fx[key] then
		fx[key]:Stop()
		fx[key] = nil
	end
end

local function loop( ent, fx, key, path, on )
	if not on then return stop( fx, key ) end
	if fx[key] and fx[key]:IsPlaying() then return end

	fx[key] = CreateSound( ent, path )
	fx[key]:SetSoundLevel( 70 )
	fx[key]:PlayEx( 0.8, 100 )
end

local function forget( ent )
	local fx = vehicles[ent]
	if not fx then return end

	stop( fx, "sink" )
	stop( fx, "drain" )
	vehicles[ent] = nil
end

hook.Add( "EntityRemoved", "MRP_Glide.WaterFX", function( ent, fullUpdate )
	 
	 
	if fullUpdate then
		local fx = vehicles[ent]
		if fx then stop( fx, "sink" ) stop( fx, "drain" ) end
		return
	end

	forget( ent )
end )

local function bubbles( ent, fill )
	local mins, maxs = ent:WorldSpaceAABB()
	local depth = 0

	local wl = ent:WaterLevel()
	if wl >= 3 then depth = 120 elseif wl >= 1 then depth = 40 end
	if depth <= 0 then return end

	effects.Bubbles( mins, Vector( maxs.x, maxs.y, mins.z + 8 ), math.random( 2, 4 ), depth, 15 )
end

local function drips( ent )
	local mins, maxs = ent:WorldSpaceAABB()
	local ed = EffectData()
	ed:SetOrigin( Vector( math.Rand( mins.x, maxs.x ), math.Rand( mins.y, maxs.y ), mins.z + 2 ) )
	ed:SetScale( 0.4 )
	util.Effect( "GlassImpact", ed )
end

timer.Create( "MRP_Glide.WaterFX", INTERVAL, 0, function()
	local cfg = GL.CFG and GL.CFG.Water
	if not cfg then return end

	local assets = GL.CFG.Assets
	local eye = EyePos()
	local maxDist = ( cfg.EffectsDistance or 2000 ) ^ 2

	for ent, fx in pairs( vehicles ) do
		if not IsValid( ent ) then
			forget( ent )
		else
			local fill = ent:GetNW2Float( NW_FILL, 0 )
			local wet = ent.GetWaterState and ent:GetWaterState() > 0
			local near = not ent:IsDormant() and eye:DistToSqr( ent:GetPos() ) < maxDist

			local sinking = near and wet and fill > 0 and fill < 1
			local draining = near and not wet and fill > 0

			loop( ent, fx, "sink", assets.WaterSink, cfg.Sounds and sinking )
			loop( ent, fx, "drain", assets.WaterDrain, cfg.Sounds and draining )

			if cfg.Particles then
				if sinking then bubbles( ent, fill ) elseif draining then drips( ent ) end
			end
		end
	end
end )

 
for _, ent in ents.Iterator() do
	if ent.IsGlideVehicle then vehicles[ent] = vehicles[ent] or {} end
end

