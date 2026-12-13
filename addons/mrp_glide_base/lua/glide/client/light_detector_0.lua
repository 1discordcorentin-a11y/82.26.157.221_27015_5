-- oink.industries
-- lua source: addons/mrp_glide_base/lua/glide/client/light_detector.lua
local areHeadlightsOn = false

 
 
local function AutoToggleHeadlights()
    local vehicle = Glide.currentVehicle
    if not IsValid( vehicle ) then return end

    local c = render.ComputeLighting( vehicle:GetPos(), Vector( 0, 0, 1 ) )
    local avg = ( c[1] * 0.2126 ) + ( c[2] * 0.7152 ) + ( c[3] * 0.0722 )  
    local shouldBeOn = Either( areHeadlightsOn, avg < 1.3, avg < 0.2 )

    if areHeadlightsOn ~= shouldBeOn then
        areHeadlightsOn = shouldBeOn

        if shouldBeOn and not Glide.Config.autoHeadlightOn then return end
        if not shouldBeOn and not Glide.Config.autoHeadlightOff then return end

        Glide.StartCommand( Glide.CMD_SET_HEADLIGHTS )
        net.WriteBool( shouldBeOn )
        net.SendToServer()
    end
end

 
 
 
hook.Remove( "Glide_OnLocalEnterVehicle", "Glide.AutoToggleHeadlights" )
timer.Remove( "Glide.AutoToggleHeadlights" )

hook.Add( "Glide_OnLocalExitVehicle", "Glide.AutoToggleHeadlights", function()
    timer.Remove( "Glide.AutoToggleHeadlights" )
end )

