-- oink.industries
-- lua source: addons/mrp_combat/lua/mrp_combat/cl_hud.lua















local M = MRP_Combat

local function S(n) return MRP.S(n) end

local HINT_TIME, HINT_FADE = 9, 1.2

 
 
 
 
local HINT_MAXW, HINT_LINE = 720, 26

 
 
local function hintRows(widths, gap, maxW)
	local total = 0
	for i, w in ipairs(widths) do total = total + w + (i > 1 and gap or 0) end

	local n = math.max(1, math.ceil(total / maxW))
	local target = total / n
	local rows, cur = {}, nil

	for i, w in ipairs(widths) do
		if cur and #rows < n - 1 and cur.width + gap + w > target + w / 2 then
			rows[#rows + 1] = cur
			cur = nil
		end

		if cur then
			cur.last, cur.width = i, cur.width + gap + w
		else
			cur = { first = i, last = i, width = w }
		end
	end

	rows[#rows + 1] = cur
	return rows
end

local function keyName(id, fallback)
	local V = M.View
	return (V and V.KeyName and V.KeyName(id)) or fallback
end

 
 
 
local function hints(ply)
	local has = function(id) return M.HasTech(ply, id) end
	local list = {
		{ "Clic gauche", "jab" },
		{ "Double clic", "crochet / uppercut" },
	}

	if has("lourd") then list[#list + 1] = { "Clic maintenu", "coup chargé" } end

	list[#list + 1] = { "Clic droit", "garde" }

	local low, front = has("lowkick"), has("frontkick")

	if low and front then
		list[#list + 1] = { MRP.Keys.Bind("+reload"), "low kick (maintenu : front kick)" }
	elseif low then
		list[#list + 1] = { MRP.Keys.Bind("+reload"), "low kick" }
	elseif front then
		list[#list + 1] = { MRP.Keys.Bind("+reload") .. " maintenu", "front kick" }
	end

	list[#list + 1] = { keyName("combat_suplex", "-"), has("dropkick") and "super (en l'air : drop kick)" or "super" }
	list[#list + 1] = { keyName("combat_super_choix", "-"), "finishers et coups" }
	list[#list + 1] = { keyName("combat_vue", "-"), "vue" }

	return list
end

local shown, popAt, last = 0, -10, 0
local powerShown, powerLast = 0, 0

local function SH(n) return MRP.SH and MRP.SH(n) or MRP.S(n) end

 
local function paintOld(ply, w, now, meter)
	local full
	local bw, bh = S(320), S(50)
	local x, y = math.floor(ScrW() / 2 - bw / 2), ScrH() - S(126)
	local C = MRP.Color

	MRP.Draw.RoundedBox(x, y, bw, bh, S(MRP.Radius.LG), C.OverlayBg)

	draw.SimpleText(MRP.Upper("Élan"), MRP.Font.HudMicro, x + S(14), y + S(15), C.OverlayMuted,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local sup = M.MySuper and M.MySuper() or M.Supers[1]
	local cost = M.Num(sup.id .. "_cost")
	local right, rcol = ("%s  %d %%"):format(sup.name, math.floor(shown + 0.5)), C.OverlaySoft

	full = meter >= cost

	if full then
		right = MRP.Upper(keyName("combat_suplex", "?")) .. " - " .. MRP.Upper(sup.name)
		rcol = MRP.Alpha(C.OverlayText, 170 + 85 * math.abs(math.sin(now * 4)))
	end

	draw.SimpleText(right, MRP.Font.HudStrong, x + bw - S(14), y + S(15), rcol,
		TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	 
	local age = now - popAt
	local pop = (age >= 0 and age < 0.35) and (1 - age / 0.35) or 0
	local tx, tw = x + S(14), bw - S(28)
	local th = S(8) + math.floor(S(4) * pop)
	local ty = y + S(34) - math.floor(th / 2)

	MRP.Draw.RoundedBox(tx, ty, tw, th, S(MRP.Radius.XS), C.OverlayTrack)

	local fw = math.floor(tw * math.Clamp(shown / 100, 0, 1))

	if fw >= S(4) then
		if full then
			MRP.Draw.GradientRounded(tx, ty, fw, th, S(MRP.Radius.XS), MRP.Grad.Brand)
		else
			MRP.Draw.RoundedBox(tx, ty, fw, th, S(MRP.Radius.XS), MRP.Alpha(C.OverlayText, 200 + 55 * pop))
		end
	end

	 
	if cost < 100 then
		local mx = tx + math.floor(tw * cost / 100)
		surface.SetDrawColor(C.OverlayText)
		surface.DrawRect(mx, ty - S(3), math.max(1, S(2)), th + S(6))
	end

	 
	local power = M.Charging(w, CurTime())

	if power then
		powerShown = math.max(powerShown, 0.001)
		powerLast = power
	else
		powerShown = MRP.Approach(powerShown, 0, 6)
	end

	if powerShown > 0 then
		local a = power and 1 or powerShown
		local pw, ph = S(220), S(30)
		local px, py = math.floor(ScrW() / 2 - pw / 2), y - ph - S(8)
		local fullNow = powerLast >= 1
		local pulse = fullNow and (0.6 + 0.4 * math.abs(math.sin(now * 9))) or 1

		MRP.Draw.RoundedBox(px, py, pw, ph, S(MRP.Radius.MD), MRP.Alpha(C.OverlayBg, C.OverlayBg.a * a))
		draw.SimpleText(MRP.Upper("Puissance"), MRP.Font.HudMicro, px + S(12), py + ph / 2, MRP.Alpha(C.OverlayMuted, 255 * a),
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local lx = px + S(12) + MRP.TextWidth(MRP.Upper("Puissance"), MRP.Font.HudMicro) + S(10)
		local lw = px + pw - S(12) - lx
		local lh = S(6)
		local ly = py + math.floor(ph / 2 - lh / 2)

		MRP.Draw.RoundedBox(lx, ly, lw, lh, S(MRP.Radius.XS), MRP.Alpha(C.OverlayTrack, C.OverlayTrack.a * a))

		local fw = math.floor(lw * math.Clamp(powerLast, 0, 1))
		if fw >= S(3) then
			MRP.Draw.RoundedBox(lx, ly, fw, lh, S(MRP.Radius.XS), MRP.Alpha(C.OverlayText, 255 * a * pulse))
		end
	end

	 
	local since = CurTime() - (w.GetDeployedAt and w:GetDeployedAt() or 0)
	local a = 1 - math.Clamp((since - HINT_TIME) / HINT_FADE, 0, 1)

	if a > 0 then
		local HINTS = hints(ply)
		local font = MRP.Font.HudMicro
		local parts, widths, gap = {}, {}, S(18)

		for i, h in ipairs(HINTS) do
			local kw = MRP.TextWidth(MRP.Upper(h[1]), font)
			local lw = MRP.TextWidth(h[2], font)
			parts[i] = { kw, lw }
			widths[i] = kw + S(6) + lw
		end

		for r, row in ipairs(hintRows(widths, gap, S(HINT_MAXW))) do
			local cx = math.floor(ScrW() / 2 - row.width / 2)
			local cy = y + bh + S(14) + (r - 1) * S(HINT_LINE)

			for i = row.first, row.last do
				local h = HINTS[i]
				if i > row.first then cx = cx + gap end
				draw.SimpleText(MRP.Upper(h[1]), font, cx, cy, MRP.Alpha(C.OverlayText, 235 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				cx = cx + parts[i][1] + S(6)
				draw.SimpleText(h[2], font, cx, cy, MRP.Alpha(C.OverlayMuted, 235 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				cx = cx + parts[i][2]
			end
		end
	end
end








local K_FULL, K_POWER = "combat.full", "combat.power"
local wasFull, wasPower = false, false
local hintW = {}

local function paintSticker(ply, w, now, meter)
	local St = MRP.Sticker
	local C = MRP.Color

	local bw = SH(320)
	local x, y = math.floor(ScrW() / 2 - bw / 2), ScrH() - SH(126)
	local bh = SH(50)

	local sup = M.MySuper and M.MySuper() or M.Supers[1]
	local cost = M.Num(sup.id .. "_cost")
	local full = meter >= cost

	if full and not wasFull then St.Mark(K_FULL) end
	wasFull = full

	 
	local ly = y + SH(15)
	St.Text(MRP.Upper("Élan"), MRP.Font.HudMicro, x, ly, C.OverlayMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if full then
		local right = MRP.Upper(sup.name)
		local rw = MRP.TextWidth(right, MRP.Font.HudStrong)
		local fage = St.Since(K_FULL)
		local pushed = St.Push(x + bw - rw / 2, ly, 1 + 0.3 * St.Bounce(fage, 0.35),
			fage < 0.45 and 10 * math.sin(fage * 32) * (1 - fage / 0.45) or 0)

		local kname = MRP.Upper(keyName("combat_suplex", "?"))
		local kw = MRP.TextWidth(kname, MRP.Font.HudStrong) + SH(12)

		St.Text(right, MRP.Font.HudStrong, x + bw, ly, C.OverlayText, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		St.Key(kname, x + bw - rw - SH(8) - kw, ly, true, MRP.Brand.Coral)

		St.Pop(pushed)
	else
		St.Text(("%s  %d %%"):format(sup.name, math.floor(shown + 0.5)), MRP.Font.HudStrong, x + bw, ly,
			C.OverlaySoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	 
	local age = now - popAt
	local th = SH(12)
	local ty = y + SH(34) - math.floor(th / 2)
	local pushed = St.Push(x + bw / 2, ty + th / 2, 1 + 0.06 * St.Bounce(age, 0.3))

	St.Bar(x, ty, bw, th, shown / 100, full and MRP.Brand.Coral
		or MRP.Alpha(C.OverlayText, 200 + 55 * ((age >= 0 and age < 0.35) and (1 - age / 0.35) or 0)))

	 
	if cost < 100 then
		local mx = x + math.floor(bw * cost / 100)
		local mw = math.max(2, SH(3))
		MRP.Draw.RoundedBox(mx - mw / 2, ty - SH(3), mw, th + SH(6), mw / 2, MRP.Brand.Paper)
	end

	St.Pop(pushed)

	 
	local power = M.Charging(w, CurTime())

	if power then
		powerShown = math.max(powerShown, 0.001)
		powerLast = power
	else
		powerShown = MRP.Approach(powerShown, 0, 6)
	end

	local fullNow = (power and powerLast >= 1) and true or false
	if fullNow and not wasPower then St.Mark(K_POWER) end
	wasPower = fullNow

	if powerShown > 0 then
		local a = power and 1 or powerShown
		local pw = SH(220)
		local px, py = math.floor(ScrW() / 2 - pw / 2), y - SH(22)
		local label = MRP.Upper("Puissance")
		local lx = px + MRP.TextWidth(label, MRP.Font.HudMicro) + SH(10)
		local lw = px + pw - lx
		local lh = SH(10)
		local page = St.Since(K_POWER)
		local pp = St.Push(lx + lw / 2, py, 1 + 0.12 * St.Bounce(page, 0.3),
			page < 0.45 and 4 * math.sin(page * 32) * (1 - page / 0.45) or 0)

		St.Text(label, MRP.Font.HudMicro, px, py, MRP.Fade(C.OverlayMuted, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		St.Bar(lx, py - lh / 2, lw, lh, powerLast, fullNow and MRP.Brand.Coral or C.OverlayText,
			a * (fullNow and (0.6 + 0.4 * math.abs(math.sin(now * 9))) or 1))

		St.Pop(pp)
	end

	 
	local since = CurTime() - (w.GetDeployedAt and w:GetDeployedAt() or 0)
	local a = 1 - math.Clamp((since - HINT_TIME) / HINT_FADE, 0, 1)

	if a > 0 then
		local HINTS = hints(ply)
		local font, kfont = MRP.Font.HudMicro, MRP.Font.HudStrong
		local gap, kgap = SH(16), SH(6)
		local widths = {}

		for i, h in ipairs(HINTS) do
			local kw = MRP.TextWidth(MRP.Upper(h[1]), kfont) + SH(12)
			local lw = MRP.TextWidth(h[2], font)
			hintW[i * 2 - 1], hintW[i * 2] = kw, lw
			widths[i] = kw + kgap + lw
		end

		for r, row in ipairs(hintRows(widths, gap, SH(HINT_MAXW))) do
			local cx = math.floor(ScrW() / 2 - row.width / 2)
			local cy = y + bh + SH(14) + (r - 1) * SH(HINT_LINE)

			for i = row.first, row.last do
				local h = HINTS[i]
				if i > row.first then cx = cx + gap end
				St.Key(MRP.Upper(h[1]), cx, cy, false, nil, a)
				cx = cx + hintW[i * 2 - 1] + kgap
				St.Text(h[2], font, cx, cy, MRP.Fade(C.OverlayMuted, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				cx = cx + hintW[i * 2]
			end
		end
	end
end

local function paintHud()
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return end

	local w = M.Holding(ply)
	if not w or not w.GetMeter then return end

	local now = RealTime()
	local meter = w:GetMeter()

	 
	if meter > last + 0.5 then popAt = now end
	last = meter

	shown = MRP.Approach(shown, meter, 14)

	if MRP.Sticker and MRP.Sticker.Key then
		return paintSticker(ply, w, now, meter)
	end

	return paintOld(ply, w, now, meter)
end

hook.Add("HUDPaint", "MRP_Combat.HUD", function()
	if MRP.Draw.Screen then MRP.Draw.Screen(paintHud) else paintHud() end
end)

 

local have = {}

 
function M.PlaySound(ent, id)
	local snd = M.SoundIndex[id]
	if not snd then return end

	local path = snd.files[math.random(#snd.files)]

	if have[path] == nil then have[path] = file.Exists("sound/" .. path, "GAME") end

	 
	if not have[path] then
		path = snd.fallback
		if not path then return end
	end

	if snd.level <= 0 or not IsValid(ent) then
		surface.PlaySound(path)
	else
		ent:EmitSound(path, snd.level, math.random(95, 105), snd.vol)
	end
end

net.Receive("mrp_combat.Snd", function()
	local snd = M.Sounds[net.ReadUInt(5)]
	local ent = net.ReadEntity()

	if snd and IsValid(ent) then M.PlaySound(ent, snd.id) end
end)

 

local perfect

net.Receive("mrp_combat.Perfect", function()
	perfect = { mine = net.ReadBool(), auto = net.ReadBool(), t0 = RealTime() }
	if perfect.mine then M.PlaySound(nil, "cloche") else surface.PlaySound("buttons/button10.wav") end
end)

hook.Add("HUDPaint", "MRP_Combat.Perfect", function()
	if not perfect then return end

	local age = RealTime() - perfect.t0
	if age > 1.4 then perfect = nil return end

	local a = math.Clamp(1 - (age - 1.0) / 0.4, 0, 1)
	local pop = 1 + 0.25 * math.exp(-age * 10)
	local text = perfect.mine and (perfect.auto and "CONTRE" or "CONTRE PARFAIT") or "CONTRÉ !"
	local font = MRP.Font.HudNumber
	local x, y = ScrW() / 2, ScrH() * 0.32

	local m = Matrix()
	m:Translate(Vector(x, y, 0))
	m:Scale(Vector(pop, pop, 1))
	m:Translate(Vector(-x, -y, 0))

	cam.PushModelMatrix(m)
		if perfect.mine then
			local w, h = MRP.TextSize(text, font)
			surface.SetAlphaMultiplier(a)
			MRP.Draw.TextGradient(text, font, x - w / 2, y - h / 2, MRP.Grad.Brand)
			surface.SetAlphaMultiplier(1)
		else
			local St = MRP.Sticker
			if St then
				St.Text(text, font, x, y, MRP.Alpha(MRP.Color.OverlayText, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			else
				draw.SimpleText(text, font, x, y, MRP.Alpha(MRP.Color.OverlayText, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
	cam.PopModelMatrix()
end)

 










local aimTrace = {}

hook.Add("HUDPaint", "MRP_Combat.Reticle", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() or not M.Holding(ply) then return end
	if M.InSuplex(ply) or M.KnockedOut(ply) then return end

	local V = M.View
	if V and V.Victim and V.Victim() then return end
	if MRP.Cam and MRP.Cam.Active and MRP.Cam.Active() then return end
	if GetViewEntity() ~= ply then return end

	local R = MRP.Reticle
	if not R then return end

	local eye = ply:EyePos()
	aimTrace.start = eye
	aimTrace.endpos = eye + ply:GetAimVector() * (M.Num("jab_range") + 8)
	aimTrace.filter = ply
	aimTrace.mask = MASK_SHOT_HULL

	local tr = util.TraceLine(aimTrace)
	local ent = tr.Entity
	local hit = IsValid(ent) and (ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot()) and (not ent.Alive or ent:Alive())

	local x, y = ScrW() / 2, ScrH() / 2
	local sc = tr.HitPos:ToScreen()

	if sc.visible then x, y = math.Round(sc.x), math.Round(sc.y) end

	local col = hit and MRP.Color.Accent or MRP.Color.OverlayText
	local a = R.Alpha
	local ring = MRP.SH(R.Ring) * (hit and R.HitGrow or 1)

	MRP.Draw.Circle(x, y, MRP.SH(R.Dot), MRP.Alpha(col, a))
	MRP.Draw.Arc(x, y, ring, MRP.SH(R.Stroke), 0, 360, MRP.Alpha(col, a * 0.8))
end)

