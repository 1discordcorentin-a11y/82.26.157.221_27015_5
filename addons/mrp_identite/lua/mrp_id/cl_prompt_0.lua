-- oink.industries
-- lua source: addons/mrp_identite/lua/mrp_id/cl_prompt.lua







































MRP_ID = MRP_ID or {}







local OFFER = nil
local WAIT = nil
local MET = nil

 
local PANEL_DIST = 420

 
 
 
 
 
local SIDE_WORLD = 14
local SIDE_GAP = 21

 
 
local PANEL_MIN_W = 155

 
 
local AIM_MARGIN = 6

 
 
local HINT_GRACE = 0.35

 
 
 

net.Receive("mrp_id.Offer", function()
	local from = net.ReadEntity()
	local life = net.ReadUInt(8)

	if not IsValid(from) then return end

	OFFER = { ply = from, until_ = CurTime() + life, life = life }

	MRP.Play("Brand")

	 
	 
	MRP.Notify({
		title = "Présentation",
		text = "Quelqu'un se présente à vous. Visez le panneau à côté de lui pour répondre.",
		kind = "brand",
		icon = "user",
		life = math.min(life, 8),
	})
end)

net.Receive("mrp_id.Wait", function()
	local target = net.ReadEntity()
	local life = net.ReadUInt(8)

	if not IsValid(target) then return end

	WAIT = { ply = target, until_ = CurTime() + life, life = life }
end)

net.Receive("mrp_id.Met", function()
	local who = net.ReadEntity()

	if not IsValid(who) then return end

	MET = { ply = who, until_ = CurTime() + 3 }

	if OFFER and OFFER.ply == who then OFFER = nil end
	if WAIT and WAIT.ply == who then WAIT = nil end
end)

 
 
 

 
local function purge(now)
	if OFFER and (not IsValid(OFFER.ply) or OFFER.until_ < now) then OFFER = nil end
	if WAIT and (not IsValid(WAIT.ply) or WAIT.until_ < now) then WAIT = nil end
	if MET and (not IsValid(MET.ply) or MET.until_ < now) then MET = nil end
end

 
local function busy(ply)
	return (OFFER and OFFER.ply == ply) or (WAIT and WAIT.ply == ply)
		or (MET and MET.ply == ply) or false
end

 
 
 
 
 
 
 
 
 
 
local function obstacle(ply)
	local me = LocalPlayer()

	if not IsValid(me) or not IsValid(ply) or not ply:IsPlayer() or ply == me then return "" end
	if not ply:Alive() or ply:GetNoDraw() then return "" end
	if MRP_ID.BlockedTarget and MRP_ID.BlockedTarget(me, ply) then return "" end
	if MRP_ID.Met(ply) then return "Vous vous connaissez déjà" end
	if MRP_ID.Hidden(ply) or MRP_ID.Hidden(me) then return "Pas à visage caché" end

	if me:GetPos():DistToSqr(ply:GetPos()) > MRP_ID.Range() ^ 2 then
		return "Approchez-vous pour répondre"
	end

	local free, why = MRP_ID.HandsFree(me)
	if not free then return why end

	return nil
end

local function reachable(ply)
	return obstacle(ply) == nil
end

 
local function underCrosshair()
	local me = LocalPlayer()

	if not IsValid(me) or not me:Alive() then return nil end

	local ent = me:GetEyeTrace().Entity

	if IsValid(ent) and ent:IsPlayer() then return ent end

	return nil
end

 
local function screenTaken()
	if MRP.Overlay and MRP.Overlay.Active() then return true end

	return vgui.CursorVisible()
end

 
 
 

local function present(ply)
	if not IsValid(ply) then return end

	net.Start("mrp_id.Do")
		net.WriteEntity(ply)
	net.SendToServer()
end





local ANSWER = {
	label = "Se présenter aussi",
	icon = "check",
	enabled = function(ent) return reachable(ent) end,
}

local ANSWER_LIST = { ANSWER }





local PLATES = {
	offer = { icon = "user", tone = "info", minWidth = PANEL_MIN_W,
		subtitle = "se présente à vous", actions = ANSWER_LIST },
	wait  = { icon = "user", tone = "warning", minWidth = PANEL_MIN_W,
		subtitle = "a reçu votre présentation" },
	met   = { icon = "check", tone = "success", minWidth = PANEL_MIN_W,
		subtitle = "Vous vous connaissez" },
}

 
local function fill(kind, data, now)
	local plate = PLATES[kind]

	if kind == "met" then
		 
		 
		plate.title = MRP_ID.Knows(data.ply) and data.ply:Nick() or MRP_ID.UnknownLabel()

		return plate
	end

	if kind == "offer" then
		local why = obstacle(data.ply)

		ANSWER.label = (why and why ~= "") and why or "Se présenter aussi"
		ANSWER.icon = why and "user" or "check"
	end

	local left = math.max(0, data.until_ - now)

	plate.title = MRP_ID.UnknownLabel()
	plate.progress = left / math.max(data.life, 1)
	plate.progressLabel = ("%d s"):format(math.ceil(left))

	return plate
end





local anims = {}

 
local HOVER = nil

 
 
local NUDGE = 0

 
local function occluded(ply, pos, eye)
	local trace = util.TraceLine({
		start = eye,
		endpos = pos,
		filter = { ply, LocalPlayer() },
		mask = MASK_OPAQUE,
	})

	return trace.Hit and trace.Fraction < 0.98
end

 
 
 
 
 
 
 
local function place(ply, w, h)
	local body = ply:WorldSpaceCenter()

	body.z = body.z + 10  

	local right = EyeAngles():Right()

	right.z = 0
	right:Normalize()

	local s = body:ToScreen()

	if not s.visible then return nil end

	local side = (body + right * SIDE_WORLD):ToScreen()
	local gap = math.max(side.x - s.x, 0) + MRP.SH(SIDE_GAP)
	local margin = MRP.SH(MRP.Space.SM)

	local x = s.x + gap
	local flip = false

	if x + w > ScrW() - margin then
		x = s.x - gap - w
		flip = true
	end

	local y = math.Clamp(s.y - h / 2, margin, ScrH() - h - margin)

	return s.x, s.y, x, y, flip
end

 
 
 
 
local function drawLeader(bx, by, x, y, w, h, flip, accent, alpha)
	local ex = flip and (x + w) or x
	local ey = math.Clamp(by, y + MRP.SH(MRP.Radius.LG), y + h - MRP.SH(MRP.Radius.LG))
	local col = MRP.Alpha(accent, alpha * 0.7)

	MRP.Draw.Stroke(bx, by, ex, ey, MRP.SH(1.5), col)

	 
	local St = MRP.Sticker

	if St and St.Circle then
		St.Circle(bx, by, MRP.SH(3), accent, alpha / 255)
		return
	end

	 
	 
	MRP.Draw.Circle(bx, by, MRP.SH(4), MRP.Alpha(MRP.Color.OverlayBg, alpha))
	MRP.Draw.Circle(bx, by, MRP.SH(2), MRP.Alpha(accent, alpha))
end

local function drawLeaderScreen(...)
	local screen = MRP.Draw.Screen

	if screen then return screen(drawLeader, ...) end

	return drawLeader(...)
end

local TONE_COLOR = { info = "Info", warning = "Warning", success = "Success" }

 
local function drawPanel(kind, data, now, eye, hx, hy, canAim)
	local ply = data.ply
	local anim = anims[ply]

	if not anim then
		anim = { anim = 0 }
		anims[ply] = anim
	end

	local opts = fill(kind, data, now)
	local w = MRP.World.PlateWidth(opts)
	local h = MRP.World.PlateHeight(opts)

	local bx, by, x, y, flip = place(ply, w, h)
	local near = eye:DistToSqr(ply:GetPos()) <= PANEL_DIST ^ 2
	local visible = bx ~= nil and near and not occluded(ply, ply:WorldSpaceCenter(), eye)

	anim.anim = MRP.Approach(anim.anim, visible and 1 or 0, 9)

	if not bx or anim.anim <= 0.01 then return false end

	 
	local ease = MRP.Ease.OutBack(anim.anim)
	local slide = (1 - ease) * MRP.SH(13) * (flip and 1 or -1)

	x = x + slide

	local alpha = 255 * MRP.Ease.InOutQuad(anim.anim)
	local accent = MRP.Color[TONE_COLOR[opts.tone] or "Primary"] or MRP.Color.Primary

	 
	 
	local m = MRP.SH(AIM_MARGIN)
	local aimed = canAim and opts.actions ~= nil and anim.anim > 0.9
		and hx >= x - m and hx <= x + w + m and hy >= y - m and hy <= y + h + m

	drawLeaderScreen(bx, by, x, y, w, h, flip, accent, alpha)

	MRP.World.DrawPlate(x, y, opts, alpha, aimed and 1 or nil, ply)

	






	if opts.actions then
		local pulse = 0.35 + 0.25 * math.sin(RealTime() * 4)
		local nudge = math.max(0, 1 - (RealTime() - NUDGE) / 1.2)

		if aimed then pulse = 1 end

		pulse = math.max(pulse, nudge)

		surface.SetAlphaMultiplier(alpha / 255 * pulse)
		MRP.Draw.Outline(x, y, w, h, MRP.SH(MRP.Radius.LG), MRP.SH(MRP.Stroke.Thin), MRP.Color.Primary)
		surface.SetAlphaMultiplier(1)
	end

	return aimed
end

 
 
 

 
local LOOK = { ply = nil, since = 0, last = 0 }
local hintAnim = 0

 
local function hintTarget(now)
	local ply = underCrosshair()

	if ply and reachable(ply) and not busy(ply) then
		if LOOK.ply ~= ply then
			LOOK.ply = ply
			LOOK.since = now
		end

		LOOK.last = now
	elseif LOOK.ply and (now - LOOK.last > HINT_GRACE or not reachable(LOOK.ply) or busy(LOOK.ply)) then
		LOOK.ply = nil
	end

	if not LOOK.ply then return nil end
	if now - LOOK.since < MRP_ID.HintDelay() then return nil end

	return LOOK.ply
end

 
local function drawHint(alpha)
	local key = MRP.Upper(MRP.Keys.Bind("+use"))
	local label = "Se présenter"

	 
	local pad = MRP.SH(4.5)
	local kh = MRP.SH(18)
	local kw = math.max(kh, MRP.TextWidth(key, MRP.Font.HudStrong) + MRP.SH(9))
	local tw = MRP.TextWidth(label, MRP.Font.HudText)
	local w = pad + kw + MRP.SH(4.5) + tw + pad * 2
	local h = kh + pad * 2

	local x = math.floor(ScrW() / 2 - w / 2)
	local y = math.floor(ScrH() / 2 + MRP.SH(33) + (1 - alpha / 255) * MRP.SH(4.5))

	




	local St = MRP.Sticker

	if St and St.Key and St.Text and St.Since then
		local a = alpha / 255
		local skw = MRP.TextWidth(key, MRP.Font.HudStrong) + MRP.SH(6) * 2
		local sw = skw + MRP.SH(6) + tw
		local sx = math.floor(ScrW() / 2 - sw / 2)
		local cy = y + h / 2
		local p = St.Push(ScrW() / 2, cy, 1 + 0.2 * St.Bounce(St.Since("mrp_id.hint"), 0.3))

		St.Key(key, sx, cy, false, nil, a)
		St.Text(label, MRP.Font.HudText, sx + skw + MRP.SH(6), cy,
			MRP.Alpha(MRP.Color.OverlayText, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		St.Pop(p)
		return
	end

	MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Alpha(MRP.Color.OverlayBg, alpha * 0.85))

	 
	local kx, ky = x + pad, y + pad

	MRP.Draw.RoundedBox(kx, ky, kw, kh, MRP.SH(MRP.Radius.SM), MRP.Fade(MRP.Color.OverlayTrack, alpha / 255))
	MRP.Draw.Outline(kx, ky, kw, kh, MRP.SH(MRP.Radius.SM), MRP.SH(MRP.Stroke.Hair), MRP.Fade(MRP.Color.OverlayBorder, alpha / 255))
	MRP.Draw.Text(key, MRP.Font.HudStrong, kx + kw / 2, ky + kh / 2,
		MRP.Alpha(MRP.Color.OverlayText, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	MRP.Draw.Text(label, MRP.Font.HudText, kx + kw + MRP.SH(4.5), y + h / 2,
		MRP.Alpha(MRP.Color.OverlaySoft, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

 
 
 

hook.Add("HUDPaint", "MRP_ID.Prompt", function()
	HOVER = nil

	if not MRP.Draw or not MRP.World or not MRP_ID.Enabled() then return end

	local me = LocalPlayer()

	if not IsValid(me) then return end

	local now = CurTime()

	purge(now)

	 
	if screenTaken() or MRP_ID.Blocked(me) then
		hintAnim = 0
		MRP_ID.HintShown = 0

		return
	end

	local eye = EyePos()
	local hx, hy = ScrW() * 0.5, ScrH() * 0.5
	local drawn = {}

	if WAIT then
		drawPanel("wait", WAIT, now, eye, hx, hy, false)
		drawn[WAIT.ply] = true
	end

	if MET then
		drawPanel("met", MET, now, eye, hx, hy, false)
		drawn[MET.ply] = true
	end

	 
	 
	if OFFER then
		drawn[OFFER.ply] = true

		local aimed = drawPanel("offer", OFFER, now, eye, hx, hy, true)

		 
		if aimed and not OFFER.hovered then MRP.Play("Hover") end

		OFFER.hovered = aimed
		HOVER = aimed and OFFER.ply or nil
	end

	 
	for ply in pairs(anims) do
		if not drawn[ply] then anims[ply] = nil end
	end

	local target = hintTarget(now)

	 
	if target and hintAnim <= 0.01 and MRP.Sticker and MRP.Sticker.Mark then MRP.Sticker.Mark("mrp_id.hint") end

	hintAnim = MRP.Approach(hintAnim, target and 1 or 0, target and 5 or 10)

	 
	MRP_ID.HintShown = hintAnim

	if hintAnim > 0.01 then
		local screen = MRP.Draw.Screen
		local a = 255 * MRP.Ease.InOutQuad(hintAnim)

		if screen then screen(drawHint, a) else drawHint(a) end
	end
end)

 
 
 
 
 
 
 
 

hook.Add("PlayerBindPress", "MRP_ID.Prompt", function(_, bind, pressed)
	if not pressed or bind ~= "+use" then return end
	if not OFFER or not IsValid(OFFER.ply) then return end
	if MRP_ID.Blocked(LocalPlayer()) then return end

	if HOVER == OFFER.ply then
		if not reachable(OFFER.ply) then
			MRP.Play("Warning")

			return true
		end

		MRP.Play("Click")
		present(OFFER.ply)

		return true
	end

	if underCrosshair() == OFFER.ply then
		NUDGE = RealTime()

		return true
	end
end)







function MRP_ID.Carrier()
	return nil
end

 
 
hook.Remove("Think", "MRP_ID.Menu")
hook.Remove("ShutDown", "MRP_ID.Menu")

 
if MRP.World then
	for _, ply in ipairs(player.GetAll()) do
		if MRP.World.Get(ply) then MRP.World.Detach(ply) end
	end
end

