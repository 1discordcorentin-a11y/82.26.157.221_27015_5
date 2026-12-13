-- oink.industries
-- lua source: addons/mrp_btp/lua/mrp_btp/cl_tranchee.lua























local B = MRP_BTP
local Draw = MRP.Draw

local DIRT = CreateMaterial("mrp_btp_dirt_v1", "UnlitGeneric", {
	["$basetexture"] = "nature/dirtfloor003a",
	["$vertexcolor"] = "1",
})

local LIFT = 0.6           
local SMOOTH = 10          

 
 
 

local function gray(v) return Color(v, v * 0.96, v * 0.9) end

 
local function quad(a, b, c, d, col)
	render.DrawQuad(a, b, c, d, col)
	render.DrawQuad(d, c, b, a, col)
end

local function depthShown(ent, i)
	ent.mrpBTPD = ent.mrpBTPD or {}
	local target = B.TrenchDepthOf(ent, i)
	local cur = ent.mrpBTPD[i] or target
	cur = Lerp(math.min(1, FrameTime() * SMOOTH), cur, target)
	ent.mrpBTPD[i] = cur
	return cur
end

 
 
 

local function drawSegment(ent, i, d)
	local hw = B.TrenchWidth / 2
	local c = B.TrenchSegLocal(i)
	local y0, y1 = c.y - B.TrenchSeg / 2, c.y + B.TrenchSeg / 2
	local z = -d * B.TrenchDepth

	local function W(x, y, zz) return ent:LocalToWorld(Vector(x, y, zz)) end

	 
	render.SetStencilReferenceValue(i + 1)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilZFailOperation(STENCIL_KEEP)

	render.OverrideColorWriteEnable(true, false)
	render.OverrideDepthEnable(true, false)
	render.SetColorMaterial()
	quad(W(-hw, y0, LIFT), W(hw, y0, LIFT), W(hw, y1, LIFT), W(-hw, y1, LIFT), color_white)
	render.OverrideDepthEnable(false)
	render.OverrideColorWriteEnable(false)

	 
	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)

	cam.IgnoreZ(true)
	render.SetMaterial(DIRT)

	 
	local shade = 1 - d * 0.35
	quad(W(-hw, y0, z), W(hw, y0, z), W(hw, y1, z), W(-hw, y1, z), gray(150 * shade))    
	quad(W(-hw, y0, 0), W(-hw, y1, 0), W(-hw, y1, z), W(-hw, y0, z), gray(105 * shade))   
	quad(W(hw, y0, 0), W(hw, y1, 0), W(hw, y1, z), W(hw, y0, z), gray(105 * shade))
	quad(W(-hw, y0, 0), W(hw, y0, 0), W(hw, y0, z), W(-hw, y0, z), gray(90 * shade))
	quad(W(-hw, y1, 0), W(hw, y1, 0), W(hw, y1, z), W(-hw, y1, z), gray(90 * shade))

	cam.IgnoreZ(false)
end

local heapMdl

local function heap()
	if IsValid(heapMdl) then return heapMdl end
	heapMdl = ClientsideModel(B.Models.tas, RENDERGROUP_OPAQUE)
	if IsValid(heapMdl) then heapMdl:SetNoDraw(true) end
	return heapMdl
end

function B.DrawTranchee(ent)
	if EyePos():DistToSqr(ent:GetPos()) > 2500 * 2500 then return end

	local any = false
	local depths = {}
	for i = 0, B.TRENCH_SEGS - 1 do
		depths[i] = depthShown(ent, i)
		if depths[i] > 0.01 then any = true end
	end

	if any then
		render.ClearStencil()
		render.SetStencilEnable(true)
		render.SetStencilWriteMask(255)
		render.SetStencilTestMask(255)
		render.SetStencilFailOperation(STENCIL_KEEP)

		for i = 0, B.TRENCH_SEGS - 1 do
			if depths[i] > 0.01 then drawSegment(ent, i, depths[i]) end
		end

		render.SetStencilEnable(false)
	end

	 
	local prog = 0
	for i = 0, B.TRENCH_SEGS - 1 do prog = prog + depths[i] end
	prog = prog / B.TRENCH_SEGS

	if prog > 0.02 then
		local m = heap()
		if m then
			local k = 0.25 + 0.55 * prog
			local mat = Matrix()
			mat:Scale(Vector(0.45 * k, 1.1 * k, 1.6 * k))
			m:EnableMatrix("RenderMultiply", mat)
			m:SetPos(ent:LocalToWorld(Vector(B.TrenchWidth / 2 + 28, 0, 0)))
			m:SetAngles(ent:GetAngles())
			m:SetupBones()
			m:DrawModel()
		end
	end
end

 
 
 

function B.DrawTrancheeMarks(ent)
	if ent:GetState() ~= B.S_ORDERED then return end
	if EyePos():DistToSqr(ent:GetPos()) > 1500 * 1500 then return end

	local lit = ent:GetLit()
	local pulse = 0.5 + 0.5 * math.sin(CurTime() * 6)
	local hw = B.TrenchWidth / 2
	local k = 10    

	cam.Start3D2D(ent:LocalToWorld(Vector(0, 0, LIFT + 0.3)), ent:GetAngles(), 0.1)
		for i = 0, B.TRENCH_SEGS - 1 do
			local c = B.TrenchSegLocal(i)
			 
			local x, y = -hw * k, (-c.y - B.TrenchSeg / 2) * k
			local w, h = hw * 2 * k, B.TrenchSeg * k

			if B.BitSet(lit, i) and B.TrenchDepthOf(ent, i) < 0.999 then
				Draw.Outline(x + 8, y + 8, w - 16, h - 16, 20, 12, MRP.Alpha(MRP.Color.Primary, 140 + 110 * pulse))
			elseif B.TrenchDepthOf(ent, i) < 0.01 then
				 
				Draw.Outline(x + 8, y + 8, w - 16, h - 16, 20, 6, MRP.Alpha(MRP.Color.Text, 45))
			end
		end
	cam.End3D2D()
end

