-- oink.industries
-- lua source: addons/mrp_hud/lua/mrp_hud/cl_election.lua

















local Draw = MRP.Draw

local fade = MRP.Fade

local M = {
	Height  = 34,
	PadX    = MRP.Space.SM,
	Icon    = 22,
	Glyph   = 14,
	Space   = MRP.Space.SM,
}

local state = { intro = 0, phase = "" }







local function paint(phase, restant, votants, frac)
	if not MRP_HUD.Banner then return end    

	local ligne = phase == "vote" and ("Vote en cours, %d votant%s"):format(votants, votants > 1 and "s" or "")
		or "Candidatures au guichet de la mairie"

	MRP_HUD.Banner("elections", 30, {
		icon = "flag", title = "Élections", line = ligne,
		clock = MRP.Clock(restant), seconds = restant, frac = frac,
		accent = MRP.Brand.Peach, brand = true,
	}, state.intro)
end

hook.Add("HUDPaint", "MRP_HUD.Election", function()
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local phase = GetGlobal2String("MRP.ElectionPhase", "")
	local on = phase ~= "" and MRP_HUD.Source.ShouldDraw(LocalPlayer())

	 
	if phase ~= "" then state.phase = phase end

	state.intro = MRP.Approach(state.intro, on and 1 or 0, MRP.Speed.Base)

	if state.intro < 0.01 then return end

	local fin = GetGlobal2Float("MRP.ElectionFin", 0)
	local restant = math.max(0, math.ceil(fin - CurTime()))

	 
	if fin ~= state.fin then state.fin, state.total = fin, math.max(1, fin - CurTime()) end

	local frac = math.Clamp((fin - CurTime()) / state.total, 0, 1)

	 
	local screen = MRP.Draw.Screen
	local votants = GetGlobal2Int("MRP.ElectionVotants", 0)

	if screen then screen(paint, state.phase, restant, votants, frac) else paint(state.phase, restant, votants, frac) end
end)

