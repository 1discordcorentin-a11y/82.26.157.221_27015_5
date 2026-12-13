-- oink.industries
-- lua source: addons/mrp_hud/lua/mrp_hud/cl_couvrefeu.lua


















local CFG  = MRP_HUD.Config
local Draw = MRP.Draw

local fade = MRP.Fade

 
local M = {
	Height  = 34,
	PadX    = MRP.Space.SM,
	Icon    = 22,
	Glyph   = 14,
	Space   = MRP.Space.SM,
}

local state = { intro = 0 }

 
MRP_HUD.CouvreFeuRect = MRP_HUD.CouvreFeuRect or { x = 0, y = 0, w = 0, h = 0, visible = false }






local function paint(restant, frac)
	if not MRP_HUD.Banner then return end    

	local x, y, w, h = MRP_HUD.Banner("couvrefeu", 20, {
		icon = "warning", title = "Couvre-feu", line = "Restez chez vous",
		clock = restant and MRP.Clock(restant) or nil, seconds = restant, frac = frac,
		accent = MRP.Color.Danger, urgent = true,
	}, state.intro)

	local rect = MRP_HUD.CouvreFeuRect
	rect.x, rect.y, rect.w, rect.h, rect.visible = x, y, w, h, state.intro > 0.01
end

hook.Add("HUDPaint", "MRP_HUD.CouvreFeu", function()
	if MRP.Overlay and MRP.Overlay.Active() then return end

	CFG = MRP_HUD.Config

	local on = GetGlobalBool("DarkRP_LockDown") and MRP_HUD.Source.ShouldDraw(LocalPlayer())

	state.intro = MRP.Approach(state.intro, on and 1 or 0, MRP.Speed.Base)

	if state.intro < 0.01 then
		MRP_HUD.CouvreFeuRect.visible = false
		return
	end

	local fin = GetGlobal2Float("MRP.CouvreFeuFin", 0)
	local restant = fin > 0 and math.max(0, math.ceil(fin - CurTime())) or nil

	 
	 
	if fin ~= state.fin then state.fin, state.total = fin, math.max(1, fin - CurTime()) end

	local frac = restant and math.Clamp((fin - CurTime()) / state.total, 0, 1) or nil

	 
	local screen = MRP.Draw.Screen
	if screen then screen(paint, restant, frac) else paint(restant, frac) end
end)

