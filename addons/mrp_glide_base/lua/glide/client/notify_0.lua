-- oink.industries
-- lua source: addons/mrp_glide_base/lua/glide/client/notify.lua







 
hook.Remove( "PostRenderVGUI", "Glide.RenderNotifications" )
Glide.notifications = {}

local KIND_BY_ICON = {
    ["locked.png"] = "danger",
    ["unlocked.png"] = "success",
}

local function PlainText( text )
    text = tostring( text or "" )

    if text:sub( 1, 1 ) == "#" then
        text = language.GetPhrase( text )
    end

     
    text = text:gsub( "<[^>]*>", "" )

    return string.Trim( text )
end

function Glide.Notify( params )
    if type( params ) ~= "table" then return end

    local text = PlainText( params.text )
    if text == "" then return end

    local icon = type( params.icon ) == "string" and string.GetFileFromFilename( params.icon ) or ""
    local kind = KIND_BY_ICON[icon:lower()] or "info"

    if MRP and MRP.Notify then
        MRP.Notify( text, kind, params.lifetime )
    end
end

local givenHints = {}

local function HasGivenHint( text )
    local id = util.MD5( text )

    if givenHints[id] or not Glide.Config.enableTips then
        return true
    end

    givenHints[id] = true

    return false
end

 
 
 
 
function Glide.ShowTip( _text, _icon )
    do return end

    local text, icon = _text, _icon
    if HasGivenHint( text ) then return end

    if text:sub( 1, 1 ) == "#" then
        text = language.GetPhrase( text )
    end

    Glide.Notify( {
        text = text,
        icon = icon or "materials/glide/icons/car.png"
    } )
end

function Glide.ShowKeyTip( _text, _key, _icon, _immediate )
    do return end  

    local text, key, icon, immediate = _text, _key, _icon, _immediate
    if not immediate and HasGivenHint( text ) then return end

    if text:sub( 1, 1 ) == "#" then
        text = language.GetPhrase( text )
    end

    local keyName = input.GetKeyName( key )
    if not keyName then return end

    local colorTag = string.format( "<b><color=%d,%d,%d,255>", Glide.THEME_COLOR.r, Glide.THEME_COLOR.g, Glide.THEME_COLOR.b )

    Glide.Notify( {
        text = text:format( colorTag .. keyName:upper() .. "</color></b>" ),
        icon = icon or "materials/glide/icons/car.png",
        immediate = immediate
    } )
end

hook.Add( "Glide_OnLocalEnterVehicle", "Glide.ShowVehicleTips", function( _, seatIndex )
    if seatIndex > 1 then return end

    timer.Simple( 2, function()
        local veh = Glide.currentVehicle
        if not IsValid( veh ) then return end

        if Glide.HasBaseClass( veh, "base_glide_car" ) then
            Glide.ShowKeyTip( "#glide.notify.tip.headlights", Glide.Config.binds["general_controls"]["headlights"] )

        elseif Glide.HasBaseClass( veh, "base_glide_heli" ) and Glide.Config.mouseFlyMode == Glide.MOUSE_FLY_MODE.AIM then
            Glide.ShowTip( "#glide.notify.tip.heli_controls", "materials/glide/icons/helicopter.png" )

        elseif Glide.HasBaseClass( veh, "base_glide_plane_vtol" ) then
            Glide.ShowKeyTip( "#glide.notify.tip.vtol_toggle", Glide.Config.binds["aircraft_controls"]["landing_gear"], "materials/glide/icons/plane.png" )
        end
    end )
end )

