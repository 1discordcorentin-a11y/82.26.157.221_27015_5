-- oink.industries
-- lua source: addons/mrp_cooking/lua/mrp_cooking/cl_prep.lua






















local C = MRP_Cooking
local G = C.Game
local V = C.View

local TAU = math.pi * 2

local function inside(x, y, r)
	return r[3] and x >= r[1] and y >= r[2] and x <= r[1] + r[3] and y <= r[2] + r[4]
end

 
 
local function button(r, label, hot, variant)
	V.Button(r, label, hot, variant)
end

 
local OVEN_LOOK = {
	inside = Color(40, 18, 8, 255),
	glass  = Color(255, 150, 60, 18),
}

 
 
 
 
 
local function cursorOnPlane(x, y, o, normal, ax, ay)
	local u, v = 0, 0
	for _ = 1, 8 do
		local p = (o + ax * u + ay * v):ToScreen()
		local pu = (o + ax * (u + 0.5) + ay * v):ToScreen()
		local pv = (o + ax * u + ay * (v + 0.5)):ToScreen()
		local a11, a21 = (pu.x - p.x) * 2, (pu.y - p.y) * 2
		local a12, a22 = (pv.x - p.x) * 2, (pv.y - p.y) * 2
		local det = a11 * a22 - a12 * a21
		if math.abs(det) < 1e-6 then return nil end
		local ex, ey = x - p.x, y - p.y
		local du, dv = (a22 * ex - a12 * ey) / det, (-a21 * ex + a11 * ey) / det
		u, v = u + du, v + dv
		if math.abs(du) + math.abs(dv) < 0.01 then break end
	end
	if math.abs(u) > 200 or math.abs(v) > 200 then return nil end
	return u, v, o + ax * u + ay * v
end

C.CursorOnPlane = cursorOnPlane

 
 
 

C.RollView = C.RollView or {}
local RV = C.RollView

local function sendRoll(board, strokes)
	net.Start(C.Net.RollEnd)
		net.WriteEntity(board)
		local n = math.min(#strokes, C.Limits.strokes)
		net.WriteUInt(n, 6)
		for i = 1, n do
			local s = strokes[i]
			net.WriteUInt(s.qa, 8)
			net.WriteUInt(s.ql, 8)
			net.WriteUInt(math.Clamp(math.floor(s.t * 1000), 0, 1048575), 20)
		end
	net.SendToServer()
end

local function finishRoll(abort)
	if not RV.active then return end
	RV.active = false
	if IsValid(RV.board) then sendRoll(RV.board, abort and {} or RV.strokes) end
	V.Close()
end

 
local function shortest(shape)
	local mi, mv = 1, math.huge
	for i, v in ipairs(shape) do if v < mv then mi, mv = i, v end end
	return (mi - 1) / #shape * TAU, mv
end

local function openRoll(board, dough, already)
	local spot = board:LocalToWorld(C.Anchor.cut)
	local camPos = spot + board:GetForward() * 9 + Vector(0, 0, 22)

	RV.active = true
	RV.board, RV.dough = board, dough
	RV.shape = (already and already ~= "") and G.RollDecode(already) or G.RollNew()
	RV.strokes = {}
	RV.start = SysTime()
	RV.stroke = nil
	RV.mx, RV.my = ScrW() / 2, ScrH() / 2
	RV.pin = nil

	local take, done = {}, {}

	 
	local function plane()
		return spot + Vector(0, 0, 0.5), board:GetUp(), board:GetForward(), -board:GetRight()
	end

	V.Open({
		kind = "roll", ent = board, reach = 140,
		quit = function() finishRoll(false) end,
		pos = camPos, ang = (spot - camPos):Angle(), fov = 55,

		press = function(code, x, y)
			if code == MOUSE_RIGHT then return finishRoll(false) end
			if code ~= MOUSE_LEFT then return end

			if inside(x, y, take) then
				RV.active = false
				 
				 
				 
				 
				 
				local ready = G.RollMin(RV.shape) >= G.RollReady
				sendRoll(board, ready and {} or RV.strokes)
				C.Send(board, "rolltake")
				return V.Close()
			end
			if inside(x, y, done) then return finishRoll(false) end

			local o, n, ax, ay = plane()
			local u, v = cursorOnPlane(x, y, o, n, ax, ay)
			if u then RV.stroke = { u0 = u, v0 = v, u1 = u, v1 = v } end
		end,

		move = function(x, y)
			RV.mx, RV.my = x, y
			local o, n, ax, ay = plane()
			local u, v = cursorOnPlane(x, y, o, n, ax, ay)
			if u then
				RV.pin = { u = u, v = v }
				if RV.stroke then RV.stroke.u1, RV.stroke.v1 = u, v end
			end
		end,

		release = function(code)
			if code ~= MOUSE_LEFT or not RV.stroke then return end
			local s = RV.stroke
			RV.stroke = nil

			local du, dv = s.u1 - s.u0, s.v1 - s.v0
			local len = math.sqrt(du * du + dv * dv) / (C.PizzaRadius * 2)
			if len < 0.15 then return end

			 
			local t = SysTime() - RV.start
			local last = RV.strokes[#RV.strokes]
			if last and t < last.t + 0.12 then return end
			if #RV.strokes >= C.Limits.strokes then return end

			 
			 
			 
			 
			local qa = math.floor((math.atan2(dv, du) % TAU) / TAU * 256) % 256
			local ql = math.Clamp(math.floor(len * 200 + 0.5), 0, 255)
			RV.strokes[#RV.strokes + 1] = { qa = qa, ql = ql, t = t }
			G.RollApply(RV.shape, qa / 256 * TAU, ql / 200)
			if IsValid(board) then C.PlayAt("Roll", board:LocalToWorld(C.Anchor.cut)) end
		end,

		think = function()
			if not IsValid(RV.dough) then finishRoll(true) end
		end,

		paint = function(w, h)
			local ready = G.RollMin(RV.shape) >= G.RollReady
			local q = G.RollQuality(RV.shape)

			local full = #RV.strokes >= C.Limits.strokes
			V.Title(w, "Étaler : Pâte à pizza", ready and ("Ronde à %d %%"):format(math.floor(q * 100 + 0.5))
				or full and "Terminez, puis clic gauche sur la pâte pour continuer"
				or G.RollMin(RV.shape) > G.RollStart and "Encore trop étroite : étalez dans le sens de la flèche"
				or "Passez le rouleau d'un bord à l'autre")

			 
			local o, n, ax, ay = plane()
			local R = C.PizzaRadius
			 
			 
			local thin, thick = MRP.S(3), MRP.S(6)
			local ink = MRP.Alpha(MRP.Brand.Ink, 200)
			for k = 0, 47, 2 do
				local a0, a1 = k / 48 * TAU, (k + 1) / 48 * TAU
				local p0 = (o + ax * math.cos(a0) * R + ay * math.sin(a0) * R):ToScreen()
				local p1 = (o + ax * math.cos(a1) * R + ay * math.sin(a1) * R):ToScreen()
				MRP.Draw.Stroke(p0.x, p0.y, p1.x, p1.y, thick, ink, true)
				MRP.Draw.Stroke(p0.x, p0.y, p1.x, p1.y, thin, MRP.Brand.Coral, true)
			end

			 
			 
			if not ready and (#RV.strokes > 0 or G.RollMin(RV.shape) > G.RollStart) then
				local th = shortest(RV.shape)
				local d = ax * math.cos(th) + ay * math.sin(th)
				local side = ax * -math.sin(th) + ay * math.cos(th)
				local tipA, tipB = o + d * R * 1.15, o - d * R * 1.15
				local pa, pb = tipA:ToScreen(), tipB:ToScreen()
				local pulse = 0.75 + 0.25 * math.sin(RealTime() * 5)
				local col = MRP.Alpha(MRP.Brand.Coral, 255 * pulse)
				MRP.Draw.Stroke(pa.x, pa.y, pb.x, pb.y, thick, ink, true)
				MRP.Draw.Stroke(pa.x, pa.y, pb.x, pb.y, thin, col, true)
				for _, tip in ipairs({ { tipA, -1 }, { tipB, 1 } }) do
					local t0 = tip[1]:ToScreen()
					for _, sgn in ipairs({ -1, 1 }) do
						local wing = (tip[1] + d * tip[2] * 1.4 + side * sgn * 1.0):ToScreen()
						MRP.Draw.Stroke(t0.x, t0.y, wing.x, wing.y, thick, ink, true)
						MRP.Draw.Stroke(t0.x, t0.y, wing.x, wing.y, thin, col, true)
					end
				end
			end

			local s = RV.stroke
			if s then
				local p0 = (o + ax * s.u0 + ay * s.v0):ToScreen()
				local p1 = (o + ax * s.u1 + ay * s.v1):ToScreen()
				MRP.Draw.Stroke(p0.x, p0.y, p1.x, p1.y, thick, ink, true)
				MRP.Draw.Stroke(p0.x, p0.y, p1.x, p1.y, thin, MRP.Brand.Peach, true)
			end

			local bw, bh = MRP.S(200), MRP.S(50)
			local by = h - MRP.S(160)
			take[1], take[2], take[3], take[4] = w / 2 - bw - MRP.S(10), by, bw, bh
			done[1], done[2], done[3], done[4] = w / 2 + MRP.S(10), by, bw, bh
			button(take, "Reprendre", inside(RV.mx, RV.my, take), "secondary")
			button(done, "Terminer", inside(RV.mx, RV.my, done), ready and "success" or "primary")

			V.Hint(w, h, "Clic enfoncé, passez le rouleau en travers de la pâte, dans tous les sens ; {touche:+jump} ou clic droit : terminer")
			V.Cursor(RV.mx, RV.my, RV.stroke ~= nil)
		end,

		onClose = function()
			if RV.active then
				RV.active = false
				if IsValid(board) then sendRoll(board, {}) end
			end
		end,
	})
end

net.Receive(C.Net.RollBegin, function()
	local board = net.ReadEntity()
	local dough = net.ReadEntity()
	local shape = net.ReadString()
	if IsValid(board) and IsValid(dough) then openRoll(board, dough, shape) end
end)

 
hook.Add("PostDrawOpaqueRenderables", "MRP_Cooking.RollView", function(depth, sky)
	if depth or sky or not RV.active or not IsValid(RV.board) then return end

	local board = RV.board
	local spot = board:LocalToWorld(C.Anchor.cut)
	 
	 
	C.DrawDoughShape(RV.shape, spot + Vector(0, 0, 0.1), board:GetAngles())

	local pin = RV.pin
	if pin then
		local ax, ay = board:GetForward(), -board:GetRight()
		local s = RV.stroke
		local dir = s and Vector(s.u1 - s.u0, s.v1 - s.v0, 0) or Vector(1, 0, 0)
		local a = math.deg(math.atan2(dir.y, dir.x))
		local pos = spot + ax * pin.u + ay * pin.v + Vector(0, 0, s and 1.2 or 2.4)
		 
		local pa = board:GetAngles()
		pa:RotateAroundAxis(pa:Up(), a)
		C.DrawRollingPin(pos, pa)
	end
end)

 
C.HideDough = function(ent) return RV.active and RV.dough == ent end

 
 
 

C.PourView = C.PourView or {}
local PV = C.PourView

local POUR_STEP = 0.05           
local POUR_MAX = 90              

local function sendPour(plate, points)
	net.Start(C.Net.PourEnd)
		net.WriteEntity(plate)
		local n = math.min(#points, C.Limits.pours)
		net.WriteUInt(n, 7)
		for i = 1, n do
			local p = points[i]
			net.WriteUInt(math.Clamp(math.floor((p.x + 1.2) / 2.4 * 255 + 0.5), 0, 255), 8)
			net.WriteUInt(math.Clamp(math.floor((p.y + 1.2) / 2.4 * 255 + 0.5), 0, 255), 8)
			net.WriteUInt(math.Clamp(math.floor(p.t * 1000), 0, 1048575), 20)
		end
	net.SendToServer()
end

local function finishPour(abort)
	if not PV.active then return end
	PV.active = false
	if IsValid(PV.plate) then sendPour(PV.plate, abort and {} or PV.points) end
	V.Close()
end

local function openPour(plate, can)
	local center = plate:GetPos() + plate:GetUp() * 0.8
	local camPos = center + plate:GetForward() * 8 + Vector(0, 0, 20)

	PV.active = true
	PV.plate, PV.can = plate, can
	PV.points = {}
	PV.previewN, PV.preview = nil, nil
	PV.start = SysTime()
	PV.pouring = false
	PV.lastAt = 0
	PV.mx, PV.my = ScrW() / 2, ScrH() / 2
	PV.aim = nil

	local R = C.PizzaRadius

	local function plane()
		return center, plate:GetUp(), plate:GetForward(), -plate:GetRight()
	end

	V.Open({
		kind = "pour", ent = plate, reach = 150,
		quit = function() finishPour(#PV.points == 0) end,
		pos = camPos, ang = (center - camPos):Angle(), fov = 55,

		press = function(code)
			if code == MOUSE_RIGHT then return finishPour(#PV.points == 0) end
			if code == MOUSE_LEFT and #PV.points < POUR_MAX then PV.pouring = true end
		end,

		release = function(code)
			if code == MOUSE_LEFT then PV.pouring = false end
		end,

		move = function(x, y)
			PV.mx, PV.my = x, y
			local o, n, ax, ay = plane()
			local u, v, hit = cursorOnPlane(x, y, o, n, ax, ay)
			if u then PV.aim = { x = u / R, y = v / R, hit = hit } end
		end,

		think = function()
			if not IsValid(PV.can) or not IsValid(PV.plate) then return finishPour(true) end
			if not PV.pouring or not PV.aim then return end

			local t = SysTime() - PV.start
			if t - PV.lastAt < POUR_STEP then return end
			PV.lastAt = t

			PV.points[#PV.points + 1] = { x = PV.aim.x, y = PV.aim.y, t = t }
			if #PV.points % 12 == 1 then PV.can:EmitSound(C.Sounds.pour) end

			if #PV.points >= POUR_MAX then
				PV.pouring = false
				timer.Simple(0.4, function() finishPour(false) end)
			end
		end,

		paint = function(w, h)
			local left = 1 - #PV.points / POUR_MAX
			V.Title(w, "Verser : Sauce tomate", ("Boîte : %d %%"):format(math.floor(left * 100 + 0.5)))

			 
			local bw, bh = MRP.S(300), MRP.S(10)
			MRP.Draw.RoundedBox(w / 2 - bw / 2, MRP.S(110), bw, bh, bh / 2, MRP.Color.OverlayTrack)
			MRP.Draw.RoundedBox(w / 2 - bw / 2, MRP.S(110), math.max(bh, bw * left), bh, bh / 2, MRP.Color.OverlayText)

			V.Hint(w, h, "Clic enfoncé : verser ; nappez en spirale sans toucher le bord ; {touche:+jump} ou clic droit : terminer")
			V.Cursor(PV.mx, PV.my, PV.pouring)
		end,

		onClose = function()
			if PV.active then
				PV.active = false
				if IsValid(plate) then sendPour(plate, {}) end
			end
		end,
	})
end

net.Receive(C.Net.PourBegin, function()
	local plate = net.ReadEntity()
	local can = net.ReadEntity()
	if IsValid(plate) and IsValid(can) then openPour(plate, can) end
end)

 
 
 
 
function C.PourPreview(plate)
	if not PV.active or PV.plate ~= plate or #PV.points == 0 then return nil end
	if PV.previewN ~= #PV.points then
		PV.previewN = #PV.points
		PV.preview = G.SauceEncode(G.RollDecode(plate:GetShape()), PV.points)
	end
	return PV.preview
end

local POUR_SPOUT = Vector(2.4, 0, 7.92)

 
hook.Add("PostDrawTranslucentRenderables", "MRP_Cooking.PourView", function(depth, sky)
	if depth or sky or not PV.active or not IsValid(PV.can) or not IsValid(PV.plate) then return end

	local aim = PV.aim
	local plate = PV.plate
	local center = plate:GetPos() + plate:GetUp() * 0.8
	local target = aim and aim.hit or center
	local tilt = PV.pouring and 115 or 20

	PV.tilt = Lerp(FrameTime() * 10, PV.tilt or 20, tilt)

	 
	 
	 
	local a = plate:GetAngles()
	a:RotateAroundAxis(a:Right(), -PV.tilt)
	local spout = a:Forward() * POUR_SPOUT.x + a:Up() * POUR_SPOUT.z
	local canPos = target - Vector(spout.x, spout.y, 0) + Vector(0, 0, math.max(3.5 - spout.z, 2))
	PV.can:SetRenderOrigin(canPos)
	PV.can:SetRenderAngles(a)
	PV.can:SetupBones()
	PV.can:DrawModel()
	PV.can:SetRenderOrigin(nil)
	PV.can:SetRenderAngles(nil)

	if PV.pouring and #PV.points < POUR_MAX then
		render.SetColorMaterial()
		local from = canPos + spout
		local wob = math.sin(CurTime() * 30) * 0.08
		render.DrawBeam(from, target + Vector(wob, 0, 0.5), 0.45, 0, 1, C.PizzaLook.sauce)
	end
end)

 
C.HidePourCan = function(ent) return PV.active and PV.can == ent end

 
 
 

local HEAT_WORDS = { [0] = "Éteint", "Doux", "Moyen", "Vif" }

local function bakeBar(x, y, w, h, value)
	local scale = C.Burn
	MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Color.OverlayTrack)
	MRP.Draw.RoundedBox(x + G.PullLow / scale * w, y, (G.PullHigh - G.PullLow) / scale * w, h, MRP.S(3), MRP.Alpha(MRP.Color.Success, 110))
	local frac = math.Clamp(value / scale, 0, 1)
	if frac > 0 then
		MRP.Draw.RoundedBox(x, y, math.max(h, w * frac), h, h / 2, value >= C.Burn and MRP.Color.Danger or MRP.Color.Warning)
	end
	local word, key = G.CookState(value)
	 
	 
	local ink = key == "TextMuted" and MRP.Color.OverlayMuted or MRP.Color[key] or MRP.Color.OverlayText
	MRP.Draw.Text("Cuisson", MRP.Font.HudStrong, x, y - MRP.S(14), MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	MRP.Draw.Text(word, MRP.Font.HudStrong, x + w, y - MRP.S(14), ink, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

 
local function porthole(cx, cy, r, plate)
	MRP.Draw.Circle(cx, cy, r + MRP.S(10), MRP.Color.OverlayBg)
	MRP.Draw.Circle(cx, cy, r, OVEN_LOOK.inside)

	if not IsValid(plate) then
		MRP.Draw.Text("Vide", MRP.Font.BodyStrong, cx, cy, MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end

	local shape = G.RollDecode(plate:GetShape())
	if #shape == 0 then return end

	 
	local size = r * 2
	cam.Start3D(Vector(0, 0, 24), Angle(90, 0, 0), 32, cx - r, cy - r, size, size, 1, 100)
		 
		render.SuppressEngineLighting(true)
		render.ResetModelLighting(1, 0.62, 0.35)
		render.SetModelLighting(BOX_TOP, 1.2, 0.8, 0.5)
		C.LookLight = true
		 
		C.DrawPizza({ shape = shape, skin = C.PizzaSkin(plate:LayerList(), plate:GetSauce(), plate:GetBake()), slot = "hublot" .. plate:EntIndex() },
			Vector(0, 0, 0), Angle(0, 0, 0))
		C.LookLight = nil
		render.SuppressEngineLighting(false)
	cam.End3D()

	 
	MRP.Draw.Circle(cx, cy, r, OVEN_LOOK.glass)
end

local function openOven(oven, slot)
	local a = C.Anchor.oven[slot]
	local face = oven:LocalToWorld(a.hinge + Vector(0, 0, C.OvenDoor.height / 2))
	local camPos = face + oven:GetForward() * 26 + Vector(0, 0, 6)

	local mx, my = ScrW() / 2, ScrH() / 2
	local pull, minus, plus = {}, {}, {}
	local wheelAt = 0

	local function setHeat(delta)
		local level = math.Clamp(oven["GetHeat" .. slot](oven) + delta, 0, C.HeatLevels)
		C.Send(oven, "ovenheat", slot * 4 + level)
	end

	V.Open({
		kind = "oven", ent = oven, reach = 160,
		pos = camPos, ang = (face - camPos):Angle(), fov = 55,

		press = function(code, x, y)
			if code == MOUSE_RIGHT then return V.Close() end
			if code ~= MOUSE_LEFT then return end
			if inside(x, y, pull) then
				C.Send(oven, "ovenpull", slot)
				return V.Close()
			end
			if inside(x, y, minus) then return setHeat(-1) end
			if inside(x, y, plus) then return setHeat(1) end
		end,

		move = function(x, y) mx, my = x, y end,

		wheel = function(d)
			if SysTime() - wheelAt < 0.12 then return end
			wheelAt = SysTime()
			setHeat(d > 0 and 1 or -1)
		end,

		paint = function(w, h)
			local plate = oven["GetPan" .. slot](oven)
			local heat = oven["GetHeat" .. slot](oven)

			V.Title(w, ("Four, étage %s"):format(slot == 1 and "du bas" or "du haut"), HEAT_WORDS[heat])

			porthole(w / 2, h / 2 - MRP.S(20), MRP.S(170), IsValid(plate) and plate or nil)

			 
			local bs, cw = MRP.S(52), MRP.S(34)
			local total = bs * 2 + C.HeatLevels * cw + MRP.S(8) * (C.HeatLevels + 1)
			local gx, gy = (w - total) / 2, MRP.S(122)
			minus[1], minus[2], minus[3], minus[4] = gx, gy, bs, bs
			button(minus, "−", inside(mx, my, minus), heat > 0 and "secondary" or "danger")
			for k = 1, C.HeatLevels do
				local cx = gx + bs + MRP.S(8) * k + cw * (k - 1)
				MRP.Draw.RoundedBox(cx, gy + MRP.S(8), cw, bs - MRP.S(16), MRP.S(MRP.Radius.SM), k <= heat and MRP.Color.Warning or MRP.Color.OverlayTrack)
			end
			plus[1], plus[2], plus[3], plus[4] = gx + total - bs, gy, bs, bs
			button(plus, "+", inside(mx, my, plus), "secondary")

			if IsValid(plate) then
				local bw = MRP.S(420)
				bakeBar((w - bw) / 2, h - MRP.S(235), bw, MRP.S(14), plate:GetBake())
				pull[1], pull[2], pull[3], pull[4] = (w - MRP.S(220)) / 2, h - MRP.S(205), MRP.S(220), MRP.S(52)
				local b = plate:GetBake()
				button(pull, "Sortir", inside(mx, my, pull), b >= G.PullLow and b < C.Burn and "success" or "primary")
			else
				pull[3] = nil
			end

			V.Hint(w, h, heat == 0 and "Le four est éteint : allumez-le avec + (ou la molette)"
				or "Lâchez une pizza devant la porte pour l'enfourner ; {touche:+jump} ou clic droit : quitter")
			V.Cursor(mx, my, false)
		end,
	})
end

net.Receive(C.Net.OvenView, function()
	local oven = net.ReadEntity()
	local slot = net.ReadUInt(2)
	if IsValid(oven) and slot >= 1 and slot <= #C.Anchor.oven then openOven(oven, slot) end
end)

