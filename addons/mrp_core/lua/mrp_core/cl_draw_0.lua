-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_draw.lua


















MRP.Draw = MRP.Draw or {}

local Draw = MRP.Draw

local cos, sin, rad, sqrt, abs = math.cos, math.sin, math.rad, math.sqrt, math.abs
local atan2 = math.atan2
local ceil, floor, min, max = math.ceil, math.floor, math.min, math.max
local Clamp = math.Clamp

local SetDrawColor = surface.SetDrawColor
local DrawRect = surface.DrawRect
local DrawPoly = surface.DrawPoly
local NoTexture = draw.NoTexture

 
 
 

 
 
 
 
 
 
 
 
 
local smoothCvar = CreateClientConVar("mrp_ui_smooth", "1", true, false,
	"Lisse les bords des formes dessinees par ModernlyRP")

local FEATHER = 0.6         
local FEATHER_ALPHA = 0.45

local smooth = true

local function updateSmooth()
	smooth = smoothCvar:GetBool()
end

cvars.AddChangeCallback("mrp_ui_smooth", updateSmooth, "MRP.Draw")
updateSmooth()

 
function Draw.IsSmooth() return smooth end

local polyPool = {}

local function pool(n)
	local buf = polyPool[n]

	if not buf then
		buf = {}

		for i = 1, n do buf[i] = { x = 0, y = 0 } end

		polyPool[n] = buf
	end

	return buf
end

local function put(buf, i, x, y)
	local v = buf[i]
	v.x = x
	v.y = y
end

 
function Draw.Pool(n) return pool(n) end
Draw.SetVertex = put

 
 
 





















local meshCvar = CreateClientConVar("mrp_ui_mesh", "1", true, false,
	"Trace les formes du HUD en un seul maillage par forme (0 : surface.DrawPoly)")
local meshOn = meshCvar:GetBool()

cvars.AddChangeCallback("mrp_ui_mesh", function() meshOn = meshCvar:GetBool() end, "MRP.Draw.Mesh")

local screenDepth = 0
local WHITE = Material("vgui/white")
local V = Vector()
local GetAlphaMultiplier = surface.GetAlphaMultiplier
local SetMaterial = render.SetMaterial
local MeshBegin, MeshEnd = mesh.Begin, mesh.End
local MeshPosition, MeshColor, MeshAdvance = mesh.Position, mesh.Color, mesh.AdvanceVertex

local function meshMode() return meshOn and screenDepth > 0 end

local function vertexNow(x, y, r, g, b, a)
	V:SetUnpacked(x, y, 0)
	MeshPosition(V)
	MeshColor(r, g, b, a)
	MeshAdvance()
end

 
 
 


















local bakeCvar = CreateClientConVar("mrp_ui_bake", "1", true, false,
	"Garde en maillage fixe les formes du HUD qui ne changent pas (0 : retracees a chaque image)")
local bakeOn = bakeCvar:GetBool() and isfunction(Mesh)

local BAKE_MAX = 768      
local BAKE_IDLE = 300     
local BAKE_SWEEP = 30     
local BAKE_VERTS = 30000  

local bakeFrame = 0
local bakes, bakeCount, bakeFree = {}, 0, {}

 
 
local recOn = false
local recType, rn, tn = 0, 0, 0
local RX, RY, RR, RG, RB, RA = {}, {}, {}, {}, {}, {}
local TX, TY, TR, TG, TB, TA = {}, {}, {}, {}, {}, {}

local function vertex(x, y, r, g, b, a)
	if recOn then
		local n = rn + 1
		rn = n
		RX[n], RY[n], RR[n], RG[n], RB[n], RA[n] = x, y, r, g, b, a
		return
	end

	V:SetUnpacked(x, y, 0)
	MeshPosition(V)
	MeshColor(r, g, b, a)
	MeshAdvance()
end

local function recPush(i)
	local n = tn + 1
	tn = n
	TX[n], TY[n], TR[n], TG[n], TB[n], TA[n] = RX[i], RY[i], RR[i], RG[i], RB[i], RA[i]
end

 
local function primBegin(kind, count)
	if recOn then
		recType, rn = kind, 0
		return
	end

	SetMaterial(WHITE)
	MeshBegin(kind, count)
end








local function primEnd()
	if not recOn then
		MeshEnd()
		return
	end

	if recType == MATERIAL_POLYGON then
		for i = 2, rn - 1 do
			recPush(1) recPush(i) recPush(i + 1)
		end
	elseif recType == MATERIAL_TRIANGLE_STRIP then
		for i = 1, rn - 2 do
			if i % 2 == 1 then
				recPush(i) recPush(i + 1) recPush(i + 2)
			else
				recPush(i) recPush(i + 2) recPush(i + 1)
			end
		end
	elseif recType == MATERIAL_QUADS then
		for q = 1, rn - 3, 4 do
			recPush(q) recPush(q + 1) recPush(q + 2)
			recPush(q) recPush(q + 2) recPush(q + 3)
		end
	end

	rn = 0
end

 
 
local gradIds, gradNext = setmetatable({}, { __mode = "k" }), 0

local function gradId(grad)
	local id = gradIds[grad]

	if not id then
		gradNext = gradNext + 1
		id = gradNext
		gradIds[grad] = id
	end

	return id
end

local HUGE = math.huge

 
 
 
 
local function bakeFind(kind, p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12)
	if not bakeOn or recOn then return nil end

	local key = kind * 0.0137 + p1 * 1.0001 + p2 * 3.7183 + p3 * 13.1416 + p4 * 37.6692
		+ p5 * 101.5772 + p6 * 307.3891 + p7 * 1009.41 + p8 * 3011.7 + p9 * 9001.3
		+ p10 * 27011.9 + p11 * 81013.1 + p12 * 243007.3

	if key ~= key or key == HUGE or key == -HUGE then return nil end

	local t = bakes[key]

	if t then
		if t[1] == kind and t[2] == p1 and t[3] == p2 and t[4] == p3 and t[5] == p4
			and t[6] == p5 and t[7] == p6 and t[8] == p7 and t[9] == p8 and t[10] == p9
			and t[11] == p10 and t[12] == p11 and t[13] == p12 then
			local seen = t.seen

			if seen ~= bakeFrame then
				t.streak = (seen == bakeFrame - 1) and t.streak + 1 or 1
				t.seen = bakeFrame
			end

			if t.mesh or t.streak >= 2 then return t end

			return nil
		end

		 
		if t.mesh then return nil end
	else
		if bakeCount >= BAKE_MAX then return nil end

		local nf = #bakeFree
		t = bakeFree[nf]

		if t then bakeFree[nf] = nil else t = {} end

		bakes[key] = t
		bakeCount = bakeCount + 1
	end

	t[1], t[2], t[3], t[4], t[5], t[6], t[7] = kind, p1, p2, p3, p4, p5, p6
	t[8], t[9], t[10], t[11], t[12], t[13] = p7, p8, p9, p10, p11, p12
	t.seen, t.streak, t.mesh = bakeFrame, 1, nil

	return nil
end

 
local function bakeUse(t)
	local m = t.mesh

	if m then
		NoTexture()    
		SetMaterial(WHITE)
		m:Draw()
		return true
	end

	recOn, rn, tn = true, 0, 0

	return false
end

 
local function bakeEnd(t)
	recOn = false

	if tn < 3 then return end

	local m = tn <= BAKE_VERTS and Mesh() or nil

	 
	 
	if m and not pcall(MeshBegin, m, MATERIAL_TRIANGLES, tn / 3) then
		bakeOn = false
		m:Destroy()
		m = nil
	end

	if not m then
		SetMaterial(WHITE)
		MeshBegin(MATERIAL_TRIANGLES, tn / 3)
	end

	for i = 1, tn do
		vertexNow(TX[i], TY[i], TR[i], TG[i], TB[i], TA[i])
	end

	MeshEnd()

	if m then
		t.mesh = m
		SetMaterial(WHITE)
		m:Draw()
	end
end

local function bakeDrop(key, t)
	if t.mesh then
		t.mesh:Destroy()
		t.mesh = nil
	end

	bakes[key] = nil
	bakeCount = bakeCount - 1
	bakeFree[#bakeFree + 1] = t
end

 
 
local function bakeSweep(all)
	for key, t in pairs(bakes) do
		local idle = bakeFrame - t.seen

		if all or idle > (t.mesh and BAKE_IDLE or 1) then bakeDrop(key, t) end
	end
end

cvars.AddChangeCallback("mrp_ui_bake", function()
	bakeOn = bakeCvar:GetBool() and isfunction(Mesh)
	if not bakeOn then bakeSweep(true) end
end, "MRP.Draw.Bake")

 
function Draw.BakeStats()
	local cooked = 0

	for _, t in pairs(bakes) do
		if t.mesh then cooked = cooked + 1 end
	end

	return bakeCount, cooked
end












local function ringStrip(cx, cy, radius, inner, startAng, span, seg, r, g, b, a)
	for i = 0, seg do
		local t = rad(startAng + span * (i / seg))
		local c, s = cos(t), sin(t)

		vertex(cx + c * inner,  cy + s * inner,  r, g, b, a)
		vertex(cx + c * radius, cy + s * radius, r, g, b, a)
	end
end

local arcSegments    

 
 
 
 
local function outlineRibbon(x1, y1, x2, y2, outer, inner, seg, r, g, b, a)
	primBegin(MATERIAL_TRIANGLE_STRIP, (seg + 1) * 8)

	ringStrip(x1, y1, outer, inner, 180, 90, seg, r, g, b, a)
	ringStrip(x2, y1, outer, inner, 270, 90, seg, r, g, b, a)
	ringStrip(x2, y2, outer, inner,   0, 90, seg, r, g, b, a)
	ringStrip(x1, y2, outer, inner,  90, 90, seg, r, g, b, a)

	local c, s = cos(rad(180)), sin(rad(180))

	vertex(x1 + c * inner, y1 + s * inner, r, g, b, a)
	vertex(x1 + c * outer, y1 + s * outer, r, g, b, a)

	primEnd()
end

 
 
 
local function fill(buf, r, g, b, a)
	if meshMode() then
		local n = #buf

		a = a * GetAlphaMultiplier()

		primBegin(MATERIAL_POLYGON, n)

		for i = 1, n do
			local v = buf[i]
			vertex(v.x, v.y, r, g, b, a)
		end

		primEnd()

		return
	end

	SetDrawColor(r, g, b, a)
	DrawPoly(buf)
end

 
 
 
function Draw.Screen(fn, ...)
	screenDepth = screenDepth + 1

	local a, b, c = fn(...)

	screenDepth = screenDepth - 1

	return a, b, c
end

 
function Draw.InScreen() return meshMode() end

local PANEL = FindMetaTable("Panel")
local paintManual = Draw._PaintManual or PANEL.PaintManual

Draw._PaintManual = paintManual

function PANEL:PaintManual(...)
	if screenDepth == 0 then return paintManual(self, ...) end

	local depth = screenDepth

	screenDepth = 0
	paintManual(self, ...)
	screenDepth = depth
end

 
 
hook.Add("PreRender", "MRP.Draw.ScreenReset", function()
	screenDepth = 0
	recOn = false
	bakeFrame = bakeFrame + 1

	if bakeFrame % BAKE_SWEEP == 0 and bakeCount > 0 then bakeSweep(false) end
end)

 
 
 

 
function Draw.Box(x, y, w, h, col)
	SetDrawColor(col.r, col.g, col.b, col.a)
	DrawRect(x, y, w, h)
end

 
local function cornerSegments(r)
	if r <= 0 then return 0 end
	return Clamp(ceil(r * 0.55), 3, 14)
end

 
 
 
local function buildRounded(x, y, w, h, tl, tr, br, bl)
	local lim = min(w, h) / 2

	tl = Clamp(tl, 0, lim)
	tr = Clamp(tr, 0, lim)
	br = Clamp(br, 0, lim)
	bl = Clamp(bl, 0, lim)

	local stl, str = cornerSegments(tl), cornerSegments(tr)
	local sbr, sbl = cornerSegments(br), cornerSegments(bl)

	local n = (stl + 1) + (str + 1) + (sbr + 1) + (sbl + 1)
	local buf = pool(n)
	local i = 0

	 
	local cx, cy = x + tl, y + tl
	for s = 0, stl do
		local a = rad(180 + (s / max(stl, 1)) * 90)
		i = i + 1
		put(buf, i, cx + cos(a) * tl, cy + sin(a) * tl)
	end

	 
	cx, cy = x + w - tr, y + tr
	for s = 0, str do
		local a = rad(270 + (s / max(str, 1)) * 90)
		i = i + 1
		put(buf, i, cx + cos(a) * tr, cy + sin(a) * tr)
	end

	 
	cx, cy = x + w - br, y + h - br
	for s = 0, sbr do
		local a = rad((s / max(sbr, 1)) * 90)
		i = i + 1
		put(buf, i, cx + cos(a) * br, cy + sin(a) * br)
	end

	 
	cx, cy = x + bl, y + h - bl
	for s = 0, sbl do
		local a = rad(90 + (s / max(sbl, 1)) * 90)
		i = i + 1
		put(buf, i, cx + cos(a) * bl, cy + sin(a) * bl)
	end

	return buf, n
end

 
 
 
function Draw.RoundedBox(x, y, w, h, r, col)
	if w <= 0 or h <= 0 then return end

	if r <= 0 then
		return Draw.Box(x, y, w, h, col)
	end

	local bk = meshMode() and bakeFind(smooth and 3 or 2, x, y, w, h, r, col.r, col.g, col.b,
		col.a * GetAlphaMultiplier(), 0, 0, 0)

	if bk and bakeUse(bk) then return end

	NoTexture()

	if smooth then
		local f = FEATHER
		local halo = buildRounded(x - f, y - f, w + f * 2, h + f * 2,
			r + f, r + f, r + f, r + f)

		fill(halo, col.r, col.g, col.b, col.a * FEATHER_ALPHA)
	end

	local buf = buildRounded(x, y, w, h, r, r, r, r)

	fill(buf, col.r, col.g, col.b, col.a)

	if bk then bakeEnd(bk) end
end

 
function Draw.RoundedBoxEx(x, y, w, h, tl, tr, br, bl, col)
	if w <= 0 or h <= 0 then return end

	local bk = meshMode() and bakeFind(smooth and 5 or 4, x, y, w, h, tl, tr, br, bl, col.r, col.g, col.b,
		col.a * GetAlphaMultiplier())

	if bk and bakeUse(bk) then return end

	NoTexture()

	if smooth then
		local f = FEATHER
		local halo = buildRounded(x - f, y - f, w + f * 2, h + f * 2,
			tl > 0 and tl + f or 0, tr > 0 and tr + f or 0,
			br > 0 and br + f or 0, bl > 0 and bl + f or 0)

		fill(halo, col.r, col.g, col.b, col.a * FEATHER_ALPHA)
	end

	local buf = buildRounded(x, y, w, h, tl, tr, br, bl)

	fill(buf, col.r, col.g, col.b, col.a)

	if bk then bakeEnd(bk) end
end

 
 
local function bandRect(ax, ay, bx, by, col, alphaScale)
	local buf = pool(4)

	put(buf, 1, ax, ay)
	put(buf, 2, bx, ay)
	put(buf, 3, bx, by)
	put(buf, 4, ax, by)

	fill(buf, col.r, col.g, col.b, col.a * alphaScale)
end

 
 
 
 
function Draw.Outline(x, y, w, h, r, thickness, col)
	thickness = max(1, thickness or 1)

	if r <= 0 then
		SetDrawColor(col.r, col.g, col.b, col.a)
		DrawRect(x, y, w, thickness)
		DrawRect(x, y + h - thickness, w, thickness)
		DrawRect(x, y + thickness, thickness, h - thickness * 2)
		DrawRect(x + w - thickness, y + thickness, thickness, h - thickness * 2)
		return
	end

	r = Clamp(r, 0, min(w, h) / 2)

	local bk = meshMode() and bakeFind(smooth and 7 or 6, x, y, w, h, r, thickness, col.r, col.g, col.b,
		col.a * GetAlphaMultiplier(), 0, 0)

	if bk and bakeUse(bk) then return end

	









	NoTexture()

	local x1, x2 = x + r, x + w - r
	local y1, y2 = y + r, y + h - r

	








	local f = smooth and FEATHER or 0
	local featherInner = (r + f) - (thickness + f * 2)    

	if meshMode() and featherInner >= 0 then
		local seg = arcSegments(r, 90)
		local cr, cg, cb = col.r, col.g, col.b
		local ca = col.a * GetAlphaMultiplier()

		if smooth then outlineRibbon(x1, y1, x2, y2, r + f, featherInner, seg, cr, cg, cb, ca * FEATHER_ALPHA) end

		outlineRibbon(x1, y1, x2, y2, r, r - thickness, seg, cr, cg, cb, ca)

		if bk then bakeEnd(bk) end

		return
	end

	if smooth then
		if x2 > x1 then
			bandRect(x1, y - f, x2, y + thickness + f, col, FEATHER_ALPHA)
			bandRect(x1, y + h - thickness - f, x2, y + h + f, col, FEATHER_ALPHA)
		end

		if y2 > y1 then
			bandRect(x - f, y1, x + thickness + f, y2, col, FEATHER_ALPHA)
			bandRect(x + w - thickness - f, y1, x + w + f, y2, col, FEATHER_ALPHA)
		end
	end

	if x2 > x1 then
		bandRect(x1, y, x2, y + thickness, col, 1)
		bandRect(x1, y + h - thickness, x2, y + h, col, 1)
	end

	if y2 > y1 then
		bandRect(x, y1, x + thickness, y2, col, 1)
		bandRect(x + w - thickness, y1, x + w, y2, col, 1)
	end

	Draw.Arc(x1, y1, r, thickness, 180, 270, col)
	Draw.Arc(x2, y1, r, thickness, 270, 360, col)
	Draw.Arc(x2, y2, r, thickness,   0,  90, col)
	Draw.Arc(x1, y2, r, thickness,  90, 180, col)

	if bk then bakeEnd(bk) end
end

 
 
 
 
 
 
 
function Draw.FramedBox(x, y, w, h, r, thickness, fillCol, edgeCol)
	if w <= 0 or h <= 0 then return end

	thickness = max(1, thickness or 1)

	if r <= 0 or fillCol.a < 255 or edgeCol.a < 255 or GetAlphaMultiplier() < 1 then
		Draw.RoundedBox(x, y, w, h, r, fillCol)
		Draw.Outline(x, y, w, h, r, thickness, edgeCol)

		return
	end

	r = Clamp(r, 0, min(w, h) / 2)

	local inset = thickness + (smooth and FEATHER or 0)

	Draw.RoundedBox(x, y, w, h, r, edgeCol)
	Draw.RoundedBox(x + inset, y + inset, w - inset * 2, h - inset * 2, max(r - inset, 0), fillCol)
end

 
 
 

local function fillCircle(cx, cy, radius, col, alphaScale)
	local seg = Clamp(ceil(radius * 1.6), 10, 72)
	local buf = pool(seg)

	for i = 1, seg do
		local a = rad((i / seg) * 360)
		put(buf, i, cx + cos(a) * radius, cy + sin(a) * radius)
	end

	fill(buf, col.r, col.g, col.b, col.a * (alphaScale or 1))
end

function Draw.Circle(cx, cy, radius, col)
	local bk = meshMode() and bakeFind(smooth and 9 or 8, cx, cy, radius, col.r, col.g, col.b,
		col.a * GetAlphaMultiplier(), 0, 0, 0, 0, 0)

	if bk and bakeUse(bk) then return end

	NoTexture()

	if smooth then
		fillCircle(cx, cy, radius + FEATHER, col, FEATHER_ALPHA)
	end

	fillCircle(cx, cy, radius, col)

	if bk then bakeEnd(bk) end
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
local ARC_ERROR = 0.3

function arcSegments(radius, span)    
	local byAngle = Clamp(ceil(abs(span) / 3), 2, 128)
	local byLength = ceil(abs(rad(span)) * radius / 2.5)
	local byError = byLength

	if radius > ARC_ERROR then
		byError = ceil(abs(rad(span)) / (2 * math.acos(1 - ARC_ERROR / radius)))
	end

	return Clamp(min(byLength, byError), 2, byAngle)
end

 
 
 
local gradSteps = setmetatable({}, { __mode = "k" })

local function gradientSteps(grad)
	local n = gradSteps[grad]
	if n then return n end

	n = 0

	for i = 2, #grad do
		local a, b = grad[i - 1].col, grad[i].col

		n = n + max(abs(a.r - b.r), abs(a.g - b.g), abs(a.b - b.b), abs(a.a - b.a))
	end

	gradSteps[grad] = n

	return n
end

function Draw.Arc(cx, cy, radius, thickness, startAng, endAng, col)
	local span = endAng - startAng
	if abs(span) < 0.01 then return end

	local bk = meshMode() and bakeFind(smooth and 11 or 10, cx, cy, radius, thickness, startAng, endAng,
		col.r, col.g, col.b, col.a * GetAlphaMultiplier(), 0, 0)

	if bk and bakeUse(bk) then return end

	local seg = arcSegments(radius, span)

	NoTexture()

	 
	if smooth then
		Draw.ArcRaw(cx, cy, radius + FEATHER, thickness + FEATHER * 2,
			startAng, endAng, col, FEATHER_ALPHA, seg)
	end

	Draw.ArcRaw(cx, cy, radius, thickness, startAng, endAng, col, 1, seg)

	if bk then bakeEnd(bk) end
end

 
 
 
function Draw.ArcRaw(cx, cy, radius, thickness, startAng, endAng, col, alphaScale, seg)
	local span = endAng - startAng
	seg = seg or arcSegments(radius, span)

	local inner = max(0, radius - thickness)

	 
	if meshMode() then
		primBegin(MATERIAL_TRIANGLE_STRIP, seg * 2)
		ringStrip(cx, cy, radius, inner, startAng, span, seg,
			col.r, col.g, col.b, col.a * (alphaScale or 1) * GetAlphaMultiplier())
		primEnd()

		return
	end

	NoTexture()
	SetDrawColor(col.r, col.g, col.b, col.a * (alphaScale or 1))

	 
	 
	local buf = pool(4)

	for i = 0, seg - 1 do
		local a1 = rad(startAng + span * (i / seg))
		local a2 = rad(startAng + span * ((i + 1) / seg))

		local c1, s1 = cos(a1), sin(a1)
		local c2, s2 = cos(a2), sin(a2)

		put(buf, 1, cx + c1 * inner,  cy + s1 * inner)
		put(buf, 2, cx + c1 * radius, cy + s1 * radius)
		put(buf, 3, cx + c2 * radius, cy + s2 * radius)
		put(buf, 4, cx + c2 * inner,  cy + s2 * inner)

		DrawPoly(buf)
	end
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
function Draw.GradientArc(cx, cy, radius, thickness, startAng, endAng, grad)
	local span = endAng - startAng
	if abs(span) < 0.01 then return end

	 
	 
	local slices = Clamp(ceil(abs(rad(span)) * radius / 1.5), 2, 256)
	slices = min(slices, max(gradientSteps(grad), arcSegments(radius, span)))

	local inner = max(0, radius - thickness)
	local buf = pool(4)
	local asMesh = meshMode()
	local am = asMesh and GetAlphaMultiplier() or 1

	local bk = asMesh and bakeFind(smooth and 13 or 12, cx, cy, radius, thickness, startAng, endAng,
		gradId(grad), am, 0, 0, 0, 0)

	if bk and bakeUse(bk) then return end

	NoTexture()

	 
	 
	for pass = smooth and 1 or 2, 2 do
		local outerR, innerR, alpha = radius, inner, 1

		if pass == 1 then
			outerR, innerR, alpha = radius + FEATHER, max(0, inner - FEATHER), FEATHER_ALPHA
		end

		 
		 
		if asMesh then
			primBegin(MATERIAL_QUADS, slices)

			for i = 0, slices - 1 do
				local a1 = rad(startAng + span * (i / slices))
				local a2 = rad(startAng + span * ((i + 1) / slices))
				local col = MRP.GradColor(grad, (i + 0.5) / slices)
				local r, g, b, a = col.r, col.g, col.b, col.a * alpha * am

				local c1, s1 = cos(a1), sin(a1)
				local c2, s2 = cos(a2), sin(a2)

				vertex(cx + c1 * innerR, cy + s1 * innerR, r, g, b, a)
				vertex(cx + c1 * outerR, cy + s1 * outerR, r, g, b, a)
				vertex(cx + c2 * outerR, cy + s2 * outerR, r, g, b, a)
				vertex(cx + c2 * innerR, cy + s2 * innerR, r, g, b, a)
			end

			primEnd()
		else
			for i = 0, slices - 1 do
				local a1 = rad(startAng + span * (i / slices))
				local a2 = rad(startAng + span * ((i + 1) / slices))
				local col = MRP.GradColor(grad, (i + 0.5) / slices)

				local c1, s1 = cos(a1), sin(a1)
				local c2, s2 = cos(a2), sin(a2)

				SetDrawColor(col.r, col.g, col.b, col.a * alpha)

				put(buf, 1, cx + c1 * innerR, cy + s1 * innerR)
				put(buf, 2, cx + c1 * outerR, cy + s1 * outerR)
				put(buf, 3, cx + c2 * outerR, cy + s2 * outerR)
				put(buf, 4, cx + c2 * innerR, cy + s2 * innerR)

				DrawPoly(buf)
			end
		end
	end

	if bk then bakeEnd(bk) end
end

 
 
local function strokeBand(x1, y1, x2, y2, dx, dy, len, half, col, alphaScale)
	local nx, ny = -dy / len * half, dx / len * half

	 
	 
	local buf = pool(4)
	put(buf, 1, x1 - nx, y1 - ny)
	put(buf, 2, x2 - nx, y2 - ny)
	put(buf, 3, x2 + nx, y2 + ny)
	put(buf, 4, x1 + nx, y1 + ny)

	fill(buf, col.r, col.g, col.b, col.a * alphaScale)
end

 
 
function Draw.Stroke(x1, y1, x2, y2, thickness, col, round)
	local dx, dy = x2 - x1, y2 - y1
	local len = sqrt(dx * dx + dy * dy)
	if len < 0.01 then return end

	NoTexture()

	local half = thickness / 2

	if smooth then strokeBand(x1, y1, x2, y2, dx, dy, len, half + FEATHER, col, FEATHER_ALPHA) end

	strokeBand(x1, y1, x2, y2, dx, dy, len, half, col, 1)

	 
	 
	if round ~= false and thickness > 1.5 then
		Draw.Circle(x1, y1, half, col)
		Draw.Circle(x2, y2, half, col)
	end
end

 
 
 
 
 
 
 
local function fillCapsule(x1, y1, x2, y2, half, col, alphaScale)
	local seg = Clamp(ceil(half * 1.6), 10, 72)
	local k = max(5, ceil(seg / 2))
	local base = atan2(y2 - y1, x2 - x1)
	local buf = pool((k + 1) * 2)
	local i = 0

	 
	 
	for s = 0, k do
		local a = base + rad(-90 + 180 * s / k)
		i = i + 1
		put(buf, i, x2 + cos(a) * half, y2 + sin(a) * half)
	end

	for s = 0, k do
		local a = base + rad(90 + 180 * s / k)
		i = i + 1
		put(buf, i, x1 + cos(a) * half, y1 + sin(a) * half)
	end

	fill(buf, col.r, col.g, col.b, col.a * (alphaScale or 1))
end

function Draw.Capsule(x1, y1, x2, y2, thickness, col)
	local dx, dy = x2 - x1, y2 - y1
	if dx * dx + dy * dy < 0.0001 then return end

	NoTexture()

	local half = thickness / 2

	if smooth then fillCapsule(x1, y1, x2, y2, half + FEATHER, col, FEATHER_ALPHA) end

	fillCapsule(x1, y1, x2, y2, half, col, 1)
end













local CONTOUR_STEPS = 6    

 
 
 
function Draw.ContourPath(w, h, r, half, old)
	if old and old.w == w and old.h == h and old.r == r and old.half == half then return old end

	local x0, y0, x1, y1 = half, half, w - half, h - half
	local rr = math.max(r - half, 0)
	local pts = {}

	local function arc(cx, cy, a0, a1)
		for i = 0, CONTOUR_STEPS do
			local a = math.rad(a0 + (a1 - a0) * i / CONTOUR_STEPS)
			local px, py = cx + math.cos(a) * rr, cy + math.sin(a) * rr
			local last = pts[#pts]

			 
			if not last or abs(last[1] - px) + abs(last[2] - py) > 0.01 then pts[#pts + 1] = { px, py } end
		end
	end

	arc(x0 + rr, y0 + rr, 180, 270)    
	arc(x1 - rr, y0 + rr, 270, 360)    
	arc(x1 - rr, y1 - rr, 0, 90)       
	arc(x0 + rr, y1 - rr, 90, 180)     

	local len, nrm, total = { 0 }, {}, 0

	for i = 2, #pts do
		local dx, dy = pts[i][1] - pts[i - 1][1], pts[i][2] - pts[i - 1][2]
		local l = sqrt(dx * dx + dy * dy)
		total = total + l
		len[i] = total
		nrm[i] = { -dy / l, dx / l }    
	end

	 
	 
	 
	local miter = {}

	for i = 2, #pts - 1 do
		local a, b = nrm[i], nrm[i + 1]
		local mx, my = a[1] + b[1], a[2] + b[2]
		local ml = sqrt(mx * mx + my * my)

		if ml > 0.0001 then
			mx, my = mx / ml, my / ml
			local c = mx * a[1] + my * a[2]
			miter[i] = { mx / c, my / c }
		else
			miter[i] = a
		end
	end

	return { w = w, h = h, r = r, half = half, pts = pts, len = len, nrm = nrm, miter = miter, total = total,
		x0 = x0, top = y0 + rr, bottom = y1 - rr }
end

 
local function miterBand(ax, ay, amx, amy, bx, by, bmx, bmy, half, col, alphaScale)
	local buf = pool(4)
	put(buf, 1, ax - amx * half, ay - amy * half)
	put(buf, 2, bx - bmx * half, by - bmy * half)
	put(buf, 3, bx + bmx * half, by + bmy * half)
	put(buf, 4, ax + amx * half, ay + amy * half)

	fill(buf, col.r, col.g, col.b, col.a * alphaScale)
end

 
 
 
 
 
function Draw.ContourStroke(path, ox, oy, from, thick, col)
	local pts, len, nrm, miter = path.pts, path.len, path.nrm, path.miter
	local n = #pts
	local half = thick / 2
	local sx, sy

	NoTexture()

	for i = 2, n do
		local a, b = len[i - 1], len[i]

		if b > from then
			local p, q = pts[i - 1], pts[i]
			local ax, ay = p[1], p[2]
			local am, bm = miter[i - 1], miter[i] or nrm[i]

			if not sx then
				 
				 
				local k = a >= from and 0 or (from - a) / math.max(b - a, 0.001)
				ax, ay = ax + (q[1] - ax) * k, ay + (q[2] - ay) * k
				am = nrm[i]
				sx, sy = ox + ax, oy + ay
			end

			ax, ay = ox + ax, oy + ay
			local bx, by = ox + q[1], oy + q[2]

			if smooth then miterBand(ax, ay, am[1], am[2], bx, by, bm[1], bm[2], half + FEATHER, col, FEATHER_ALPHA) end
			miterBand(ax, ay, am[1], am[2], bx, by, bm[1], bm[2], half, col, 1)
		end
	end

	 
	if sx and thick > 1.5 then
		Draw.Circle(sx, sy, half, col)
		Draw.Circle(ox + pts[n][1], oy + pts[n][2], half, col)
	end
end

 
 
 
 
 
 
local function fillStar(cx, cy, radius, inner, spikes, spin, col, alphaScale)
	local n = spikes * 2
	local buf = pool(n + 2)
	local step = math.pi / spikes
	local ri = radius * inner

	put(buf, 1, cx, cy)

	for i = 0, n do
		local a = spin + i * step
		local rr = i % 2 == 0 and radius or ri
		put(buf, i + 2, cx + cos(a) * rr, cy + sin(a) * rr)
	end

	fill(buf, col.r, col.g, col.b, col.a * (alphaScale or 1))
end

function Draw.Star(cx, cy, radius, inner, spikes, spin, col)
	NoTexture()

	if smooth then
		fillStar(cx, cy, radius + FEATHER, inner, spikes, spin, col, FEATHER_ALPHA)
	end

	fillStar(cx, cy, radius, inner, spikes, spin, col)
end

 
 
 
 
 
 
 
 
 
 
 

local maskDepth = 0
local maskSmooth = true










local maskHalo = false

local function inHalo()
	return halo ~= nil and halo.RenderedEntity ~= nil and IsValid(halo.RenderedEntity())
end

function Draw.MaskStart()
	if maskDepth > 0 then
		ErrorNoHalt("[mrp_core] MRP.Draw.MaskStart imbrique : le masque precedent n'a pas ete ferme\n")
	end

	maskDepth = maskDepth + 1

	 
	 
	maskSmooth = smooth
	smooth = false

	maskHalo = inHalo()
	if maskHalo then return end

	 
	 
	render.OverrideColorWriteEnable(true, false)

	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilWriteMask(0xFF)
	render.SetStencilTestMask(0xFF)
	render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
end

 
function Draw.MaskInvert()
	if maskHalo then return end

	render.SetStencilReferenceValue(0)
	render.SetStencilPassOperation(STENCIL_REPLACE)
end

 
function Draw.MaskContent()
	 
	smooth = maskSmooth
	if maskHalo then return end

	render.OverrideColorWriteEnable(false, false)

	render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)
end

function Draw.MaskEnd()
	smooth = maskSmooth
	maskDepth = max(0, maskDepth - 1)

	if maskHalo then
		maskHalo = false
		return
	end

	render.OverrideColorWriteEnable(false, false)
	render.SetStencilEnable(false)
	render.ClearStencil()
end

 
 
 
 
function Draw.InMask()
	return maskDepth > 0 and not maskHalo
end

 
 
function Draw.Mask(shapeFn, contentFn)
	Draw.MaskStart()
	shapeFn()
	Draw.MaskContent()
	contentFn()
	Draw.MaskEnd()
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
function Draw.Clip(x, y, w, h, r, fn, ...)
	if w <= 0 or h <= 0 then return end

	Draw.MaskStart()
	Draw.RoundedBox(x, y, w, h, r, color_white)
	Draw.MaskContent()

	fn(...)

	Draw.MaskEnd()
end

 
 
 
 
function Draw.ClipEx(x, y, w, h, tl, tr, br, bl, fn, ...)
	if w <= 0 or h <= 0 then return end

	Draw.MaskStart()
	Draw.RoundedBoxEx(x, y, w, h, tl, tr, br, bl, color_white)
	Draw.MaskContent()

	fn(...)

	Draw.MaskEnd()
end

 
 
 

 
local BAND_PX = 2
local BAND_MIN, BAND_MAX = 2, 128

local function bandCount(length)
	return Clamp(ceil(length / BAND_PX), BAND_MIN, BAND_MAX)
end

 
 
 
 
local function paintGradient(x, y, w, h, grad, angle)
	angle = angle or grad.angle or 0

	local n = #grad
	if n == 0 then return end

	if n == 1 then
		return Draw.Box(x, y, w, h, grad[1].col)
	end

	local a = angle % 360

	 
	 
	 
	 
	local flatLen = (a == 0 or a == 180) and w or (a == 90 or a == 270) and h or nil

	if gradientSteps(grad) == 0 and (not flatLen or flatLen / bandCount(flatLen) >= 1) then
		local col = grad[1].col
		SetDrawColor(col.r, col.g, col.b, col.a)

		if a == 0 or a == 180 then
			local x0 = floor(x)
			DrawRect(x0, y, max(1, floor(x + w) - x0), h)
		elseif a == 90 or a == 270 then
			local y0 = floor(y)
			DrawRect(x, y0, w, max(1, floor(y + h) - y0))
		else
			 
			 
			 
			DrawRect(floor(x) - 1, floor(y) - 1, ceil(w) + 3, ceil(h) + 3)
		end

		return
	end

	
















	










	if a == 0 or a == 180 then
		local flip = a == 180
		local bands = bandCount(w)
		local step = w / bands
		local edge = floor(x)

		if step < 1 then
			for i = 0, bands - 1 do
				local t = (i + 0.5) / bands
				local col = MRP.GradColor(grad, flip and (1 - t) or t)
				local nextEdge = floor(x + (i + 1) * step)

				SetDrawColor(col.r, col.g, col.b, col.a)
				DrawRect(edge, y, max(1, nextEdge - edge), h)

				edge = nextEdge
			end

			return
		end

		local runCol, runStart = nil, edge

		for i = 0, bands - 1 do
			local t = (i + 0.5) / bands
			local col = MRP.GradColor(grad, flip and (1 - t) or t)

			if col ~= runCol then
				if runCol then
					SetDrawColor(runCol.r, runCol.g, runCol.b, runCol.a)
					DrawRect(runStart, y, edge - runStart, h)
				end

				runCol, runStart = col, edge
			end

			edge = floor(x + (i + 1) * step)
		end

		SetDrawColor(runCol.r, runCol.g, runCol.b, runCol.a)
		DrawRect(runStart, y, max(1, edge - runStart), h)

		return
	end

	if a == 90 or a == 270 then
		local flip = a == 270
		local bands = bandCount(h)
		local step = h / bands
		local edge = floor(y)

		if step < 1 then
			for i = 0, bands - 1 do
				local t = (i + 0.5) / bands
				local col = MRP.GradColor(grad, flip and (1 - t) or t)
				local nextEdge = floor(y + (i + 1) * step)

				SetDrawColor(col.r, col.g, col.b, col.a)
				DrawRect(x, edge, w, max(1, nextEdge - edge))

				edge = nextEdge
			end

			return
		end

		local runCol, runStart = nil, edge

		for i = 0, bands - 1 do
			local t = (i + 0.5) / bands
			local col = MRP.GradColor(grad, flip and (1 - t) or t)

			if col ~= runCol then
				if runCol then
					SetDrawColor(runCol.r, runCol.g, runCol.b, runCol.a)
					DrawRect(x, runStart, w, edge - runStart)
				end

				runCol, runStart = col, edge
			end

			edge = floor(y + (i + 1) * step)
		end

		SetDrawColor(runCol.r, runCol.g, runCol.b, runCol.a)
		DrawRect(x, runStart, w, max(1, edge - runStart))

		return
	end

	 
	 
	local ar = rad(a)
	local dx, dy = cos(ar), sin(ar)

	local cx, cy = x + w / 2, y + h / 2
	local projected = abs(w * dx) + abs(h * dy)      
	local across = abs(w * dy) + abs(h * dx)         

	 
	 
	 
	local bands = min(bandCount(projected), max(gradientSteps(grad), 2))
	local step = projected / bands
	local halfAcross = across / 2 + 2

	 
	local px, py = -dy, dx

	local start = -projected / 2
	local buf = pool(4)

	










	local overlap = 0.5

	for i = 1, n do
		if (grad[i].col.a or 255) < 255 then overlap = 0 break end
	end

	NoTexture()

	 
	 
	 
	local runCol, runFrom = nil, 0

	for i = 0, bands do
		local col = i < bands and MRP.GradColor(grad, (i + 0.5) / bands) or nil

		if col ~= runCol then
			if runCol then
				local t0 = start + runFrom * step
				local t1 = start + (i - 1) * step + step + overlap

				local x0, y0 = cx + dx * t0, cy + dy * t0
				local x1, y1 = cx + dx * t1, cy + dy * t1

				put(buf, 1, x0 - px * halfAcross, y0 - py * halfAcross)
				put(buf, 2, x1 - px * halfAcross, y1 - py * halfAcross)
				put(buf, 3, x1 + px * halfAcross, y1 + py * halfAcross)
				put(buf, 4, x0 + px * halfAcross, y0 + py * halfAcross)

				fill(buf, runCol.r, runCol.g, runCol.b, runCol.a)
			end

			runCol, runFrom = col, i
		end
	end
end

Draw.PaintGradient = paintGradient

 
 
local function gradAt(grad, t)
	local n = #grad
	local first = grad[1]

	if n == 1 or t <= first.pos then
		local c = first.col
		return c.r, c.g, c.b, c.a or 255
	end

	for i = 1, n - 1 do
		local a, b = grad[i], grad[i + 1]

		if t <= b.pos then
			local span = b.pos - a.pos
			local k = span > 0 and (t - a.pos) / span or 0
			local ca, cb = a.col, b.col

			return ca.r + (cb.r - ca.r) * k, ca.g + (cb.g - ca.g) * k,
				ca.b + (cb.b - ca.b) * k, (ca.a or 255) + ((cb.a or 255) - (ca.a or 255)) * k
		end
	end

	local c = grad[n].col
	return c.r, c.g, c.b, c.a or 255
end






























local RAMP_W = 256
local RAMP_PNG = "iVBORw0KGgoAAAANSUhEUgAAAQAAAAABCAYAAAAxWXB3AAAAF0lEQVR42mP8//8/AxAwjuJRPIpHHgYA9MsD/u6/JXwAAAAASUVORK5CYII="
local rampPng, flatLin, rampLin    

local function gradMaterials()
	if flatLin == nil then
		flatLin, rampLin = false, false

		file.CreateDir("mrp_core")
		file.Write("mrp_core/rampe.png", util.Base64Decode(RAMP_PNG))

		local png = Material("data/mrp_core/rampe.png", "smooth")

		if png and not png:IsError() then
			rampPng = png

			flatLin = CreateMaterial("mrp_core_degrade_plat", "UnlitGeneric", {
				["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1,
				["$linearwrite"] = 1,
			})

			rampLin = CreateMaterial("mrp_core_degrade_rampe", "UnlitGeneric", {
				["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1,
				["$translucent"] = 1, ["$linearwrite"] = 1,
			})
			rampLin:SetTexture("$basetexture", png:GetTexture("$basetexture"))
		end
	end

	return flatLin ~= false
end

 
local function gradDirect(grad)
	if #grad ~= 2 or not (grad[2].pos > grad[1].pos) then return false end

	return (grad[1].col.a or 255) >= 255 and (grad[2].col.a or 255) >= 255
		and GetAlphaMultiplier() >= 1 and gradMaterials()
		and cam.GetModelMatrix():IsIdentity()
end

 
 
 
 
 
local function gradFill(buf, count, x, y, w, h, grad, angle)
	local ar = rad((angle or grad.angle or 0) % 360)
	local dx, dy = cos(ar), sin(ar)
	local cx, cy = x + w / 2, y + h / 2
	local inv = 1 / (abs(w * dx) + abs(h * dy))

	if meshMode() then
		SetMaterial(flatLin)
		MeshBegin(MATERIAL_POLYGON, count)

		for i = 1, count do
			local v = buf[i]
			local r, g, b = gradAt(grad, ((v.x - cx) * dx + (v.y - cy) * dy) * inv + 0.5)

			vertexNow(v.x, v.y, r, g, b, 255)
		end

		MeshEnd()

		return
	end

	local s0, s1 = grad[1], grad[2]
	local A, B = s0.col, s1.col
	local k = 1 / (s1.pos - s0.pos)

	 
	 
	 
	for i = 1, count do
		local v = buf[i]
		local t = ((v.x - cx) * dx + (v.y - cy) * dy) * inv + 0.5

		v.u = (0.5 + (t - s0.pos) * k * (RAMP_W - 1)) / RAMP_W
		v.v = 0.5
	end

	surface.SetMaterial(flatLin)
	SetDrawColor(A.r, A.g, A.b, 255)
	DrawPoly(buf)

	surface.SetMaterial(rampLin)
	SetDrawColor(B.r, B.g, B.b, 255)
	DrawPoly(buf)

	NoTexture()
end

 
 
 
 
function Draw.GradientBox(x, y, w, h, grad, angle)
	if w <= 0 or h <= 0 then return end

	local a = (angle or grad.angle or 0) % 360

	if a == 0 or a == 90 or a == 180 or a == 270 then
		return paintGradient(x, y, w, h, grad, a)
	end

	Draw.MaskStart()
		Draw.Box(x, y, w, h, color_white)
	Draw.MaskContent()
		paintGradient(x, y, w, h, grad, a)
	Draw.MaskEnd()
end

 
 
 
function Draw.GradientRounded(x, y, w, h, r, grad, angle)
	if w <= 0 or h <= 0 then return end

	if r <= 0 then
		return Draw.GradientBox(x, y, w, h, grad, angle)
	end

	 
	 
	Draw.GradientHalo(x, y, w, h, r, grad)

	if gradDirect(grad) then
		local buf, n = buildRounded(x, y, w, h, r, r, r, r)
		return gradFill(buf, n, x, y, w, h, grad, angle)
	end

	Draw.MaskStart()
		Draw.RoundedBox(x, y, w, h, r, color_white)
	Draw.MaskContent()
		paintGradient(x, y, w, h, grad, angle)
	Draw.MaskEnd()
end

 
 
 
 
 
 
 
 
function Draw.GradientPill(x, y, w, h, r, grad)
	if w <= 0 or h <= 0 or #grad == 0 then return end

	local a = (grad.angle or 0) % 360

	if not meshMode() or (a ~= 0 and a ~= 180) then
		return Draw.GradientRounded(x, y, w, h, r, grad)
	end

	local am = GetAlphaMultiplier()
	local rev = a == 180

	local bk = bakeFind(smooth and 15 or 14, x, y, w, h, r, gradId(grad), am, 0, 0, 0, 0, 0)

	if bk and bakeUse(bk) then return end

	if smooth then
		local f = FEATHER
		local halo = buildRounded(x - f, y - f, w + f * 2, h + f * 2, r + f, r + f, r + f, r + f)
		local cr, cg, cb, ca = gradAt(grad, 0.5)

		NoTexture()
		fill(halo, cr, cg, cb, ca * FEATHER_ALPHA)
	end

	local buf, count = buildRounded(x, y, w, h, r, r, r, r)

	primBegin(MATERIAL_POLYGON, count)

	for i = 1, count do
		local v = buf[i]
		local t = Clamp((v.x - x) / w, 0, 1)
		local cr, cg, cb, ca = gradAt(grad, rev and 1 - t or t)

		vertex(v.x, v.y, cr, cg, cb, ca * am)
	end

	primEnd()

	if bk then bakeEnd(bk) end
end

 
 
 
 
 
function Draw.GradientHalo(x, y, w, h, r, grad)
	if not smooth then return end

	local f = FEATHER
	local halo = buildRounded(x - f, y - f, w + f * 2, h + f * 2,
		r + f, r + f, r + f, r + f)
	local tint = MRP.GradColor(grad, 0.5)

	NoTexture()
	fill(halo, tint.r, tint.g, tint.b, tint.a * FEATHER_ALPHA)
end

 
function Draw.GradientRoundedEx(x, y, w, h, tl, tr, br, bl, grad, angle)
	if w <= 0 or h <= 0 then return end

	if smooth then
		local f = FEATHER
		local halo = buildRounded(x - f, y - f, w + f * 2, h + f * 2,
			tl > 0 and tl + f or 0, tr > 0 and tr + f or 0,
			br > 0 and br + f or 0, bl > 0 and bl + f or 0)
		local tint = MRP.GradColor(grad, 0.5)

		NoTexture()
		fill(halo, tint.r, tint.g, tint.b, tint.a * FEATHER_ALPHA)
	end

	if gradDirect(grad) then
		local buf, n = buildRounded(x, y, w, h, tl, tr, br, bl)
		return gradFill(buf, n, x, y, w, h, grad, angle)
	end

	Draw.MaskStart()
		Draw.RoundedBoxEx(x, y, w, h, tl, tr, br, bl, color_white)
	Draw.MaskContent()
		paintGradient(x, y, w, h, grad, angle)
	Draw.MaskEnd()
end

 
 
 
function Draw.GradientOutline(x, y, w, h, r, thickness, grad, angle)
	thickness = max(1, thickness)

	Draw.MaskStart()
		Draw.RoundedBox(x, y, w, h, r, color_white)
	Draw.MaskInvert()
		Draw.RoundedBox(x + thickness, y + thickness, w - thickness * 2, h - thickness * 2,
			max(0, r - thickness), color_white)
	Draw.MaskContent()
		paintGradient(x, y, w, h, grad, angle)
	Draw.MaskEnd()
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
function Draw.EdgeGradient(x, y, w, h, r, thickness, grad, edge)
	if w <= 0 or h <= 0 then return end

	thickness = Clamp(thickness or 1, 1, h)

	local ey = edge == "bottom" and (y + h - thickness) or y

	 
	 
	Draw.Clip(x, y, w, h, r, paintGradient, x, ey, w, thickness, grad, 0)
end

 
 
 
 
 
 
 
 
 
 
 
 
 
function Draw.EdgeBar(x, y, w, h, r, thickness, col, edge)
	if w <= 0 or h <= 0 then return end

	local bx, by, bw, bh = x, y, w, h

	if edge == "top" or edge == "bottom" then
		bh = Clamp(thickness or 1, 1, h)
		if edge == "bottom" then by = y + h - bh end
	else
		bw = Clamp(thickness or 1, 1, w)
		if edge == "right" then bx = x + w - bw end
	end

	Draw.Clip(x, y, w, h, r, Draw.Box, bx, by, bw, bh, col)
end

 
 
 

 
 
 
 
function Draw.Shadow(x, y, w, h, r, elevation)
	elevation = elevation or MRP.Elevation.Medium

	local spread = MRP.S(elevation.spread)
	if spread <= 0 then return end

	













	local clipped = DisableClipping(true)

	local layers = 5
	local col = MRP.Color.Shadow

	NoTexture()

	for i = layers, 1, -1 do
		local t = i / layers
		local grow = spread * t
		local a = elevation.alpha * (1 - t) ^ 2 / layers * 2.2

		if a >= 1 then
			local buf, n = buildRounded(
				x - grow, y - grow + spread * 0.25,
				w + grow * 2, h + grow * 2,
				r + grow, r + grow, r + grow, r + grow
			)

			fill(buf, col.r, col.g, col.b, a)
		end
	end

	DisableClipping(clipped)
end

 
 
 
 
 
 
 
 
 
 
 
 
 
function Draw.Glow(x, y, w, h, r, col, spread, intensity)
	spread = spread or MRP.S(12)
	intensity = intensity or 1

	local clipped = DisableClipping(true)

	local layers = 4

	NoTexture()

	for i = layers, 1, -1 do
		local t = i / layers
		local grow = spread * t
		local a = col.a * intensity * (1 - t) ^ 2 / layers * 2.5

		if a >= 1 then
			local buf = buildRounded(x - grow, y - grow, w + grow * 2, h + grow * 2,
				r + grow, r + grow, r + grow, r + grow)

			fill(buf, col.r, col.g, col.b, a)
		end
	end
	DisableClipping(clipped)
end

 
 
 

local blurMat = Material("pp/blurscreen")

 
 
 
 
function Draw.Blur(panel, amount, passes)
	if not IsValid(panel) then return end

	amount = amount or 6
	passes = passes or 3

	local x, y = panel:LocalToScreen(0, 0)
	local sw, sh = ScrW(), ScrH()

	surface.SetDrawColor(255, 255, 255, 255)
	surface.SetMaterial(blurMat)

	for i = 1, passes do
		blurMat:SetFloat("$blur", (i / passes) * amount)
		blurMat:Recompute()

		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(-x, -y, sw, sh)
	end
end

 
 
 

local matCache = {}

 
 
 
 
function Draw.Mat(path, params)
	if not isstring(path) then return path end

	local key = path .. (params or "")
	local m = matCache[key]

	if not m then
		m = Material(path, params or "smooth mips")
		matCache[key] = m
	end

	return m
end

 
function Draw.Image(mat, x, y, w, h, col)
	col = col or MRP.Color.White

	surface.SetDrawColor(col.r, col.g, col.b, col.a)
	surface.SetMaterial(Draw.Mat(mat))
	surface.DrawTexturedRect(x, y, w, h)
end

 
 
function Draw.ImageFit(mat, x, y, w, h, ratio, col)
	local iw, ih = w, w / ratio

	if ih > h then
		ih = h
		iw = h * ratio
	end

	Draw.Image(mat, x + (w - iw) / 2, y + (h - ih) / 2, iw, ih, col)
end

 
 
 
 
 
 
local cellHeight = {}

hook.Add("MRP.ScreenChanged", "MRP.Draw.CellHeight", function() cellHeight = {} end)

local function centerNudge(font, alignY)
	if alignY ~= TEXT_ALIGN_CENTER then return 0 end

	local h = cellHeight[font]

	if not h then
		surface.SetFont(font)
		local _, th = surface.GetTextSize("M")
		h = th
		cellHeight[font] = h
	end

	return math.Round(h * (MRP.TextCenterNudge or 0))
end

Draw.CenterNudge = centerNudge

 
local strfind = string.find

local function keyFill(text)
	if isstring(text) and strfind(text, "{touche:", 1, true) and MRP.Keys and MRP.Keys.Fill then
		return MRP.Keys.Fill(text)
	end

	return text
end

Draw.KeyFill = keyFill

function Draw.Text(text, font, x, y, col, alignX, alignY)
	text = keyFill(text)

	return draw.SimpleText(text, font, x, y - centerNudge(font, alignY), col,
		alignX or TEXT_ALIGN_LEFT, alignY or TEXT_ALIGN_TOP)
end

 
function Draw.TextShadow(text, font, x, y, col, alignX, alignY, offset)
	text = keyFill(text)
	offset = offset or MRP.S(1)
	y = y - centerNudge(font, alignY)

	draw.SimpleText(text, font, x + offset, y + offset,
		MRP.Alpha(MRP.Color.Black, 170), alignX or TEXT_ALIGN_LEFT, alignY or TEXT_ALIGN_TOP)

	return draw.SimpleText(text, font, x, y, col,
		alignX or TEXT_ALIGN_LEFT, alignY or TEXT_ALIGN_TOP)
end














 
 
 
 
local glyphCache, glyphCount = {}, 0
local GLYPH_MAX = 2000

hook.Add("MRP.ScreenChanged", "MRP.Draw.GlyphCache", function() glyphCache, glyphCount = {}, 0 end)

local function glyphsOf(text, font)
	local byFont = glyphCache[font]
	if not byFont then byFont = {} glyphCache[font] = byFont end

	local g = byFont[text]
	if g then return g end

	surface.SetFont(font)

	local tw, th = surface.GetTextSize(text)
	local chars = MRP.Chars(text)
	local widths = {}

	 
	 
	for i = 1, #chars do widths[i] = (surface.GetTextSize(chars[i])) end

	if glyphCount >= GLYPH_MAX then
		glyphCache, glyphCount = {}, 0
		byFont = {} glyphCache[font] = byFont
	end

	g = { tw = tw, th = th, chars = chars, widths = widths }
	byFont[text] = g
	glyphCount = glyphCount + 1

	return g
end

function Draw.TextGradient(text, font, x, y, grad, alignX, alignY)
	text = tostring(text or "")

	local g = glyphsOf(text, font)
	local tw, th = g.tw, g.th
	if tw <= 0 then return 0, th end

	local ax = alignX or TEXT_ALIGN_LEFT
	local ay = alignY or TEXT_ALIGN_TOP

	local gx = ax == TEXT_ALIGN_CENTER and (x - tw / 2) or ax == TEXT_ALIGN_RIGHT and (x - tw) or x
	local gy = ay == TEXT_ALIGN_CENTER and (y - th / 2 - centerNudge(font, ay))
		or ay == TEXT_ALIGN_BOTTOM and (y - th) or y

	local cx = gx
	local chars, widths = g.chars, g.widths

	for i = 1, #chars do
		local cw = widths[i]

		draw.SimpleText(chars[i], font, cx, gy,
			MRP.GradColor(grad, (cx + cw / 2 - gx) / tw),
			TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		cx = cx + cw
	end

	return tw, th
end

 
 
 
















local function mat(name) return Draw.Mat("modernlyrp/" .. name .. ".png", "smooth mips noclamp") end

MRP.Logo = {
	Mark          = mat("logo26_mark_dark"),     
	MarkLight     = mat("logo26_mark_light"),    
	MarkWhite     = mat("logo26_mark_white"),    

	Wordmark      = mat("logo26_word_dark"),
	WordmarkLight = mat("logo26_word_light"),
	WordmarkWhite = mat("logo26_word_white"),

	Spark         = mat("logo26_spark"),         
	SparkWhite    = mat("logo26_spark_white"),

	 
	MarkRatio     = 1,
	WordmarkRatio = 1024 / 256,
}

local function usable(m) return m and not (m.IsError and m:IsError()) end

 
function MRP.Logo.Word()
	return MRP.Logo.Wordmark
end

 
function MRP.Logo.MarkMat()
	return MRP.Logo.Mark
end

 
 
 
function MRP.Logo.MarkColor()
	return MRP.Color.Text
end

 
 
function MRP.Logo.WordWidth(height)
	if not usable(MRP.Logo.WordmarkWhite) then return 0 end

	return height * MRP.Logo.WordmarkRatio
end

 
 
 
 
 
 
 
function MRP.Logo.DrawWord(x, y, height, col, dark)
	local m

	if col then
		m = MRP.Logo.WordmarkWhite
	elseif dark ~= nil then
		m = dark and MRP.Logo.Wordmark or MRP.Logo.WordmarkLight
	else
		m = MRP.Logo.Word()
	end

	if not usable(m) then return 0 end

	local w = height * MRP.Logo.WordmarkRatio

	Draw.Image(m, x, y, w, height, col or color_white)

	return w
end

 
 
 
 
 
function MRP.Logo.MarkWidth(size)
	if not usable(MRP.Logo.MarkWhite) then return 0 end

	return size * MRP.Logo.MarkRatio
end

 
 
 
 
 
 
 
 
function MRP.Logo.DrawMark(x, y, size, col, dark)
	local m

	if col then
		m = MRP.Logo.MarkWhite
	elseif dark ~= nil then
		m = dark and MRP.Logo.Mark or MRP.Logo.MarkLight
	else
		m = MRP.Logo.MarkMat()
	end

	if not usable(m) then return 0 end

	local w = size * MRP.Logo.MarkRatio

	Draw.Image(m, x, y, w, size, col or color_white)

	 
	return w
end









local SPARK_BOX = 1.18

 
 
 
 
 
function Draw.Spark(x, y, size, col)
	local S = MRP.Spark
	size = size or S.Size

	local m = col and MRP.Logo.SparkWhite or MRP.Logo.Spark
	if not usable(m) then return end

	local k = size / S.Size
	local box = MRP.S(size * SPARK_BOX)

	local clipped = DisableClipping(true)
	Draw.Image(m, x + MRP.S(S.DX * k), y + MRP.S(S.DY * k), box, box, col or color_white)
	DisableClipping(clipped)
end







local blobMat = mat("ambient26_blob")
local sin, cos = math.sin, math.cos

 
 
 
function Draw.Ambient(x, y, w, h, _, t)
	local A = MRP.Ambient
	local pal = A.dark
	t = t or RealTime()

	Draw.Box(x, y, w, h, pal.base)

	if not usable(blobMat) then return end

	for i, col in ipairs(pal.blobs) do
		local ph = i * 2.1
		local u = 0.5 + sin(t * A.Speed * (1 + i * 0.37) + ph) * (0.30 + A.Drift)
		local v = 0.5 + cos(t * A.Speed * (0.8 + i * 0.29) + ph * 1.7) * (0.32 + A.Drift)
		local d = w * A.Size * (0.9 + 0.1 * sin(t * A.Speed * 2 + ph))

		Draw.Image(blobMat, x + w * u - d / 2, y + h * v - d / 2, d, d, col)
	end
end

