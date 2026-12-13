-- oink.industries
-- lua source: addons/mrp_btp/lua/mrp_btp/cl_dalle.lua




















local B = MRP_BTP
local Draw = MRP.Draw

local SCALE = 0.1            
local POUR_TIME = 0.35       
local POUR_WAVE = 0.06       
local LIT_RAISE = 1.2        
local DEBRIS_LIFE = 2.5

 
 
 

 
 
local function hash(ent, i, salt)
	local x = (ent:EntIndex() * 73856093 + i * 19349663 + salt * 83492791) % 2147483647
	x = (x * 1103515245 + 12345) % 2147483648
	return x / 2147483648
end

local function ease(t)
	t = math.Clamp(t, 0, 1)
	return 1 - (1 - t) ^ 3
end

local function tileModel(ent)
	if IsValid(ent.mrpTileMdl) then return ent.mrpTileMdl end

	local m = ClientsideModel(B.TileModel, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return nil end

	m:SetNoDraw(true)
	m:SetMaterial(B.Materials.dalle)

	 
	local size = B.TileGeometry(ent, 0)
	local mins, maxs = m:GetModelBounds()
	local k = (size - B.TileJoint) / (maxs.x - mins.x)
	local mat = Matrix()
	mat:Scale(Vector(k, k, 1))
	m:EnableMatrix("RenderMultiply", mat)

	ent.mrpTileMdl = m
	return m
end

function B.DalleCleanup(ent)
	if IsValid(ent.mrpTileMdl) then ent.mrpTileMdl:Remove() end
end

 
 
 

local function burst(ent, i)
	local _, cx, cy = B.TileGeometry(ent, i)
	local top = ent:OBBMaxs().z
	local origin = ent:LocalToWorld(Vector(cx, cy, top))

	for k = 1, 3 do
		local p = ents.CreateClientProp(B.Models.debris[(k + i) % #B.Models.debris + 1])
		if IsValid(p) then
			p:SetPos(origin + VectorRand() * 5 + Vector(0, 0, 4))
			p:SetAngles(AngleRand())
			p:SetMaterial(B.Materials.dalle)
			p:Spawn()
			p:SetCollisionGroup(COLLISION_GROUP_DEBRIS)

			local phys = p:GetPhysicsObject()
			if IsValid(phys) then
				phys:SetVelocity(VectorRand() * 70 + Vector(0, 0, math.Rand(120, 210)))
				phys:AddAngleVelocity(VectorRand() * 500)
			end

			SafeRemoveEntityDelayed(p, DEBRIS_LIFE + k * 0.15)
		end
	end

	local fx = EffectData()
	fx:SetOrigin(origin)
	fx:SetNormal(ent:GetUp())
	fx:SetScale(1.5)
	fx:SetMagnitude(1)
	util.Effect("WheelDust", fx)

	 
	if MRP.Fx and MRP.Fx.Burst then MRP.Fx.Burst(origin, "eclats", { n = 6 }) end
end

 
 
local CRACK_TIME = 0.18

local function crack(ent, i)
	ent.mrpCrackAt = ent.mrpCrackAt or {}
	ent.mrpCrackAt[i] = CurTime()

	if MRP.Fx and MRP.Fx.Burst then
		local _, cx, cy = B.TileGeometry(ent, i)
		MRP.Fx.Burst(ent:LocalToWorld(Vector(cx, cy, ent:OBBMaxs().z)), "poussiere", { n = 4 })
	end
end

 
local function watch(ent, tiles, near)
	local prev = ent.mrpPrevTiles
	ent.mrpPrevTiles = tiles
	if not prev or prev == tiles or not near then return end

	for i = 0, B.TILES - 1 do
		local now, before = B.TileState(tiles, i), B.TileState(prev, i)
		if now == B.T_BROKEN and before ~= B.T_BROKEN then
			burst(ent, i)
		elseif now == B.T_CRACKED and before ~= B.T_CRACKED then
			crack(ent, i)
		end
	end
end

 
 
 

function B.DrawDalle(ent)
	local tiles = ent:GetTiles()
	local near = EyePos():DistToSqr(ent:GetPos()) < 1200 * 1200

	watch(ent, tiles, near)

	if ent:GetState() == B.S_DONE and ent:GetNoDraw() then return end

	local m = tileModel(ent)
	if not m then return end

	local lit = ent:GetState() == B.S_ORDERED and ent:GetLit() or 0
	local poured = CurTime() - ent:GetPouredAt()
	local pulse = 0.5 + 0.5 * math.sin(CurTime() * 7)
	local coral = MRP.Color.Primary
	local ang = ent:GetAngles()

	for i = 0, B.TILES - 1 do
		local s = B.TileState(tiles, i)

		if s ~= B.T_BROKEN then
			local _, cx, cy = B.TileGeometry(ent, i)
			local col, row = i % B.GRID, math.floor(i / B.GRID)

			 
			local rise = ease((poured - (col + row) * POUR_WAVE) / POUR_TIME)
			local z = (rise - 1) * (ent:OBBMaxs().z * 2)

			local a = Angle(ang.p, ang.y, ang.r)
			local r, g, b = 1, 1, 1

			if s == B.T_CRACKED then
				 
				z = z - 0.8
				a:RotateAroundAxis(ent:GetForward(), (hash(ent, i, 1) - 0.5) * 7)
				a:RotateAroundAxis(ent:GetRight(), (hash(ent, i, 2) - 0.5) * 7)
				r, g, b = 0.68, 0.68, 0.7
			end

			if B.TileLit(lit, i) then
				z = z + LIT_RAISE * pulse
				local t = 0.35 + 0.35 * pulse
				r = Lerp(t, r, coral.r / 255)
				g = Lerp(t, g, coral.g / 255)
				b = Lerp(t, b, coral.b / 255)
			end

			m:SetPos(ent:LocalToWorld(Vector(cx, cy, z)))
			m:SetAngles(a)
			m:SetupBones()

			render.SetColorModulation(r, g, b)
			m:DrawModel()
		end
	end

	render.SetColorModulation(1, 1, 1)
end

 
 
 

function B.DrawDalleOverlay(ent)
	if ent:GetNoDraw() or ent:GetState() == B.S_DONE then return end
	if EyePos():DistToSqr(ent:GetPos()) > 1200 * 1200 then return end

	local top = ent:OBBMaxs().z
	local pos = ent:LocalToWorld(Vector(0, 0, top + 0.12))
	if (EyePos() - pos):Dot(ent:GetUp()) <= 0 then return end

	local tiles = ent:GetTiles()
	local lit = ent:GetState() == B.S_ORDERED and ent:GetLit() or 0
	local k = 1 / SCALE
	local pulse = 0.5 + 0.5 * math.sin(CurTime() * 7)

	cam.Start3D2D(pos, ent:GetAngles(), SCALE)
		for i = 0, B.TILES - 1 do
			local s = B.TileState(tiles, i)
			local size, cx, cy = B.TileGeometry(ent, i)
			local x, y = cx * k, -cy * k      
			local half = (size - B.TileJoint) / 2 * k

			if s == B.T_CRACKED then
				 
				local a = hash(ent, i, 3) * math.pi
				local dx, dy = math.cos(a) * half * 0.9, math.sin(a) * half * 0.9
				local mx, my = (hash(ent, i, 4) - 0.5) * half * 0.6, (hash(ent, i, 5) - 0.5) * half * 0.6
				local col = MRP.Alpha(MRP.Color.Sunken, 200)
				 
				local at = ent.mrpCrackAt and ent.mrpCrackAt[i]
				local t = at and math.Clamp((CurTime() - at) / CRACK_TIME, 0, 1) or 1
				local t1, t2 = math.min(1, t * 2), math.max(0, t * 2 - 1)
				local ax, ay = x - dx, y - dy
				Draw.Stroke(ax, ay, Lerp(t1, ax, x + mx), Lerp(t1, ay, y + my), 5, col, true)
				if t2 > 0 then
					Draw.Stroke(x + mx, y + my, Lerp(t2, x + mx, x + dx * 0.8), Lerp(t2, y + my, y + dy * 1.1), 4, col, true)
				end
			end

			if s ~= B.T_BROKEN and B.TileLit(lit, i) then
				local grow = half + 6 + pulse * 10
				Draw.Outline(x - grow, y - grow, grow * 2, grow * 2, 18, 10, MRP.Alpha(MRP.Color.Primary, 140 + 110 * pulse))
			end
		end
	cam.End3D2D()
end

