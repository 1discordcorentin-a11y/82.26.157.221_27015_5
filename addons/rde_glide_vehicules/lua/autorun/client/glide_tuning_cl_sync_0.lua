-- oink.industries
-- lua source: addons/rde_glide_vehicules/lua/autorun/client/glide_tuning_cl_sync.lua
local tracked = {}

net.Receive( "GlideTuning_PropAttached", function()
    local veh = net.ReadEntity()
    local prop = net.ReadEntity()

    if not IsValid( veh ) or not IsValid( prop ) then return end

    tracked[veh:EntIndex()] = { veh = veh, prop = prop, lastColor = nil, lastSkin = nil }
end )

hook.Add( "EntityRemoved", "GlideTuning_CleanupSync", function( ent )
    tracked[ent:EntIndex()] = nil
end )

local function ColorsEqual( a, b )
    return a and b and a.r == b.r and a.g == b.g and a.b == b.b and a.a == b.a
end

hook.Add( "Think", "GlideTuning_SyncVisuals", function()
    for index, data in pairs( tracked ) do
        local veh, prop = data.veh, data.prop

        if not IsValid( veh ) or not IsValid( prop ) then
            tracked[index] = nil
            continue
        end

        local color = veh:GetColor()
        if not ColorsEqual( color, data.lastColor ) then
            prop:SetColor( color )
            data.lastColor = color
        end

        local skin = veh:GetSkin()
        if skin ~= data.lastSkin then
            prop:SetSkin( skin )
            data.lastSkin = skin
        end
    end
end )

