-- oink.industries
-- lua source: addons/mrp_glide_base/lua/glide/client/sprites.lua
local lights = {}
local lightCount = 0

 
 
 
 
 
 
 
 
local MAX_LIGHTS = 10
local MAX_DIST_SQR = 2000 * 2000
local KEY_OFFSET = 16384

local GetLocalViewLocation = Glide.GetLocalViewLocation

function Glide.DrawLight( pos, color, size, brightness )
    if lightCount >= MAX_LIGHTS then return end
    if pos:DistToSqr( GetLocalViewLocation() ) > MAX_DIST_SQR then return end

    lightCount = lightCount + 1

    local data = lights[lightCount]

    if not data then
        data = {}
        lights[lightCount] = data
    end

    data[1] = pos
    data[2] = color.r
    data[3] = color.g
    data[4] = color.b
    data[5] = size or 70
    data[6] = brightness or 5
end

local CurTime = CurTime
local DynamicLight = DynamicLight

hook.Add( "Think", "Glide.DrawLights", function()
    if lightCount < 1 then return end

    local t = CurTime()
    local data, light

    for i = 1, lightCount do
        data = lights[i]
        light = DynamicLight( KEY_OFFSET + i )

        if light then
            light.pos = data[1]
            light.r = data[2]
            light.g = data[3]
            light.b = data[4]
            light.dietime = t + 0.25
            light.decay = 5000
            light.size = data[5]
            light.brightness = data[6]
        end
    end

    lightCount = 0
end )

local sprites = {}
local spriteCount = 0

 
 
function Glide.DrawLightSprite( pos, dir, size, color, material )
    spriteCount = spriteCount + 1

    local s = sprites[spriteCount]

    if not s then
        s = {}
        sprites[spriteCount] = s
    end

    s[1] = pos
    s[2] = size
    s[3] = dir
    s[4] = material
    s[5] = color.r
    s[6] = color.g
    s[7] = color.b
    s[8] = color.a
end

local Max = math.max
local Clamp = math.Clamp

local SetMaterial = render.SetMaterial
local DrawSprite = render.DrawSprite
local DepthRange = render.DepthRange

local GetLocalViewLocation = Glide.GetLocalViewLocation
local DEFAULT_MAT = Material( "glide/effects/light_glow" )
local spriteColor = Color( 255, 255, 255 )

hook.Add( "PreDrawEffects", "Glide.DrawSprites", function()
    if spriteCount < 1 then return end

    local pos, ang = GetLocalViewLocation()
    local dir = -ang:Forward()
    local s, dot

    for i = 1, spriteCount do
        s = sprites[i]

         
         
         
         
        DepthRange( 0.0, Clamp( pos:DistToSqr( s[1] ) / 200000, 0.999, 1 ) )

         
        dot = s[3] and dir:Dot( s[3] ) or 1
        dot = ( dot - 0.5 ) * 2
        s[2] = s[2] * Max( 0, dot )

        spriteColor.r = s[5]
        spriteColor.g = s[6]
        spriteColor.b = s[7]
        spriteColor.a = s[8]

        SetMaterial( s[4] or DEFAULT_MAT )
        DrawSprite( s[1], s[2], s[2], spriteColor )

         
        s[1], s[3], s[4] = nil, nil, nil
    end

    spriteCount = 0
    DepthRange( 0.0, 1.0 )
end )

