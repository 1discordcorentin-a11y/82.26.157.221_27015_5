-- oink.industries
-- lua source: addons/mrp_heist/lua/mrp_holdup/cl_state.lua

















MRP_Holdup = MRP_Holdup or {}

local Draw = MRP.Draw
local fade = MRP.Fade

local ROLE_NONE, ROLE_VICTIM, ROLE_RAIDER = 0, 1, 2

local state = {
	role   = ROLE_NONE,
	other  = "",
	count  = 0,
	expire = 0,
	intro  = 0,
	victim = NULL,
}

MRP_Holdup.State = state

 
 
 

net.Receive("mrp_holdup.State", function()
	local role = net.ReadUInt(2)
	local other = MRP.Net.ReadString(64)
	local count = net.ReadUInt(4)
	local left = net.ReadFloat()
	local victim = net.ReadEntity()

	state.role = role
	state.other = other
	state.count = count
	state.expire = CurTime() + math.max(0, left)
	state.victim = victim

	if role == ROLE_NONE then state.intro = 0 end
end)

 
 
 

 
local M = {
	Height = 34,
	PadX   = MRP.Space.SM,
	Icon   = 16,
	Gap    = 8,
	Top    = 65,
}

local function label()
	if state.role == ROLE_VICTIM then
		local text = ("%s vous braque"):format(state.other ~= "" and state.other or "Quelqu'un")

		if state.count > 1 then
			text = ("%s et %d autre(s) vous braquent"):format(state.other, state.count - 1)
		end

		return text, "Armes confisquées, vous ne pouvez plus parler", "lock", MRP.Color.Danger
	end

	return ("Vous braquez %s"):format(state.other ~= "" and state.other or "quelqu'un"),
		("%s en le visant pour le libérer"):format(MRP_Holdup.KeyName()), "shield", nil
end









local seen = { role = ROLE_NONE, count = 0, urgent = false, sec = -1 }

local function paintSticker(x, y, w, h, alpha, title, sub, icon, tone)
	local St = MRP.Sticker

	if seen.role ~= state.role or seen.count ~= state.count then
		seen.role, seen.count = state.role, state.count
		St.Mark("mrp_holdup.state")
	end

	local d = MRP.SH(M.Height)
	local icx, icy = x + d / 2, y + h / 2
	local age = St.Since("mrp_holdup.state")
	local wiggle = age < 0.45 and 14 * math.sin(age * 32) * (1 - age / 0.45) or 0
	local pushed = St.Push(icx, icy, 1 + 0.35 * St.Bounce(age, 0.35), wiggle)

	St.Icon(icon, icx, icy, d, tone or MRP.Color.OverlayBg, alpha)

	St.Pop(pushed)

	local tx = x + d + MRP.SH(M.Gap) + MRP.SH(2)

	St.Text(title, MRP.Font.HudTitle, tx, y + h * 0.3, fade(MRP.Color.OverlayText, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	St.Text(sub, MRP.Font.HudText, tx, y + h * 0.72, fade(MRP.Color.OverlaySoft, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local left = state.expire - CurTime()
	local urgent = left > 0 and left <= 60

	if urgent ~= seen.urgent then
		seen.urgent = urgent
		if urgent then St.Mark("mrp_holdup.clock") end
	end

	if not urgent then return end

	local sec = math.ceil(left)

	if seen.sec ~= sec then
		seen.sec = sec
		seen.secText = sec .. "s"
	end

	local font = MRP.Font.HudStrong
	local ph = MRP.SH(20)
	local pw = MRP.TextWidth(seen.secText, font) + MRP.SH(8) * 2
	local px, py = x + w - pw, y + (h - ph) / 2
	local cp = St.Push(px + pw / 2, py + ph / 2, 1 + 0.35 * St.Bounce(St.Since("mrp_holdup.clock"), 0.35))

	St.Pill(px, py, pw, ph, MRP.Color.Danger, alpha)
	Draw.Text(seen.secText, font, math.Round(px + pw / 2), math.Round(py + ph / 2),
		fade(St.InkOn(MRP.Color.Danger), alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	St.Pop(cp)
end

hook.Add("HUDPaint", "MRP.Holdup.State", function()
	if state.role == ROLE_NONE then return end

	local ply = LocalPlayer()

	if not IsValid(ply) or not ply:Alive() then return end

	state.intro = math.min(1, state.intro + FrameTime() * 4)

	local alpha = MRP.Ease.OutCubic(state.intro)

	 
	local title, sub, icon, tone = label()

	local h     = MRP.SH(M.Height)
	local padX  = MRP.SH(M.PadX)
	local iconS = MRP.SH(M.Icon)
	local gap   = MRP.SH(M.Gap)

	surface.SetFont(MRP.Font.HudTitle)
	local titleW = surface.GetTextSize(title)

	surface.SetFont(MRP.Font.HudText)
	local subW = surface.GetTextSize(sub)

	 
	 
	 
	local w = padX * 2 + iconS + gap + math.max(titleW, subW) + MRP.SH(25)
	local x = (ScrW() - w) / 2
	local y = MRP.SH(M.Top) + MRP.SH(9) * (alpha - 1)

	local r = MRP.SH(MRP.Radius.LG)

	 
	if MRP.Sticker and Draw.Screen then
		Draw.Screen(paintSticker, x - MRP.SH(14), y, w + MRP.SH(28), h, alpha, title, sub, icon, tone)
		return
	end

	 
	 
	Draw.Shadow(x, y, w, h, r, MRP.Elevation.World)
	Draw.RoundedBox(x, y, w, h, r, fade(MRP.Color.OverlayGlass, alpha))

	if tone then
		Draw.RoundedBox(x, y, w, h, r, MRP.Alpha(tone, 40 * alpha))
		Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), fade(tone, alpha))
	else
		Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), fade(MRP.Color.OverlayBorder, alpha))
	end

	MRP.Icon(icon, x + padX, y + (h - iconS) / 2, iconS, fade(tone or MRP.Color.OverlayText, alpha))

	local tx = x + padX + iconS + gap

	draw.SimpleText(title, MRP.Font.HudTitle, tx, y + h * 0.3,
		fade(MRP.Color.OverlayText, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	draw.SimpleText(sub, MRP.Font.HudText, tx, y + h * 0.68,
		fade(MRP.Color.OverlayMuted, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	 
	 
	local left = state.expire - CurTime()

	if left > 0 and left <= 60 then
		draw.SimpleText(("%ds"):format(math.ceil(left)), MRP.Font.HudStrong,
			x + w - padX, y + h / 2, fade(MRP.Color.OverlaySoft, alpha),
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end)

 
 
 
 
 
 
 
 
 
 

local KEY_ID = "holdup_raid"

if MRP.Keys and MRP.Keys.Register then
	MRP.Keys.Register({
		 
		 
		id = KEY_ID, group = "Combat", order = 40,
		label = "Braquer / relâcher",
		help = "Arme à feu en main, face à une personne qui a les mains en l'air",
		convar = "mrp_holdup_key", default = KEY_G, context = "arme",
	})
end

local function keyCode()
	if MRP.Keys and MRP.Keys.Entries and MRP.Keys.Entries[KEY_ID] then return MRP.Keys.Get(KEY_ID) end

	return KEY_G
end

function MRP_Holdup.KeyName()
	local code = keyCode()

	if code <= 0 then return "non assignée" end

	return MRP.Keys and MRP.Keys.Name and MRP.Keys.Name(code, true) or string.upper(input.GetKeyName(code) or "G")
end

local function busy(ply)
	return gui.IsGameUIVisible() or vgui.GetKeyboardFocus() ~= nil or vgui.CursorVisible()
		or (ply.IsTyping and ply:IsTyping())
		or (MRP.Keys and MRP.Keys.IsCapturing and MRP.Keys.IsCapturing())
end

hook.Add("PlayerButtonDown", "MRP.Holdup.Key", function(ply, button)
	if ply ~= LocalPlayer() or not IsFirstTimePredicted() then return end
	if button ~= keyCode() or button <= 0 then return end
	if busy(ply) or not MRP_Holdup.Enabled() then return end

	 
	local wep = ply:GetActiveWeapon()

	if not IsValid(wep) or not MRP_Holdup.IsTrigger(wep:GetClass()) then return end

	net.Start("mrp_holdup.Key")
	net.SendToServer()
end)






hook.Add("MRP_ID.BlockTarget", "MRP.Holdup", function(ply, target)
	if ply ~= LocalPlayer() then return end
	if state.role == ROLE_VICTIM then return true end
	if state.role == ROLE_RAIDER and target == state.victim then return true end
end)

 
 
 
 
 
 
 
 
 

local AIM = { ply = nil, since = 0 }
local hint = { anim = 0, label = nil, ready = false }

local function aimed(range)
	local me = LocalPlayer()
	local tr = me:GetEyeTrace()
	local ent = tr.Entity

	if not IsValid(ent) or not ent:IsPlayer() or not ent:Alive() then return nil end
	if me:GetShootPos():DistToSqr(tr.HitPos) > range ^ 2 then return nil end

	return ent
end

local function surrendering(ply)
	local wep = ply:GetActiveWeapon()

	return IsValid(wep) and wep:GetClass() == MRP_Holdup.SurrenderClass()
end

 
local function wanted(now)
	local me = LocalPlayer()

	if not IsValid(me) or not me:Alive() or not MRP_Holdup.Enabled() then return nil end
	if state.role == ROLE_VICTIM or keyCode() <= 0 then return nil end
	if vgui.CursorVisible() or (MRP.Overlay and MRP.Overlay.Active and MRP.Overlay.Active()) then return nil end

	local wep = me:GetActiveWeapon()

	if not IsValid(wep) or not MRP_Holdup.IsTrigger(wep:GetClass()) then return nil end

	if state.role == ROLE_RAIDER then
		local target = aimed(math.max(MRP_Holdup.Distance(), MRP_Holdup.BreakDistance()))

		if target and target == state.victim then return "Relâcher", true end

		return nil
	end

	if not MRP_Holdup.JobCanRaid(me) then return nil end

	local target = aimed(MRP_Holdup.Distance())

	if not target or not surrendering(target) then
		AIM.ply = nil

		return nil
	end

	if AIM.ply ~= target then
		AIM.ply = target
		AIM.since = now
	end

	return "Braquer", now - AIM.since >= MRP_Holdup.AimTime()
end

local function drawRaidHint(alpha, label, ready)
	local St = MRP.Sticker
	local key = MRP_Holdup.KeyName()
	local a = alpha / 255

	 
	local above = (MRP_ID and MRP_ID.HintShown) or 0
	local y = ScrH() / 2 + MRP.SH(33) + MRP.SH(27 + 6) * math.Clamp(above, 0, 1)
	local cy = math.floor(y + MRP.SH(13.5) + (1 - a) * MRP.SH(4.5))

	local font = MRP.Font.HudText
	local tw = MRP.TextWidth(label, font)
	local textCol = ready and MRP.Color.OverlayText or MRP.Color.OverlaySoft
	local textA = ready and alpha or alpha * 0.6

	if St and St.Key and St.Text and St.Push then
		local skw = MRP.TextWidth(key, MRP.Font.HudStrong) + MRP.SH(6) * 2
		local sw = skw + MRP.SH(6) + tw
		local sx = math.floor(ScrW() / 2 - sw / 2)
		local p = St.Push(ScrW() / 2, cy, 1 + 0.2 * St.Bounce(St.Since("mrp_holdup.hint"), 0.3))

		St.Key(key, sx, cy, ready, nil, ready and a or a * 0.6)
		St.Text(label, font, sx + skw + MRP.SH(6), cy, MRP.Alpha(textCol, textA), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		St.Pop(p)

		return
	end

	 
	local kw = MRP.TextWidth(key, MRP.Font.HudStrong) + MRP.SH(9)
	local sx = math.floor(ScrW() / 2 - (kw + MRP.SH(4.5) + tw) / 2)

	Draw.Text(key, MRP.Font.HudStrong, sx + kw / 2, cy, MRP.Alpha(MRP.Color.OverlayText, textA), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	Draw.Text(label, font, sx + kw + MRP.SH(4.5), cy, MRP.Alpha(textCol, textA), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "MRP.Holdup.Hint", function()
	if not MRP.Draw then return end

	local now = CurTime()
	local label, ready = wanted(now)
	local St = MRP.Sticker

	if label then
		 
		if St and St.Mark and (hint.anim <= 0.01 or label ~= hint.label or (ready and not hint.ready)) then
			St.Mark("mrp_holdup.hint")
		end

		hint.label, hint.ready = label, ready
	end

	hint.anim = MRP.Approach(hint.anim, label and 1 or 0, label and 6 or 10)

	if hint.anim <= 0.01 or not hint.label then return end

	local a = 255 * MRP.Ease.InOutQuad(hint.anim)

	if Draw.Screen then
		Draw.Screen(drawRaidHint, a, hint.label, hint.ready)
	else
		drawRaidHint(a, hint.label, hint.ready)
	end
end)

