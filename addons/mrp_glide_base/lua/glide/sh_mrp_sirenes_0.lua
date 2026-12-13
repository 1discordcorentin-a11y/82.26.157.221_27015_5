-- oink.industries
-- lua source: addons/mrp_glide_base/lua/glide/sh_mrp_sirenes.lua




































 
 
 
 
do
    local land = Glide.InputGroups and Glide.InputGroups["land_controls"]

    if land and land["siren_tone"] == nil then
        Glide.AddInputAction( "land_controls", "siren_tone", KEY_NONE )
    end
end

Glide.MRP_SirenTypes = {
    police = {
        name = "Police",
        tones = {
            { name = "Wail", sound = ")glide/alarms/police_siren_3.wav" },
            { name = "Yelp", sound = ")glide/alarms/police_siren_1.wav" },
            { name = "Phaser", sound = "glide/alarms/quick_wail_1.wav" },
        },
        horn = ")glide/horns/police_horn_2.wav",
    },

    ambulance = {
        name = "Ambulance",
        tones = {
            { name = "Wail", sound = "glide/alarms/wail_3.wav" },
            { name = "Yelp", sound = "glide/alarms/quick_wail_2.wav" },
            { name = "Wail lent", sound = "glide/alarms/wail_1.wav" },
        },
        horn = ")glide/horns/police_horn_1.wav",
    },

    pompiers = {
        name = "Pompiers",
        tones = {
            { name = "Mécanique", sound = ")glide/alarms/firetruck_wail.wav" },
            { name = "Wail", sound = "glide/alarms/wail_2.wav" },
            { name = "Yelp", sound = "glide/alarms/quick_wail_1.wav" },
        },
        horn = "glide/horns/large_truck_horn_2.wav",
    },
}

 
Glide.MRP_SirenClasses = {
     
    rde_vapid_interceptor_police = "police",
    rde_vapid_interceptor_noose = "police",
    rde_vapid_scout_police = "police",
    rde_bravado_buffalo_police = "police",
    rde_bravado_buffalo_noose = "police",
    rde_declasse_angora_police = "police",
    rde_declasse_angora_noose = "police",
    rde_declasse_yosemite_police = "police",
    rde_brute_centurion = "police",
    rde_brute_riot = "police",

     
    sovereign_lcpd = "police",
    vapid_sandking_ambulance = "ambulance",
    mtl_firetruck1 = "pompiers",
    mtl_firetruck2 = "pompiers",
    mtl_firetruck_ladder = "pompiers",
    mtl_firetruck_tiller = "pompiers",
    mtl_hazmat_truck_fdlc = "pompiers",
    brute_bastion_fdlc = "pompiers",
    brute_stockade_fdlc_rescue = "pompiers",
    declasse_granger_retro_fdlc = "pompiers",
}

 
 
local GUESS = {
    { "pompiers", { "fire", "rfd", "fdlc", "pompier", "ladder", "tiller", "hazmat" } },
    { "ambulance", { "ambulance", "ems", "medic", "samu" } },
}

local DEFAULT_SIREN = ")glide/alarms/police_siren_3.wav"

local function guess( ent )
    local hay = ( ent:GetClass() .. " " .. tostring( ent.PrintName or "" ) ):lower()

    for _, rule in ipairs( GUESS ) do
        for _, word in ipairs( rule[2] ) do
            if hay:find( word, 1, true ) then return rule[1] end
        end
    end

     
    if ent.SirenLoopSound and ent.SirenLoopSound ~= DEFAULT_SIREN then return nil end

    return "police"
end

 
function Glide.MRP_SirenProfile( ent )
    local id = ent.mrpSirenType

    if id == nil then
        id = ent.SirenType or Glide.MRP_SirenClasses[ent:GetClass()] or guess( ent ) or false
        ent.mrpSirenType = id
    end

    return id and Glide.MRP_SirenTypes[id] or nil
end

 
function Glide.MRP_SirenTone( ent )
    local profile = Glide.MRP_SirenProfile( ent )
    if not profile then return 1, nil end

    local i = ent:GetNW2Int( "MRPSirenTone", 1 )
    if i < 1 or i > #profile.tones then i = 1 end

    return i, profile.tones[i]
end

if SERVER then
     
     
    function Glide.MRP_NextSirenTone( ent )
        local profile = Glide.MRP_SirenProfile( ent )
        if not ent.CanSwitchSiren or not profile or ent:GetSirenState() < 2 then return end

        local i = Glide.MRP_SirenTone( ent ) % #profile.tones + 1
        ent:SetNW2Int( "MRPSirenTone", i )
    end
end

