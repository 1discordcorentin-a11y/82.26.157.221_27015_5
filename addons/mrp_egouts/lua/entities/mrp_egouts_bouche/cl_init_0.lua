-- oink.industries
-- lua source: addons/mrp_egouts/lua/entities/mrp_egouts_bouche/cl_init.lua
include("shared.lua")









local R = 24       
local SEG = 32
local EP = 2.2     

 
local PLAQUE_LIT = CreateMaterial("mrp_egouts_plaque_lit", "VertexLitGeneric", {
	["$basetexture"] = "decals/decalmetalmanhole004a",
	["$alphatest"] = 1,
})

 
 
local PLAQUE = CreateMaterial("mrp_egouts_plaque4", "UnlitGeneric", {
	["$basetexture"] = "decals/decalmetalmanhole004a",
	["$alphatest"] = 1,
	["$vertexcolor"] = 1,
})
local TROU = CreateMaterial("mrp_egouts_trou2", "UnlitGeneric", {
	["$basetexture"] = "tools/toolsblack",
})

local function vert(x, y, z, nx, ny, nz, u, v, c)
	mesh.Position(Vector(x, y, z))
	mesh.Normal(Vector(nx, ny, nz))
	mesh.TexCoord(0, u, v)
	mesh.Color(c, c, c, 255)
	mesh.AdvanceVertex()
end

 
local flat
local function buildFlat()
	if flat then return flat end
	flat = Mesh()
	mesh.Begin(flat, MATERIAL_TRIANGLES, SEG)
	for i = 0, SEG - 1 do
		local a0, a1 = i / SEG * math.pi * 2, (i + 1) / SEG * math.pi * 2
		 
		vert(0, 0, 0, 0, 0, 1, 0.5, 0.5, 255)
		vert(math.cos(a1) * R, math.sin(a1) * R, 0, 0, 0, 1, 0.5 + math.cos(a1) * 0.5, 0.5 - math.sin(a1) * 0.5, 255)
		vert(math.cos(a0) * R, math.sin(a0) * R, 0, 0, 0, 1, 0.5 + math.cos(a0) * 0.5, 0.5 - math.sin(a0) * 0.5, 255)
	end
	mesh.End()
	return flat
end

 
 
local disc
local function buildDisc()
	if disc then return disc end
	disc = Mesh()
	mesh.Begin(disc, MATERIAL_TRIANGLES, SEG * 4)
	local EDGE = 0.47  
	for i = 0, SEG - 1 do
		local a0, a1 = i / SEG * math.pi * 2, (i + 1) / SEG * math.pi * 2
		local c0, s0, c1, s1 = math.cos(a0), math.sin(a0), math.cos(a1), math.sin(a1)
		 
		vert(0, 0, 0, 0, 0, 1, 0.5, 0.5, 255)
		vert(c1 * R, s1 * R, 0, 0, 0, 1, 0.5 + c1 * 0.5, 0.5 - s1 * 0.5, 255)
		vert(c0 * R, s0 * R, 0, 0, 0, 1, 0.5 + c0 * 0.5, 0.5 - s0 * 0.5, 255)
		 
		local u0, v0 = 0.5 + c0 * EDGE, 0.5 - s0 * EDGE
		local u1, v1 = 0.5 + c1 * EDGE, 0.5 - s1 * EDGE
		local cm, sm = math.cos((a0 + a1) / 2), math.sin((a0 + a1) / 2)
		vert(c0 * R, s0 * R, 0, cm, sm, 0, u0, v0, 150)
		vert(c1 * R, s1 * R, 0, cm, sm, 0, u1, v1, 150)
		vert(c1 * R, s1 * R, -EP, cm, sm, 0, u1, v1, 95)
		vert(c0 * R, s0 * R, 0, cm, sm, 0, u0, v0, 150)
		vert(c1 * R, s1 * R, -EP, cm, sm, 0, u1, v1, 95)
		vert(c0 * R, s0 * R, -EP, cm, sm, 0, u0, v0, 95)
		 
		vert(0, 0, -EP, 0, 0, -1, 0.5, 0.5, 70)
		vert(c0 * R, s0 * R, -EP, 0, 0, -1, 0.5 + c0 * 0.5, 0.5 - s0 * 0.5, 70)
		vert(c1 * R, s1 * R, -EP, 0, 0, -1, 0.5 + c1 * 0.5, 0.5 - s1 * 0.5, 70)
	end
	mesh.End()
	return disc
end

local function drawDisc(mat, pos, ang, tint, scale, msh)
	local m = Matrix()
	m:SetTranslation(pos)
	m:SetAngles(ang)
	if scale then m:Scale(Vector(scale, scale, 1)) end
	cam.PushModelMatrix(m)
	 
	if tint then mat:SetVector("$color", tint) end
	render.SetMaterial(mat)
	local m2 = msh or buildDisc()
	m2:Draw()
	if tint then mat:SetVector("$color", Vector(1, 1, 1)) end
	cam.PopModelMatrix()
end

 
function ENT:GroundAngle()
	local pos = self:GetPos()
	if self.EgGroundAt and self.EgGroundAt > CurTime() and self.EgGroundPos == pos then
		return self.EgGroundAng, self.EgGroundUp
	end
	self.EgGroundAt, self.EgGroundPos = CurTime() + 2, pos
	local tr = util.TraceLine({ start = pos + Vector(0, 0, 16), endpos = pos - Vector(0, 0, 32), mask = MASK_SOLID_BRUSHONLY })
	local up = (tr.Hit and tr.HitNormal.z > 0.7) and tr.HitNormal or Vector(0, 0, 1)
	local fwd = self:GetAngles():Forward()
	fwd = (fwd - up * fwd:Dot(up)):GetNormalized()
	self.EgGroundAng, self.EgGroundUp = fwd:AngleEx(up), up
	return self.EgGroundAng, up
end

function ENT:Initialize()
	self:SetRenderBounds(Vector(-64, -64, -4), Vector(64, 64, 24))
end

function ENT:PlatePos()
	local f = self:OpenFrac()
	local pos = self:GetPos()
	local ang = self:GroundAngle()
	 
	 
	local e = 1 - (1 - f) ^ 2
	return pos + ang:Forward() * 46 * e + ang:Up() * (0.9 + 3 * math.sin(math.pi * f) + (EP - 0.8) * e), ang, f
end

function ENT:Draw()
	local pp, ang, f = self:PlatePos()
	if f > 0 then drawDisc(TROU, self:GetPos() + ang:Up() * 0.6, ang, nil, 0.86, buildFlat()) end
	drawDisc(PLAQUE, pp, ang, self:GroundTint(pp, ang))
end

 
 
 
local ASPHALTE = 0.32  
function ENT:GroundTint(pp, ang)
	if self.EgTintAt and self.EgTintAt > CurTime() then return self.EgTint end
	self.EgTintAt = CurTime() + 0.5
	local up = ang:Up()
	local sc = render.GetSurfaceColor(pp + up * 8 + ang:Right() * 30, pp - up * 16 + ang:Right() * 30)
	local v = Vector(1, 1, 1)
	if sc then
		local k = 1 / ASPHALTE
		v = Vector(math.Clamp(sc.x * k, 0.02, 1), math.Clamp(sc.y * k, 0.02, 1), math.Clamp(sc.z * k, 0.02, 1))
		 
		local l = (v.x + v.y + v.z) / 3
		v = Vector(l, l, l)
	end
	self.EgTint = v
	return v
end

 
hook.Add("PreDrawTranslucentRenderables", "mrp_egouts.LampePlaques", function(depth, sky)
	if depth or sky or not render.RenderFlashlights then return end
	local list = {}
	local eye = EyePos()
	for _, e in MRP.EachOfClass("mrp_egouts_bouche") do
		if not e:IsDormant() and e:GetPos():DistToSqr(eye) < 1500 * 1500 then list[#list + 1] = e end
	end
	if #list == 0 then return end
	render.RenderFlashlights(function()
		for _, e in ipairs(list) do
			local pp, ang = e:PlatePos()
			drawDisc(PLAQUE_LIT, pp, ang)
		end
	end)
end)

