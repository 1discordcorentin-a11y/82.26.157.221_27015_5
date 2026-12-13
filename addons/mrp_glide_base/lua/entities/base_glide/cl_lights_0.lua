-- oink.industries
-- lua source: addons/mrp_glide_base/lua/entities/base_glide/cl_lights.lua
function ENT:OnHeadlightColorChange()
     
    self.headlightState = 0
end

function ENT:CreateHeadlight( index, offset, angles, color, texture, fovScale )
    color = color or Color( 255, 255, 255 )

    local state = self.headlightState
    local fov = state > 1 and 85 or 75
    local light = ProjectedTexture()

    self.activeHeadlights[index] = light

    light:SetConstantAttenuation( 0 )
    light:SetLinearAttenuation( 50 )
    light:SetTexture( texture or "glide/effects/headlight_rect" )
    light:SetBrightness( state > 1 and 8 or 5 )
    light:SetEnableShadows( Glide.Config.headlightShadows and self.isLocalPlayerInVehicle )
    light:SetColor( color )
    light:SetNearZ( 10 )
    light:SetFarZ( state > 1 and 3000 or 1500 )
    light:SetFOV( fov * ( fovScale or 1 ) )
    light:SetPos( self:LocalToWorld( offset ) )
    light:SetAngles( self:LocalToWorldAngles( angles or Angle() ) )
    light:Update()
end

function ENT:RemoveHeadlights()
    if not self.activeHeadlights then return end

    for _, light in pairs( self.activeHeadlights ) do
        if IsValid( light ) then
            light:Remove()
        end
    end

    self.activeHeadlights = {}
end

local IsValid = IsValid
local CurTime = CurTime
local DrawLight = Glide.DrawLight
local DrawLightSprite = Glide.DrawLightSprite

local COLOR_BRAKE = Color( 255, 0, 0, 255 )
local COLOR_REV = Color( 255, 255, 255, 200 )

local DEFAULT_BRIGHTNESS = {
    ["signal_left"] = 6,
    ["signal_right"] = 6,
    ["taillight"] = 1
}

local lightState = {
    brake = false,
    reverse = false,
    headlight = false,
    taillight = false,
    signal_left = false,
    signal_right = false
}

local colorHeadlight = Color( 255, 255, 255 )
local DEFAULT_HEADLIGHT_ANGLES = Angle( 10, 0, 0 )

 
 
 
 
 
local PROJECTED_ON_SQR = 1500 * 1500
local PROJECTED_OFF_SQR = 1650 * 1650

 
function ENT:UpdateLights( selfTbl )
    local headlightState = selfTbl.GetHeadlightState( self )

    if headlightState > 0 then
        local colorVec = selfTbl.GetHeadlightColor( self )
        colorHeadlight.r = colorVec[1] * 255
        colorHeadlight.g = colorVec[2] * 255
        colorHeadlight.b = colorVec[3] * 255
    end

     
    local projectedState = headlightState

    if projectedState > 0 and not selfTbl.isLocalPlayerInVehicle then
        local rf = selfTbl.rfMisc
        local limit = ( selfTbl.headlightState or 0 ) > 0 and PROJECTED_OFF_SQR or PROJECTED_ON_SQR

        if rf and rf.lastDistance and rf.lastDistance > limit then
            projectedState = 0
        end
    end

     
    if selfTbl.headlightState ~= projectedState then
        selfTbl.headlightState = projectedState
        selfTbl.RemoveHeadlights( self )

         
         
         
        if projectedState > 0 then
            local enable

            for index, v in ipairs( selfTbl.Headlights ) do
                enable = true

                 
                if v.ifBodygroupId then
                    enable = self:GetBodygroup( v.ifBodygroupId ) == ( v.ifSubModelId or 0 )
                end

                if enable then
                    v.angles = v.angles or Angle( 10, 0, 0 )
                    selfTbl.CreateHeadlight( self, index, v.offset, v.angles, v.color or colorHeadlight, v.texture, v.fovScale )
                end
            end
        end
    end

    if projectedState > 0 and selfTbl.shouldThinkNow then
        local l, hasLight

        for index, data in ipairs( selfTbl.Headlights ) do
            l = selfTbl.activeHeadlights[index]
            hasLight = IsValid( l )

            if hasLight then
                l:SetPos( self:LocalToWorld( data.offset ) )
                 
                 
                l:SetAngles( self:LocalToWorldAngles( data.angles or DEFAULT_HEADLIGHT_ANGLES ) )
                l:Update()
            end

             
            if data.ifBodygroupId and hasLight ~= ( self:GetBodygroup( data.ifBodygroupId ) == ( data.ifSubModelId or 0 ) ) then
                selfTbl.headlightState = 0  
            end
        end
    end

     
    local allowLights = selfTbl.IsEngineOn( self ) or headlightState > 0

    lightState.brake = allowLights and selfTbl.IsBraking( self )
    lightState.reverse = allowLights and selfTbl.IsReversing( self )
    lightState.headlight = headlightState > 0
    lightState.taillight = headlightState > 0

    local signal = selfTbl.GetTurnSignalState( self )
    local signalBlink = ( CurTime() % selfTbl.TurnSignalCycle ) > selfTbl.TurnSignalCycle * 0.5

    lightState.signal_left = signal == 1 or signal == 3
    lightState.signal_right = signal == 2 or signal == 3

     
     
     
     
     
    local any = signal > 0

    if not any then
        for _, on in pairs( lightState ) do
            if on then any = true break end
        end
    end

    if not any then return end

    local myPos = self:GetPos()
    local pos, dir, ltype, enable

    for _, l in ipairs( selfTbl.LightSprites ) do
        ltype = l.type
        enable = lightState[ltype]

         
        if ltype == "signal_left" or ltype == "signal_right" then
            enable = enable and signalBlink
        end

         
        if l.signal and signal > 0 then
            if l.signal == "left" and lightState.signal_left then
                enable = signalBlink

            elseif l.signal == "right" and lightState.signal_right then
                enable = signalBlink
            end
        end

         
         
        if
            ( l.beamType == "low" and headlightState ~= 1 ) or
            ( l.beamType == "high" and headlightState ~= 2 )
        then
            enable = false
        end

         
        if l.ifBodygroupId then
            enable = enable and self:GetBodygroup( l.ifBodygroupId ) == ( l.ifSubModelId or 0 )
        end

        if enable then
            pos = self:LocalToWorld( l.offset )
            dir = self:LocalToWorld( l.dir ) - myPos
        end

        if enable and ltype == "headlight" then
            DrawLightSprite( pos, dir, l.size or 30, l.color or colorHeadlight, l.spriteMaterial )

        elseif enable and ( ltype == "taillight" or ltype == "signal_left" or ltype == "signal_right" ) then
            DrawLightSprite( pos, dir, l.size or 30, l.color or COLOR_BRAKE, l.spriteMaterial )
            DrawLight( pos + dir * 10, l.color or COLOR_BRAKE, l.lightRadius, l.lightBrightness or DEFAULT_BRIGHTNESS[ltype] )

        elseif enable and ltype == "brake" then
            DrawLightSprite( pos, dir, l.size or 30, l.color or COLOR_BRAKE, l.spriteMaterial )
            DrawLight( pos + dir * 10, l.color or COLOR_BRAKE, l.lightRadius, l.lightBrightness )

        elseif enable and ltype == "reverse" then
            DrawLightSprite( pos, dir, l.size or 20, l.color or COLOR_REV, l.spriteMaterial )
            DrawLight( pos + dir * 10, l.color or COLOR_REV, l.lightRadius, l.lightBrightness )
        end
    end
end

