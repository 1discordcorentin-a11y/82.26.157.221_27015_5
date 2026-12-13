-- oink.industries
-- lua source: addons/mrp_bucheron/lua/mrp_bucheron/cl_fell.lua















local B = MRP_Bucheron

local FADE = 1.4           
local LYING = 86           
local SEGMENTS = 28

local UP = Vector(0, 0, 1)

 
 
 

 
local function fallTheta(tree, now)
	local a, b = tree:GetStateStart(), tree:GetStateEnd()
	local t = math.Clamp((now - a) / math.max(b - a, 0.01), 0, 1)
	 
	return LYING * t ^ 2.4
end

 
 
local function tiltedAngles(tree, theta)
	local fy = tree:GetFallYaw()
	local ang = Angle(theta, fy, 0)
	ang:RotateAroundAxis(ang:Up(), tree:GetAngles().y - fy)
	return ang
end

local function treeHeight(tree)
	if not tree.mrpHeight then
		local sc = B.TreeType(tree).scale
		local mins, maxs = tree:GetModelBounds()
		tree.mrpHeight = math.max(150, (maxs.z - mins.z) * sc)
		tree.mrpWide = math.max(maxs.x - mins.x, maxs.y - mins.y) * sc
	end
	return tree.mrpHeight
end

local function ensureBounds(tree)
	if tree.mrpBounded then return end
	local h = treeHeight(tree)
	local r = math.max(h, tree.mrpWide or h) + 60
	tree:SetRenderBounds(Vector(-r, -r, -40), Vector(r, r, h + 40))
	tree.mrpBounded = true
end

 
 
 

local function drawClipped(tree, normal, point)
	local old = render.EnableClipping(true)
	render.PushCustomClipPlane(normal, normal:Dot(point))
	tree:DrawModel()
	render.PopCustomClipPlane()
	render.EnableClipping(old)
end












local CAP = CreateMaterial("mrp_bucheron_tranche_v1", "UnlitGeneric", {
	["$basetexture"] = "modernlyrp/bucheron/tranche",
})

local outlines = {}

local function hull(pts)
	table.sort(pts, function(a, b) return a.x < b.x or (a.x == b.x and a.y < b.y) end)
	local function cross(o, a, b) return (a.x - o.x) * (b.y - o.y) - (a.y - o.y) * (b.x - o.x) end
	local lower, upper = {}, {}
	for _, p in ipairs(pts) do
		while #lower >= 2 and cross(lower[#lower - 1], lower[#lower], p) <= 0 do table.remove(lower) end
		lower[#lower + 1] = p
	end
	for i = #pts, 1, -1 do
		local p = pts[i]
		while #upper >= 2 and cross(upper[#upper - 1], upper[#upper], p) <= 0 do table.remove(upper) end
		upper[#upper + 1] = p
	end
	table.remove(lower) table.remove(upper)
	for _, p in ipairs(upper) do lower[#lower + 1] = p end
	return lower
end

 
local function outlineOf(tree)
	local t = B.TreeType(tree)
	if outlines[t.id] ~= nil then return outlines[t.id] or nil end

	local meshes = util.GetModelMeshes(t.model)
	local z = B.CutHeight / t.scale
	local reach = (t.radius * 2.2) / t.scale
	local cx, cy = t.cx / t.scale, t.cy / t.scale
	local pts = {}

	for _, m in ipairs(meshes or {}) do
		local tri = m.triangles
		for i = 1, #tri - 2, 3 do
			local v = { tri[i].pos, tri[i + 1].pos, tri[i + 2].pos }
			for k = 1, 3 do
				local p, q = v[k], v[k % 3 + 1]
				if (p.z - z) * (q.z - z) < 0 then
					local f = (z - p.z) / (q.z - p.z)
					local x, y = p.x + (q.x - p.x) * f, p.y + (q.y - p.y) * f
					 
					if (x - cx) ^ 2 + (y - cy) ^ 2 < reach * reach then
						pts[#pts + 1] = { x = x * t.scale, y = y * t.scale }
					end
				end
			end
		end
	end

	if #pts < 3 then outlines[t.id] = false return nil end

	 
	 
	 
	local h = hull(pts)
	local mx, my = 0, 0
	for _, p in ipairs(h) do mx, my = mx + p.x, my + p.y end
	mx, my = mx / #h, my / #h
	local rmax = 1
	for _, p in ipairs(h) do rmax = math.max(rmax, math.sqrt((p.x - mx) ^ 2 + (p.y - my) ^ 2)) end
	outlines[t.id] = { pts = h, r = rmax, cx = mx, cy = my }
	return outlines[t.id]
end

 
local function drawCap(tree, origin, ang, faceDown)
	local o = outlineOf(tree)
	if not o then return end

	local t = B.TreeType(tree)
	local z = B.CutHeight + (faceDown and -0.3 or 0.3)
	local world = {}
	for i, p in ipairs(o.pts) do
		world[i] = {
			pos = LocalToWorld(Vector(p.x, p.y, z), angle_zero, origin, ang),
			u = 0.5 + 0.43 * (p.x - o.cx) / o.r,
			v = 0.5 + 0.43 * (p.y - o.cy) / o.r,
		}
	end

	local center = LocalToWorld(Vector(t.cx, t.cy, z), angle_zero, origin, ang)
	local light = render.ComputeLighting(center + ang:Up() * 4, faceDown and -ang:Up() or ang:Up())
	local k = math.Clamp((light.x + light.y + light.z) / 3 * 1.6, 0.25, 1)

	render.SetMaterial(CAP)
	render.SetColorModulation(k, k, k)
	local n = #world
	 
	for pass = 1, 2 do
		mesh.Begin(MATERIAL_POLYGON, n)
		for j = 1, n do
			local w = world[pass == 1 and j or (n - j + 1)]
			mesh.Position(w.pos)
			mesh.TexCoord(0, w.u, w.v)
			mesh.Color(255, 255, 255, 255)
			mesh.AdvanceVertex()
		end
		mesh.End()
	end
	render.SetColorModulation(1, 1, 1)
end

local function drawStump(tree)
	local cut = B.TrunkPos(tree) + UP * B.CutHeight
	drawClipped(tree, -UP, cut)
	drawCap(tree, tree:GetPos(), tree:GetAngles(), false)
end

local function drawTop(tree, theta, alpha)
	local t = B.TreeType(tree)
	local hinge = B.TrunkPos(tree) + UP * B.CutHeight
	local ang = tiltedAngles(tree, theta)
	local up = ang:Up()

	 
	local origin = LocalToWorld(Vector(-t.cx, -t.cy, -B.CutHeight), angle_zero, hinge, ang)
	tree:SetRenderOrigin(origin)
	tree:SetRenderAngles(ang)
	tree:SetupBones()

	if alpha < 1 then render.SetBlend(alpha) end
	drawClipped(tree, up, hinge)
	if alpha >= 1 then drawCap(tree, origin, ang, true) end
	if alpha < 1 then render.SetBlend(1) end

	tree:SetRenderOrigin(nil)
	tree:SetRenderAngles(nil)
	tree:SetupBones()
end

local function setScale(tree, f)
	if f >= 0.999 then
		if tree.mrpScaled then tree:DisableMatrix("RenderMultiply") tree.mrpScaled = nil end
		return
	end
	local m = Matrix()
	m:Scale(Vector(f, f, f))
	tree:EnableMatrix("RenderMultiply", m)
	tree.mrpScaled = true
end

function B.DrawTree(tree)
	ensureBounds(tree)

	local now = CurTime()
	local s = tree:GetState()

	if s == B.T_GROWING then
		local a, b = tree:GetStateStart(), tree:GetStateEnd()
		local t = math.Clamp((now - a) / math.max(b - a, 0.01), 0, 1)
		setScale(tree, 0.12 + 0.88 * B.Ease(t))
		tree:DrawModel()
		return
	end

	setScale(tree, 1)

	if s == B.T_STANDING then
		local p = tree:GetProgress()
		if p > 0.72 and now - tree:GetLastCut() < 1.5 then
			 
			local amp = (p - 0.72) * 7
			local ang = tree:GetAngles()
			ang.p = ang.p + math.sin(now * 11) * amp * 0.4
			ang.r = ang.r + math.cos(now * 8.5) * amp * 0.4
			tree:SetRenderAngles(ang)
			tree:DrawModel()
			tree:SetRenderAngles(nil)
		else
			tree:DrawModel()
		end
	elseif s == B.T_FALLING then
		drawStump(tree)
		drawTop(tree, fallTheta(tree, now), 1)
	elseif s == B.T_STUMP then
		drawStump(tree)
		local since = now - tree:GetStateStart()
		if since < FADE then drawTop(tree, LYING, 1 - since / FADE) end
	end
end

 
 
 

local emitter
local function getEmitter()
	if not emitter or not emitter:IsValid() then emitter = ParticleEmitter(Vector(0, 0, 0)) end
	return emitter
end

local CHIPS = { "effects/fleck_wood1", "effects/fleck_wood2" }
local SMOKE = "particle/particle_smokegrenade"

local function chips(tree, toward)
	local em = getEmitter()
	local t = B.TreeType(tree)
	local z = B.ZoneZ(tree, CurTime())
	local face = (toward - B.TrunkPos(tree)) * Vector(1, 1, 0)
	face:Normalize()
	local origin = B.TrunkPos(tree) + UP * z + face * t.radius
	local side = face:Angle():Right()

	for _ = 1, 3 do
		local p = em:Add(CHIPS[math.random(#CHIPS)], origin)
		if p then
			p:SetVelocity(side * math.Rand(-160, 160) + face * math.Rand(40, 120) + UP * math.Rand(30, 140))
			p:SetDieTime(math.Rand(0.8, 1.4))
			p:SetStartAlpha(255)
			p:SetEndAlpha(0)
			p:SetStartSize(math.Rand(1, 2))
			p:SetEndSize(0.5)
			p:SetRoll(math.Rand(0, 360))
			p:SetRollDelta(math.Rand(-8, 8))
			p:SetGravity(Vector(0, 0, -600))
			p:SetCollide(true)
			p:SetBounce(0.2)
		end
	end

	local d = em:Add(SMOKE, origin)
	if d then
		d:SetVelocity(side * math.Rand(-60, 60) + face * 30 + UP * 10)
		d:SetDieTime(1.2)
		d:SetStartAlpha(70)
		d:SetEndAlpha(0)
		d:SetStartSize(2)
		d:SetEndSize(9)
		d:SetColor(196, 160, 110)
		d:SetGravity(Vector(0, 0, -20))
	end
end

local function dust(tree)
	local em = getEmitter()
	local base = B.TrunkPos(tree)
	local dir = Angle(0, tree:GetFallYaw(), 0):Forward()
	local length = treeHeight(tree) * 0.9

	for i = 1, 26 do
		local pos = base + dir * (length * i / 26) + UP * 8
		local p = em:Add(SMOKE, pos)
		if p then
			p:SetVelocity(VectorRand() * Vector(140, 140, 40) + UP * 40)
			p:SetDieTime(math.Rand(1.6, 2.6))
			p:SetStartAlpha(110)
			p:SetEndAlpha(0)
			p:SetStartSize(12)
			p:SetEndSize(math.Rand(40, 70))
			p:SetColor(150, 132, 104)
			p:SetAirResistance(80)
			p:SetGravity(Vector(0, 0, -15))
		end

		local c = em:Add(CHIPS[math.random(#CHIPS)], pos)
		if c then
			c:SetVelocity(VectorRand() * 120 + UP * 160)
			c:SetDieTime(1.2)
			c:SetStartAlpha(255)
			c:SetEndAlpha(0)
			c:SetStartSize(2)
			c:SetEndSize(1)
			c:SetGravity(Vector(0, 0, -600))
			c:SetCollide(true)
		end
	end
end

local nextScan = 0
local trees, trunks = {}, {}

local function trunkChips(trunk)
	local em = getEmitter()
	local origin = trunk:WorldSpaceCenter() + UP * 12
	for _ = 1, 3 do
		local p = em:Add(CHIPS[math.random(#CHIPS)], origin + VectorRand() * 6)
		if p then
			p:SetVelocity(VectorRand() * 120 + UP * math.Rand(60, 160))
			p:SetDieTime(math.Rand(0.8, 1.3))
			p:SetStartAlpha(255)
			p:SetEndAlpha(0)
			p:SetStartSize(math.Rand(1, 2))
			p:SetEndSize(0.5)
			p:SetGravity(Vector(0, 0, -600))
			p:SetCollide(true)
		end
	end
end

hook.Add("Think", "MRP_Bucheron.TreeFX", function()
	local now = CurTime()
	local me = LocalPlayer()
	if not IsValid(me) then return end

	if now > nextScan then
		nextScan = now + 1
		trees = ents.FindByClass(B.Classes.tree)
		trunks = ents.FindByClass(B.Classes.trunk)
	end

	 
	for _, trunk in ipairs(trunks) do
		if IsValid(trunk) and now - trunk:GetLastCut() < 0.15 and (trunk.mrpChip or 0) < now then
			trunk.mrpChip = now + 0.06
			trunkChips(trunk)
		end
	end

	local eye = me:EyePos()

	for _, tree in ipairs(trees) do
		if IsValid(tree) and tree:GetPos():DistToSqr(eye) < 2000 * 2000 then
			local s = tree:GetState()

			 
			if s == B.T_STANDING and now - tree:GetLastCut() < 0.15 and (tree.mrpChip or 0) < now then
				tree.mrpChip = now + 0.06
				local cutter = tree:GetCutter()
				chips(tree, IsValid(cutter) and cutter:GetPos() or eye)
			end

			 
			 
			local plate = MRP.World.Get(tree)
			if plate then plate.offset = 88 - tree:OBBMaxs().z end

			 
			if s == B.T_STUMP and tree.mrpSeen ~= B.T_STUMP and now - tree:GetStateStart() < 1 then
				dust(tree)
			end
			tree.mrpSeen = s
		end
	end
end)

 
 
 

local function ringPoints(center, r)
	local pts = {}
	for i = 0, SEGMENTS do
		local a = i / SEGMENTS * math.pi * 2
		pts[i] = center + Vector(math.cos(a) * r, math.sin(a) * r, 0)
	end
	return pts
end

local function band(center, r, half, col)
	local lo = ringPoints(center - UP * half, r)
	local hi = ringPoints(center + UP * half, r)

	for i = 0, SEGMENTS - 1 do
		render.DrawQuad(lo[i], lo[i + 1], hi[i + 1], hi[i], col)
		render.DrawQuad(hi[i], hi[i + 1], lo[i + 1], lo[i], col)
	end
end

local function ring(center, r, width, col)
	band(center, r, width, col)
end









local function aimedTree(me)
	local eye, dir = me:EyePos(), me:GetAimVector()
	local best, bestT, bestHit

	for _, tree in ipairs(trees) do
		if IsValid(tree) and tree:GetState() == B.T_STANDING then
			local t = B.TreeType(tree)
			local base = B.TrunkPos(tree)
			local px, py = eye.x - base.x, eye.y - base.y
			local a = dir.x * dir.x + dir.y * dir.y
			local bb = 2 * (px * dir.x + py * dir.y)
			local c = px * px + py * py - t.radius * t.radius
			local disc = bb * bb - 4 * a * c

			if a > 1e-6 and disc >= 0 then
				local k = (-bb - math.sqrt(disc)) / (2 * a)
				if k > 0 and k < 220 and (not bestT or k < bestT) then
					local hit = eye + dir * k
					local z = hit.z - base.z
					if z >= 0 and z <= t.trunk then best, bestT, bestHit = tree, k, hit end
				end
			end
		end
	end

	 
	if best then
		local tr = util.TraceLine({ start = eye, endpos = bestHit, mask = MASK_SOLID_BRUSHONLY })
		if tr.Hit and tr.Fraction < 0.98 then return nil end
	end

	return best, bestHit
end
B.AimedTree = aimedTree

hook.Add("PostDrawTranslucentRenderables", "MRP_Bucheron.Zone", function(depth, sky)
	if depth or sky then return end
	if not B.HoldingSaw() then return end

	local me = LocalPlayer()
	if not B.IsLumberjack(me) then return end

	local tree, hit = aimedTree(me)
	if not tree then return end

	local t = B.TreeType(tree)
	local base = B.TrunkPos(tree)
	local zone = B.ZoneZ(tree, CurTime())
	local half = B.Num("zone_width")
	local r = t.radius + 1.2

	render.SetColorMaterial()

	 
	band(base + UP * zone, r, half, MRP.Alpha(MRP.Color.Primary, 70))
	ring(base + UP * (zone + half), r + 0.3, 0.6, MRP.Alpha(MRP.Color.Primary, 230))
	ring(base + UP * (zone - half), r + 0.3, 0.6, MRP.Alpha(MRP.Color.Primary, 230))

	 
	local lz = hit.z - base.z
	local d = math.abs(lz - zone)
	if d <= B.CutBand then
		local col = d <= half and MRP.Color.Success or MRP.Color.Warning
		ring(Vector(base.x, base.y, hit.z), r + 0.6, 0.9, MRP.Alpha(col, 240))
	end
end)

 
 
 

local SK_ZONE = "mrp_bucheron.zone"
local cutIn = false
local zoneLabels = {}

local function zoneLabel(q)
	local s = zoneLabels[q]
	if not s then
		s = ("Dans la zone, qualité %d %%"):format(q)
		zoneLabels[q] = s
	end
	return s
end

local function stickerCut(x, y, w, h, p, label, inZone)
	local St = MRP.Sticker
	local bh = MRP.SH(10)
	local by = y + (h - bh) / 2
	local push = St.Push(x + w / 2, by + bh / 2, 1 + 0.12 * St.Bounce(St.Since(SK_ZONE), 0.3))
	St.Bar(x, by, w, bh, p, inZone and MRP.Color.Success or MRP.Color.Primary)
	St.Pop(push)

	St.Text(label, MRP.Font.HudText, ScrW() / 2, by + bh + MRP.SH(7),
		inZone and MRP.Color.OverlayText or MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

hook.Add("HUDPaint", "MRP_Bucheron.CutHUD", function()
	if not B.HoldingSaw() then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local me = LocalPlayer()
	local tree, hit = aimedTree(me)
	if not tree or not B.IsLumberjack(me) then return end

	local p = tree:GetProgress()
	local w, h = MRP.SH(220), MRP.SH(8)
	local x, y = ScrW() / 2 - w / 2, ScrH() / 2 + MRP.SH(46)

	local zone = B.ZoneZ(tree, CurTime())
	local d = math.abs((hit.z - tree:GetPos().z) - zone)
	local inZone = d <= B.Num("zone_width")
	local label
	if d > B.CutBand then
		label = "Visez à hauteur de hanche"
	elseif inZone then
		label = zoneLabel(math.floor(tree:GetQuality() + 0.5))
	else
		label = zone > (hit.z - tree:GetPos().z) and "Plus haut" or "Plus bas"
	end

	 
	 
	if MRP.Sticker and MRP.Draw.Screen then
		if inZone and not cutIn then MRP.Sticker.Mark(SK_ZONE) end
		cutIn = inZone
		MRP.Draw.Screen(stickerCut, x, y, w, h, p, label, inZone)
		return
	end

	MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Color.OverlayTrack)
	if p > 0 then
		MRP.Draw.GradientRounded(x, y, math.max(h, w * p), h, h / 2, MRP.Grad.Ruban)
	end

	MRP.Draw.TextShadow(label, MRP.Font.HudText, ScrW() / 2, y + h + MRP.SH(6),
		inZone and MRP.Color.OverlayText or MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end)

