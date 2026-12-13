-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_scale.lua


















local DESIGN_W, DESIGN_H = 1920, 1080
local MIN_SCALE, MAX_SCALE = 0.75, 2.0

















local DENSITY = 1.25

 
 
 
local uiScale = CreateClientConVar("mrp_ui_scale", "1", true, false,
	"Taille generale des interfaces ModernlyRP", 0.8, 1.5)













local hudScale = CreateClientConVar("mrp_hud_scale", "1", true, false,
	"Taille du HUD ModernlyRP", 0.6, 1.2)

local hudFit = 1

local scale = 1
local scaleW = 1
local breakpoint = "lg"
local compact = false

local Clamp, floor = math.Clamp, math.floor

 
 
local function recompute()
	local w, h = ScrW(), ScrH()
	local user = Clamp(uiScale:GetFloat(), 0.8, 1.5)

	scale = Clamp(h / DESIGN_H, MIN_SCALE, MAX_SCALE) * DENSITY * user
	scaleW = Clamp(w / DESIGN_W, MIN_SCALE, MAX_SCALE) * DENSITY * user

	





	local logicalW = w / scale * DENSITY

	if logicalW < 1200 then
		breakpoint = "sm"
	elseif logicalW < 1600 then
		breakpoint = "md"
	elseif logicalW < 2200 then
		breakpoint = "lg"
	else
		breakpoint = "xl"
	end

	compact = breakpoint == "sm"

	local k = h / DESIGN_H
	local fitH = Clamp(k / Clamp(k, MIN_SCALE, MAX_SCALE), 0.5, 1.5)
	local aspect = (w / h) / (16 / 9)
	local fitW = aspect < 1 and (0.5 + 0.5 * aspect) or 1

	hudFit = fitH * fitW * Clamp(hudScale:GetFloat(), 0.6, 1.2)

	hook.Run("MRP.ScreenChanged", scale, breakpoint)
end

 
 
 
 
 
 
 
 
function MRP.S(n)
	return floor(n * scale + 0.5)
end

 
 
 
function MRP.SW(n)
	return floor(n * scaleW + 0.5)
end

 
function MRP.Scale()
	return scale
end

 
function MRP.UIScale()
	return Clamp(uiScale:GetFloat(), 0.8, 1.5)
end

 
 
 
function MRP.SetUIScale(value)
	RunConsoleCommand("mrp_ui_scale", tostring(Clamp(value, 0.8, 1.5)))
end

 
 
function MRP.HudFit()
	return hudFit
end

 
function MRP.HudScaleSetting()
	return Clamp(hudScale:GetFloat(), 0.6, 1.2)
end

function MRP.SetHudScale(value)
	RunConsoleCommand("mrp_hud_scale", tostring(Clamp(value, 0.6, 1.2)))
end

 
function MRP.VW(fraction)
	return floor(ScrW() * fraction + 0.5)
end

 
function MRP.VH(fraction)
	return floor(ScrH() * fraction + 0.5)
end

 
function MRP.Breakpoint()
	return breakpoint
end

 
function MRP.IsCompact()
	return compact
end

 
 
 
 
 
 
 
function MRP.Responsive(values)
	local order = { "sm", "md", "lg", "xl" }
	local found

	for _, key in ipairs(order) do
		if values[key] ~= nil then found = values[key] end
		if key == breakpoint then break end
	end

	return found ~= nil and found or values.default
end

 
 
 
 
function MRP.WindowSize(fracW, fracH, minW, minH, maxW, maxH)
	local w = Clamp(ScrW() * fracW, MRP.S(minW or 320), MRP.S(maxW or 3000))
	local h = Clamp(ScrH() * fracH, MRP.S(minH or 240), MRP.S(maxH or 2000))

	return floor(w), floor(h)
end

 
 
 
 
 
 
 
function MRP.Columns(available, minCol, gap)
	gap = MRP.S(gap or MRP.Space.MD)
	minCol = MRP.S(minCol)

	local count = math.max(1, floor((available + gap) / (minCol + gap)))
	local colW = floor((available - gap * (count - 1)) / count)

	return count, colW
end

hook.Add("OnScreenSizeChanged", "MRP.Scale", recompute)
cvars.AddChangeCallback("mrp_ui_scale", function() recompute() end, "MRP.Scale")
cvars.AddChangeCallback("mrp_hud_scale", function() recompute() end, "MRP.Scale")

recompute()

