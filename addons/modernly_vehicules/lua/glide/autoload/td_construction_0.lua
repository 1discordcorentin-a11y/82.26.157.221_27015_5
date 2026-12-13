-- oink.industries
-- lua source: addons/modernly_vehicules/lua/glide/autoload/td_construction.lua














TDConstruction = TDConstruction or {}

 
list.Set( "GlideCategories", "ModernlyRP - Engins de chantier", {
    name = "ModernlyRP - Engins de chantier",
    icon = "glide/icons/truck.png"
} )

Glide.SetupInputGroup( "td_construction_controls" )
Glide.AddInputAction( "td_construction_controls", "td_arm_up", KEY_UP )
Glide.AddInputAction( "td_construction_controls", "td_arm_down", KEY_DOWN )
Glide.AddInputAction( "td_construction_controls", "td_tool_a", MOUSE_LEFT )
Glide.AddInputAction( "td_construction_controls", "td_tool_b", MOUSE_RIGHT )

if CLIENT then
    language.Add( "glide.input.td_construction_controls", "Engins de chantier" )
    language.Add( "glide.input.td_arm_up", "Lever (bras, flèche, benne, fourches)" )
    language.Add( "glide.input.td_arm_down", "Baisser (bras, flèche, benne, fourches)" )
    language.Add( "glide.input.td_tool_a", "Remonter le godet / sortir le télescopique / incliner le mât en arrière" )
    language.Add( "glide.input.td_tool_b", "Vider le godet / rentrer le télescopique / incliner le mât en avant" )
end

 
sound.Add( {
    name = "TDConstruction.HydraulicLoop",
    channel = CHAN_STATIC, volume = 0.8, level = 75, pitch = 100,
    sound = "td_construction/hydraulique_boucle.wav"
} )

sound.Add( {
    name = "TDConstruction.HydraulicStart",
    channel = CHAN_AUTO, volume = 0.7, level = 75, pitch = { 95, 105 },
    sound = { "td_construction/hydraulique_debut_1.wav", "td_construction/hydraulique_debut_2.wav" }
} )

sound.Add( {
    name = "TDConstruction.HydraulicStop",
    channel = CHAN_AUTO, volume = 0.8, level = 75, pitch = { 95, 105 },
    sound = { "td_construction/hydraulique_fin_1.wav", "td_construction/hydraulique_fin_2.wav" }
} )

local rad, deg, sin, cos, atan2, sqrt = math.rad, math.deg, math.sin, math.cos, math.atan2, math.sqrt

local function RotAbout( c, a, p )
    local s, k = sin( rad( a ) ), cos( rad( a ) )
    local x, z = p[1] - c[1], p[2] - c[2]
    return { c[1] + x * k - z * s, c[2] + x * s + z * k }
end

local function Ang( a, b ) return deg( atan2( b[2] - a[2], b[1] - a[1] ) ) end
local function Dist( a, b ) return sqrt( ( b[1] - a[1] ) ^ 2 + ( b[2] - a[2] ) ^ 2 ) end
local function Wrap( a ) return ( a + 540 ) % 360 - 180 end

 
local function Circles( c0, r0, c1, r1, near )
    local d = Dist( c0, c1 )
    local a = ( r0 * r0 - r1 * r1 + d * d ) / ( 2 * d )
    local h = sqrt( math.max( 0, r0 * r0 - a * a ) )
    local mx, mz = c0[1] + a * ( c1[1] - c0[1] ) / d, c0[2] + a * ( c1[2] - c0[2] ) / d
    local s1 = { mx + h * ( c1[2] - c0[2] ) / d, mz - h * ( c1[1] - c0[1] ) / d }
    local s2 = { mx - h * ( c1[2] - c0[2] ) / d, mz + h * ( c1[1] - c0[1] ) / d }
    return Dist( s1, near ) < Dist( s2, near ) and s1 or s2
end

 
 
function TDConstruction.SolveZBar( spec, boom, bucket )
    local pv = spec.pivots
    local B2b = RotAbout( pv.bucket, bucket, pv.bucket_link )
    local Q2b = Circles( pv.bellcrank, Dist( pv.bellcrank, pv.tilt_link ), B2b, Dist( pv.tilt_link, pv.bucket_link ), pv.tilt_link )
    local psi = Wrap( Ang( pv.bellcrank, Q2b ) - Ang( pv.bellcrank, pv.tilt_link ) )
    local linkAbs = Wrap( Ang( Q2b, B2b ) - Ang( pv.tilt_link, pv.bucket_link ) )
    local Q1w = RotAbout( pv.boom, boom, RotAbout( pv.bellcrank, psi, pv.tilt_rod ) )
    local alpha = Wrap( Ang( pv.tilt_cyl, Q1w ) - Ang( pv.tilt_cyl, pv.tilt_rod ) )
    local Ew = RotAbout( pv.boom, boom, pv.lift_rod )
    local beta = Wrap( Ang( pv.lift_cyl, Ew ) - Ang( pv.lift_cyl, pv.lift_rod ) )

    return {
        boom = boom,
        bucket = bucket,
        bellcrank = psi,
        tilt_link = Wrap( linkAbs - psi ),
        tilt_rod = Wrap( alpha - boom - psi ),
        tilt_cyl = alpha,
        lift_cyl = beta,
        lift_rod = Wrap( beta - boom )
    }
end

 
 
function TDConstruction.SolveReach( spec, boom, ext )
    local pv = spec.pivots
    local Ew = RotAbout( pv.boom, boom, pv.lift_rod )
    local beta = Wrap( Ang( pv.lift_cyl, Ew ) - Ang( pv.lift_cyl, pv.lift_rod ) )
    local ax = rad( spec.extAxis )

    return {
        boom = boom,
        spreader = -boom,
        lift_cyl = beta,
        lift_rod = Wrap( beta - boom )
    }, {
        boom_ext = { ext * cos( ax ), ext * sin( ax ) }
    }
end

 
 
function TDConstruction.SolveTipper( spec, bed )
    local pv = spec.pivots
    local base, pin = pv.ram, spec.ramPin
    local Pw = RotAbout( pv.bed, bed, pin )
    local L0 = Dist( base, pin )
    local e = Dist( base, Pw ) - L0
    local n = spec.ramStages
    local ux, uz = ( pin[1] - base[1] ) / L0, ( pin[2] - base[2] ) / L0

    local rel, trans = { bed = bed, ram = Wrap( Ang( base, Pw ) - Ang( base, pin ) ) }, {}

    for k = 1, n - 1 do
        trans["ram_" .. k] = { ux * e / ( n - 1 ), uz * e / ( n - 1 ) }
    end

    return rel, trans
end

local function Tipper( hinge, ramBase, ramPin )
    return {
        solve = TDConstruction.SolveTipper,
        pivots = { bed = hinge, ram = ramBase, ram_1 = ramBase, ram_2 = ramBase, ram_3 = ramBase, ram_4 = ramBase },
        ramPin = ramPin, ramStages = 5,
        armMin = 0, armMax = 45, armSpeed = 9,    
        toolMin = 0, toolMax = 0, toolSpeed = 0   
    }
end

 
 
function TDConstruction.SolveForklift( spec, lift, tilt )
    local pv = spec.pivots
    local Ew = RotAbout( pv.mast, tilt, spec.tiltBoss )

    return {
        mast = tilt,
        tilt_cyl = Wrap( Ang( pv.tilt_cyl, Ew ) - Ang( pv.tilt_cyl, spec.tiltBoss ) )
    }, {
        mast_inner = { 0, lift / 2 },
        carriage = { 0, lift / 2 }
    }
end

 
TDConstruction.FORKLIFT = {
    solve = TDConstruction.SolveForklift,
    pivots = {
        mast = { 33, -16 },
        mast_inner = { 45, -32 },
        carriage = { 50, -27 },
        tilt_cyl = { 26.44, -7.56 }
    },
    tiltBoss = { 44.93, -0.6 },
    armMin = 0, armMax = 100, armSpeed = 30,    
    toolMin = -5, toolMax = 8, toolSpeed = 6    
}

 
TDConstruction.TIPPER_TD1 = Tipper( { -171.24, -6.17 }, { -38, -12.5 }, { -7, -11.6 } )
TDConstruction.TIPPER_TD2 = Tipper( { -158.2, 6.74 }, { 0, 2 }, { 40, 14 } )

 
TDConstruction.LOADER = {
    solve = TDConstruction.SolveZBar,
    pivots = {
        boom = { 36.8, 23.7 },
        bucket = { 129.8, -39.2 },
        bellcrank = { 100.79, -3.39 },
        tilt_link = { 95.75, -40.0 },
        bucket_link = { 123.4, -23.7 },
        tilt_rod = { 92.5, 23.25 },
        tilt_cyl = { 42.5, 23.93 },
        lift_cyl = { 31.73, -29.92 },
        lift_rod = { 52.32, 6.72 }
    },
    armMin = 0, armMax = 75, armSpeed = 18,        
    toolMin = -50, toolMax = 45, toolSpeed = 35,   

     
    ToolMin = function( spec, arm ) return spec.toolMin * math.Clamp( arm / 30, 0, 1 ) end
}

 
TDConstruction.REACH_STACKER = {
    solve = TDConstruction.SolveReach,
    pivots = {
        boom = { -147.6, 162.6 },
        boom_ext = { -147.6, 162.6 },
        spreader = { 262.0, 248.0 },
        lift_cyl = { 97.0, 98.4 },
        lift_rod = { 23.5, 215.2 }
    },
    extAxis = 12.29,                                
    armMin = -12, armMax = 30, armSpeed = 8,        
    toolMin = 0, toolMax = 150, toolSpeed = 45      
}

if SERVER then
     
    function TDConstruction.ThinkHydraulics( ent, spec, dt )
        local arm, tool = ent:GetArmAngle(), ent:GetToolValue()

        if ent:GetEngineState() == 2 then
            local armDir = ( ent:GetInputBool( 1, "td_arm_up" ) and 1 or 0 ) - ( ent:GetInputBool( 1, "td_arm_down" ) and 1 or 0 )
            local toolDir = ( ent:GetInputBool( 1, "td_tool_a" ) and 1 or 0 ) - ( ent:GetInputBool( 1, "td_tool_b" ) and 1 or 0 )

            arm = math.Clamp( arm + armDir * spec.armSpeed * dt, spec.armMin, spec.armMax )
            tool = tool + toolDir * spec.toolSpeed * dt
        end

        tool = math.Clamp( tool, spec.ToolMin and spec.ToolMin( spec, arm ) or spec.toolMin, spec.toolMax )

        if arm ~= ent:GetArmAngle() then ent:SetArmAngle( arm ) end
        if tool ~= ent:GetToolValue() then ent:SetToolValue( tool ) end
    end
end

if CLIENT then
    local ManipulateBoneAngles = FindMetaTable( "Entity" ).ManipulateBoneAngles
    local ManipulateBonePosition = FindMetaTable( "Entity" ).ManipulateBonePosition

     
     
    local function UpdateSound( ent, targetArm, targetTool )
        local now = CurTime()

        if ent.tdSndArm ~= targetArm or ent.tdSndTool ~= targetTool then
            if ent.tdSndArm ~= nil then ent.tdMoveTime = now end
            ent.tdSndArm, ent.tdSndTool = targetArm, targetTool
        end

        local moving = ent.tdMoveTime ~= nil and now - ent.tdMoveTime < 0.15

        if moving and not ent.tdMoving then
            ent.tdMoving = true
            ent:EmitSound( "TDConstruction.HydraulicStart" )
            ent.tdLoop = ent.tdLoop or CreateSound( ent, "TDConstruction.HydraulicLoop" )
            ent.tdLoop:PlayEx( 0, 100 )
            ent.tdLoop:ChangeVolume( 0.8, 0.2 )

        elseif not moving and ent.tdMoving then
            ent.tdMoving = false
            ent:EmitSound( "TDConstruction.HydraulicStop" )
            if ent.tdLoop then ent.tdLoop:FadeOut( 0.25 ) end
        end
    end

     
    function TDConstruction.UpdateBones( ent, spec )
        local dt = FrameTime()
        local targetArm, targetTool = ent:GetArmAngle(), ent:GetToolValue()

        UpdateSound( ent, targetArm, targetTool )

        ent.tdArm = Lerp( math.min( 1, dt * 15 ), ent.tdArm or targetArm, targetArm )
        ent.tdTool = Lerp( math.min( 1, dt * 15 ), ent.tdTool or targetTool, targetTool )

        if ent.tdLastArm == ent.tdArm and ent.tdLastTool == ent.tdTool and ent.tdBonesModel == ent:GetModel() then return end
        ent.tdLastArm, ent.tdLastTool = ent.tdArm, ent.tdTool

        if ent.tdBonesModel ~= ent:GetModel() then
            ent.tdBonesModel = ent:GetModel()
            ent.tdBones = {}
            for name in pairs( spec.pivots ) do
                local id = ent:LookupBone( name )
                if id then ent.tdBones[name] = id end
            end
        end

        local rel, trans = spec.solve( spec, ent.tdArm, ent.tdTool )

        for name, id in pairs( ent.tdBones ) do
             
            local a = rel[name]
            if a then ManipulateBoneAngles( ent, id, Angle( -a, 0, 0 ), false ) end

            local t = trans and trans[name]
            if t then ManipulateBonePosition( ent, id, Vector( t[1], 0, t[2] ), false ) end
        end
    end
end

