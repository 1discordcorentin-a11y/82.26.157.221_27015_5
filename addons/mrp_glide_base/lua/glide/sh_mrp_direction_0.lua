-- oink.industries
-- lua source: addons/mrp_glide_base/lua/glide/sh_mrp_direction.lua























































Glide.MRP_Direction = Glide.MRP_Direction or {}

local D = Glide.MRP_Direction

 
 
D.DefaultGrip = D.DefaultGrip or 0.9

 
 
D.FORCE_TO_ACCEL = 600 / 9

 
 
D.FALLBACK_WHEELBASE = 110

 
 
D.Legacy = D.Legacy or false

local Atan, Deg, Min, Max = math.atan, math.deg, math.min, math.max

 
 
 
D.AERO_REF_SPEED = 200 / ( 3600 * 0.0000254 * 0.75 )
D.AERO_MAX_FACTOR = 1.5

 
 
 
 
 
 
 
 
 
D.LOW_SPEED_RATE = 1.3
D.HIGH_SPEED_RATE = 0.5

 
function D.RateFactor( speed )
    return D.LOW_SPEED_RATE - ( D.LOW_SPEED_RATE - D.HIGH_SPEED_RATE ) * Min( speed / D.AERO_REF_SPEED, 1 )
end




























D.ARCADE_FADE_SPEED = 90 / ( 3600 * 0.0000254 * 0.75 )

 
 
 
D.ASSIST_FADE_SPEED = 100 / ( 3600 * 0.0000254 * 0.75 )

 
 
 
 
 
D.ARCADE_LOW_SPEED = 40 / ( 3600 * 0.0000254 * 0.75 )
D.ARCADE_FULL_SPEED = 70 / ( 3600 * 0.0000254 * 0.75 )

local function smoothstep( a, b, x )
    local t = math.Clamp( ( x - a ) / ( b - a ), 0, 1 )
    return t * t * ( 3 - 2 * t )
end

 
 
 
 
 
D.LOW_STIFF_BOOST = 0.7
D.LOW_STIFF_END = 100 / ( 3600 * 0.0000254 * 0.75 )

function D.LowSpeedStiffness( speed )
    return 1 + D.LOW_STIFF_BOOST * ( 1 - smoothstep( D.ARCADE_LOW_SPEED, D.LOW_STIFF_END, speed ) )
end

 
 
function D.ArcadeWindow( speed, fade )
    local x = speed / fade
    x = x * x
    return smoothstep( D.ARCADE_LOW_SPEED, D.ARCADE_FULL_SPEED, speed ) / ( 1 + x * x )
end

function D.ArcadeMult( arcade, speed )
    if not arcade or arcade <= 1 then return 1 end

    return 1 + ( arcade - 1 ) * D.ArcadeWindow( speed, D.ARCADE_FADE_SPEED )
end

 
 
 
 
function D.AeroGrip( downforce, speed )
    if not downforce or downforce <= 0 then return 1 end

    local x = speed / D.AERO_REF_SPEED

    return 1 + downforce * Min( x * x, D.AERO_MAX_FACTOR )
end

 
 
 
 
 
 
function D.Limit( speed, maxAngle, wheelbase, latAccel )
    if speed < 1 or latAccel <= 0 then return maxAngle end

    return Min( maxAngle, Deg( Atan( wheelbase * latAccel / ( speed * speed ) ) ) )
end

 
 
 
 
function D.Wheelbase( wheels )
    local fx, fn, rx, rn = 0, 0, 0, 0

    for _, w in ipairs( wheels ) do
        if w.steer then
            fx, fn = fx + w.x, fn + 1
        else
            rx, rn = rx + w.x, rn + 1
        end
    end

    if fn < 1 or rn < 1 then return D.FALLBACK_WHEELBASE end

    local l = math.abs( fx / fn - rx / rn )

    return l > 10 and l or D.FALLBACK_WHEELBASE
end

 
 
 
 
function D.LateralCapacity( sideTractionSum, mass )
    return sideTractionSum * D.FORCE_TO_ACCEL / Max( mass, 1 )
end

if not SERVER then return end

local CurTime = CurTime
local IsValid = IsValid

 
 
 
 
function D.Read( ent, selfTbl )
    local cache = selfTbl.mrpDirection
    local now = CurTime()

    if cache and now < cache.nextRead then return cache end

    cache = cache or {}
    cache.nextRead = now + 0.5

    local wheels, traction = {}, 0

    for _, w in ipairs( selfTbl.wheels or {} ) do
        if IsValid( w ) and w.params then
            local p = w.params
            wheels[#wheels + 1] = { x = p.basePos and p.basePos[1] or 0, steer = ( p.steerMultiplier or 0 ) ~= 0 }
            traction = traction + ( p.sideTractionMax or 0 )
        end
    end

    local phys = ent:GetPhysicsObject()
    local mass = IsValid( phys ) and phys:GetMass() or 1000

    cache.wheelbase = D.Wheelbase( wheels )

     
     
     
    cache.yawScale = IsValid( phys ) and phys:GetInertia()[3] / 2.2 or mass
    cache.latAccel = D.LateralCapacity( traction, mass ) * ( selfTbl.MRPSteerGrip or D.DefaultGrip )

    selfTbl.mrpDirection = cache

    return cache
end

 
 
function D.Cone( ent, selfTbl, maxAngle, extraGrip )
    if maxAngle <= 0 then return 1 end

    local c = D.Read( ent, selfTbl )
    local latAccel = c.latAccel * ( selfTbl.mrpAeroGrip or 1 ) * ( extraGrip or 1 )
        * D.ArcadeMult( selfTbl.MRPArcade, selfTbl.totalSpeed or 0 )

    return D.Limit( selfTbl.totalSpeed or 0, maxAngle, c.wheelbase, latAccel ) / maxAngle
end

 
 
 
 
D.YAW_ASSIST_K = 4
D.ASSIST_ACCEL_RATIO = 1.2
D.SPIN_K = 12
D.SPIN_DAMP = 10
D.ASSIST_MIN_SPEED = 150    

local Rad, Tan, Atan2, Clamp, Abs = math.rad, math.tan, math.atan2, math.Clamp, math.abs

 
 
 
function D.YawTorque( ent, selfTbl, phys )
    local assist = selfTbl.MRPYawAssist or 0
    if assist <= 0 then return 0 end
    if ( selfTbl.groundedCount or 0 ) < 2 then return 0 end

    local fwd = selfTbl.forwardSpeed or 0
    if fwd < D.ASSIST_MIN_SPEED then return 0 end
    if selfTbl.GetInputBool( ent, 1, "handbrake", selfTbl ) then return 0 end

    local c = D.Read( ent, selfTbl )
    local mass = c.yawScale or phys:GetMass()
    local r = phys:GetAngleVelocity()[3]                  

     
     
    local vel = phys:GetVelocity()
    local vR = vel:Dot( ent:GetRight() )
    local beta = Deg( Atan2( vR, fwd ) )
    local slipMax = selfTbl.MRPSlipMax or 20

     
    local steer = selfTbl.steerAngle and selfTbl.steerAngle[2] or 0
    local target = Deg( fwd * Tan( Rad( steer ) ) / Max( c.wheelbase, 1 ) )

     
     
    local accel = c.latAccel * ( selfTbl.mrpAeroGrip or 1 ) * ( 1 + 0.5 * ( ( selfTbl.mrpTrailGrip or 1 ) - 1 ) )
    local rMax = Deg( accel * D.ASSIST_ACCEL_RATIO / fwd )
    target = Clamp( target, -rMax, rMax )

     
     
     
    local gain = 1
    if target * beta > 0 then
        gain = 1 - Clamp( ( Abs( beta ) - slipMax * 0.6 ) / ( slipMax * 0.4 ), 0, 1 )
    end

    local torque = mass * D.YAW_ASSIST_K * assist * gain * D.ArcadeWindow( fwd, D.ASSIST_FADE_SPEED ) * ( target - r )

     
     
    if Abs( beta ) > slipMax then
        torque = torque - mass * D.SPIN_K * ( Abs( beta ) - slipMax ) * ( beta > 0 and 1 or -1 )
        if r * beta > 0 then torque = torque - mass * D.SPIN_DAMP * r end
    end

    return torque
end

