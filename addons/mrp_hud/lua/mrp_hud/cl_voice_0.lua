-- oink.industries
-- lua source: addons/mrp_hud/lua/mrp_hud/cl_voice.lua




















 
MRP_HUD.Mark = MRP_HUD.Mark or function() end
MRP_HUD.Since = MRP_HUD.Since or function() return 99 end
MRP_HUD.PushAt = MRP_HUD.PushAt or function() return false end
MRP_HUD.PopAt = MRP_HUD.PopAt or function() end
MRP_HUD.Bounce = MRP_HUD.Bounce or function() return 0 end

local CFG  = MRP_HUD.Config
local Draw = MRP.Draw

local fade = MRP.Fade

 
 
 

local M = {
	Height  = 34,               
	PadX    = MRP.Space.SM,
	Icon    = 18,
	Gap     = MRP.Space.SM,    
	Gutter  = MRP.Space.SM,    

	Bars    = 4,
	BarW    = 3,
	BarGap  = 3,
	BarMax  = 16,
	BarMin  = 4,

	 
	ModeIcon = 16,
	ModeGap  = MRP.Space.XS,
	ModeOff  = 0.4,         

	 
	StMic    = 26,
	StMode   = 22,
	StPad    = 6,
}

 
 
 

local state = {
	intro = 0,
	level = 0,
	talk  = 0,    
}

 
MRP_HUD.VoiceRect = MRP_HUD.VoiceRect or { x = 0, y = 0, w = 0, h = 0, visible = false }

 
 
 







local function paintVoice()
	local alpha = state.intro
	local St = MRP.Sticker
	if not (St and St.Icon and St.Pill and St.Text) then St = nil end

	local h      = MRP.SH(M.Height)
	local padX   = St and MRP.SH(M.StPad) or MRP.SH(M.PadX)
	local iconS  = St and MRP.SH(M.StMic) or MRP.SH(M.Icon)
	local gap    = MRP.SH(M.Gap)
	local barW   = MRP.SH(M.BarW)
	local barGap = MRP.SH(M.BarGap)
	local barMax = MRP.SH(M.BarMax)
	local barMin = MRP.SH(M.BarMin)

	local barsW = M.Bars * barW + (M.Bars - 1) * barGap
	local w = padX * 2 + iconS + gap + barsW
	if St then w = iconS + gap + barsW end

	




	local V = MRP_Voice
	local mode = V and V.LocalMode and V.LocalMode()
	local useIcons = mode and V.IconsReady()
	local modeIcon = St and MRP.SH(M.StMode) or MRP.SH(M.ModeIcon)
	local modeGap = MRP.SH(M.ModeGap)
	local modeW = 0

	 
	 
	 
	 
	local shownModes = state.modes
	if not shownModes then shownModes = { 1, 2, 3 } state.modes = shownModes end
	shownModes[4] = nil
	shownModes[5] = nil

	if V and V.MODE_MEGAPHONE and V.CanUseMode and V.CanUseMode(LocalPlayer(), V.MODE_MEGAPHONE) then
		shownModes[#shownModes + 1] = V.MODE_MEGAPHONE
	end

	 
	if V and V.MODE_CABIN and V.CanUseMode and V.CanUseMode(LocalPlayer(), V.MODE_CABIN) then
		shownModes[#shownModes + 1] = V.MODE_CABIN
	end

	if useIcons then
		modeW = #shownModes * modeIcon + (#shownModes - 1) * modeGap
	elseif mode then
		modeW = MRP.TextWidth(V.Modes[mode].label, MRP.Font.HudText)
	end

	if mode then w = w + padX + modeW end

	





	local rect = MRP_HUD.Rect
	local x, y

	if rect and rect.visible and rect.w > 0 then
		x = rect.x
		y = rect.y - MRP.SH(M.Gutter) - h
	else
		x = MRP.SH(CFG.MarginX)
		y = ScrH() - MRP.SH(CFG.MarginY) - h
	end

	 
	y = y + MRP.SH(14) * (1 - MRP.Ease.OutCubic(alpha))

	local vr = MRP_HUD.VoiceRect
	vr.x, vr.y, vr.w, vr.h = x, y, w, h
	vr.visible = alpha > 0.01

	local r = MRP.SH(MRP.Radius.LG)

	if not CFG.Surface and not St then
		Draw.Shadow(x, y, w, h, r, MRP.Elevation.World)
	end

	 
	if state.intro < 0.02 or not state.at then state.at = RealTime() end
	local enter = math.Clamp((RealTime() - state.at) / 0.3, 0, 1)
	local boxPush = MRP.Vif and enter < 1 and MRP_HUD.PushAt(x, y + h / 2, 0.8 + 0.2 * MRP.Vif.Ease.pop(enter))

	if not St then
		Draw.RoundedBox(x, y, w, h, r, fade(MRP.Color.OverlayGlass, alpha))
		Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair),
			fade(MRP.Color.OverlayBorder, alpha))
	end

	 
	local left = St and x or (x + padX)

	 
	local micAlpha = alpha * (0.35 + 0.65 * state.talk)

	 
	local micPush = MRP_HUD.PushAt(left + iconS / 2, y + h / 2, 1 + 0.22 * state.level * state.talk)
	if St then
		St.Icon("mic", left + iconS / 2, y + h / 2, iconS, MRP.Brand.Sky, micAlpha)
	else
		MRP_HUD.Icon("mic", x + padX, y + (h - iconS) / 2, iconS,
			fade(MRP.Brand.Sky, micAlpha))
	end
	MRP_HUD.PopAt(micPush)

	




	local bx = left + iconS + gap
	local cy = y + h / 2
	local t = CurTime()

	for i = 1, M.Bars do
		local wave = 0.55 + 0.45 * math.sin(t * 11 + i * 1.7)
		local k = math.Clamp(state.level * wave, 0, 1)
		local bh = barMin + (barMax - barMin) * k

		 
		local col = MRP.Vif and MRP.Mix(MRP.Brand.Sky, MRP.Brand.Coral, k) or MRP.Brand.Sky

		if St then
			St.Pill(bx + (i - 1) * (barW + barGap), cy - bh / 2, barW, bh, col, micAlpha)
		else
			Draw.RoundedBox(bx + (i - 1) * (barW + barGap), cy - bh / 2, barW, bh,
				barW / 2, fade(col, micAlpha))
		end
	end

	if not mode then
		MRP_HUD.PopAt(boxPush)
		return
	end

	 
	if mode ~= state.lastMode then
		if state.lastMode then MRP_HUD.Mark("voice.mode") end
		state.lastMode = mode
	end

	 
	local sep = bx + barsW + padX / 2
	local hair = MRP.SH(MRP.Stroke.Hair)

	if not St then
		Draw.RoundedBox(sep - hair / 2, y + h * 0.25, hair, h * 0.5, 0,
			fade(MRP.Color.OverlayBorder, alpha))
	end

	local mx = bx + barsW + padX

	if not useIcons then
		local text = St and St.Text or Draw.Text

		text(V.Modes[mode].label, MRP.Font.HudText, mx, cy,
			fade(MRP.Color.OverlayText, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP_HUD.PopAt(boxPush)
		return
	end

	local modeBump = 1 + 0.4 * MRP_HUD.Bounce(MRP_HUD.Since("voice.mode"), 0.4)

	for slot, i in ipairs(shownModes) do
		local on = i == mode
		local ix = mx + (slot - 1) * (modeIcon + modeGap)
		local pushed = on and MRP_HUD.PushAt(ix + modeIcon / 2, cy, modeBump)

		if St then
			St.Icon(V.Modes[i].icon, ix + modeIcon / 2, cy, modeIcon,
				on and MRP.Brand.Sky or MRP.Color.OverlayBg, on and alpha or alpha * (M.ModeOff + 0.3))
		else
			MRP_HUD.Icon(V.Modes[i].icon, ix,
				cy - modeIcon / 2, modeIcon,
				on and fade(MRP.Brand.Sky, alpha) or fade(MRP.Color.OverlayText, alpha * M.ModeOff))
		end

		MRP_HUD.PopAt(pushed)
	end

	MRP_HUD.PopAt(boxPush)
end

 
 
 

hook.Add("HUDPaint", "MRP_HUD.Voice", function()
	 
	if MRP.Overlay and MRP.Overlay.Active() and not (MRP.Overlay.Keeps and MRP.Overlay.Keeps("voice")) then return end

	CFG = MRP_HUD.Config

	if not CFG.Voice or not CFG.Voice.Enabled then return end
	if not MRP_HUD.Opt("show_voice", true) then return end

	local ply = LocalPlayer()
	local speaking = IsValid(ply) and ply.IsSpeaking and ply:IsSpeaking()

	




	local V = MRP_Voice
	local hasModes = V and V.LocalMode and V.LocalMode() ~= nil
	local shown = speaking or (hasModes and (V.RecentlyChanged()
		or MRP_HUD.Opt("voice_range_always", false)))

	state.talk = MRP.Approach(state.talk, speaking and 1 or 0, MRP.Speed.Fast)
	state.intro = MRP.Approach(state.intro, shown and 1 or 0,
		shown and MRP.Speed.Snap or MRP.Speed.Fast)

	if state.intro < 0.01 then
		MRP_HUD.VoiceRect.visible = false
		return
	end

	





	local volume = (speaking and ply.VoiceVolume) and ply:VoiceVolume() or 0

	state.level = MRP.Approach(state.level,
		math.max(speaking and 0.25 or 0, math.min(1, volume * 2.5)), MRP.Speed.Fast)

	 
	local screen = MRP.Draw.Screen
	if screen then screen(paintVoice) else paintVoice() end
end)









hook.Add("PlayerStartVoice", "MRP_HUD.NoDefaultVoice", function()
	if CFG.Voice and CFG.Voice.HideDefault then return true end
end)

hook.Add("PlayerEndVoice", "MRP_HUD.NoDefaultVoice", function()
	if CFG.Voice and CFG.Voice.HideDefault then return true end
end)

