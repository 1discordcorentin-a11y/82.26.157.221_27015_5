-- oink.industries
-- lua source: addons/mrp_hud/lua/mrp_hud/cl_ammo.lua





























MRP_HUD.Mark = MRP_HUD.Mark or function() end
MRP_HUD.Since = MRP_HUD.Since or function() return 99 end
MRP_HUD.PushAt = MRP_HUD.PushAt or function() return false end
MRP_HUD.PopAt = MRP_HUD.PopAt or function() end
MRP_HUD.Bounce = MRP_HUD.Bounce or function() return 0 end
MRP_HUD.Burst = MRP_HUD.Burst or function() end

local CFG    = MRP_HUD.Config
local Source = MRP_HUD.Source
local Draw   = MRP.Draw

local fade = MRP.Fade

 
 
 

local M = {
	Tile   = 40,              
	Icon   = 18,
	PadX   = MRP.Space.MD,    
	PadR   = MRP.Space.MD,
	PadY   = MRP.Space.SM,

	GaugeH = 5,
	GaugeGap = MRP.Space.XS,

	MinBody = 90,            

	ModeH   = 18,            
	ModePad = MRP.Space.XS,
}

 
 
 

local state = {
	intro = 0,
	lastClip = nil,
	lastReserve = nil,
	lastWeapon = nil,
	lastMode = nil,
	swap = 0,      
}

 
MRP_HUD.AmmoRect = MRP_HUD.AmmoRect or { x = 0, y = 0, w = 0, h = 0, visible = false }

 
 
 

 
local function stickerText(St, str, font, x, y, col, ax, ay, scale)
	local p = MRP_HUD.PushAt(x, y, scale or 1)

	St.Text(str, font, x, y, col, ax, ay)

	MRP_HUD.PopAt(p)
end








local function paintAmmoStickers(St, x, y, w, h, tile, padX, innerH, nameH, countH, bodyW,
	countText, suffix, name, mode, safe, modeW, modeGap, hasClip, frac, low, pulse, alpha)
	local iconD = MRP.SH(34)
	local icx, icy = x + tile / 2, y + h / 2
	local tone = low and MRP.Color.Danger or MRP.Brand.Peach

	 
	local age, kind = MRP_HUD.Since("ammo")
	local ip = MRP_HUD.PushAt(icx, icy, kind == "reload" and (1 + 0.3 * MRP_HUD.Bounce(age, 0.35)) or 1)

	St.Icon("ammo", icx, icy, iconD, tone, alpha * pulse)

	MRP_HUD.PopAt(ip)

	if kind == "reload" then MRP_HUD.Burst(icx, icy, age, 0.45, iconD * 0.75, MRP.Brand.Peach, 7) end

	local tx = x + tile + padX
	local ty = y + (h - innerH) / 2

	local shownName = MRP.Truncate(name, MRP.Font.HudTitle, bodyW - modeGap - modeW)

	St.Text(shownName, MRP.Font.HudTitle, tx, ty, fade(MRP.Color.OverlaySoft, alpha))

	 
	if mode then
		local mh = MRP.SH(M.ModeH)
		local mx = tx + MRP.TextWidth(shownName, MRP.Font.HudTitle) + modeGap
		local my = math.Round(ty + (nameH - mh) / 2)
		local fill = safe and MRP.Color.Danger or MRP.Color.OverlayBg
		local kick = MRP_HUD.Kick(state, "mode")
		local mp = MRP_HUD.PushAt(mx + modeW / 2, my + mh / 2, kick)

		St.Pill(mx, my, modeW, mh, fill, alpha)
		Draw.Text(mode, MRP.Font.HudMicro, math.Round(mx + modeW / 2), math.Round(my + mh / 2),
			fade(St.InkOn(fill), alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		MRP_HUD.PopAt(mp)
	end

	local cy = ty + nameH

	stickerText(St, countText, MRP.Font.HudNumber, tx, cy,
		fade(low and MRP.Color.Danger or MRP.Color.OverlayText, alpha * pulse),
		TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, MRP_HUD.Kick(state, "clip"))

	if suffix then
		St.Text(suffix, MRP.Font.HudStrong, tx + MRP.TextWidth(countText, MRP.Font.HudNumber),
			cy + (countH - select(2, MRP.TextSize(suffix, MRP.Font.HudStrong))),
			fade(MRP.Color.OverlaySoft, alpha))
	end

	MRP_HUD.DrawFloat("ammo", tx, y - MRP.SH(MRP.Space.XXS), MRP.Font.HudTitle,
		MRP_HUD.DeltaNumber, TEXT_ALIGN_LEFT, alpha)

	if hasClip then
		local shown = MRP.Motion(state, "clip", math.Clamp(frac, 0, 1), MRP.Speed.Base)

		St.Bar(tx, ty + nameH + countH + MRP.SH(M.GaugeGap), bodyW, MRP.SH(M.GaugeH) + MRP.SH(2), shown,
			low and MRP.Color.Danger or MRP.Color.OverlayText, alpha * pulse)
	end
end

local function paintAmmo(clip, clipMax, reserve, name, mode, safe)
	local alpha = state.intro
	local St = MRP.Sticker
	if not (St and St.Icon and St.Bar and St.Text) then St = nil end

	local tile   = MRP.SH(M.Tile)
	local padX   = MRP.SH(M.PadX)
	local padR   = St and 0 or MRP.SH(M.PadR)
	local padY   = MRP.SH(M.PadY)
	local gaugeH = MRP.SH(M.GaugeH)

	 
	 
	local hasClip = clip >= 0 and clipMax > 0

	local countText = hasClip and tostring(clip) or tostring(reserve)
	local suffix = hasClip and (" / " .. reserve) or nil

	local modeW = mode and (MRP.TextWidth(mode, MRP.Font.HudMicro) + MRP.SH(M.ModePad) * 2) or 0
	local modeGap = mode and MRP.SH(MRP.Space.XS) or 0

	local nameW  = MRP.TextWidth(name, MRP.Font.HudTitle) + modeGap + modeW
	local countW = MRP.TextWidth(countText, MRP.Font.HudNumber)
		+ (suffix and MRP.TextWidth(suffix, MRP.Font.HudStrong) or 0)

	local bodyW = math.max(MRP.SH(M.MinBody), nameW, countW)

	local nameH  = select(2, MRP.TextSize(name, MRP.Font.HudTitle))
	local countH = select(2, MRP.TextSize(countText, MRP.Font.HudNumber))

	local innerH = nameH + countH + (hasClip and (MRP.SH(M.GaugeGap) + gaugeH) or 0)

	local w = tile + padX + bodyW + padR
	local h = math.max(tile, innerH + padY * 2)

	 
	 
	w = MRP.Motion(state, "w", w, MRP.Speed.Fast)
	h = MRP.Motion(state, "h", h, MRP.Speed.Fast)

	local x = ScrW() - MRP.SH(CFG.Ammo.MarginX) - w
	local y = ScrH() - MRP.SH(CFG.Ammo.MarginY) - h

	 
	local veh = MRP_HUD.VehicleRect
	if veh and veh.frame >= FrameNumber() - 1 then
		y = math.min(y, veh.y - MRP.SH(MRP.Space.SM) - h)
	end

	 
	 
	y = y + MRP.SH(24) * (1 - MRP.Ease.OutCubic(alpha))

	local since = CurTime() - state.swap

	if since < MRP.Duration.Base then
		x = x + MRP.SH(18) * (1 - MRP.Ease.OutCubic(since / MRP.Duration.Base))
	end

	local rect = MRP_HUD.AmmoRect
	rect.x, rect.y, rect.w, rect.h = x, y, w, h

	 
	 
	 
	local age, kind = MRP_HUD.Since("ammo")
	local scale, ang, dx = 1, 0, 0

	if kind == "shot" then
		local k = math.max(0, 1 - age / 0.14)
		dx, ang = MRP.SH(4) * k * k, -1.5 * k * k
	elseif kind == "reload" then
		scale = 1 + 0.08 * MRP_HUD.Bounce(age, 0.4)
	end

	if hasClip and clip / clipMax <= 0.25 and MRP.Vif then
		scale = scale * (1 + 0.025 * math.max(0, math.sin(CurTime() * 7)))
	end

	local ammoPush = MRP_HUD.PushAt(x + w, y + h, scale, ang, dx, 0)
	rect.visible = alpha > 0.01

	local r = MRP.SH(MRP.Radius.LG)

	 
	 
	local frac = hasClip and (clip / clipMax) or 1
	local low = hasClip and frac <= CFG.Ammo.Critical
	local pulse = low and (0.72 + 0.28 * math.abs(math.sin(CurTime() * 3.4))) or 1

	if St then
		paintAmmoStickers(St, x, y, w, h, tile, padX, innerH, nameH, countH, bodyW,
			countText, suffix, name, mode, safe, modeW, modeGap, hasClip, frac, low, pulse, alpha)

		MRP_HUD.PopAt(ammoPush)
		return
	end

	 
	if not CFG.Surface then
		Draw.Shadow(x, y, w, h, r, MRP.Elevation.World)
	end

	Draw.RoundedBox(x, y, w, h, r, fade(MRP.Color.OverlayGlass, alpha))

	 
	 
	Draw.RoundedBoxEx(x, y, tile, h, r, 0, 0, r,
		fade(low and MRP.Color.DangerSoft or MRP.Color.OverlayRaise, alpha))

	local iconS = MRP.SH(M.Icon)

	MRP.Icon("ammo", x + (tile - iconS) / 2, y + (h - iconS) / 2, iconS,
		fade(low and MRP.Color.Danger or MRP.Color.OverlayText, alpha * pulse))

	Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair),
		fade(MRP.Color.OverlayBorder, alpha))

	 
	local tx = x + tile + padX
	local ty = y + (h - innerH) / 2

	local shownName = MRP.Truncate(name, MRP.Font.HudTitle, bodyW - modeGap - modeW)

	Draw.Text(shownName, MRP.Font.HudTitle, tx, ty, fade(MRP.Color.OverlayMuted, alpha))

	 
	 
	 
	if mode then
		local mh = MRP.SH(M.ModeH)
		local mx = tx + MRP.TextWidth(shownName, MRP.Font.HudTitle) + modeGap
		local my = ty + (nameH - mh) / 2

		Draw.RoundedBox(mx, my, modeW, mh, MRP.SH(MRP.Radius.XS),
			fade(safe and MRP.Color.DangerSoft or MRP.Color.OverlayRaise, alpha))

		MRP_HUD.TextScaled(mode, MRP.Font.HudMicro, mx + modeW / 2, my + mh / 2,
			fade(safe and MRP.Color.Danger or MRP.Color.OverlayText, alpha),
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, MRP_HUD.Kick(state, "mode"))
	end

	





	local cy = ty + nameH

	MRP_HUD.TextScaled(countText, MRP.Font.HudNumber, tx, cy,
		fade(low and MRP.Color.Danger or MRP.Color.OverlayText, alpha * pulse),
		TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, MRP_HUD.Kick(state, "clip"))

	if suffix then
		Draw.Text(suffix, MRP.Font.HudStrong, tx + MRP.TextWidth(countText, MRP.Font.HudNumber),
			cy + (countH - select(2, MRP.TextSize(suffix, MRP.Font.HudStrong))),
			fade(MRP.Color.OverlayMuted, alpha))
	end

	 
	MRP_HUD.DrawFloat("ammo", tx, y - MRP.SH(MRP.Space.XXS), MRP.Font.HudTitle,
		MRP_HUD.DeltaNumber, TEXT_ALIGN_LEFT, alpha)

	 
	if hasClip then
		MRP_HUD.Gauge(state, "clip", tx, ty + nameH + countH + MRP.SH(M.GaugeGap),
			bodyW, gaugeH, frac,
			low and MRP.Color.Danger or MRP.Color.OverlayText, alpha * pulse)
	end

	MRP_HUD.PopAt(ammoPush)
end

 
 
 

local function ammoFrame()
	 
	if MRP.Overlay and MRP.Overlay.Active() then return end

	 
	 
	CFG = MRP_HUD.Config
	Source = MRP_HUD.Source

	if not CFG.Ammo or not CFG.Ammo.Enabled then return end
	if not MRP_HUD.Opt("show_ammo", true) then return end

	local ply = LocalPlayer()
	local show = Source.ShouldDraw(ply)

	local clip, clipMax, reserve

	if show then
		clip, clipMax, reserve = Source.Ammo(ply)
		show = clip ~= nil
	end

	if not show then
		state.intro = MRP.Approach(state.intro, 0, MRP.Speed.Fast)

		if state.intro < 0.01 then
			MRP_HUD.AmmoRect.visible = false
			state.lastClip, state.lastReserve, state.lastWeapon = nil, nil, nil
			return
		end

		 
		 
		clip = clip or state.lastClip or 0
		clipMax = clipMax or 0
		reserve = reserve or 0
	else
		state.intro = MRP.Approach(state.intro, 1, MRP.Speed.Base)
	end

	local wep = Source.Weapon(ply)
	local class = IsValid(wep) and wep:GetClass() or nil

	 
	 
	if class ~= state.lastWeapon then
		state.swap = CurTime()
		state.lastWeapon = class
		state.lastClip = nil
		state.lastReserve = nil
		state.lastMode = nil

		MRP.MotionSet(state, "clip", clipMax and clipMax > 0 and (clip / clipMax) or 0)
		MRP.MotionSet(state, "w", nil)
		MRP.MotionSet(state, "h", nil)
	end

	 
	 
	if state.lastClip and clip ~= state.lastClip then
		MRP_HUD.Bump(state, "clip")
		MRP_HUD.Mark("ammo", clip < state.lastClip and "shot" or "reload")
	end

	




	if state.lastReserve and reserve > state.lastReserve then
		MRP_HUD.Push("ammo", reserve - state.lastReserve)
		MRP_HUD.Bump(state, "clip")
	end

	state.lastClip = clip
	state.lastReserve = reserve

	 
	local mode, safe
	if show then
		mode, safe = Source.FireMode(ply)

		if mode and state.lastMode and mode ~= state.lastMode then
			MRP_HUD.Bump(state, "mode")
		end

		state.lastMode, state.lastSafe = mode, safe
	else
		mode, safe = state.lastMode, state.lastSafe
	end

	paintAmmo(clip, clipMax, reserve,
		MRP.Upper(Source.WeaponName(ply) or "ARME"), mode, safe)
end

 
hook.Add("HUDPaint", "MRP_HUD.Ammo", function()
	local screen = MRP.Draw.Screen

	if screen then screen(ammoFrame) else ammoFrame() end
end)

 
 
 

 
hook.Add("TFA_PopulateKeyBindHints", "MRP_HUD.Ammo", function()
	if MRP_HUD.Config.TakeOverTFA then return {} end
end)

 
 
 
local function muteFireModeNotify()
	if not MRP_HUD.Config.TakeOverTFA then return end
	local cv = GetConVar("cl_tfa_hud_firemode_notify")
	if cv and cv:GetInt() ~= 0 then RunConsoleCommand("cl_tfa_hud_firemode_notify", "0") end
end

hook.Add("InitPostEntity", "MRP_HUD.Ammo", muteFireModeNotify)
cvars.AddChangeCallback("cl_tfa_hud_firemode_notify", function() timer.Simple(0, muteFireModeNotify) end, "MRP_HUD.Ammo")
if IsValid(LocalPlayer()) then muteFireModeNotify() end

