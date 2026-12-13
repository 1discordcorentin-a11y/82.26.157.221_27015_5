-- oink.industries
-- lua source: addons/mrp_printer/lua/mrp_printer/cl_screen.lua
























local P = MRP_Printer
local S = MRP.Screen

local Col = S.Col

 
 
 

local surfCache = {}

 
 
 
 
local function inset(surf)
	local m = surf.inset or 0
	if m <= 0 then return surf end

	local cached = surf.mrpInset
	if cached then return cached end

	cached = {
		origin = surf.origin + surf.right * m + surf.down * m,
		right = surf.right, down = surf.down,
		width = surf.width - m * 2, height = surf.height - m * 2,
		canvas = surf.canvas,
	}

	surf.mrpInset = cached

	return cached
end

P.InsetSurface = inset

function P.ScreenOf(ent)
	local model = ent:GetModel() or ""
	local known = P.Screens[model]
	if known then return inset(known) end

	local cached = surfCache[model]
	if cached then return cached end

	local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
	local spanY, spanX = (maxs.y - mins.y) * 0.86, (maxs.x - mins.x) * 0.86
	local ratio = 1.6

	local width = math.min(spanY, spanX * ratio)
	local height = width / ratio
	local center = (mins + maxs) / 2

	local surf = {
		origin = Vector(center.x - height / 2, center.y - width / 2, maxs.z),
		right = Vector(0, 1, 0),
		down = Vector(1, 0, 0),
		width = width,
		height = height,
	}

	surfCache[model] = surf

	return surf
end

 
 
 

local function send(ent, action, arg)
	net.Start(P.Net.Action)
		net.WriteEntity(ent)
		net.WriteUInt(P.ActionID[action], 4)
		net.WriteUInt(arg or 0, 4)
	net.SendToServer()
end

local tintCache = {}






local function typeColor(ent)
	local v = ent:GetTint()
	local key = math.floor(v.x * 255) .. "_" .. math.floor(v.y * 255) .. "_" .. math.floor(v.z * 255)
	local col = tintCache[key]

	if not col then
		col = Color(v.x * 255, v.y * 255, v.z * 255)
		tintCache[key] = col
	end

	return col
end

local STATUS = {
	running = { "EN MARCHE",      "Success" },
	off     = { "À L'ARRÊT",      "TextMuted" },
	empty   = { "BATTERIE VIDE",  "Warning" },
	full    = { "RÉSERVE PLEINE", "Warning" },
	damaged = { "ENDOMMAGÉE",     "Warning" },
	steal   = { "PIRATAGE",       "Danger" },
	seize   = { "SAISIE",         "Danger" },
}

 
 
local function pill(st, right, cy)
	local col = MRP.Color[st[2]]
	local font = MRP.Font.Micro
	local w = S.TextW(st[1], font) + 26

	S.Rect(right - w, cy - 11, w, 22, MRP.Radius.Pill, MRP.Alpha(col, 38))
	S.Circle(right - w + 10, cy, 3, col)
	S.Text(st[1], font, right - w + 18, cy, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	return w
end

local function statusOf(ent)
	return STATUS[ent:Status()] or STATUS.running
end

 
local function levelColor(frac)
	if frac > 0.5 then return MRP.Color.Success end
	if frac > 0.2 then return MRP.Color.Warning end
	return MRP.Color.Danger
end

 
local function bar(x, y, w, h, frac, col)
	frac = math.Clamp(frac or 0, 0, 1)

	S.Rect(x, y, w, h, MRP.Radius.Pill, Col("Track"))

	if frac > 0 then S.Rect(x, y, math.max(h, w * frac), h, MRP.Radius.Pill, col) end
end

local function perMinute(ent)
	return ent:GetRate() * 60 / math.max(1, ent:GetCycleTime())
end

local function ownerName(ent)
	local owner = ent:Getowning_ent()
	return IsValid(owner) and owner:Nick() or "Propriétaire inconnu"
end


 
 
 

local L = {}    

local function layout(W, H)
	local D = MRP.Device

	L.W, L.H = W, H
	L.pad = D.CompactPad
	L.barH = D.CompactBar
	L.footH = D.CompactFoot
	L.arrow = D.Arrow
	L.footY = H - L.pad - L.footH
	L.dotsY = L.footY - 9
	L.top = L.pad + L.barH + 8             
	L.bottom = L.dotsY - 9                 
	L.inner = W - L.pad * 2
end





local function background(col)
	local r = MRP.Radius.None

	S.Rect(0, 0, L.W, L.H, r, Col("Bg"))
	S.Rect(0, 0, L.W, 3, r, col)
end








local function header(name, col, st, ent, surf)
	local cy = L.pad + L.barH / 2
	local pw = pill(st, L.W - L.pad, cy)
	local ew = 0

	 
	 
	 
	 
	if ent and surf and S.IconButton and S.ToggleFocus and S.Focused then
		ew = 32
		local ex = L.W - L.pad - pw - 8 - ew

		if S.IconButton("focus", ex, cy - 13, ew, 26, "eye", { active = S.Focused(ent), size = 0.62 }) then
			S.ToggleFocus(ent, surf)
		end

		ew = ew + 8
	end

	S.Rect(L.pad, L.pad + 4, 4, L.barH - 8, MRP.Radius.Pill, col)
	S.Text(S.Fit(name, MRP.Font.BodyStrong, L.inner - pw - ew - 20), MRP.Font.BodyStrong,
		L.pad + 12, cy, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function topBar(ent)
	header(ent:GetTypeName(), typeColor(ent), statusOf(ent), ent, P.ScreenOf(ent))
end

 
 
 
 
local function footer(ent, actions, pageCount)
	local y, h = L.footY, L.footH
	local gap = 6
	local x0, x1 = L.pad, L.W - L.pad

	if pageCount > 1 then
		if S.Arrow("prev", x0, y, L.arrow, h, "left") then
			ent.mrpPage = ((ent.mrpPage or 1) - 2) % pageCount + 1
		end

		if S.Arrow("next", x1 - L.arrow, y, L.arrow, h, "right") then
			ent.mrpPage = (ent.mrpPage or 1) % pageCount + 1
		end

		x0, x1 = x0 + L.arrow + gap, x1 - L.arrow - gap
	end

	local n = #actions
	if n == 0 then return end

	local w = (x1 - x0 - gap * (n - 1)) / n

	for i, a in ipairs(actions) do
		if S.Button(a.id, x0 + (i - 1) * (w + gap), y, w, h, a.label, {
			variant = a.variant or "primary", disabled = a.disabled, sub = a.sub, icon = a.icon,
			font = MRP.Font.SmallStrong,
		}) and a.press then a.press() end
	end
end

 
 
 
 
 
 
 

 
 
local function metric(label, value, frac, col, line)
	local x = L.pad
	local y = L.top

	S.Text(MRP.Upper(label), MRP.Font.Label, x, y + 6, Col("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	S.Text(value, MRP.Font.MoneyMedium, x, y + 34, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if frac then bar(x, y + 56, L.inner, 8, frac, col or levelColor(frac)) end

	if line then
		S.Text(S.Fit(line, MRP.Font.Small, L.inner), MRP.Font.Small, x, y + 76, Col("Muted"),
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

local function reserveLine(ent)
	local status = ent:Status()
	local stored, cap = ent:GetMoney(), math.max(1, ent:GetCapacity())

	if status == "full" then return "Pleine : elle n'imprime plus" end
	if status == "empty" then return "Batterie vide : elle n'imprime plus" end
	if status == "off" then return "À l'arrêt" end

	local seconds = math.ceil((cap - stored) / math.max(1, ent:GetRate())) * ent:GetCycleTime()

	return ("+%s par minute, pleine dans %s"):format(MRP.Money(math.floor(perMinute(ent))), MRP.FormatDuration(seconds))
end

local function drawReserve(ent)
	local stored, cap = ent:GetMoney(), math.max(1, ent:GetCapacity())

	metric("En réserve, sur " .. MRP.Money(cap), MRP.Money(stored), stored / cap, MRP.Color.Money,
		reserveLine(ent))
end

local function drawPower(ent)
	local battery = ent:GetBattery()
	local t = P.Type(ent:GetTypeID())
	local line

	if not ent:GetOn() then
		line = "Éteinte : elle ne consomme rien"
	elseif battery <= 0 then
		line = "Vide : à recharger"
	elseif t and t.drain > 0 then
		line = "Autonomie : " .. MRP.FormatDuration(battery / t.drain * ent:GetCycleTime())
	end

	metric("Batterie", math.floor(battery) .. " %", battery / 100, nil, line)
end

local function drawHealth(ent)
	local hp, maxHP = ent:GetHP(), math.max(1, ent:GetMaxHP())

	metric("Intégrité", math.floor(hp / maxHP * 100) .. " %", hp / maxHP, nil,
		("%d sur %d points, blindage %d sur %d"):format(hp, maxHP, ent:GetUpgrade("armor"), P.UpgradeByKey.armor.max))
end

 
local function drawUpgrade(ent, def)
	local x, y = L.pad, L.top
	local lvl = ent:GetUpgrade(def.key)

	S.Icon(def.icon, x, y, 24, MRP.Color.Accent)
	S.Text(def.label, MRP.Font.Title, x + 34, y + 12, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	S.Text(("%d sur %d"):format(lvl, def.max), MRP.Font.SmallStrong, L.W - L.pad, y + 12, Col("Soft"),
		TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	 
	 
	local gap = 6
	local seg = (L.inner - gap * (def.max - 1)) / def.max

	for i = 1, def.max do
		local sx = x + (i - 1) * (seg + gap)

		if i <= lvl then
			S.Rect(sx, y + 34, seg, 8, MRP.Radius.Pill, Col("Text"))
		else
			S.Rect(sx, y + 34, seg, 8, MRP.Radius.Pill, Col("Track"))
		end
	end

	S.Wrap(def.help, MRP.Font.Small, x, y + 50, L.inner, Col("Muted"), 2)
end

 
 
 

local function ownerPages(ent)
	local t = P.Type(ent:GetTypeID())

	local pages = {
		{
			draw = drawReserve,
			actions = function()
				return { { id = "collect", label = "Récupérer", icon = "money", disabled = ent:GetMoney() <= 0,
					press = function() send(ent, "collect") end } }
			end,
		},
		{
			draw = drawPower,
			actions = function()
				local missing = math.floor(100 - ent:GetBattery())
				local cost = t and missing >= 1 and P.RechargeCost(t, missing)
				local on = ent:GetOn()

				return {
					{ id = "recharge", label = "Recharger", sub = cost and MRP.Money(cost) or "Pleine",
					  disabled = missing < 1, press = function() send(ent, "recharge") end },
					{ id = "toggle", label = on and "Arrêter" or "Démarrer", variant = on and "ghost" or "success",
					  press = function() send(ent, "toggle") end },
				}
			end,
		},
		{
			draw = drawHealth,
			actions = function()
				local maxHP = ent:GetMaxHP()
				local missing = maxHP - ent:GetHP()
				local cost = t and missing > 0 and P.RepairCost(t, missing, maxHP)

				return { { id = "repair", label = cost and "Réparer" or "Intacte", icon = "tool",
					sub = cost and MRP.Money(cost) or nil, disabled = not cost,
					press = function() send(ent, "repair") end } }
			end,
		},
	}

	for i, def in ipairs(P.Upgrades) do
		pages[#pages + 1] = {
			draw = function() drawUpgrade(ent, def) end,
			actions = function()
				local price = t and P.UpgradePrice(t, def.key, ent:GetUpgrade(def.key))

				return { { id = "up_" .. def.key, label = price and "Installer" or "Maximum",
					sub = price and MRP.Money(price) or nil, disabled = not price,
					press = function() send(ent, "upgrade", i) end } }
			end,
		}
	end

	return pages
end

 
local function visitorActions(ent)
	if P.IsPolice(LocalPlayer()) then
		if not P.SeizeEnabled() then return {} end

		return { { id = "seize", label = "Saisir", icon = "shield", variant = "danger",
			sub = ("rester %d s"):format(P.SeizeTime()), press = function() send(ent, "seize") end } }
	end

	if not P.StealEnabled() then return {} end

	local empty = ent:GetMoney() <= 0

	return { { id = "steal", label = "Pirater", icon = "unlock", variant = "danger", disabled = empty,
		sub = empty and "rien à prendre" or ("rester %d s"):format(P.StealTime()),
		press = function() send(ent, "steal") end } }
end

local function visitorPages(ent)
	local actions = function() return visitorActions(ent) end

	return {
		{
			draw = function()
				local stored, cap = ent:GetMoney(), math.max(1, ent:GetCapacity())
				metric("En réserve", MRP.Money(stored), stored / cap, MRP.Color.Money,
					"Appartient à " .. ownerName(ent))
			end,
			actions = actions,
		},
		{
			draw = function()
				local x, y = L.pad, L.top
				local battery = ent:GetBattery() / 100
				local hp = ent:GetHP() / math.max(1, ent:GetMaxHP())

				S.Text(MRP.Upper("Batterie"), MRP.Font.Label, x, y + 8, Col("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				S.Text(math.floor(battery * 100) .. " %", MRP.Font.SmallStrong, L.W - L.pad, y + 8, Col("Text"),
					TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				bar(x, y + 24, L.inner, 8, battery, levelColor(battery))

				S.Text(MRP.Upper("Intégrité"), MRP.Font.Label, x, y + 52, Col("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				S.Text(math.floor(hp * 100) .. " %", MRP.Font.SmallStrong, L.W - L.pad, y + 52, Col("Text"),
					TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				bar(x, y + 68, L.inner, 8, hp, levelColor(hp))
			end,
			actions = actions,
		},
	}
end

 
local function actionScreen(ent)
	local kind = ent:GetActionKind()
	local actor = ent:GetActor()
	local start, stop = ent:GetActionStart(), ent:GetActionEnd()
	local frac = stop > start and math.Clamp((CurTime() - start) / (stop - start), 0, 1) or 0

	topBar(ent)

	local area = L.H - L.top - L.pad
	local r = math.min(40, area * 0.3)
	local cx, cy = L.pad + r + 8, L.top + area / 2

	S.Arc(cx, cy, r, 8, 0, 360, Col("Track"))
	S.Arc(cx, cy, r, 8, -90, -90 + 360 * frac, MRP.Color.Danger)
	S.Text(math.floor(frac * 100) .. " %", MRP.Font.SmallStrong, cx, cy, Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local tx = cx + r + 18
	local tw = L.W - L.pad - tx

	S.Text(kind == P.ACT_SEIZE and "Saisie en cours" or "Piratage en cours", MRP.Font.Title, tx, cy - 12, Col("Text"),
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local line = actor == LocalPlayer() and "Restez devant l'écran" or (IsValid(actor) and actor:Nick() or "")

	S.Text(S.Fit(line, MRP.Font.Small, tw), MRP.Font.Small, tx, cy + 14, Col("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

 
local function idleScreen(ent)
	local st = statusOf(ent)

	S.Rect(L.pad, L.H / 2 - 26, 5, 52, MRP.Radius.Pill, typeColor(ent))
	S.Text(S.Fit(ent:GetTypeName(), MRP.Font.H3, L.inner - 20), MRP.Font.H3, L.pad + 16, L.H / 2 - 10, Col("Text"),
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	S.Text(st[1], MRP.Font.Micro, L.pad + 16, L.H / 2 + 16, MRP.Color[st[2]], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

local cacheCvar = CreateClientConVar("mrp_printer_screen_cache", "1", true, false,
	"Peint les ecrans d'imprimante qu'on ne vise pas dans une texture (beaucoup plus leger)", 0, 1)

local REFRESH = { page = 0.3, idle = 1, busy = 1 / 15 }   
local LIVE_GRACE = 0.6       
local PAINTS = 1             
local MAX_SLOTS = 24         
local MAX_SIDE = 1024        
local STEAL_AFTER = 1        

local slots = {}             
local paintFrame, painted = -1, 0

 
local function sizeClass(pw, ph)
	return math.ceil(pw / 128) * 128, math.ceil(ph / 128) * 128
end

 
local function acquire(ent, w, h)
	local own = ent.mrpScreenSlot
	if own and own.owner == ent and own.w == w and own.h == h then return own end
	if own and own.owner == ent then own.owner = nil end
	ent.mrpScreenSlot = nil

	local now = RealTime()
	local pick

	for _, s in ipairs(slots) do
		if s.w == w and s.h == h and (not IsValid(s.owner) or now - s.used > STEAL_AFTER) then
			pick = s
			break
		end
	end

	if not pick then
		if #slots >= MAX_SLOTS then return nil end

		local name = ("mrp_printer_screen_%d"):format(#slots + 1)
		 
		local rt = GetRenderTargetEx(name, w, h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, 4 + 8 + 16, 0,
			IMAGE_FORMAT_RGBA8888)
		local mat = CreateMaterial(name, "UnlitGeneric", { ["$basetexture"] = rt:GetName(), ["$nocull"] = 1 })

		pick = { rt = rt, mat = mat, w = w, h = h }
		slots[#slots + 1] = pick
	end

	if IsValid(pick.owner) and pick.owner ~= ent then pick.owner.mrpScreenSlot = nil end

	pick.owner, pick.used, pick.next, pick.key = ent, now, 0, nil
	ent.mrpScreenSlot = pick

	return pick
end

 
local function paintInto(slot, paint, tier)
	render.PushRenderTarget(slot.rt)
		render.Clear(0, 0, 0, 255, true, true)
		cam.Start2D()
			paint(nil, nil, tier)
		cam.End2D()
	render.PopRenderTarget()
end

 
local function quad(slot, o, right, down, width, height, u1, v1)
	local r, g, b = render.GetColorModulation()
	local blend = render.GetBlend()

	render.SetColorModulation(1, 1, 1)
	render.SetBlend(1)
	render.SetMaterial(slot.mat)

	local p1, p2 = o, o + right * width
	local p3, p4 = p2 + down * height, o + down * height

	mesh.Begin(MATERIAL_QUADS, 1)
		mesh.Position(p1) mesh.TexCoord(0, 0, 0) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
		mesh.Position(p2) mesh.TexCoord(0, u1, 0) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
		mesh.Position(p3) mesh.TexCoord(0, u1, v1) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
		mesh.Position(p4) mesh.TexCoord(0, 0, v1) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
	mesh.End()

	render.SetColorModulation(r, g, b)
	render.SetBlend(blend)
end

 
 
 
 
 
 
 
 
local function direct(view, paint)
	cam.Start3D2D(view.o, view.ang, S.Scale(view.surf.width, view.W, view.tier))
		paint(view.cx, view.cy, view.tier)
	cam.End3D2D()
end

local function present(ent, view, paint, mode)
	local now = RealTime()
	local live = view.cx ~= nil or S.Pending == ent or (S.Focused and S.Focused(ent))

	if live then ent.mrpScreenLive = now + LIVE_GRACE end

	if not cacheCvar:GetBool() or live or (ent.mrpScreenLive or 0) > now then
		 
		if ent.mrpScreenSlot then ent.mrpScreenSlot.next = 0 end
		return direct(view, paint)
	end

	 
	local tier, pw, ph = view.tier

	repeat
		local k = MRP.S(1) * tier
		pw, ph = math.ceil(view.W * k), math.ceil(view.H * k)
		if pw <= MAX_SIDE and ph <= MAX_SIDE then break end
		tier = tier - 1
	until tier < 1

	if tier < 1 then return direct(view, paint) end

	local slot = acquire(ent, sizeClass(pw, ph))
	if not slot then return direct(view, paint) end

	slot.used = now

	local key = mode .. tier
	local fresh = slot.key ~= nil

	if slot.key ~= key or now >= slot.next then
		local frame = FrameNumber()
		if frame ~= paintFrame then paintFrame, painted = frame, 0 end

		 
		 
		if painted < PAINTS or slot.key ~= key then
			painted = painted + 1
			paintInto(slot, paint, tier)
			slot.key = key
			slot.next = now + REFRESH[mode] * (0.85 + 0.3 * math.random())
			fresh = true
		end
	end

	if not fresh then return direct(view, paint) end

	quad(slot, view.o, view.right, view.down, view.surf.width, view.surf.width * view.H / view.W,
		pw / slot.w, ph / slot.h)
end

 
local function viewOf(ent, surf)
	local D = MRP.Device
	local eye = EyePos()
	local dist = eye:DistToSqr(ent:GetPos())

	if dist > D.DrawDist * D.DrawDist then return end

	local o, ang, right, down, normal = S.Place(ent, surf)

	 
	if (eye - o):Dot(normal) <= 0 then return end

	local W = surf.canvas or D.Compact
	local H = math.floor(W * surf.height / surf.width)
	local near = dist < D.FullDist * D.FullDist

	local cx, cy
	if near then cx, cy = S.Aim(ent, o, right, down, normal, surf.width, W, H) end

	 
	 
	local tier = S.Resolution and S.Resolution(ent, o, right, surf.width, W) or 1

	 
	 
	local v = ent.mrpView

	if not v then
		v = {}
		ent.mrpView = v
	end

	v.surf, v.o, v.ang, v.right, v.down, v.W, v.H = surf, o, ang, right, down, W, H
	v.near, v.cx, v.cy, v.tier = near, cx, cy, tier

	return v
end

 
local cur = {}

local function paintPrinter(cx, cy, tier)
	local ent, view, near, busy = cur.ent, cur.view, cur.near, cur.busy

	layout(view.W, view.H)
	S.Begin(ent, cx, cy, tier)

	background(typeColor(ent))

	if not near then
		idleScreen(ent)
	elseif busy then
		actionScreen(ent)
	else
		local pages = ent:Getowning_ent() == LocalPlayer() and ownerPages(ent) or visitorPages(ent)
		local index = math.Clamp(ent.mrpPage or 1, 1, #pages)
		local page = pages[index]

		topBar(ent)
		page.draw(ent)
		S.Dots(L.W / 2, L.dotsY, index, #pages)
		footer(ent, page.actions(), #pages)
	end

	S.End()
end

function P.DrawScreen(ent)
	local view = viewOf(ent, P.ScreenOf(ent))
	if not view then return end

	local near = view.near
	local busy = near and ent:GetActionKind() ~= P.ACT_NONE

	cur.ent, cur.view, cur.near, cur.busy = ent, view, near, busy
	present(ent, view, paintPrinter, busy and "busy" or near and "page" or "idle")
	cur.ent, cur.view = nil, nil

	 
	if not near then ent.mrpPage = nil end
end

 
 
 
 
 
 
 
 

local RACK_STATUS = {
	empty   = { "VIDE",       "TextMuted" },
	damaged = { "ENDOMMAGÉ",  "Warning" },
	ok      = { "EN SERVICE", "Success" },
}

local function rackStatus(rack, rows)
	if rack:GetHP() < rack:GetMaxHP() * 0.35 then return RACK_STATUS.damaged end
	if #rows == 0 then return RACK_STATUS.empty end
	return RACK_STATUS.ok
end

 
local function rackTotals(rows)
	local tot = { money = 0, cap = 0, perMin = 0, lowest = 100, cost = 0 }

	for _, row in ipairs(rows) do
		local p = row.ent
		local t = P.Type(p:GetTypeID())
		local missing = math.floor(100 - p:GetBattery())

		tot.money = tot.money + p:GetMoney()
		tot.cap = tot.cap + p:GetCapacity()
		if p:Status() == "running" or p:Status() == "damaged" then tot.perMin = tot.perMin + perMinute(p) end
		tot.lowest = math.min(tot.lowest, p:GetBattery())
		if t and missing >= 1 then tot.cost = tot.cost + P.RechargeCost(t, missing) end
	end

	return tot
end

local function rackPages(rack, rows, owner)
	local tot = rackTotals(rows)
	local pages = {}

	pages[#pages + 1] = {
		draw = function()
			if #rows == 0 then
				metric("Rack vide", "0 / " .. P.RackSlots, 0, MRP.Color.Money,
					"Relâchez une machine contre le rack pour la ranger")
				return
			end

			metric(("Réserves, %d machines sur %d"):format(#rows, P.RackSlots), MRP.Money(tot.money),
				tot.money / math.max(1, tot.cap), MRP.Color.Money,
				("+%s par minute en tout"):format(MRP.Money(math.floor(tot.perMin))))
		end,
		actions = function()
			if not owner then return {} end

			return { { id = "rack_collect", label = "Tout récupérer", icon = "money", disabled = tot.money <= 0,
				press = function() send(rack, "rack_collect") end } }
		end,
	}

	if owner and #rows > 0 then
		pages[#pages + 1] = {
			draw = function()
				metric("Batterie la plus basse", math.floor(tot.lowest) .. " %", tot.lowest / 100, nil,
					("Recharge groupée dès qu'une batterie descend à %d %%"):format(P.RackThreshold()))
			end,
			actions = function()
				local ready = tot.lowest <= P.RackThreshold() and tot.cost > 0

				return { { id = "rack_recharge", label = "Tout recharger", disabled = not ready,
					sub = tot.cost > 0 and MRP.Money(tot.cost) or "Pleines",
					press = function() send(rack, "rack_recharge") end } }
			end,
		}
	end

	pages[#pages + 1] = {
		draw = function()
			local hp, maxHP = rack:GetHP(), math.max(1, rack:GetMaxHP())

			metric("Solidité du rack", math.floor(hp / maxHP * 100) .. " %", hp / maxHP, nil,
				"Il encaisse les tirs qui visent les machines rangées")
		end,
		actions = function()
			if not owner then return {} end

			local maxHP = rack:GetMaxHP()
			local missing = maxHP - rack:GetHP()
			local cost = missing > 0 and math.ceil(P.RackRepair() * missing / math.max(1, maxHP))

			return { { id = "rack_repair", label = cost and "Réparer" or "Intact", icon = "tool",
				sub = cost and MRP.Money(cost) or nil, disabled = not cost,
				press = function() send(rack, "rack_repair") end } }
		end,
	}

	if owner then
		for _, row in ipairs(rows) do
			local p = row.ent

			pages[#pages + 1] = {
				draw = function()
					local cap = math.max(1, p:GetCapacity())
					local hp = math.floor(p:GetHP() / math.max(1, p:GetMaxHP()) * 100)

					metric(("Place %d : %s"):format(row.slot, p:GetTypeName()), MRP.Money(p:GetMoney()),
						p:GetMoney() / cap, typeColor(p),
						("Batterie %d %%, intégrité %d %%"):format(math.floor(p:GetBattery()), hp))
				end,
				actions = function()
					return { { id = "rack_eject_" .. row.slot, label = "Sortir du rack", variant = "ghost",
						press = function() send(rack, "rack_eject", row.slot) end } }
				end,
			}
		end
	end

	return pages
end

function P.DrawRackScreen(rack)
	local surf = inset(P.RackDef(rack:GetModel()).screen)
	local view = viewOf(rack, surf)
	if not view then return end

	local near = view.near

	present(rack, view, function(cx, cy, tier)
		layout(view.W, view.H)

		local rows = rack:Printers()
		local st = rackStatus(rack, rows)

		S.Begin(rack, cx, cy, tier)

		background(MRP.Color.Primary)

		if not near then
			S.Rect(L.pad, L.H / 2 - 26, 5, 52, MRP.Radius.Pill, MRP.Color.Primary)
			S.Text("Rack d'imprimantes", MRP.Font.H3, L.pad + 16, L.H / 2 - 10, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			S.Text(("%d sur %d, %s"):format(#rows, P.RackSlots, st[1]), MRP.Font.Micro, L.pad + 16, L.H / 2 + 16,
				MRP.Color[st[2]], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		else
			local pages = rackPages(rack, rows, rack:Getowning_ent() == LocalPlayer())
			local index = math.Clamp(rack.mrpPage or 1, 1, #pages)
			local page = pages[index]

			header("Rack d'imprimantes", MRP.Color.Primary, st, rack, surf)
			page.draw()
			S.Dots(L.W / 2, L.dotsY, index, #pages)
			footer(rack, page.actions(), #pages)
		end

		S.End()
	end, near and "page" or "idle")

	if not near then rack.mrpPage = nil end
end

 
hook.Add("MRP.Inventory.ItemDetail", "MRP_Printer", function(item)
	if item.class ~= P.Class then return end
	local m = istable(item.data) and tonumber(item.data.m) or 0
	return m > 0 and (MRP.Money(m) .. " dedans") or "Vide"
end)

