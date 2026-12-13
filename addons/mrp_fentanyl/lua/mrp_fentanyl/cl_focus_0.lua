-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/mrp_fentanyl/cl_focus.lua



































local F = MRP_Fentanyl

 
 
local V = F.FocusView or {}
F.FocusView = V

 
 
local OVERLAY = "mrp_fentanyl.poste"

local FOV = 50           
local MARGIN = 1.15      
local HULL = Vector(4, 4, 4)    
local NEAR, FAR = 0.4, 2.5      
local LEASH = 16         
local MOVED, TURNED = 8, 8      
local SIGHT_EVERY = 0.2         

 
local EXIT = bit.bor(IN_FORWARD, IN_BACK, IN_MOVELEFT, IN_MOVERIGHT, IN_JUMP, IN_DUCK, IN_ATTACK, IN_ATTACK2)
 
local ANALOG = 1073741824

local enabled = CreateClientConVar("mrp_fentanyl_focus", "1", true, false,
	"Laboratoire : la caméra cadre l'appareil pendant le geste (0 : jamais).", 0, 1)

 
 
 

 
function F.FocusActive()
	return V.open == true
end

 
 
 
 
function F.FocusClose(instant)
	if not V.open then return end
	V.open = false

	 
	 
	V.dismissed = V.endT

	local lost = V.lost
	V.ent, V.name, V.held, V.gauge, V.lost, V.camPos = nil, nil, nil, nil, nil, nil
	 
	V.backT = not instant and (RealTime() + MRP.Duration.Base) or nil

	 
	 
	if not lost and MRP.Cam and MRP.Cam.Active() then
		MRP.Cam.Release(instant and { instant = true } or { duration = MRP.Duration.Base })
	end

	if MRP.Overlay and MRP.Overlay.Has(OVERLAY) then MRP.Overlay.Leave(OVERLAY) end
end

 
F.FocusClose(true)

 
 
 

 
 
local function blocks(e)
	return not (e:IsPlayer() or e.MRPFentanylStation or e.MRPFentanylItem)
end

 
 
 
 
local function pose(me, ent, name)
	local def = F.FocusDef(ent, name)
	if not def or not def.target or not def.dir or (def.height or 0) <= 0 then return nil end

	local target = ent:LocalToWorld(def.target)
	local dir = Vector(def.dir)
	dir:Rotate(ent:GetAngles())
	dir:Normalize()

	 
	local vfov = 2 * math.atan(math.tan(math.rad(FOV) / 2) * 3 / 4)
	local dist = def.height * MARGIN / 2 / math.tan(vfov / 2)

	 
	 
	local tr = util.TraceHull({
		start = me:EyePos(), endpos = target + dir * dist,
		mins = -HULL, maxs = HULL, mask = MASK_SOLID, filter = blocks,
	})
	if tr.StartSolid then return nil end

	local pos = tr.HitPos
	local d = pos:Distance(target)
	if d < dist * NEAR or d > dist * FAR then return nil end

	 
	if util.TraceLine({ start = pos, endpos = target, mask = MASK_SOLID, filter = blocks }).Hit then return nil end

	return pos, (target - pos):Angle()
end

 
 
 

 
 
local function unfit(me)
	return not me:Alive() or me:InVehicle() or me:GetObserverMode() ~= OBS_MODE_NONE
		or GetViewEntity() ~= me or F.InOverdose(me)
		or (MRP_Medic ~= nil and MRP_Medic.IsDown ~= nil and MRP_Medic.IsDown(me) == true)
end

 
local function foreign()
	for _, name in ipairs(MRP.Overlay.List()) do
		if name ~= OVERLAY then return true end
	end

	return MRP.Screen ~= nil and MRP.Screen.Focused ~= nil and MRP.Screen.Focused() == true
end

local function inReach(me, ent)
	local eye = me:EyePos()
	local reach = F.FocusRange + LEASH
	return eye:DistToSqr(ent:NearestPoint(eye)) <= reach * reach
end

local function moved(ent)
	if ent:GetPos():DistToSqr(V.entPos) > MOVED * MOVED then return true end

	local a, b = ent:GetAngles(), V.entAng
	return math.abs(math.AngleDifference(a.p, b.p)) > TURNED
		or math.abs(math.AngleDifference(a.y, b.y)) > TURNED
		or math.abs(math.AngleDifference(a.r, b.r)) > TURNED
end

 
local function frame(ent, name, pos)
	V.ent, V.name, V.camPos = ent, name, pos
	V.entPos, V.entAng = ent:GetPos(), ent:GetAngles()
	V.gauge = nil
end









local function sightLost(me, now)
	if now < (V.sightT or 0) then return false end
	V.sightT = now + SIGHT_EVERY

	return util.TraceLine({ start = me:EyePos(), endpos = V.camPos, mask = MASK_SOLID, filter = blocks }).Hit
end

local function open(me, ent, name, endT, pos, ang)
	V.open, V.endT, V.lost, V.held, V.backT, V.sightT = true, endT, nil, nil, nil, nil
	V.eyes = me:EyeAngles()
	V.openT = RealTime()
	frame(ent, name, pos)

	 
	local serial = (V.serial or 0) + 1
	V.serial = serial
	local function gone()
		if V.open and V.serial == serial then V.lost = true end
	end

	 
	 
	 
	MRP.Cam.Take({ pos = me:EyePos(), ang = V.eyes, fov = me:GetFOV(), duration = 0, drawviewer = false, onRelease = gone })
	MRP.Cam.MoveTo({ pos = pos, ang = ang, fov = FOV, duration = MRP.Duration.Slow })

	MRP.Overlay.Enter(OVERLAY)
end

hook.Add("Think", "MRP_Fentanyl.Focus", function()
	local me = LocalPlayer()
	 
	if not IsValid(me) or not MRP.Cam or not MRP.Overlay then return end

	 
	 
	if IsValid(me:GetNW2Entity(F.NW_MANUAL)) then
		if V.open then F.FocusClose(true) end
		return
	end

	local now = CurTime()
	local ent = me:GetNW2Entity(F.NW_FOCUS)
	local name = me:GetNW2String(F.NW_FOCUSNAME, "")
	local endT = me:GetNW2Float(F.NW_FOCUSEND, 0)

	if V.open then
		 
		if V.lost or not MRP.Cam.Active() then
			V.lost = true
			F.FocusClose(true)
			return
		end

		 
		 
		 
		 
		if unfit(me) or not IsValid(V.ent) or endT <= 0 or not IsValid(ent) or name == ""
			or not MRP.Overlay.Has(OVERLAY) or foreign() then
			F.FocusClose(true)
			return
		end

		 
		if now >= endT or not enabled:GetBool() or gui.IsGameUIVisible() or vgui.CursorVisible() then
			F.FocusClose(false)
			return
		end

		V.endT = endT

		 
		if ent ~= V.ent or name ~= V.name then
			local pos, ang = pose(me, ent, name)
			if not pos then
				F.FocusClose(false)
				return
			end

			frame(ent, name, pos)
			MRP.Cam.MoveTo({ pos = pos, ang = ang, duration = MRP.Duration.Slow })
			return
		end

		 
		 
		if moved(V.ent) or not inReach(me, V.ent) or sightLost(me, RealTime()) then F.FocusClose(false) end
		return
	end

	if endT <= now or endT == V.dismissed or not IsValid(ent) or name == "" then return end
	if not enabled:GetBool() then return end
	 
	if endT - now <= MRP.Duration.Slow then return end
	 
	if unfit(me) or MRP.Cam.Active() or MRP.Overlay.Active() or vgui.CursorVisible() or gui.IsGameUIVisible() then return end
	if not inReach(me, ent) then return end

	local pos, ang = pose(me, ent, name)
	if not pos then
		 
		 
		V.dismissed = endT
		return
	end

	open(me, ent, name, endT, pos, ang)
end)

 
 
 












hook.Add("CreateMove", "MRP_Fentanyl.Focus", function(cmd)
	if not V.open then return end

	local down = bit.band(cmd:GetButtons(), EXIT)
	if cmd:GetForwardMove() ~= 0 or cmd:GetSideMove() ~= 0 then down = bit.bor(down, ANALOG) end

	local held = V.held or down
	if bit.band(down, bit.bnot(held)) ~= 0 then
		F.FocusClose(false)
		return
	end
	V.held = bit.band(held, down)

	cmd:SetViewAngles(V.eyes)
end)

 
hook.Add("OnPauseMenuShow", "MRP_Fentanyl.Focus", function()
	if not V.open then return end

	F.FocusClose(false)
	return false
end)

 
 
hook.Add("PlayerBindPress", "MRP_Fentanyl.Focus", function(_, bind)
	if not V.open then return end

	bind = string.lower(bind or "")
	if bind == "invnext" or bind == "invprev" or bind == "lastinv" or string.sub(bind, 1, 4) == "slot" then return true end
end)

 
 
hook.Add("MRP.WeaponSelectBlocked", "MRP_Fentanyl.Focus", function()
	if V.open then return true end
end)

 
 
local function away()
	return V.open == true or (V.backT ~= nil and RealTime() < V.backT)
end

hook.Add("PreDrawViewModel", "MRP_Fentanyl.Focus", function()
	if away() then return true end
end)

hook.Add("PreDrawPlayerHands", "MRP_Fentanyl.Focus", function()
	if away() then return true end
end)

 
 
 
 
 
 
 
 

local TOP, BOTTOM = 30, 27    
local GAUGE_W, GAUGE_H = 266, 7

 
local function exitKey()
	return MRP.Upper(MRP.Keys.Bind("+jump"))
end

local function card(x, y, w, h)
	local r = MRP.SH(MRP.Radius.LG)
	MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayBg)
	MRP.Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
end







local SK_TITLE = "mrp_fentanyl.focus"
local lastTitle

local function stickerFocus(title, detail, frac)
	local St = MRP.Sticker
	local w, h = ScrW(), ScrH()
	local gap = MRP.SH(MRP.Space.XS)
	local sep = MRP.SH(MRP.Space.SM)

	if title ~= lastTitle then
		if lastTitle then St.Mark(SK_TITLE) end
		lastTitle = title
	end

	local titleFont, detailFont = MRP.Font.HudTitle, MRP.Font.HudText
	local tw = MRP.TextWidth(title, titleFont)
	local dw = 0
	if detail then
		detail = MRP.Truncate("- " .. detail, detailFont, math.max(0, w * 0.6 - tw - sep))
		dw = sep + MRP.TextWidth(detail, detailFont)
	end

	local lineH = MRP.LineHeight("HudTitle", 1.2)
	local ty = MRP.SH(TOP) + lineH / 2
	local tx = (w - tw - dw) / 2

	local p = St.Push(w / 2, ty, 1 + 0.18 * St.Bounce(St.Since(SK_TITLE), 0.35))
	St.Text(title, titleFont, tx, ty, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	if detail then
		St.Text(detail, detailFont, tx + tw + sep, ty, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	St.Pop(p)

	if frac then
		local inner = math.max(tw + dw, MRP.SH(GAUGE_W))
		local barH = MRP.SH(GAUGE_H + 4)
		local bx, by = (w - inner) / 2, ty + lineH / 2 + gap * 2
		St.Pill(bx, by, inner, barH, MRP.Color.OverlayBg)
		local f = math.Clamp(frac, 0, 1)
		if f > 0.003 then
			local inset = barH * 0.18
			local ih = barH - inset * 2
			MRP.Draw.GradientRounded(bx + inset, by + inset, math.max((inner - inset * 2) * f, ih), ih, ih / 2, MRP.Grad.Ruban, 0)
		end
	end

	 
	local key = exitKey()
	local hintFont = MRP.Font.HudText
	local main, also = "Reprendre la main", "ou bougez : la vue revient"
	local kw = MRP.TextWidth(key, MRP.Font.HudStrong) + MRP.SH(6) * 2
	local mw, aw = MRP.TextWidth(main, hintFont), MRP.TextWidth(also, hintFont)
	local x = (w - (kw + gap * 2 + mw + sep + aw)) / 2
	local my = h - MRP.SH(BOTTOM) - MRP.SH(14)

	St.Key(key, x, my, false)
	St.Text(main, hintFont, x + kw + gap * 2, my, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	St.Text(also, hintFont, x + kw + gap * 2 + mw + sep, my, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "MRP_Fentanyl.Focus", function()
	if not V.open or not F.FocusText then return end

	local title, detail, frac = F.FocusText(V.ent)
	if not title then return end

	 
	 
	if frac then V.gauge = true elseif V.gauge then frac = 1 end

	local w, h = ScrW(), ScrH()
	local pad, gap = MRP.SH(MRP.Space.MD), MRP.SH(MRP.Space.XS)

	surface.SetAlphaMultiplier(math.Clamp((RealTime() - V.openT) / MRP.Duration.Base, 0, 1))

	if MRP.Sticker and MRP.Draw.Screen then
		MRP.Draw.Screen(stickerFocus, title, detail, frac)
		surface.SetAlphaMultiplier(1)
		return
	end

	 
	local titleFont, detailFont = MRP.Font.HudTitle, MRP.Font.HudText
	local tw = MRP.TextWidth(title, titleFont)
	local sep = MRP.SH(MRP.Space.SM)
	local dw = 0
	if detail then
		detail = MRP.Truncate("- " .. detail, detailFont, math.max(0, w * 0.6 - tw - sep))
		dw = sep + MRP.TextWidth(detail, detailFont)
	end

	local lineH = MRP.LineHeight("HudTitle", 1.2)
	local barH = MRP.SH(GAUGE_H)
	local inner = math.max(tw + dw, MRP.SH(GAUGE_W))
	local cw, ch = inner + pad * 2, pad * 2 + lineH + (frac and (gap + barH) or 0)
	local cx, cy = (w - cw) / 2, MRP.SH(TOP)

	card(cx, cy, cw, ch)

	local tx, ty = cx + (cw - tw - dw) / 2, cy + pad + lineH / 2
	MRP.Draw.Text(title, titleFont, tx, ty, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	if detail then
		MRP.Draw.Text(detail, detailFont, tx + tw + sep, ty, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	if frac then
		local bx, by = cx + pad, cy + pad + lineH + gap
		MRP.Draw.RoundedBox(bx, by, inner, barH, barH / 2, MRP.Color.OverlayTrack)
		MRP.Draw.GradientRounded(bx, by, math.max(inner * math.Clamp(frac, 0, 1), barH), barH, barH / 2, MRP.Grad.Ruban, 0)
	end

	 
	local key = exitKey()
	local keyFont, hintFont = MRP.Font.HudMicro, MRP.Font.HudText
	local main, also = "Reprendre la main", "ou bougez : la vue revient"
	local kw = MRP.TextWidth(key, keyFont) + gap * 2
	local kh = MRP.LineHeight("HudMicro", 1.5)
	local mw, aw = MRP.TextWidth(main, hintFont), MRP.TextWidth(also, hintFont)
	local bw, bh = pad + kw + gap + mw + sep + aw + pad, kh + gap * 2
	local bx, by = (w - bw) / 2, h - bh - MRP.SH(BOTTOM)

	card(bx, by, bw, bh)

	local my = by + bh / 2
	MRP.Draw.RoundedBox(bx + pad, my - kh / 2, kw, kh, MRP.SH(MRP.Radius.SM), MRP.Color.OverlayRaise)
	MRP.Draw.Text(key, keyFont, bx + pad + kw / 2, my, MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	MRP.Draw.Text(main, hintFont, bx + pad + kw + gap, my, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	MRP.Draw.Text(also, hintFont, bx + pad + kw + gap + mw + sep, my, MRP.Color.OverlayMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	surface.SetAlphaMultiplier(1)
end)

