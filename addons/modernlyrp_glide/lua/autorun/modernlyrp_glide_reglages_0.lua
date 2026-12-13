-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/autorun/modernlyrp_glide_reglages.lua























AddCSLuaFile()

local AVANT, ARRIERE, LATERAL = 1, 2, 3

 
local POSE_PASSAGER = {
    ["ValveBiped.Bip01_L_UpperArm"] = Angle( 20, 50, 0 ),
    ["ValveBiped.Bip01_R_UpperArm"] = Angle( -20, 50, 0 ),
    ["ValveBiped.Bip01_L_Forearm"] = Angle( 0, -20, 0 ),
    ["ValveBiped.Bip01_R_Forearm"] = Angle( 0, -20, 0 ),
}

 
local POSE_ARRIERE = table.Copy( POSE_PASSAGER )
POSE_ARRIERE["ValveBiped.Bip01_L_Calf"] = Angle( 0, 35, 0 )
POSE_ARRIERE["ValveBiped.Bip01_R_Calf"] = Angle( 0, 35, 0 )
local POSTURE_ARRIERE = { sequence = "drive_jeep", pose = POSE_ARRIERE }

 
local POSE_NEUTRE = {}
for nom in pairs( POSE_PASSAGER ) do POSE_NEUTRE[nom] = Angle() end
for nom in pairs( POSTURE_ARRIERE.pose or {} ) do POSE_NEUTRE[nom] = Angle() end

 
local VOITURES = {
    ["009"] = true, ["135"] = true, ["36099"] = true, ["599xx"] = true, ["arnage"] = true, ["camaro17"] = true,
    ["chalengerdemon"] = true, ["chargerhellcat"] = true, ["chiron"] = true, ["cobaltss"] = true,
    ["corvete14"] = true, ["corvete20"] = true, ["cumtinentalsuperpuper"] = true, ["dart68"] = true,
    ["dirt_s_burton_beachcomber"] = true, ["dirt_s_duke_coupe"] = true, ["dirt_s_larock_sprinter"] = true,
    ["dirt_s_robson_avenger"] = true, ["dirt_s_zenden_cup"] = true, ["eldorado"] = true,
    ["exid_1982_ford_e_150_commercial_van"] = true, ["exid_1986_gmc_sierra"] = true, ["exid_1987_jeep_wrangler"] = true,
    ["exid_1994_jeep_grand_cherokee_zj"] = true, ["exid_2002_ford_f_250"] = true, ["exid_2003_ford_excursion"] = true,
    ["exid_2027_audi_rs5_sportback"] = true, ["exid_volkswagen_golf_mk3"] = true, ["focusst"] = true, ["fusion"] = true,
    ["gt17"] = true, ["gtav_cheval_marshall"] = true, ["gtav_vapid_liberator"] = true, ["honcivicmugen"] = true,
    ["honcivicvti"] = true, ["honfit"] = true, ["honnsx17"] = true, ["impala64"] = true, ["jagcx75"] = true,
    ["koeageraone1"] = true, ["laferrari"] = true, ["lamhuracan14"] = true, ["lamreuvelto23"] = true,
    ["lamsestoelemento10"] = true, ["lamurus18"] = true, ["m330"] = true, ["m4"] = true, ["m590"] = true,
    ["mustang500"] = true, ["q7"] = true, ["r818"] = true, ["ramsrt10"] = true, ["raptorsvt"] = true,
    ["shelbyomni"] = true, ["spark"] = true, ["tt"] = true, ["veronss"] = true, ["vipersrt10"] = true, ["x5"] = true,
}

 
local SIEGES = {
     
     
     
     
     
    ["impala64"] = { deplace = { [3] = Vector( -27, 18, -8 ), [4] = Vector( -27, -18, -8 ) } },
    ["q7"] = { deplace = { [3] = Vector( -34, 17, -2 ), [4] = Vector( -34, -17, -2 ) } },
    ["x5"] = { deplace = { [4] = Vector( -38, -17, 1 ) } },
    ["m590"] = { deplace = { [3] = Vector( -38, 16, -5 ), [4] = Vector( -38, -17, -5 ) } },
    ["fusion"] = { deplace = { [3] = Vector( -30, 15, -6 ), [4] = Vector( -30, -15, -6 ) } },
    ["lamurus18"] = { deplace = { [1] = Vector( -6, 17, 9 ), [3] = Vector( -33, 17, 10 ), [4] = Vector( -33, -17, 10 ) } },
    ["exid_2027_audi_rs5_sportback"] = { deplace = { [3] = Vector( -36, -17, -1 ), [4] = Vector( -36, 17, -1 ) } },
    ["exid_volkswagen_golf_mk3"] = { deplace = { [3] = Vector( -36, -17, -6 ), [4] = Vector( -36, 17, -6 ) } },
    ["exid_1987_jeep_wrangler"] = { deplace = { [3] = Vector( -52, -14, -11 ), [4] = Vector( -52, 14, -11 ) } },
    ["exid_1994_jeep_grand_cherokee_zj"] = { deplace = { [3] = Vector( -30, -20, -7 ), [4] = Vector( -30, 20, -7 ) } },
    ["exid_2002_ford_f_250"] = { deplace = { [3] = Vector( -7, -25, -2 ), [4] = Vector( -7, 25, -2 ) } },
     
    ["chargerhellcat"] = {
         
        deplace = { [1] = Vector( -16.2, 18.36, -9 ) },
        ajout = {
            { Vector( -49.7, 18.4, -7.6 ), Angle( 0, -90, 0 ), Vector( -32, 86, 54 ) },
            { Vector( -49.7, -18.4, -7.6 ), Angle( 0, -90, 0 ), Vector( -32, -86, 54 ) },
        },
    },
     
     
    ["chalengerdemon"] = { deplace = { [1] = Vector( -22.25, 16.91, 6.8 ) } },
     
     
     
    ["cobaltss"] = {
        deplace = { [1] = Vector( -18, 16, -9 ) },
        ajout = {
            { Vector( -52, 15, -10 ), Angle( 0, -90, 0 ), Vector( 0, 80, 50 ) },
            { Vector( -52, -15, -10 ), Angle( 0, -90, 0 ), Vector( 0, -80, 50 ) },
        },
    },
    ["spark"] = {
        deplace = { [1] = Vector( -11, -11, -9 ) },
        ajout = {
            { Vector( -34, -11, -6 ), Angle( 0, -90, 0 ), Vector( 0, -80, 50 ) },
            { Vector( -34, 11, -6 ), Angle( 0, -90, 0 ), Vector( 0, 80, 50 ) },
        },
        avant = Vector( 0, 0, 3 ),
    },
    ["shelbyomni"] = {
        ajout = {
            { Vector( -45, 14, -6 ), Angle( 0, -90, 0 ), Vector( 0, 80, 50 ) },
            { Vector( -45, -14, -6 ), Angle( 0, -90, 0 ), Vector( 0, -80, 50 ) },
        },
        avant = Vector( 0, 0, 3 ),
    },
    ["focusst"] = {
        ajout = {
            { Vector( -45, -15, -7 ), Angle( 0, -90, 0 ), Vector( 0, -80, 0 ) },
            { Vector( -45, 15, -7 ), Angle( 0, -90, 0 ), Vector( 0, 80, 0 ) },
        },
    },
    ["honcivicvti"] = {
        ajout = {
            { Vector( -51, -13, 1 ), Angle( 0, -90, 0 ), Vector( 0, -80, 0 ) },
            { Vector( -51, 13, 1 ), Angle( 0, -90, 0 ), Vector( 0, 80, 0 ) },
        },
        avant = Vector( 0, 0, 4 ),
    },
     
    ["honfit"] = {
        deplace = { [1] = Vector( -17, 13, -1 ), [3] = Vector( -45, 13, 3 ), [4] = Vector( -45, -13, 3 ) },
        avant = Vector( 0, 0, 3 ),
    },
    ["eldorado"] = {
        deplace = { [1] = Vector( -2, 17.5, -8 ) },
        ajout = {
            { Vector( -37, 17, -10 ), Angle( 0, -90, 0 ), Vector( -20, 80, 50 ) },
            { Vector( -37, -17, -10 ), Angle( 0, -90, 0 ), Vector( -20, -80, 50 ) },
        },
    },
    ["cumtinentalsuperpuper"] = {
        deplace = { [1] = Vector( -9, 19, 1 ) },
        ajout = {
            { Vector( -50, 17, 1 ), Angle( 0, -90, 0 ), Vector( 0, 80, 0 ) },
            { Vector( -50, -17, 1 ), Angle( 0, -90, 0 ), Vector( 0, -80, 0 ) },
        },
    },
    ["135"] = {
        deplace = { [1] = Vector( -15.5, 16, -7 ) },
        ajout = {
            { Vector( -45, 14, -7 ), Angle( 0, -90, 0 ), Vector( 0, 80, 50 ) },
            { Vector( -45, -14, -7 ), Angle( 0, -90, 0 ), Vector( 0, -80, 50 ) },
        },
    },
    ["m330"] = {
        deplace = { [1] = Vector( -11, 14, -5 ) },
        ajout = {
            { Vector( -45, 14, -3 ), Angle( 0, -90, 0 ), Vector( 0, 80, 50 ) },
            { Vector( -45, -14, -3 ), Angle( 0, -90, 0 ), Vector( 0, -80, 50 ) },
        },
    },
    ["m4"] = {
        deplace = { [1] = Vector( -14.5, 16, 3 ) },
        ajout = {
            { Vector( -50, 15, 3 ), Angle( 0, -90, 0 ), Vector( 0, 80, 50 ) },
            { Vector( -50, -15, 3 ), Angle( 0, -90, 0 ), Vector( 0, -80, 50 ) },
        },
    },
     
    ["chiron"] = { deplace = { [1] = Vector( -3, 20, -6 ) } },
    ["corvete14"] = { deplace = { [1] = Vector( -33.3, 17, -7 ) } },
    ["jagcx75"] = { deplace = { [1] = Vector( -5, 16, 2 ) } },
    ["koeageraone1"] = { deplace = { [1] = Vector( -6, 17, 6 ) } },
    ["lamreuvelto23"] = { deplace = { [1] = Vector( -6.2, 17, -1 ) } },
    ["raptorsvt"] = { deplace = { [1] = Vector( 0, 24, 6 ) } },
    ["gt17"] = { deplace = { [1] = Vector( -11, 13, -11 ) }, avant = Vector( 0, 0, 3 ) },
    ["honcivicmugen"] = { deplace = { [1] = Vector( -13.4, -14, 2 ) }, avant = Vector( 0, 0, 3 ) },
    ["laferrari"] = { deplace = { [1] = Vector( -5, 17, -10 ) }, avant = Vector( 0, 0, 1 ) },
    ["lamsestoelemento10"] = { deplace = { [1] = Vector( -14.3, 17, 1 ) }, avant = Vector( 0, 0, -2 ) },
     
    ["599xx"] = { avant = Vector( 0, 0, 3 ) },
    ["r818"] = { avant = Vector( 0, 0, 3 ) },
    ["tt"] = { avant = Vector( 0, 0, 4 ) },
    ["dart68"] = { avant = Vector( 0, 0, 1 ) },
    ["dirt_s_robson_avenger"] = { avant = Vector( 0, 0, 1 ) },
    ["exid_1982_ford_e_150_commercial_van"] = { avant = Vector( -3, 0, 0 ) },
    ["exid_1986_gmc_sierra"] = { avant = Vector( -2, 0, 0 ) },
     
    ["glide_mt07"] = { deplace = { [2] = Vector( -33, 0, 7 ) } },
    ["glide_mt25"] = { deplace = { [2] = Vector( -27, 0, 9 ) } },
}

 
 
local BRAS_PLIES = {
    ["ValveBiped.Bip01_L_Forearm"] = Angle( -10, -50, 0 ), ["ValveBiped.Bip01_R_Forearm"] = Angle( 10, -50, 0 ),
    ["ValveBiped.Bip01_L_UpperArm"] = Angle( 5, 30, 0 ), ["ValveBiped.Bip01_R_UpperArm"] = Angle( -5, 30, 0 ),
}
local BRAS_TENDUS = {
    ["ValveBiped.Bip01_L_Forearm"] = Angle(), ["ValveBiped.Bip01_R_Forearm"] = Angle(),
    ["ValveBiped.Bip01_L_UpperArm"] = Angle(), ["ValveBiped.Bip01_R_UpperArm"] = Angle(),
}
local BRAS = {
     
    ["spark"] = BRAS_PLIES,
    ["focusst"] = BRAS_PLIES,
     
    ["honfit"] = BRAS_TENDUS,
}

 
 
 
local CONDUCTEUR = {
    ["009"] = { Vector( -28, 18, -10 ), { 10, -35 } },
    ["599xx"] = { Vector( -28, 17, -10 ), { 20, -50 } },
    ["arnage"] = { Vector( -10.5, 19, 12.5 ), { 30, -35 } },
    ["brute_bastion_fdlc"] = { Vector( 49.5, 21, 27 ) },
    ["brute_stockade_fdlc_rescue"] = { Vector( 67, 25, 6 ), { 10, 0 } },
    ["brute_stockade_gruppe6"] = { Vector( 22.5, 31, 29 ), { 0, 15 } },
    ["camaro17"] = { Vector( -16.5, 17, -5.5 ), { 20, -50 } },
    ["chalengerdemon"] = { Vector( -21.8, 16.9, 6.8 ), { -10, 0 } },
    ["corvete20"] = { Vector( -11, 16, -6 ), { 20, -20 } },
    ["dart68"] = { Vector( -5, 14, -11 ), { 20, -35 } },
    ["declasse_granger_retro_fdlc"] = { Vector( 4.5, 20, -1.5 ), { 0, 15 } },
    ["dirt_s_duke_coupe"] = { Vector( -43, 14, -9 ), { 10, -20 } },
    ["dirt_s_larock_sprinter"] = { Vector( -39.5, 0, 1 ), { 10, 15 } },
    ["dirt_s_robson_avenger"] = { Vector( -30, 12, -4.5 ), { 10, 0 } },
    ["exid_1986_gmc_sierra"] = { Vector( 2, 22.5, -22.5 ), { 0, 15 } },
    ["exid_1987_jeep_wrangler"] = { Vector( -24.5, 18.5, -12.5 ) },
    ["exid_1994_jeep_grand_cherokee_zj"] = { Vector( -4.5, 24, -6 ), { 10, 0 } },
    ["exid_2003_ford_excursion"] = { Vector( 9, 20.5, -3 ), { 10, 0 } },
    ["glide_towtruck"] = { Vector( 40.5, 24.1, 15 ), { 0, 15 } },
    ["gtav_cheval_marshall"] = { Vector( 2.5, 19, 13.5 ), { 10, 0 } },
    ["gtav_hauler"] = { Vector( 90.5, 35, 21 ), { 0, 15 } },
    ["gtav_vapid_liberator"] = { Vector( 8, 19, 13.5 ), { 10, 0 } },
    ["honcivicvti"] = { Vector( -18, -13, -2 ) },
    ["honnsx17"] = { Vector( -18.5, -18, -8.5 ), { 20, -50 } },
    ["impala64"] = { Vector( -8, 18, -10 ), { 20, -35 } },
    ["lamhuracan14"] = { Vector( -12.5, 18.6, 1.5 ) },
    ["m590"] = { Vector( -8, 16, -4.5 ), { 20, -35 } },
    ["mtl_firetruck1"] = { Vector( 118, 28, -5.5 ), { 10, 0 } },
    ["mtl_firetruck2"] = { Vector( 128.5, 29, -2 ), { 0, 30 } },
    ["mtl_firetruck_ladder"] = { Vector( 127.5, 29, -5 ), { 0, 15 } },
    ["mtl_firetruck_tiller"] = { Vector( 127.5, 29, -5 ), { 0, 15 } },
    ["mustang500"] = { Vector( -13.5, 16, -7 ), { 30, -50 } },
    ["r818"] = { Vector( -15, 16, -12 ), { 20, -35 } },
    ["ramsrt10"] = { Vector( 2.5, 23, 5.5 ), { 30, -50 } },
    ["raptorsvt"] = { Vector( 0, 24, 5.5 ), { 0, 15 } },
    ["rde_declasse_angora_noose"] = { Vector( 6.5, 20, -6.5 ) },
    ["rde_declasse_angora_police"] = { Vector( 6.5, 20, -6.5 ) },
    ["rde_declasse_yosemite_police"] = { Vector( 6.5, 20, -6.5 ) },
    ["rde_vapid_scout_police"] = { Vector( -15, 20, -18 ) },
    ["td2_loader01_glide"] = { Vector( -29, 0, 84 ), { 0, 30 } },
    ["td2_truck01_tipper_glide"] = { Vector( 57, 18, 22 ), { -10, 30 } },
    ["td_forklift_glide"] = { Vector( -17, 0, -2.5 ), { 10, 30 } },
    ["td_loader_glide"] = { Vector( -28, 0, 16 ), { 10, 30 } },
    ["td_loaderfork_glide"] = { Vector( -28, 0, 15 ), { 10, 30 } },
    ["vapid_sandking_ambulance"] = { Vector( 16, 22, 9 ), { 0, 30 } },
    ["veronss"] = { Vector( 9.5, 20, -6.5 ), { 20, -50 } },
    ["vipersrt10"] = { Vector( -28.5, 19, -7 ), { 20, -35 } },
    ["x5"] = { Vector( -8.5, 17, 0 ), { 20, -50 } },
}

local function poseBras( angles )
    local bras, avant = Angle( 0, angles[1], 0 ), Angle( 0, angles[2], 0 )
    return {
        ["ValveBiped.Bip01_L_UpperArm"] = bras, ["ValveBiped.Bip01_R_UpperArm"] = bras,
        ["ValveBiped.Bip01_L_Forearm"] = avant, ["ValveBiped.Bip01_R_Forearm"] = avant,
    }
end

 
 
local MOTEUR = {
     
    ["lamurus18"] = { masse = 2100 },
}

 
 
 
local ECHELLE = {
     
     
    ["chargerhellcat"] = 1.08,
    ["chalengerdemon"] = 0.89,
}

 
local VUE = {
     
    ["chargerhellcat"] = 8,
}

local REGLAGES_MOTEUR = {
    pont = "SetDifferentialRatio", coupleMin = "SetMinRPMTorque", coupleMax = "SetMaxRPMTorque",
    regimeMax = "SetMaxRPM", efficacite = "SetTransmissionEfficiency", freins = "SetBrakePower",
}

 
local function occupant( vehicle, seatIndex )
    for _, ply in player.Iterator() do
        if ply:GlideGetVehicle() == vehicle and ply:GlideGetSeatIndex() == seatIndex then
            return ply, ply:GetVehicle()
        end
    end
end

 
local function posture( vehicle, seatIndex )
    local ply, seat = occupant( vehicle, seatIndex )
    if not IsValid( ply ) then return "drive_jeep", POSE_PASSAGER end
    if ply:GetAllowWeaponsInVehicle() and IsValid( ply:GetActiveWeapon() ) then return "sit", POSE_NEUTRE end

    local rang = IsValid( seat ) and seat:GetNWInt( "MRP_Rang", AVANT ) or AVANT
    if rang == LATERAL then return "sit", POSE_NEUTRE end
    if rang == ARRIERE then return POSTURE_ARRIERE.sequence, POSTURE_ARRIERE.pose or POSE_NEUTRE end
    return "drive_jeep", POSE_PASSAGER
end

 
local function classerSieges( vehicle, decalageAvant )
    local driver = vehicle.seats and vehicle.seats[1]
    if not IsValid( driver ) then return end
    local refPos = vehicle:WorldToLocal( driver:GetPos() )
    local refAng = vehicle:WorldToLocalAngles( driver:GetAngles() )

    for index, seat in ipairs( vehicle.seats ) do
        if index > 1 and IsValid( seat ) then
            local a = vehicle:WorldToLocalAngles( seat:GetAngles() )
            local p = vehicle:WorldToLocal( seat:GetPos() )
            local rang = math.abs( math.AngleDifference( a.y, refAng.y ) ) > 10 and LATERAL
                or ( p.x < refPos.x - 5 and ARRIERE or AVANT )
            seat:SetNWInt( "MRP_Rang", rang )
            if rang == AVANT then
                 
                 
                seat:SetPos( vehicle:LocalToWorld( Vector( refPos.x, p.y, refPos.z ) + ( decalageAvant or vector_origin ) ) )
            end
            if rang ~= LATERAL then
                seat:SetAngles( vehicle:LocalToWorldAngles( Angle( refAng.p, a.y, refAng.r ) ) )
            end
        end
    end
end

 
local NOMS = {
    ["chargerhellcat"] = "Dodge Charger HellCat",
}

 
local function echelleEffets( ENT, k )
    for _, l in ipairs( ENT.Headlights or {} ) do if l.offset then l.offset = l.offset * k end end
    for _, l in ipairs( ENT.LightSprites or {} ) do
        if l.offset then l.offset = l.offset * k end
        if l.size then l.size = l.size * k end
    end
    for _, e in ipairs( ENT.ExhaustOffsets or {} ) do if e.pos then e.pos = e.pos * k end end
    for _, e in ipairs( ENT.EngineSmokeStrips or {} ) do
        if e.offset then e.offset = e.offset * k end
        if e.width then e.width = e.width * k end
    end
    for _, e in ipairs( ENT.EngineFireOffsets or {} ) do if e.offset then e.offset = e.offset * k end end
end

 
 
local SUBSTITUEES = { "CreateSeat", "CreateWheel", "ChangeWheelRadius", "SetSuspensionLength", "PhysicsInit" }
local function avecEchelle( self, k, fn, ... )
    local tbl = self:GetTable()
    local avant = {}
    for _, nom in ipairs( SUBSTITUEES ) do avant[nom] = { rawget( tbl, nom ) } end
    local seat, wheel, radius, susp, phys = self.CreateSeat, self.CreateWheel, self.ChangeWheelRadius, self.SetSuspensionLength, self.PhysicsInit
    self.CreateSeat = function( s, offset, ang, exitPos, hidden )
        return seat( s, offset and offset * k, ang, exitPos and exitPos * k, hidden )
    end
    self.CreateWheel = function( s, offset, params )
        params = params or {}
        params.radius = ( params.radius or 15 ) * k
        if params.suspensionLength then params.suspensionLength = params.suspensionLength * k end
        return wheel( s, offset * k, params )
    end
    self.ChangeWheelRadius = function( s, r, ... ) return radius( s, r * k, ... ) end
    self.SetSuspensionLength = function( s, l ) return susp( s, l * k ) end
    self.PhysicsInit = function( s, solid, massCenter ) return phys( s, solid, massCenter and massCenter * k ) end
    local ok, err = pcall( fn, self, ... )
    for _, nom in ipairs( SUBSTITUEES ) do rawset( tbl, nom, avant[nom][1] ) end
    if not ok then error( err, 0 ) end
end

 
if CLIENT then
    hook.Add( "NetworkEntityCreated", "ModernlyRP.GlideEchelle", function( ent )
        local k = ECHELLE[ent:GetClass()]
        if not k then return end
        local m = Matrix()
        m:Scale( Vector( k, k, k ) )
        ent:EnableMatrix( "RenderMultiply", m )
        local mn, mx = ent:GetModelRenderBounds()
        if mn then ent:SetRenderBounds( mn * k, mx * k ) end
    end )
end

hook.Add( "PreRegisterSENT", "ModernlyRP.GlideReglages", function( ENT, class )
    if NOMS[class] then ENT.PrintName = NOMS[class] end

    local k = ECHELLE[class]
    if k then
        if CLIENT then echelleEffets( ENT, k ) end
        if SERVER and ENT.InitializePhysics then
            local init = ENT.InitializePhysics
            ENT.InitializePhysics = function( self, ... )
                init( self, ... )
                 
                 
                local phys = self:GetPhysicsObject()
                if not IsValid( phys ) then return end
                local centre = phys:GetMassCenter()
                local convexes = {}
                for i, c in ipairs( phys:GetMeshConvexes() or {} ) do
                    local pts = {}
                    for j, v in ipairs( c ) do pts[j] = v.pos * k end
                    convexes[i] = pts
                end
                if #convexes > 0 then self:PhysicsInitMultiConvex( convexes, "metal", centre * k ) end
            end
        end

    end

    local voiture = VOITURES[class]

    if voiture then
        ENT.GetPlayerSitSequence = function( self, seatIndex )
            if seatIndex < 2 then return "drive_jeep" end
            return ( posture( self, seatIndex ) )
        end

        if CLIENT then
            local original = ENT.GetSeatBoneManipulations
            ENT.GetSeatBoneManipulations = function( self, seatIndex )
                if seatIndex > 1 then
                    local _, pose = posture( self, seatIndex )
                    return pose
                end
                if original then return original( self, seatIndex ) end
            end
        end
    end

    local conducteur = CONDUCTEUR[class]
    local bras = BRAS[class] or ( conducteur and conducteur[2] and poseBras( conducteur[2] ) )
    if CLIENT and bras then
        local original = ENT.GetSeatBoneManipulations
        ENT.GetSeatBoneManipulations = function( self, seatIndex )
            if seatIndex == 1 then return bras end
            if original then return original( self, seatIndex ) end
        end
    end

    local vue = VUE[class]
    if vue then
        local original = ENT.GetFirstPersonOffset
        ENT.GetFirstPersonOffset = function( self, seatIndex, localEyePos )
             
            local f = original or ( self.BaseClass and self.BaseClass.GetFirstPersonOffset )
            local pos = f and f( self, seatIndex, localEyePos ) or localEyePos
            return pos + Vector( 0, 0, vue )
        end
    end

    local moteur = MOTEUR[class]
    if moteur and moteur.masse then ENT.ChassisMass = moteur.masse end

    local sieges = SIEGES[class]
    if SERVER and ( sieges or voiture or moteur or k or conducteur ) and ENT.CreateFeatures then
        sieges = sieges or {}
        local original = ENT.CreateFeatures
        ENT.CreateFeatures = function( self, ... )
            if k then avecEchelle( self, k, original, ... ) else original( self, ... ) end
            for cle, fonction in pairs( REGLAGES_MOTEUR ) do
                if moteur and moteur[cle] then self[fonction]( self, moteur[cle] ) end
            end
            for index, pos in pairs( sieges.deplace or {} ) do
                local seat = self.seats and self.seats[index]
                if IsValid( seat ) then seat:SetPos( self:LocalToWorld( pos ) ) end
            end
            local conduite = conducteur and self.seats and self.seats[1]
            if IsValid( conduite ) then conduite:SetPos( self:LocalToWorld( conducteur[1] ) ) end
            for _, s in ipairs( sieges.ajout or {} ) do
                self:CreateSeat( s[1], s[2], s[3], true )
            end
            if voiture then classerSieges( self, sieges.avant ) end
        end
    end
end )

