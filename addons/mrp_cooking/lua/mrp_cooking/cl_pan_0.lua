-- oink.industries
-- lua source: addons/mrp_cooking/lua/mrp_cooking/cl_pan.lua























local C = MRP_Cooking
local G = C.Game
local V = C.View

C.PanView = C.PanView or {}
local PV = C.PanView

local FLICK_PX = 90           
local FLICK_TIME = 0.28
local DRAIN_PX = 170          
local TAU = math.pi * 2

local HEAT_WORDS = { [0] = "Éteint", "Doux", "Moyen", "Vif" }

 
 
local function bar(x, y, w, h, value, label, scale, zone, state, col)
	scale = scale or C.Burn
	MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Color.OverlayTrack)

	if zone then
		MRP.Draw.RoundedBox(x + zone[1] / scale * w, y, (zone[2] - zone[1]) / scale * w, h, MRP.S(3), MRP.Alpha(MRP.Color.Success, 110))
	end

	local frac = math.Clamp(value / scale, 0, 1)
	if frac > 0 then
		MRP.Draw.RoundedBox(x, y, math.max(h, w * frac), h, h / 2, col or (value >= C.Burn and MRP.Color.Danger or MRP.Color.Warning))
	end

	local word, key = state(value)
	 
	 
	local ink = key == "TextMuted" and MRP.Color.OverlayMuted or MRP.Color[key] or MRP.Color.OverlayText
	MRP.Draw.Text(label, MRP.Font.HudStrong, x, y - MRP.S(14), MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	MRP.Draw.Text(word, MRP.Font.HudStrong, x + w, y - MRP.S(14), ink, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local function cookBar(x, y, w, h, value, label)
	bar(x, y, w, h, value, label, C.Burn, { G.PullLow, G.PullHigh }, G.CookState)
end

local function stickState(v)
	if v >= 1.1 then return "Ça attache !", "Danger" end
	if v >= 0.6 then return "Ça commence à attacher", "Warning" end
	return "Rien n'attache", "Success"
end

local function waterState(v)
	if v >= 1 then return "Ça bout", "Success" end
	if v >= 0.6 then return "Frémit", "Info" end
	if v > 0.05 then return "Chauffe", "TextMuted" end
	return "Froide", "TextMuted"
end

local function button(x, y, w, h, label, hot, variant)
	V.Button({ x, y, w, h }, label, hot, variant)
end

local function inside(x, y, r)
	return r[3] and x >= r[1] and y >= r[2] and x <= r[1] + r[3] and y <= r[2] + r[4]
end

 
local function modeOf(stove, slot)
	if stove["GetTool" .. slot](stove) == 1 then return "pot" end
	local food = stove["GetPan" .. slot](stove)
	local def = IsValid(food) and C.Foods[food:GetFoodID()]
	if def and def.cook and def.cook.mode == "stir" then return "stir" end
	return "flip"
end

 
function C.StirWobble(ent)
	if not PV.stirAt or PV.food ~= ent then return nil end
	local t = CurTime() - PV.stirAt
	if t > 0.5 then return nil end
	return math.sin(t * 20) * 10 * (1 - t / 0.5)
end

 
function C.DrainTilt(stove, slot)
	if PV.stove ~= stove or PV.slot ~= slot then return 0 end
	return PV.drainTilt or 0
end

local function openPan(stove, slot)
	local base = stove:LocalToWorld(C.Anchor.burners[slot])
	local camPos = base + stove:GetForward() * 13 + Vector(0, 0, 13)

	PV.stove, PV.slot = stove, slot
	PV.press = nil
	PV.mx, PV.my = ScrW() / 2, ScrH() / 2
	PV.wheelAt = 0
	PV.drainTilt = 0
	PV.stirAt = nil

	local pull, minus, plus, tool = {}, {}, {}, {}

	local function setHeat(delta)
		local level = math.Clamp(stove["GetHeat" .. slot](stove) + delta, 0, C.HeatLevels)
		C.Send(stove, "heat", slot * 4 + level)
	end

	local function center()
		local s = (base + Vector(0, 0, 1.5)):ToScreen()
		return s.x, s.y
	end

	V.Open({
		kind = "pan", ent = stove, reach = 150,
		pos = camPos, ang = (base + Vector(0, 0, 1) - camPos):Angle(), fov = 55,

		press = function(code, x, y)
			if code == MOUSE_RIGHT then return V.Close() end
			if code ~= MOUSE_LEFT then return end

			if inside(x, y, pull) then
				C.Send(stove, "pull", slot)
				return V.Close()
			end
			if inside(x, y, tool) then return C.Send(stove, "tool", slot) end
			if inside(x, y, minus) then return setHeat(-1) end
			if inside(x, y, plus) then return setHeat(1) end

			local cx, cy = center()
			PV.press = { x = x, y = y, t = SysTime(), flipped = false, turn = 0, last = math.atan2(y - cy, x - cx) }
		end,

		move = function(x, y)
			PV.mx, PV.my = x, y
			local p = PV.press
			if not p then return end

			local mode = modeOf(stove, slot)

			 
			if mode == "flip" then
				if not p.flipped and SysTime() - p.t < FLICK_TIME and (p.y - y) > MRP.S(FLICK_PX) then
					p.flipped = true
					C.Send(stove, "flip", slot)
				end
				return
			end

			 
			local cx, cy = center()
			local a = math.atan2(y - cy, x - cx)
			local d = a - p.last
			if d > math.pi then d = d - TAU elseif d < -math.pi then d = d + TAU end
			p.last = a
			if math.sqrt((x - cx) ^ 2 + (y - cy) ^ 2) > MRP.S(24) then p.turn = p.turn + d end

			if math.abs(p.turn) >= TAU then
				p.turn = 0
				PV.stirAt = CurTime()
				PV.food = stove["GetPan" .. slot](stove)
				C.Send(stove, "stir", slot)
			end

			 
			if mode == "pot" then
				local down = y - p.y
				local straight = math.abs(p.turn) < math.pi / 2 and math.abs(x - p.x) < down * 0.6
				PV.drainTilt = straight and math.Clamp(down / MRP.S(DRAIN_PX), 0, 1) * 60 or 0
				if straight and down >= MRP.S(DRAIN_PX) then
					PV.press = nil
					PV.drainTilt = 0
					C.Send(stove, "drain", slot)
					V.Close()
				end
			end
		end,

		release = function(code)
			if code == MOUSE_LEFT then
				PV.press = nil
				PV.drainTilt = 0
			end
		end,

		wheel = function(delta)
			if SysTime() - PV.wheelAt < 0.12 then return end
			PV.wheelAt = SysTime()

			setHeat(delta > 0 and 1 or -1)
		end,

		paint = function(w, h)
			local food = stove["GetPan" .. slot](stove)
			local heat = stove["GetHeat" .. slot](stove)
			local mode = modeOf(stove, slot)
			local pot = mode == "pot"

			V.Title(w, IsValid(food) and C.FoodLabel(food:GetFoodID(), food:GetForm(), false) or (pot and "Casserole" or "Poêle vide"),
				("Feu %d : %s"):format(slot, HEAT_WORDS[heat]))

			 
			local bs = MRP.S(52)
			local gy = MRP.S(112)
			local cells = C.HeatLevels
			local cw = MRP.S(34)
			local total = bs * 2 + cells * cw + MRP.S(8) * (cells + 1)
			local gx = (w - total) / 2

			minus[1], minus[2], minus[3], minus[4] = gx, gy, bs, bs
			button(gx, gy, bs, bs, "−", inside(PV.mx, PV.my, minus), heat > 0 and "secondary" or "danger")

			for k = 1, cells do
				local cx = gx + bs + MRP.S(8) * k + cw * (k - 1)
				MRP.Draw.RoundedBox(cx, gy + MRP.S(8), cw, bs - MRP.S(16), MRP.S(MRP.Radius.SM),
					k <= heat and MRP.Color.Info or MRP.Color.OverlayTrack)
			end

			plus[1], plus[2], plus[3], plus[4] = gx + total - bs, gy, bs, bs
			button(plus[1], gy, bs, bs, "+", inside(PV.mx, PV.my, plus), "secondary")

			local bw, bh = MRP.S(420), MRP.S(14)
			local bx = (w - bw) / 2
			local by = h - MRP.S(270)
			pull[3], tool[3] = nil, nil

			if pot then
				local water = stove["GetWater" .. slot](stove)
				bar(bx, by, bw, bh, water, "Eau", 1, nil, waterState, MRP.Color.OverlayText)
				if IsValid(food) then
					cookBar(bx, by + MRP.S(56), bw, bh, food:GetCookA(), "Cuisson")
					bar(bx, by + MRP.S(112), bw, bh, food:GetCookB(), "Au fond", G.StickMax, nil, stickState, MRP.Color.Danger)
				end
			elseif IsValid(food) then
				if mode == "stir" then
					cookBar(bx, by, bw, bh, food:GetCookA(), "Cuisson")
					bar(bx, by + MRP.S(56), bw, bh, food:GetCookB(), "Au fond", G.StickMax, nil, stickState, MRP.Color.Danger)
				else
					cookBar(bx, by, bw, bh, food:GetCookA(), "Dessous (sur le feu)")
					cookBar(bx, by + MRP.S(56), bw, bh, food:GetCookB(), "Dessus")
				end

				pull[1], pull[2], pull[3], pull[4] = (w - MRP.S(220)) / 2, by + MRP.S(92), MRP.S(220), MRP.S(52)
				local ready = mode == "stir" and food:GetCookA() >= 0.6 or G.Cooked(food:GetCookA(), food:GetCookB())
				button(pull[1], pull[2], pull[3], pull[4], "Retirer", inside(PV.mx, PV.my, pull), ready and "success" or "primary")
			end

			 
			if not IsValid(food) then
				tool[1], tool[2], tool[3], tool[4] = (w - MRP.S(300)) / 2, by + (pot and MRP.S(40) or 0), MRP.S(300), MRP.S(52)
				button(tool[1], tool[2], tool[3], tool[4], pot and "Prendre une poêle" or "Prendre une casserole", inside(PV.mx, PV.my, tool), "primary")
			end

			local hint
			if heat == 0 then
				hint = "Le feu est éteint : allumez-le avec + (ou la molette)"
			elseif pot then
				hint = IsValid(food) and "Clic enfoncé, tournez en rond : remuer ; long geste vers le bas : égoutter ; {touche:+jump} ou clic droit : quitter"
					or "Attendez que l'eau bouille, puis lâchez les pâtes dans la casserole"
			elseif mode == "stir" then
				hint = food:GetForm() == "bolo" and "Tournez en rond pour remuer, puis « Retirer » ; {touche:+jump} ou clic droit : quitter"
					or "Clic enfoncé, tournez en rond : remuer ; revenue, lâchez la sauce tomate dessus"
			else
				hint = "Clic enfoncé, coup sec vers le haut : faire sauter ; − / + ou molette : le feu ; {touche:+jump} ou clic droit : quitter"
			end
			V.Hint(w, h, hint)
			V.Cursor(PV.mx, PV.my, PV.press ~= nil)
		end,

		onClose = function()
			PV.press = nil
			PV.drainTilt = 0
		end,
	})
end

net.Receive(C.Net.PanView, function()
	local stove = net.ReadEntity()
	local slot = net.ReadUInt(2)
	if not IsValid(stove) or slot < 1 or slot > C.Slots then return end
	openPan(stove, slot)
end)

 
hook.Add("PostDrawTranslucentRenderables", "MRP_Cooking.Spoon", function(depth, sky)
	if depth or sky or not V.Active("pan") or not IsValid(PV.stove) then return end
	local stove, slot = PV.stove, PV.slot
	local food = stove["GetPan" .. slot](stove)
	if modeOf(stove, slot) == "flip" or not IsValid(food) then return end

	local base = stove:LocalToWorld(C.Anchor.burners[slot]) + Vector(0, 0, 1.6)
	if not C.CursorOnPlane then return end
	local u, v = C.CursorOnPlane(PV.mx, PV.my, base, stove:GetUp(), stove:GetForward(), -stove:GetRight())
	if not u or not v then return end

	local d = math.min(math.sqrt(u * u + v * v), 2.8)
	local a = math.atan2(v, u)
	local tip = base + stove:GetForward() * math.cos(a) * d - stove:GetRight() * math.sin(a) * d

	 
	local ang = stove:GetAngles()
	ang:RotateAroundAxis(ang:Up(), math.deg(a) * 0.3)
	ang:RotateAroundAxis(ang:Right(), 55)
	C.DrawSpoon(tip, ang)
end)

