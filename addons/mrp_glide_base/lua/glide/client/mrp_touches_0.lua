-- oink.industries
-- lua source: addons/mrp_glide_base/lua/glide/client/mrp_touches.lua




















local MIGRATED_CVAR = "mrp_glide_keys_migrated"
local GEARBOX_CVAR = "mrp_glide_manual_gearbox"

 
 
 

local SECTION_LAND = "Conduite"
local SECTION_AIR = "Aéronefs"

 
 
 
local CTX_ALL = { "vehicule", "aeronef" }
local CTX_LAND = "vehicule"
local CTX_AIR = "aeronef"

local ACTIONS = {
     
    { "land_controls", "accelerate", "Accélérer", SECTION_LAND, CTX_LAND },
    { "land_controls", "brake", "Freiner, reculer", SECTION_LAND, CTX_LAND },
    { "land_controls", "steer_left", "Tourner à gauche", SECTION_LAND, CTX_LAND },
    { "land_controls", "steer_right", "Tourner à droite", SECTION_LAND, CTX_LAND },
    { "land_controls", "handbrake", "Frein à main", SECTION_LAND, CTX_LAND },
    { "land_controls", "throttle_modifier", "Modulateur d'accélération", SECTION_LAND, CTX_LAND,
        "Maintenir pour accélérer à fond (70 % sinon)." },
    { "general_controls", "toggle_engine", "Allumer ou couper le moteur", SECTION_LAND, CTX_ALL },
    { "general_controls", "headlights", "Phares", SECTION_LAND, CTX_ALL },
    { "land_controls", "horn", "Klaxon", SECTION_LAND, CTX_LAND },
    { "land_controls", "siren", "Sirène", SECTION_LAND, CTX_LAND, "Véhicules d'urgence." },
    { "land_controls", "siren_tone", "Tonalité de la sirène", SECTION_LAND, CTX_LAND,
        "Véhicules d'urgence, sirène allumée : Wail, Yelp, troisième ton." },
    { "land_controls", "signal_left", "Clignotant gauche", SECTION_LAND, CTX_LAND },
    { "land_controls", "signal_right", "Clignotant droit", SECTION_LAND, CTX_LAND },
    { "land_controls", "shift_up", "Monter un rapport", SECTION_LAND, CTX_LAND, "Boîte manuelle." },
    { "land_controls", "shift_down", "Descendre un rapport", SECTION_LAND, CTX_LAND, "Boîte manuelle." },
    { "land_controls", "shift_neutral", "Point mort", SECTION_LAND, CTX_LAND, "Boîte manuelle." },
    { "land_controls", "lean_forward", "Se pencher en avant", SECTION_LAND, CTX_LAND, "À moto." },
    { "land_controls", "lean_back", "Se pencher en arrière", SECTION_LAND, CTX_LAND, "À moto." },
    { "land_controls", "detach_trailer", "Détacher la remorque", SECTION_LAND, CTX_LAND },

     
    { "aircraft_controls", "throttle_up", "Mettre les gaz", SECTION_AIR, CTX_AIR },
    { "aircraft_controls", "throttle_down", "Réduire les gaz", SECTION_AIR, CTX_AIR },
    { "aircraft_controls", "pitch_up", "Cabrer", SECTION_AIR, CTX_AIR },
    { "aircraft_controls", "pitch_down", "Piquer", SECTION_AIR, CTX_AIR },
    { "aircraft_controls", "yaw_left", "Lacet à gauche", SECTION_AIR, CTX_AIR },
    { "aircraft_controls", "yaw_right", "Lacet à droite", SECTION_AIR, CTX_AIR },
    { "aircraft_controls", "roll_left", "Roulis à gauche", SECTION_AIR, CTX_AIR },
    { "aircraft_controls", "roll_right", "Roulis à droite", SECTION_AIR, CTX_AIR },
    { "aircraft_controls", "landing_gear", "Train d'atterrissage", SECTION_AIR, CTX_AIR },
    { "general_controls", "free_look", "Regard libre", SECTION_AIR, CTX_ALL, "En vol à la souris." }
}

 
 
Glide.MRP_ExtraKeyActions = Glide.MRP_ExtraKeyActions or {}

for _, a in ipairs( Glide.MRP_ExtraKeyActions ) do
    ACTIONS[#ACTIONS + 1] = a
end

local function ConvarName( action )
    return "mrp_glide_key_" .. action
end

local function RejectSeatKey( code )
    if Glide.SEAT_SWITCH_BUTTONS[code] then
        return "Les touches 1 à 0 servent à changer de place dans un véhicule."
    end
end

local Config = Glide.Config
local syncing = false

 
 
 

 
 
 
Config.MRP_DefaultBinds = Config.MRP_DefaultBinds or table.Copy( Config.binds )
local DEFAULTS = Config.MRP_DefaultBinds











local WALK = {
    { bind = "+forward", key = KEY_Z, actions = { { "land_controls", "accelerate" }, { "aircraft_controls", "throttle_up" } } },
    { bind = "+back", key = KEY_S, actions = { { "land_controls", "brake" }, { "aircraft_controls", "throttle_down" } } },
    { bind = "+moveleft", key = KEY_Q, actions = { { "land_controls", "steer_left" }, { "aircraft_controls", "yaw_left" } } },
    { bind = "+moveright", key = KEY_D, actions = { { "land_controls", "steer_right" }, { "aircraft_controls", "yaw_right" } } }
}

local WALK_CVAR = "mrp_glide_keys_marche"

 
local function WalkKey( w )
    if input.LookupKeyBinding( w.key ) == w.bind then return w.key end

    local name = input.LookupBinding( w.bind )
    local code = name and input.GetKeyCode( name )

    if code and code > KEY_NONE then return code end

    return w.key
end

 
local function ApplyWalk( binds )
    for _, w in ipairs( WALK ) do
        local code = WalkKey( w )

        for _, a in ipairs( w.actions ) do
            binds[a[1]] = binds[a[1]] or {}
            binds[a[1]][a[2]] = code
        end
    end
end

ApplyWalk( DEFAULTS )

 
 
Config.MRP_GlideResetBinds = Config.MRP_GlideResetBinds or Config.ResetBinds

local GlideResetBinds = Config.MRP_GlideResetBinds

function Config:ResetBinds( ... )
    GlideResetBinds( self, ... )
    ApplyWalk( self.binds )
end

 
local function PullConvars()
    local changed = false

    for _, a in ipairs( ACTIONS ) do
        local group = Config.binds[a[1]]
        local cv = GetConVar( ConvarName( a[2] ) )

        if group and cv then
            local code = cv:GetInt()

            if group[a[2]] ~= code then
                group[a[2]] = code
                changed = true
            end
        end
    end

    local gearbox = GetConVar( GEARBOX_CVAR )

    if gearbox and Config.manualGearShifting ~= gearbox:GetBool() then
        Config.manualGearShifting = gearbox:GetBool()
        changed = true
    end

     
    if Config.autoHeadlightOn ~= false or Config.autoHeadlightOff ~= false then
        Config.autoHeadlightOn = false
        Config.autoHeadlightOff = false
        changed = true
    end

    return changed
end

 
 
local function Migrate()
    syncing = true

    for _, a in ipairs( ACTIONS ) do
        local group = Config.binds[a[1]]
        local cv = GetConVar( ConvarName( a[2] ) )

        if group and cv and group[a[2]] then
            cv:SetInt( group[a[2]] )
        end
    end

    local gearbox = GetConVar( GEARBOX_CVAR )
    if gearbox then gearbox:SetBool( Config.manualGearShifting == true ) end

    GetConVar( MIGRATED_CVAR ):SetBool( true )
    syncing = false
end

 
 
 
 
local function MigrateWalk()
    local flag = GetConVar( WALK_CVAR )
    if not flag or flag:GetBool() then return false end

    local changed = false

    syncing = true

    for _, w in ipairs( WALK ) do
        for _, a in ipairs( w.actions ) do
            local cv = GetConVar( ConvarName( a[2] ) )
            local glide = Glide.InputGroups[a[1]] and Glide.InputGroups[a[1]][a[2]]
            local walk = DEFAULTS[a[1]] and DEFAULTS[a[1]][a[2]]

            if cv and glide and walk and walk ~= glide and cv:GetInt() == glide then
                cv:SetInt( walk )
                changed = true
            end
        end
    end

    flag:SetBool( true )
    syncing = false

    return changed
end

local function OnConvarChanged()
    if syncing or not Config.MRP_Loaded then return end
    if not PullConvars() then return end

     
     
    Config:Save()
    Config:TransmitInputSettings()
end

local function RegisterAction( a, order )
    local convar = ConvarName( a[2] )

    MRP.Keys.Register( {
        id = "glide_" .. a[2],
        group = a[4],
        label = a[3],
        help = a[6],
        convar = convar,
        default = DEFAULTS[a[1]] and DEFAULTS[a[1]][a[2]] or 0,
        order = a[7] or order,
        context = a[5],
        reject = RejectSeatKey
    } )

    cvars.RemoveChangeCallback( convar, "MRP_GlideBase.Touches" )
    cvars.AddChangeCallback( convar, OnConvarChanged, "MRP_GlideBase.Touches" )
end

local function Register()
    if not ( MRP and MRP.Keys and MRP.Keys.Register ) then return false end

    CreateClientConVar( MIGRATED_CVAR, "0", true, false, "Touches Glide reprises dans MRP.Keys" )
    CreateClientConVar( WALK_CVAR, "0", true, false, "Touches de deplacement Glide calees sur la marche" )

    for i, a in ipairs( ACTIONS ) do
        RegisterAction( a, i )
    end

    MRP.Keys.Option( {
        id = "glide_manual_gearbox",
        group = SECTION_LAND,
        label = "Boîte de vitesses manuelle",
        help = "Vous passez les rapports vous-même.",
        convar = GEARBOX_CVAR,
        order = 0
    } )

    cvars.RemoveChangeCallback( GEARBOX_CVAR, "MRP_GlideBase.Touches" )
    cvars.AddChangeCallback( GEARBOX_CVAR, OnConvarChanged, "MRP_GlideBase.Touches" )

     
     

    return true
end

 
 
 
 
if not Register() then
    hook.Add( "Initialize", "MRP_GlideBase.Touches", function() Register() end )
end

 
 
 
 
Config.MRP_GlideLoad = Config.MRP_GlideLoad or Config.Load

local GlideLoad = Config.MRP_GlideLoad

function Config:Load( ... )
    GlideLoad( self, ... )
    self.MRP_Loaded = true

    local migrated = GetConVar( MIGRATED_CVAR )

    if migrated and not migrated:GetBool() then
        Migrate()
    else
        PullConvars()
    end

     
    if MigrateWalk() then PullConvars() end
end
















function Glide.MRP_AddKeyAction( def )
    if type( def ) ~= "table" or type( def.group ) ~= "string" or type( def.action ) ~= "string" then return end

    local a = { def.group, def.action, def.label or def.action, def.section or SECTION_LAND,
        def.context or CTX_LAND, def.help, def.order }

    local function replaceIn( list )
        for i, b in ipairs( list ) do
            if b[2] == a[2] then list[i] = a return end
        end

        list[#list + 1] = a
    end

    replaceIn( Glide.MRP_ExtraKeyActions )
    replaceIn( ACTIONS )

     
     
    local default = Glide.InputGroups[a[1]] and Glide.InputGroups[a[1]][a[2]] or KEY_NONE

    DEFAULTS[a[1]] = DEFAULTS[a[1]] or {}
    if DEFAULTS[a[1]][a[2]] == nil then DEFAULTS[a[1]][a[2]] = default end

    if Config.binds[a[1]] and Config.binds[a[1]][a[2]] == nil then
        Config.binds[a[1]][a[2]] = default
    end

    if MRP and MRP.Keys and MRP.Keys.Register then
        RegisterAction( a, #ACTIONS )

         
        if Config.MRP_Loaded and PullConvars() then
            Config:TransmitInputSettings()
        end
    end
end

 
function Glide.MRP_OpenKeys()
    if MRP and MRP.Keys and MRP.Keys.Open then
        MRP.Keys.Open( SECTION_LAND )
    end
end

