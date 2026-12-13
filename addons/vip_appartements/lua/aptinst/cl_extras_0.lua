-- oink.industries
-- lua source: addons/vip_appartements/lua/aptinst/cl_extras.lua





local C = AptInst.Config
local cv_mirror = CreateClientConVar("aptinst_mirrors", "1", true, false, "Active les miroirs des salles de bain")

 
local spriteMats = {}
local spriteWidths = {}  
local pixvis = {}

 
 
 
local function spriteMat(path)
	path = string.lower(path):gsub("^materials/", ""):gsub("%.vmt$", "")
	if not spriteMats[path] then
		local src = Material(path)
		local tex = src:GetTexture("$basetexture")
		spriteMats[path] = CreateMaterial("aptinst_spr_" .. path:gsub("[^%w]", "_"), "UnlitGeneric", {
			["$basetexture"] = tex and tex:GetName() or "sprites/light_glow03",
			["$additive"] = 1,
			["$vertexcolor"] = 1,
			["$vertexalpha"] = 1,
			["$translucent"] = 1,
			["$nocull"] = 1,
		})
		spriteWidths[path] = tex and tex:Width() or 64
	end
	return spriteMats[path], spriteWidths[path]
end

hook.Add("AptInst.DrawTranslucent", "AptInst.Sprites", function(shell, meta)
	if AptInst.InMirror then return end
	local base = shell:GetPos()
	for i, s in ipairs(meta.ents.sprites or {}) do
		local mat, width = spriteMat(s.model)
		local pos = base + Vector(s.pos[1], s.pos[2], s.pos[3])
		pixvis[i] = pixvis[i] or util.GetPixelVisibleHandle()
		local vis = util.PixelVisible(pos, math.max(s.glow or 2, 2), pixvis[i])
		if vis and vis > 0 then
			local c = string.Explode(" ", s.color or "255 255 255")
			local size = (s.scale or 1) * math.max(width or mat:Width(), 32)
			render.SetMaterial(mat)
			render.DrawSprite(pos, size, size, Color(tonumber(c[1]) or 255, tonumber(c[2]) or 255,
				tonumber(c[3]) or 255, (s.alpha or 255) * vis))
		end
	end
end)

 
local rt, rtMat

local function mirrorRT()
	if rt then return rt, rtMat end
	rt = GetRenderTargetEx("aptinst_mirror_rt", ScrW(), ScrH(), RT_SIZE_FULL_FRAME_BUFFER,
		MATERIAL_RT_DEPTH_SEPARATE, 0, 0, IMAGE_FORMAT_RGB888)
	rtMat = CreateMaterial("aptinst_mirror_mat", "UnlitGeneric", {
		["$basetexture"] = rt:GetName(),
		["$nocull"] = 1,
	})
	return rt, rtMat
end

local function reflectVec(v, n) return v - n * (2 * v:Dot(n)) end

local MIRROR_RANGE = 320    

 
 
 
 
local MIRROR_SCALE = 0.5
local MIRROR_EVERY = 1 / 30
local mirrorAt = -math.huge    
local mirrorLast               

 
 
local function mirrorOnScreen(m, base, eye, fwd, fov, center)
	if eye:DistToSqr(center) < 48 * 48 then return true end

	local lim = math.cos(math.rad(math.min(85, fov * 0.75 + 10)))
	local d = center - eye
	d:Normalize()
	if d:Dot(fwd) > lim then return true end

	for _, p in ipairs(m.poly) do
		d:SetUnpacked(p[1], p[2], p[3])
		d:Add(base)
		d:Sub(eye)
		d:Normalize()
		if d:Dot(fwd) > lim then return true end
	end

	return false
end

 
 
local function mirrorGeom(m, base, eye)
	local n = Vector(m.normal[1], m.normal[2], m.normal[3])
	local p1 = Vector(m.poly[1][1], m.poly[1][2], m.poly[1][3]) + base
	local d = (eye - p1):Dot(n)
	local back = d < 0
	if back then n, d = -n, -d end  
	local mn = Vector(m.mins[1], m.mins[2], m.mins[3]) + base
	local mx = Vector(m.maxs[1], m.maxs[2], m.maxs[3]) + base
	 
	 
	local shift = math.max(mn:Dot(n), mx:Dot(n)) - p1:Dot(n)
	p1 = p1 + n * shift
	return n, p1, shift, back, d - shift, (mn + mx) / 2
end

 
local function activeMirror(shell, meta)
	if not cv_mirror:GetBool() then return end
	local base = shell:GetPos()
	local eye = EyePos()
	for _, m in ipairs(meta.ents.mirrors or {}) do
		local n, p1, shift, back, d, center = mirrorGeom(m, base, eye)
		if d > 1 and eye:DistToSqr(center) < MIRROR_RANGE * MIRROR_RANGE then
			return m, n, p1, shift, back, center
		end
	end
end

local mirrorState  

 
local lastU, lastV = 1, 1
local function mirrorUV()
	if mirrorState and mirrorState.u then lastU, lastV = mirrorState.u, mirrorState.v end
	return lastU, lastV
end

hook.Add("AptInst.PreRender", "AptInst.Mirror", function(origin, angles, fov)
	local shell = AptInst.CurrentShell()
	if not shell then mirrorState = nil return end
	local meta = AptInst.GetMeta(shell:GetStyle())
	if not meta then mirrorState = nil return end
	local m, n, p1, shift, back, center = activeMirror(shell, meta)
	if not m then mirrorState = nil mirrorLast = nil return end

	 
	if not mirrorOnScreen(m, shell:GetPos(), origin, angles:Forward(), fov, center) then
		mirrorState = nil
		mirrorLast = nil
		return
	end

	local tex = mirrorRT()
	 
	local ro = origin - n * (2 * (origin - p1):Dot(n))
	local f = reflectVec(angles:Forward(), n)
	local u = reflectVec(angles:Up(), n)
	local ra = f:AngleEx(u)

	mirrorState = { m = m, n = n, p1 = p1, shift = shift, back = back, base = shell:GetPos(), origin = ro, angles = ra, fov = fov }

	 
	local now = RealTime()
	if mirrorLast == m and now - mirrorAt < MIRROR_EVERY then return end
	mirrorAt, mirrorLast = now, m

	local w, h = math.floor(ScrW() * MIRROR_SCALE), math.floor(ScrH() * MIRROR_SCALE)
	mirrorState.u, mirrorState.v = w / tex:Width(), h / tex:Height()

	AptInst.InMirror = true
	AptInst.ClipPlane = { n, n:Dot(p1) + 0.5 }  
	 
	AptInst.ViewOverride = { origin = ro, angles = ra, fov = fov, aspect = ScrW() / ScrH() }
	render.PushRenderTarget(tex)
		render.Clear(0, 0, 0, 255, true, true)
		render.RenderView({
			origin = ro, angles = ra, fov = fov, x = 0, y = 0, w = w, h = h,
			zfar = C.ViewDistance, drawviewmodel = false, drawhud = false, dopostprocess = false,
			drawmonitors = false, drawviewer = true,
		})
	render.PopRenderTarget()
	AptInst.ViewOverride = nil
	AptInst.InMirror = false
	AptInst.ClipPlane = nil
end)

 
 
 







local GLASS = Color(62, 70, 78)

local function drawFlatMirror(m, base, eye)
	local n, _, shift, back = mirrorGeom(m, base, eye)
	local poly, cnt = m.poly, #m.poly
	render.SetColorMaterial()
	mesh.Begin(MATERIAL_POLYGON, cnt)
	for i = 1, cnt do
		local p = poly[back and (cnt + 1 - i) or i]
		mesh.Position(Vector(p[1], p[2], p[3]) + base + n * (shift + 0.2))
		mesh.Color(GLASS.r, GLASS.g, GLASS.b, 255)
		mesh.AdvanceVertex()
	end
	mesh.End()
end

hook.Add("AptInst.DrawTranslucent", "AptInst.MirrorFlat", function(shell, meta)
	if AptInst.InMirror or not meta then return end
	local base, eye = shell:GetPos(), EyePos()
	for _, m in ipairs(meta.ents.mirrors or {}) do
		if not (mirrorState and mirrorState.m == m) then drawFlatMirror(m, base, eye) end
	end
end)

hook.Add("AptInst.DrawTranslucent", "AptInst.MirrorDraw", function(shell)
	if AptInst.InMirror or not mirrorState then return end
	local _, mat = mirrorRT()
	local s = mirrorState

	render.SetStencilEnable(true)
	render.ClearStencil()
	render.SetStencilWriteMask(255)
	render.SetStencilTestMask(255)
	render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)

	render.OverrideColorWriteEnable(true, false)
	render.SetColorMaterial()
	mesh.Begin(MATERIAL_POLYGON, #s.m.poly)
	local poly, cnt = s.m.poly, #s.m.poly
	for i = 1, cnt do
		 
		local p = poly[s.back and (cnt + 1 - i) or i]
		mesh.Position(Vector(p[1], p[2], p[3]) + s.base + s.n * (s.shift + 0.2))
		mesh.Color(255, 255, 255, 255)
		mesh.AdvanceVertex()
	end
	mesh.End()
	render.OverrideColorWriteEnable(false)

	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)
	cam.Start2D()
		surface.SetMaterial(mat)
		surface.SetDrawColor(232, 238, 242, 255)
		 
		local u, v = mirrorUV()
		surface.DrawTexturedRectUV(0, 0, ScrW(), ScrH(), u, 0, 0, v)
	cam.End2D()
	render.SetStencilEnable(false)
end)

