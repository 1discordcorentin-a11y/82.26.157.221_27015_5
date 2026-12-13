-- oink.industries
-- lua source: addons/mrp_glide_base/lua/glide/sh_input.lua







 
Glide.SEAT_SWITCH_BUTTONS = {
    [KEY_1] = 1,
    [KEY_2] = 2,
    [KEY_3] = 3,
    [KEY_4] = 4,
    [KEY_5] = 5,
    [KEY_6] = 6,
    [KEY_7] = 7,
    [KEY_8] = 8,
    [KEY_9] = 9,
    [KEY_0] = 10
}

 
Glide.ACTION_ALIASES = {
    ["attack_alt"] = "attack"
}

Glide.InputGroups = Glide.InputGroups or {}

 
 
 
 
 
 
 
function Glide.SetupInputGroup( groupId )
    assert( type( groupId ) == "string", "Input groupId must be a string!" )

     
    Glide.InputGroups[groupId] = {}
end

 
 
 
 
 
 
 
 
 
function Glide.AddInputAction( groupId, action, defaultButton )
    assert( type( action ) == "string", "Input action must be a string!" )
    assert( type( defaultButton ) == "number", "Input defaultButton must be a number!" )

    local actions = Glide.InputGroups[groupId]

    if not actions then
        ErrorNoHalt( "Invalid input group: " .. tostring( groupId ) .. "\n" )
        return
    end

    if actions[action] then
        ErrorNoHalt( "Input action already exists: " .. tostring( action ) .. "\n" )
        return
    end

    actions[action] = defaultButton
end




Glide.SetupInputGroup( "general_controls" )

Glide.AddInputAction( "general_controls", "attack", MOUSE_LEFT )
Glide.AddInputAction( "general_controls", "switch_weapon", KEY_R )
Glide.AddInputAction( "general_controls", "toggle_engine", KEY_I )
Glide.AddInputAction( "general_controls", "headlights", KEY_H )
Glide.AddInputAction( "general_controls", "free_look", KEY_LALT )




Glide.SetupInputGroup( "land_controls" )

Glide.AddInputAction( "land_controls", "steer_left", KEY_A )
Glide.AddInputAction( "land_controls", "steer_right", KEY_D )
Glide.AddInputAction( "land_controls", "accelerate", KEY_W )
Glide.AddInputAction( "land_controls", "brake", KEY_S )

Glide.AddInputAction( "land_controls", "handbrake", KEY_SPACE )
Glide.AddInputAction( "land_controls", "throttle_modifier", KEY_LSHIFT )

Glide.AddInputAction( "land_controls", "horn", KEY_R )
Glide.AddInputAction( "land_controls", "siren", KEY_L )
Glide.AddInputAction( "land_controls", "detach_trailer", KEY_K )

Glide.AddInputAction( "land_controls", "lean_forward", KEY_UP )
Glide.AddInputAction( "land_controls", "lean_back", KEY_DOWN )

Glide.AddInputAction( "land_controls", "signal_left", KEY_LEFT )
Glide.AddInputAction( "land_controls", "signal_right", KEY_RIGHT )

Glide.AddInputAction( "land_controls", "shift_up", KEY_F )
Glide.AddInputAction( "land_controls", "shift_down", KEY_G )
Glide.AddInputAction( "land_controls", "shift_neutral", KEY_N )




Glide.SetupInputGroup( "aircraft_controls" )

Glide.AddInputAction( "aircraft_controls", "attack_alt", KEY_SPACE )
Glide.AddInputAction( "aircraft_controls", "landing_gear", KEY_G )
Glide.AddInputAction( "aircraft_controls", "countermeasures", KEY_F )

Glide.AddInputAction( "aircraft_controls", "pitch_up", KEY_DOWN )
Glide.AddInputAction( "aircraft_controls", "pitch_down", KEY_UP )
Glide.AddInputAction( "aircraft_controls", "yaw_left", KEY_A )
Glide.AddInputAction( "aircraft_controls", "yaw_right", KEY_D )
Glide.AddInputAction( "aircraft_controls", "roll_left", KEY_LEFT )
Glide.AddInputAction( "aircraft_controls", "roll_right", KEY_RIGHT )
Glide.AddInputAction( "aircraft_controls", "throttle_up", KEY_W )
Glide.AddInputAction( "aircraft_controls", "throttle_down", KEY_S )

