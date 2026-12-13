-- oink.industries
-- lua source: addons/mrp_cooking/lua/mrp_cooking/cl_parts.lua






















local C = MRP_Cooking
local G = C.Game






local LIGHT = {
	flame  = Color(70, 130, 255, 200),    
	mouth  = Color(12, 10, 10),           
	lamp   = Color(255, 90, 40, 230),     
	window = Color(255, 120, 40),         
	heater = Color(255, 120, 60, 170),    
}

 
local TICKET_INK = {
	strong = MRP.Brand.Ink,
	soft   = MRP.Alpha(MRP.Brand.Ink, 190),
}

 
 
 

 
function C.Part(ent, key, model)
	ent.mrpParts = ent.mrpParts or {}
	local p = ent.mrpParts[key]

	if IsValid(p) and p.mrpModel ~= model then
		p:Remove()
		p = nil
	end

	if not IsValid(p) then
		p = ClientsideModel(model, RENDERGROUP_OPAQUE)
		if not IsValid(p) then return nil end
		p:SetNoDraw(true)
		p.mrpModel = model
		ent.mrpParts[key] = p
	end

	return p
end

function C.DrawPart(ent, key, model, pos, ang, skin)
	local p = C.Part(ent, key, model)
	if not p then return end

	p:SetPos(pos)
	p:SetAngles(ang)
	if skin then p:SetSkin(skin) end
	p:SetupBones()
	p:DrawModel()

	return p
end

function C.FreeParts(ent)
	for _, p in pairs(ent.mrpParts or {}) do
		if IsValid(p) then p:Remove() end
	end
	ent.mrpParts = nil
end

local function ease(t)
	t = math.Clamp(t, 0, 1)
	return 1 - (1 - t) ^ 3
end

local function hash(i, j)
	local x = math.sin(i * 12.9898 + j * 78.233) * 43758.5453
	return x - math.floor(x)
end

 
 
 

 
 
 
 
function C.DrawSliced(ent, key, model, pos, ang, cuts, spread, skin, look)
	local p = not look and C.Part(ent, key, model)
	if not look and not p then return end

	local mins, maxs
	if look then
		mins, maxs = C.LookBounds(look)
	else
		p:SetPos(pos)
		p:SetAngles(ang)
		if skin then p:SetSkin(skin) end
		mins, maxs = p:OBBMins(), p:OBBMaxs()
	end

	local axis = ang:Right() * -1           
	local y0, y1 = mins.y, maxs.y

	local bounds = { 0 }
	for _, c in ipairs(cuts) do bounds[#bounds + 1] = c end
	bounds[#bounds + 1] = 1

	local pieces = #bounds - 1
	local old = render.EnableClipping(true)

	for k = 1, pieces do
		local lo = y0 + (y1 - y0) * bounds[k]
		local hi = y0 + (y1 - y0) * bounds[k + 1]
		local offset = (k - (pieces + 1) / 2) * spread
		local base = pos + axis * offset

		render.PushCustomClipPlane(axis, axis:Dot(base + axis * lo))
		render.PushCustomClipPlane(-axis, -axis:Dot(base + axis * hi))

		if look then
			C.DrawLook(look, base, ang, skin)
		else
			p:SetPos(base)
			p:SetupBones()
			p:DrawModel()
		end

		render.PopCustomClipPlane()
		render.PopCustomClipPlane()
	end

	render.EnableClipping(old)

	 
	 
	local food = not look and ent.GetFoodID and ent:GetFoodID()
	if not food or not C.Sections or not C.Sections[food] then return end

	for k = 1, pieces do
		local base = pos + axis * ((k - (pieces + 1) / 2) * spread)
		if k > 1 then C.DrawSection(food, bounds[k], base, ang, y0 + (y1 - y0) * bounds[k], -1) end
		if k < pieces then C.DrawSection(food, bounds[k + 1], base, ang, y0 + (y1 - y0) * bounds[k + 1], 1) end
	end
end

 
function C.CutsOf(ent)
	local out = {}
	for v in string.gmatch(ent:GetCuts(), "[^,]+") do out[#out + 1] = tonumber(v) end
	table.sort(out)
	return out
end

 
 
 
function C.DrawFood(ent)
	local model, look = ent:ModelFor()
	model = look and model or ent:GetModel()
	local pos, ang = ent:GetPos(), ent:GetAngles()
	local now = CurTime()
	local animated = false

	 
	local st = now - ent:GetSnapTime()
	if ent:GetSnapTime() > 0 and st < 0.32 then
		local t = ease(st / 0.32)
		local from = ent:GetSnapFrom()
		pos = LerpVector(t, from, pos) + Vector(0, 0, math.sin(t * math.pi) * 3)
		ang = Angle(ang.p, ang.y + (1 - t) * 70, ang.r)
		animated = true
	end

	 
	local ft = now - ent:GetFlipTime()
	if ent:GetFlipTime() > 0 and ft < 0.7 then
		local t = ft / 0.7
		pos = pos + Vector(0, 0, math.sin(t * math.pi) * 9)
		ang = Angle(ang.p, ang.y, ang.r + ease(t) * 180)
		animated = true
	end

	 
	local cuts
	if C.CutView and C.CutView.active and C.CutView.food == ent then
		cuts = C.CutView.cuts
	elseif not ent:GetPortion() and ent:GetForm() ~= "" then
		cuts = C.CutsOf(ent)
	end

	if cuts and #cuts > 0 then
		local spread = (C.CutView and C.CutView.food == ent) and 0.18 or 0.12
		C.DrawSliced(ent, "slice", model, pos, ang, cuts, spread, ent:GetSkin(), look)
		return true
	end

	 
	if C.StirWobble then
		local w = C.StirWobble(ent)
		if w then ang = Angle(ang.p, ang.y + w, ang.r) animated = true end
	end

	 
	 
	 
	local def = C.Foods[ent:GetFoodID()]
	local holder = ent:GetHolder()
	if def and def.boil and def.forms and not ent:GetPortion() and IsValid(holder) and holder.Kind == "stove" then
		local m, l = C.FoodModel(ent:GetFoodID(), def.forms[1].id, true)
		if l then C.DrawLook(l, pos, ang) else C.DrawPart(ent, "boil", m, pos, ang) end
		return true
	end

	if look then
		C.DrawLook(look, pos, ang, ent:GetSkin())
		return true
	end

	if animated then
		C.DrawPart(ent, "anim", model, pos, ang, ent:GetSkin())
		return true
	end

	return false
end

 
 
 

 
function C.BinsOf(board)
	local out = {}
	local i = 0
	for part in (board:GetInfo() .. "|"):gmatch("([^|]*)|") do
		i = i + 1
		local food, form, n, q = part:match("^([%w_]+):([%w_]+):(%d+):(%d+)$")
		if food then out[i] = { food = food, form = form, n = tonumber(n), q = tonumber(q) / 100 } end
	end
	return out
end

local BIN = C.Kit("bac_gastro")

local function drawBins(board)
	local bins = C.BinsOf(board)
	local ang = board:GetAngles()
	board.mrpBinSeen = board.mrpBinSeen or {}
	board.mrpBinFall = board.mrpBinFall or {}

	for i, anchor in ipairs(C.Anchor.bins) do
		local base = board:LocalToWorld(anchor)
		C.DrawPart(board, "bin" .. i, BIN, base, ang)

		local b = bins[i]
		local n = b and b.n or 0

		 
		if n > (board.mrpBinSeen[i] or 0) then board.mrpBinFall[i] = CurTime() end
		board.mrpBinSeen[i] = n

		if b and n > 0 then
			local shown = math.min(n, 8)
			local fall = CurTime() - (board.mrpBinFall[i] or 0)

			for k = 1, shown do
				local lx = (hash(i, k) - 0.5) * 2.9
				local ly = (hash(k, i) - 0.5) * 2.4
				local lz = 0.3 + math.floor((k - 1) / 3) * 0.28
				if k == shown and fall < 0.35 then lz = lz + (1 - ease(fall / 0.35)) * 7 end

				local lang = Angle(0, hash(i + k, 3) * 360, 0)
				local pos, a = LocalToWorld(Vector(lx, ly, lz), lang, base, ang)
				C.DrawFoodAt(board, ("bin%d_%d"):format(i, k), b.food, b.form, true, pos, a)
			end
		end
	end
end

 
 
 

local PAN = C.Kit("poele")
local D_WIN_Z = 5.6           
local KNOB = C.Kit("manette")
local GLOW = Material("sprites/light_glow02_add")






local KNOB_ANGLE = { [0] = 0, 90, 135, 180 }

local function knobAngle(heat)
	return KNOB_ANGLE[heat] or 0
end

local function drawStove(stove)
	local ang = stove:GetAngles()

	for slot = 1, C.Slots do
		local base = stove:LocalToWorld(C.Anchor.burners[slot])
		local food = stove["GetPan" .. slot](stove)
		local lift, tilt = 0, 0

		 
		if IsValid(food) and food:GetFlipTime() > 0 then
			local t = (CurTime() - food:GetFlipTime()) / 0.35
			if t < 1 then
				local s = math.sin(t * math.pi)
				lift, tilt = s * 1.6, s * -14
			end
		end

		 
		local pang = Angle(ang.p, ang.y + (slot == 1 and -35 or 35), ang.r)

		if stove["GetTool" .. slot](stove) == 1 then
			 
			 
			 
			local drain = C.DrainTilt and C.DrainTilt(stove, slot) or 0
			pang:RotateAroundAxis(pang:Right(), drain)
			lift = lift + 0.3 * math.min(drain / 60, 1)
			local water = stove["GetWater" .. slot](stove)
			C.DrawPot(stove, base + Vector(0, 0, lift), pang, water, water >= 1, "pot" .. slot)
			stove.mrpBubbles = stove.mrpBubbles or {}
			stove.mrpBubbles[slot] = { base = base, ang = pang, water = water }
		else
			pang:RotateAroundAxis(pang:Right(), tilt)
			C.DrawPart(stove, "pan" .. slot, PAN, base + Vector(0, 0, lift), pang)
			if stove.mrpBubbles then stove.mrpBubbles[slot] = nil end
		end
	end

	for i, anchor in ipairs(C.Anchor.knobs) do
		local heat = 0
		for slot, k in ipairs(C.KnobOfSlot) do
			if k == i then heat = stove["GetHeat" .. slot](stove) end
		end

		 
		stove.mrpKnob = stove.mrpKnob or {}
		stove.mrpKnob[i] = math.Approach(stove.mrpKnob[i] or 0, knobAngle(heat), FrameTime() * 400)

		local a = Angle(ang.p, ang.y, ang.r)
		a:RotateAroundAxis(a:Forward(), -stove.mrpKnob[i])
		C.DrawPart(stove, "knob" .. i, KNOB, stove:LocalToWorld(anchor), a)
	end
end

local function drawStoveGlow(stove)
	for _, b in pairs(stove.mrpBubbles or {}) do C.DrawBubbles(b.base, b.ang, b.water) end

	render.SetMaterial(GLOW)

	for slot = 1, C.Slots do
		local heat = stove["GetHeat" .. slot](stove)
		if heat > 0 then
			local base = stove:LocalToWorld(C.Anchor.burners[slot] - Vector(0, 0, 0.9))
			local n = 12
			for i = 1, n do
				local a = (i / n) * math.pi * 2 + CurTime() * 0.6
				local flick = 0.8 + 0.2 * math.sin(CurTime() * 23 + i * 1.7)
				local p = base + stove:GetForward() * math.cos(a) * 2.3 + stove:GetRight() * math.sin(a) * 2.3
				render.DrawSprite(p, (1.1 + heat * 0.45) * flick, (1.6 + heat * 0.7) * flick, LIGHT.flame)
			end
		end
	end
end

 
 
 

 
function C.OvenDoorAngle(oven, slot)
	local v = oven["GetDoor" .. slot](oven)
	if v == 0 then return 0 end
	if v > 0 then return ease((CurTime() - v) / 0.35) * 82 end
	return (1 - ease((CurTime() + v) / 0.35)) * 82
end

local function drawOven(oven)
	local ang = oven:GetAngles()
	local D = C.OvenDoor

	for slot, a in ipairs(C.Anchor.oven) do
		local open = C.OvenDoorAngle(oven, slot)

		if open > 0.5 or not C.OvenPlaceholder then
			local hinge = oven:LocalToWorld(a.hinge)

			 
			 
			if C.OvenPlaceholder then
				render.SetColorMaterial()
				local mouth = oven:LocalToWorld(a.hinge + Vector(0.12, 0, D.height / 2))
				render.DrawQuadEasy(mouth, ang:Forward(), D.width, D.height, LIGHT.mouth, 0)
			end

			local _, da = LocalToWorld(Vector(), Angle(open, 0, 0), hinge, ang)
			C.DrawOvenDoor(hinge, da, oven, "door" .. slot)
		end

		 
		 
		oven.mrpKnob = oven.mrpKnob or {}
		oven.mrpKnob[slot] = math.Approach(oven.mrpKnob[slot] or 0, knobAngle(oven["GetHeat" .. slot](oven)), FrameTime() * 400)
		local ka = Angle(ang.p, ang.y, ang.r)
		ka:RotateAroundAxis(ka:Forward(), -oven.mrpKnob[slot])
		C.DrawPart(oven, "knob" .. slot, KNOB, oven:LocalToWorld(a.knob), ka)
	end
end

 
 
local FRIDGE_DOOR = C.Kit("frigo_porte")

local function drawFridge(fridge)
	local v = fridge:GetDoorOpen()
	local k = 0
	if v > 0 then k = ease((CurTime() - v) / 0.45)
	elseif v < 0 then k = 1 - ease((CurTime() + v) / 0.4) end

	local _, a = LocalToWorld(Vector(), Angle(0, k * C.FridgeDoorOpen, 0), Vector(), fridge:GetAngles())
	C.DrawPart(fridge, "door", FRIDGE_DOOR, fridge:LocalToWorld(C.Anchor.fridgeDoor), a)
end

local function drawOvenGlow(oven)
	render.SetMaterial(GLOW)
	local ang = oven:GetAngles()

	for slot, a in ipairs(C.Anchor.oven) do
		local heat = oven["GetHeat" .. slot](oven)
		if heat > 0 then
			render.DrawSprite(oven:LocalToWorld(a.lamp), 2.4, 2.4, LIGHT.lamp)

			 
			if C.OvenDoorAngle(oven, slot) < 1 then
				local win = oven:LocalToWorld(a.hinge + Vector(0.35, 0, D_WIN_Z))
				local flick = 0.85 + 0.15 * math.sin(CurTime() * 3 + slot)
				for k = -2, 2 do
					render.DrawSprite(win + ang:Right() * -k * 3.2, 7 * flick, 5 * flick, ColorAlpha(LIGHT.window, 40 + heat * 18))
				end
			end
		end
	end
end

 
 
 

local TICKET = C.Kit("ticket")








local function standAng(ang)
	return (-ang:Right()):AngleEx(ang:Forward())
end

local function flatAng(ang)
	local a = Angle(ang.p, ang.y, ang.r)
	a:RotateAroundAxis(ang:Up(), 90)
	return a
end








local TICKET_BODY = 13 * 0.03

local function drawTicketText(o, a, t)
	local k = MRP.S(100) / 100
	local s = TICKET_BODY / ((MRP.FontSize.HudStrong or 17) * k)
	local function at(c) return c * 0.03 / s end    

	cam.Start3D2D(o, a, s)
		local dish = C.Dish(t.dish)
		draw.SimpleText("N° " .. t.id, MRP.Font.HudNumber, at(52), at(10), TICKET_INK.strong, TEXT_ALIGN_CENTER)
		draw.SimpleText(dish and dish.name or t.dish, MRP.Font.HudStrong, at(52), at(48), TICKET_INK.strong, TEXT_ALIGN_CENTER)
		draw.SimpleText(t.kind == "player" and "SUR PLACE" or "", MRP.Font.HudMicro, at(52), at(66), TICKET_INK.soft, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

local function rowY(index, count)
	local r = C.Anchor.tickets
	local step = math.min(4.4, (r.y1 - r.y0) / math.max(1, count - 1))
	return r.y0 + (index - 1) * step
end

local function drawTickets(pass)
	local st = C.StateOf(pass)
	local tickets = st and st.tickets or {}
	local ang = pass:GetAngles()
	local now = CurTime()
	local R = C.Anchor.tickets

	pass.mrpPrinted = pass.mrpPrinted or {}

	for i, t in ipairs(tickets) do
		local printed = pass.mrpPrinted[t.id]
		if not printed then
			printed = now
			pass.mrpPrinted[t.id] = printed
			pass:EmitSound(C.Sounds.print)
		end

		local age = now - printed
		local y = rowY(i, #tickets)
		local target = C.PassToWorld(pass, Vector(R.x, y, R.z))
		local slot = C.PassToWorld(pass, C.Anchor.printer)
		local pos, a

		if age < 0.9 then
			 
			pos = slot + Vector(0, 0, ease(age / 0.9) * 5.4)
			a = standAng(ang)
		elseif age < 1.6 then
			 
			local k = ease((age - 0.9) / 0.7)
			pos = LerpVector(k, slot + Vector(0, 0, 5.4), target) + Vector(0, 0, math.sin(k * math.pi) * 3)
			a = LerpAngle(k, standAng(ang), flatAng(ang))
		else
			pos = target
			a = flatAng(ang)
		end

		C.DrawPart(pass, "ticket" .. t.id, TICKET, pos, a)

		 
		if age >= 1.6 then
			drawTicketText(C.PassToWorld(pass, Vector(R.x, y - 1.55, R.z + 0.02)), a, t)
		end
	end

	 
	local live = {}
	for _, t in ipairs(tickets) do live[t.id] = true end
	for id in pairs(pass.mrpPrinted) do
		if not live[id] then
			pass.mrpPrinted[id] = nil
			if pass.mrpParts and IsValid(pass.mrpParts["ticket" .. id]) then
				pass.mrpParts["ticket" .. id]:Remove()
				pass.mrpParts["ticket" .. id] = nil
			end
		end
	end
end

local function drawLamps(pass)
	render.SetMaterial(GLOW)
	for _, y in ipairs({ -20, 20 }) do
		local p = C.PassToWorld(pass, Vector(0, y, C.Anchor.counterTop + 22))
		render.DrawSprite(p, 7, 7, LIGHT.heater)
	end
end

 
 
 

function C.DrawStationParts(ent)
	if ent.Kind == "board" then drawBins(ent)
	elseif ent.Kind == "stove" then drawStove(ent)
	elseif ent.Kind == "oven" then drawOven(ent)
	elseif ent.Kind == "fridge" then drawFridge(ent)
	end
end

function C.DrawStationGlow(ent)
	if ent.Kind == "stove" then drawStoveGlow(ent)
	elseif ent.Kind == "oven" then drawOvenGlow(ent)
	elseif ent.Kind == "pass" then
		drawTickets(ent)
		drawLamps(ent)
	end
end

 
 
 

 
 
 
 
function C.DrawPlate(plate, slide)
	local layers = plate:LayerList()
	local cont = C.ContainerByID[plate:GetContainer()] or C.Containers[1]
	local ang = plate:GetAngles()

	if cont.id == "pizza" then return C.DrawPizzaPlate(plate, layers, cont, slide) end
	local dish = C.Dish(plate:GetDishID())
	local heap = cont.id == "bol"
	local z = cont.base
	local fall = CurTime() - plate:GetLastLayer()

	 
	local gone = plate:GetGone() > 0 and (CurTime() - plate:GetGone()) or nil

	for i, l in ipairs(layers) do
		local skin = l.skin or 0
		if l.food == "steak" and not l.skin then skin = l.cooked and 1 or 0 end
		if l.food == "cheddar" then skin = 1 end

		local lx, ly, lz, yaw = 0, 0, z, (hash(i, 7) - 0.5) * 40

		if heap then
			lx = (hash(i, 1) - 0.5) * 2.6
			ly = (hash(1, i) - 0.5) * 2.6
			lz = cont.base + 0.05 + math.min(i, 6) * 0.22
			yaw = hash(i, 2) * 360
		end

		if i == #layers and fall < 0.4 then lz = lz + (1 - ease(fall / 0.4)) * 8 end
		if gone then lz = lz + gone * 12 end

		local pos, a = LocalToWorld(Vector(lx, ly, lz), Angle(0, yaw, 0), plate:GetPos(), ang)
		local melted = C.MeltedModel(l.food)
		if melted then
			C.DrawPart(plate, "layer" .. i, melted, pos, a, 0)
		else
			C.DrawFoodAt(plate, "layer" .. i, l.food, l.form or "", true, pos, a, skin)
		end

		if not heap then z = z + C.StackHeight(l.food, l.form or "") end
	end

	 
	for k, p in pairs(plate.mrpParts or {}) do
		local n = tonumber(tostring(k):match("^layer(%d+)$"))
		if n and n > #layers and IsValid(p) then
			p:Remove()
			plate.mrpParts[k] = nil
		end
	end

	return dish
end

 
 
 
 
 
function C.PizzaSlide(plate)
	local at = plate:GetMoveAt()
	if at <= 0 or not IsValid(plate:GetOven()) then return nil end

	local mv = CurTime() - at
	if mv >= 0.45 then return nil end

	return LerpVector(ease(math.max(mv, 0) / 0.45), plate:GetMoveFrom(), plate:GetPos())
end

 
 
 
function C.DrawPizzaPlate(plate, layers, cont, slide)
	local pos, ang = slide or plate:GetPos(), plate:GetAngles()

	local _, placeholder = C.ContainerModel(cont)
	local shape = G.RollDecode(plate:GetShape())
	if #shape == 0 then shape = G.RollNew() end

	local gone = plate:GetGone() > 0 and (CurTime() - plate:GetGone()) or nil
	if gone then pos = pos + Vector(0, 0, gone * 12) end

	 
	 
	local preview = C.PourPreview and C.PourPreview(plate)
	local skin = C.PizzaSkin(layers, plate:GetSauce(), plate:GetBake())
	C.DrawPizza({ shape = shape, skin = skin, preview = preview, peel = placeholder, base = cont.base, slot = plate }, pos, ang)

	return C.Dish(plate:GetDishID())
end

