-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_pose_thumbs.lua





















MRP.Thumb = MRP.Thumb or {}

local T = MRP.Thumb

local ATLAS, CELL = 2048, 128
local PER_ROW = ATLAS / CELL
local SLOTS = PER_ROW * PER_ROW

 
local BUDGET = 2

local VIEW_YAW = 20
local VIEW = 5      

T.Cells = T.Cells or {}    
T.Queue = T.Queue or {}    
T.Taken = T.Taken or {}    

local atlasRT, atlasMat, cleared

local function atlas()
	if atlasRT then return atlasRT end

	atlasRT = GetRenderTargetEx("mrp_thumb_atlas", ATLAS, ATLAS, RT_SIZE_NO_CHANGE,
		MATERIAL_RT_DEPTH_SEPARATE, bit.bor(4, 8, 256), 0, IMAGE_FORMAT_RGBA8888)

	atlasMat = CreateMaterial("mrp_thumb_atlas", "UnlitGeneric", {
		["$basetexture"] = atlasRT:GetName(), ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
	})

	return atlasRT
end

 
local function claimCell(model)
	for i = 1, SLOTS do
		if not T.Taken[i] then
			T.Taken[i] = model
			return i
		end
	end

	local oldest, oldestSeen

	for m, cell in pairs(T.Cells) do
		if cell.ready and (not oldestSeen or cell.seen < oldestSeen) then
			oldest, oldestSeen = m, cell.seen
		end
	end

	if not oldest then return nil end

	local i = T.Cells[oldest].index

	T.Cells[oldest] = nil
	T.Taken[i] = model

	return i
end

local function cellOrigin(i)
	return ((i - 1) % PER_ROW) * CELL, math.floor((i - 1) / PER_ROW) * CELL
end

 
 
 
 
 
local function faceYaw(ent)
	local id = ent:LookupAttachment("eyes")
	local att = id and id > 0 and ent:GetAttachment(id)
	if not att then return nil end

	local f = att.Ang:Forward()

	f.z = 0
	if f:LengthSqr() < 0.01 then return nil end

	return f:Angle().y
end

 
local function render1(model, cell)
	local rt = atlas()
	local x, y = cellOrigin(cell.index)
	local bg = MRP.Color.SurfaceHover

	render.PushRenderTarget(rt)

	if not cleared then
		render.Clear(bg.r, bg.g, bg.b, 255, true, true)
		cleared = true
	end

	 
	cam.Start2D()
		surface.SetDrawColor(bg.r, bg.g, bg.b, 255)
		surface.DrawRect(x, y, CELL, CELL)
	cam.End2D()

	render.ClearDepth()

	local ent = ClientsideModel(cell.look and cell.look.model or model, RENDERGROUP_OPAQUE)

	if IsValid(ent) then
		ent:SetNoDraw(true)
		 
		 
		ent:SetAngles(Angle(0, VIEW_YAW, 0))

		if cell.skin then ent:SetSkin(cell.skin) end
		if cell.look then MRP.Look.Dress(ent, cell.look) end

		ent:SetupBones()

		local mn, mx = ent:GetRenderBounds()
		local size = math.max(mx.x - mn.x, mx.y - mn.y, mx.z - mn.z, 8)
		local center = ent:LocalToWorld((mn + mx) / 2)
		local fov = 30
		local dist = (size / 2) / math.tan(math.rad(fov / 2)) * 1.12
		local eye = center + Vector(dist * 0.94, dist * 0.18, dist * 0.22)

		 
		 
		local head = cell.look and ent:LookupBone("ValveBiped.Bip01_Head1")

		if head then
			center = ent:GetBonePosition(head) + Vector(0, 0, 1)
			size = 17
			dist = (size / 2) / math.tan(math.rad(fov / 2))

			 
			local yaw = (faceYaw(ent) or VIEW_YAW) - 10

			eye = center + Angle(0, yaw, 0):Forward() * dist + Vector(0, 0, dist * 0.04)
		end

		render.SuppressEngineLighting(true)

		if cell.look then
			 
			render.ResetModelLighting(0.55, 0.55, 0.58)
			render.SetModelLighting(BOX_TOP, 1, 1, 1)
			render.SetModelLighting(BOX_FRONT, 1.25, 1.25, 1.25)
			render.SetModelLighting(BOX_RIGHT, 0.7, 0.7, 0.72)
		else
			render.ResetModelLighting(0.42, 0.42, 0.45)
			render.SetModelLighting(BOX_TOP, 1, 1, 1)
			render.SetModelLighting(BOX_FRONT, 0.9, 0.9, 0.9)
			render.SetModelLighting(BOX_RIGHT, 0.65, 0.65, 0.68)
		end

		 
		 
		render.SetWriteDepthToDestAlpha(false)

		cam.Start3D(eye, (center - eye):Angle(), fov, x, y, CELL, CELL, 1, dist + size * 4)
			ent:DrawModel()
		cam.End3D()

		render.SetWriteDepthToDestAlpha(true)
		render.SuppressEngineLighting(false)

		ent:Remove()
	end

	render.PopRenderTarget()

	cell.ready = true
end

hook.Add("Think", "MRP.Thumb", function()
	if #T.Queue == 0 then return end

	for _ = 1, BUDGET do
		local model = table.remove(T.Queue, 1)
		if not model then break end

		local cell = T.Cells[model]

		if cell and not cell.ready then
			local ok, err = pcall(render1, model, cell)

			 
			if not ok then
				render.PopRenderTarget()
				cell.ready = true
				ErrorNoHalt("[mrp_core] vignette " .. tostring(model) .. " : " .. tostring(err) .. "\n")
			end
		end
	end
end)

 
 
 
function T.Get(model)
	if not isstring(model) or model == "" then return nil end

	local cell = T.Cells[model]

	if not cell then
		if not util.IsValidModel(model) then return nil end

		local index = claimCell(model)
		if not index then return nil end

		cell = { index = index, ready = false, seen = RealTime() }
		T.Cells[model] = cell
		T.Queue[#T.Queue + 1] = model
	end

	cell.seen = RealTime()

	return cell
end

 
 
 
function T.GetLook(look)
	if not istable(look) or not look.key then return nil end

	local key = "look:" .. look.key
	local cell = T.Cells[key]

	if not cell then
		if not util.IsValidModel(look.model or "") then return nil end

		local index = claimCell(key)
		if not index then return nil end

		cell = { index = index, ready = false, seen = RealTime(), look = look }
		T.Cells[key] = cell
		T.Queue[#T.Queue + 1] = key
	end

	cell.seen = RealTime()

	return cell
end

 
 
 
 
function T.Draw(model, x, y, w, h, alpha)
	local cell = istable(model) and T.GetLook(model) or T.Get(model)

	if not cell or not cell.ready or not atlasMat then
		local s = math.min(w, h) * 0.4

		MRP.Icon(cell and "clock" or "box", x + (w - s) / 2, y + (h - s) / 2, s, MRP.Color.TextDisabled)

		return false
	end

	local cx, cy = cellOrigin(cell.index)
	local side = math.min(w, h)

	surface.SetMaterial(atlasMat)
	surface.SetDrawColor(255, 255, 255, alpha or 255)
	surface.DrawTexturedRectUV(x + (w - side) / 2, y + (h - side) / 2, side, side,
		cx / ATLAS, cy / ATLAS, (cx + CELL) / ATLAS, (cy + CELL) / ATLAS)

	return true
end

 
function T.Flush()
	T.Cells, T.Queue, T.Taken = {}, {}, {}
	cleared = false
end

 
if T.ViewVersion ~= VIEW then
	T.ViewVersion = VIEW
	T.Flush()
end











































MRP.Photo = MRP.Photo or {}

local Photo = MRP.Photo

local photoCvar = CreateClientConVar("mrp_ui_photo", "1", true, false,
	"Vues 3D au repos (cartes, vignettes) : 1 = une photo du modele, 0 = le modele redessine a chaque image")

local PER_FRAME = 2    
 
 
 
 
 
local POOL_MAX = 64
local STALE = 1        

 
 
local clock = SysTime

Photo.Pools = Photo.Pools or {}    

local budgetFrame, budgetLeft = -1, 0

 
local function takeBudget()
	local frame = FrameNumber()

	if budgetFrame ~= frame then budgetFrame, budgetLeft = frame, PER_FRAME end
	if budgetLeft <= 0 then return false end

	budgetLeft = budgetLeft - 1

	return true
end

 
local function sideFor(w, h)
	local need = math.max(w, h) * 2

	if need <= 128 then return 128 end
	if need <= 256 then return 256 end

	return 512
end

 
local function poolTotal()
	local n = 0
	for _, pool in pairs(Photo.Pools) do n = n + #pool end
	return n
end

local function newSlot(pool, side)
	local name = "mrp_photo_" .. side .. "_" .. (#pool + 1)
	 
	local rt = GetRenderTargetEx(name, side, side, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE,
		bit.bor(2, 256), 0, IMAGE_FORMAT_RGBA8888)

	local slot = {
		rt = rt, side = side, used = -1, seen = 0,
		mat = CreateMaterial(name .. "_mat", "UnlitGeneric", {
			["$basetexture"] = rt:GetName(), ["$translucent"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1,
		}),
	}

	pool[#pool + 1] = slot

	return slot
end








local function slotFor(panel, st, side)
	local frame, now = FrameNumber(), clock()
	local mine = st.slot

	if mine and mine.owner == panel and mine.side == side then
		mine.used, mine.seen = frame, now
		return mine, false
	end

	local pool = Photo.Pools[side]
	if not pool then pool = {} Photo.Pools[side] = pool end

	local pick, oldest

	for _, s in ipairs(pool) do
		if not IsValid(s.owner) then pick = s break end
		if s.used < frame - 1 and (not oldest or s.seen < oldest.seen) then oldest = s end
	end

	if not pick and oldest and now - oldest.seen > STALE then pick = oldest end
	if not pick and poolTotal() < POOL_MAX then pick = newSlot(pool, side) end
	if not pick then pick = oldest end
	if not pick then return nil end

	local prev = pick.owner
	if IsValid(prev) and prev ~= panel and prev.m_photo then prev.m_photo.slot = nil end

	pick.owner, pick.used, pick.seen = panel, frame, now
	st.slot = pick

	return pick, true
end

 
local function shoot(slot, scene, panel, w, h)
	 
	 
	 
	local clip = DisableClipping(true)
	 
	 
	local masked = MRP.Draw.InMask and MRP.Draw.InMask()
	if masked then render.SetStencilEnable(false) end
	render.PushRenderTarget(slot.rt)
	 
	 
	render.SetWriteDepthToDestAlpha(false)

	local ok, err = pcall(function()
		render.OverrideAlphaWriteEnable(true, true)
		render.ClearDepth()
		render.Clear(0, 0, 0, 0)

		scene(panel, slot.side, slot.side, w, h)
	end)

	render.OverrideAlphaWriteEnable(false)
	render.SetWriteDepthToDestAlpha(true)
	render.PopRenderTarget()
	if masked then render.SetStencilEnable(true) end
	DisableClipping(clip)

	return ok, err
end

 
 
 
 
function Photo.ModelScene(panel, rtw, rth, w, h)
	local ent = panel.Entity
	if not IsValid(ent) then return end

	local ang = panel.aLookAngle or (panel.vLookatPos - panel.vCamPos):Angle()
	local started = false

	local ok, err = pcall(function()
		cam.Start({ type = "3D", origin = panel.vCamPos, angles = ang, fov = panel.fFOV,
			x = 0, y = 0, w = rtw, h = rth, aspect = w / math.max(h, 1), znear = 5, zfar = panel.FarZ })
		started = true

		render.SuppressEngineLighting(true)
		render.SetLightingOrigin(ent:GetPos())

		local amb = panel.colAmbientLight
		render.ResetModelLighting(amb.r / 255, amb.g / 255, amb.b / 255)

		local col = panel.colColor
		render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255)
		 
		render.SetBlend(col.a / 255)

		for i = 0, 6 do
			local d = panel.DirectionalLight[i]
			if d then render.SetModelLighting(i, d.r / 255, d.g / 255, d.b / 255) end
		end

		if panel:PreDrawModel(ent) ~= false then
			ent:DrawModel()
			panel:PostDrawModel(ent)
		end
	end)

	render.SuppressEngineLighting(false)
	render.SetColorModulation(1, 1, 1)
	render.SetBlend(1)
	if started then cam.End3D() end

	if not ok then error(err, 0) end
end

 
local function fading(panel)
	local p, n = panel, 0

	while IsValid(p) and n < 24 do
		if p:GetAlpha() < 255 then return true end
		p, n = p:GetParent(), n + 1
	end

	return false
end

local function drawPhoto(slot, w, h)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.SetMaterial(slot.mat)
	surface.DrawTexturedRect(0, 0, w, h)
end

 
 
function Photo.Wrap(panel, opts)
	if not IsValid(panel) or panel.m_photo then return panel end

	opts = opts or {}

	local method = opts.method or "Paint"
	local paint = panel[method]
	local model = opts.scene == nil    
	local scene = opts.scene or Photo.ModelScene
	local fallback = opts.fallback or paint
	local live, ready, signature = opts.live, opts.ready, opts.signature

	 
	 
	 
	if opts.waitFade then
		local base = fallback
		fallback = function(self, w, h)
			if fading(self) then return end
			return base(self, w, h)
		end
	end

	local st = { shots = 0, born = clock(), has = false }
	panel.m_photo = st

	panel[method] = function(self, w, h)
		if not photoCvar:GetBool() or st.broken or w < 8 or h < 8 or (live and live(self)) then
			st.moving = true
			return paint(self, w, h)
		end

		local ent = model and self.Entity
		if model and not IsValid(ent) then return paint(self, w, h) end

		if ready and not ready(self) then
			st.waiting = true
			return fallback(self, w, h)
		end

		 
		local a, b, c

		if model then
			a, b, c = ent:GetModel(), ent:GetSkin(), ent:GetMaterial()
		elseif signature then
			a, b, c = signature(self)
		end

		if st.waiting or a ~= st.a or b ~= st.b or c ~= st.c or w ~= st.w or h ~= st.h then
			st.a, st.b, st.c, st.w, st.h = a, b, c, w, h
			st.waiting = nil
			st.born, st.shots, st.has = clock(), 0, false
		end

		 
		if st.moving then
			st.moving = nil
			st.retake = true
		end

		local slot, fresh = slotFor(self, st, sideFor(w, h))
		if not slot then return fallback(self, w, h) end
		if fresh then st.has = false end

		local age = clock() - st.born
		local due = not st.has or st.retake or (st.shots < 2 and age > 0.6) or (st.shots < 3 and age > 2.5)
		local shot = due and takeBudget()

		if not st.has and not shot then return fallback(self, w, h) end

		 
		 
		 
		if model then self.LastPaint = RealTime() end

		if shot then
			if model then self:LayoutEntity(ent) end

			local ok, err = shoot(slot, scene, self, w, h)

			if not ok then
				st.broken = true
				ErrorNoHalt("[mrp_core] photo d'une vue 3D : " .. tostring(err) .. "\n")

				return fallback(self, w, h)
			end

			st.has, st.retake = true, nil
			st.shots = st.shots + 1
		end

		drawPhoto(slot, w, h)
	end

	return panel
end

 
function Photo.Retake(panel)
	local st = IsValid(panel) and panel.m_photo
	if st then st.born, st.shots, st.has = clock(), 0, false end
end


























MRP.Look = MRP.Look or {}

local Look = MRP.Look

local ZEROS = string.rep("0", 32)

 
local function copyOf(ply)
	local sub, parts = {}, {}

	for i = 0, 31 do
		local m = ply:GetSubMaterial(i)

		if m ~= "" then
			sub[i] = m
			parts[#parts + 1] = i .. "=" .. m
		end
	end

	 
	 
	local bodygroups, bg = {}, {}

	for i = 0, ply:GetNumBodyGroups() - 1 do
		bodygroups[i] = ply:GetBodygroup(i)
		bg[#bg + 1] = bodygroups[i]
	end

	local model = ply:GetModel()

	return {
		key = table.concat({ model, ply:GetSkin(), table.concat(bg, ","), table.concat(parts, ",") }, "|"),
		model = model, skin = ply:GetSkin(), bodygroups = bodygroups, sub = sub,
	}
end

 
local function jobModel(teamNr)
	local job = RPExtraTeams and RPExtraTeams[teamNr]
	if not job then return nil end

	local list = istable(job.model) and job.model or { job.model }
	local model = list[1]

	if DarkRP and DarkRP.getPreferredJobModel then
		local preferred = DarkRP.getPreferredJobModel(teamNr)

		if preferred and table.HasValue(list, preferred) then model = preferred end
	end

	return isstring(model) and { key = model, model = model, skin = 0, bodygroups = ZEROS } or nil
end

 
 
 
 
 
function Look.Of(ply, teamNr)
	ply = ply or LocalPlayer()
	if not IsValid(ply) then return nil end

	local look = hook.Run("MRP.Look", ply, teamNr)

	if not istable(look) or not look.model then
		if teamNr and teamNr ~= ply:Team() then
			look = jobModel(teamNr)
		else
			look = copyOf(ply)
		end
	end

	if look and not look.color and ply.GetPlayerColor then look.color = ply:GetPlayerColor() end

	return look
end

 
 
 
function Look.Dress(ent, look)
	if not IsValid(ent) or not istable(look) or not look.model then return false end

	if ent:GetModel() ~= look.model then ent:SetModel(look.model) end

	ent:SetSkin(look.skin or 0)

	 
	if istable(look.bodygroups) then
		ent:SetBodyGroups(ZEROS)
		for i, v in pairs(look.bodygroups) do ent:SetBodygroup(i, v) end
	else
		ent:SetBodyGroups(look.bodygroups or ZEROS)
	end

	for i = 0, 31 do ent:SetSubMaterial(i, look.sub and look.sub[i] or "") end

	if look.apply then look.apply(ent) end

	 
	local color = look.color or Vector(1, 1, 1)

	ent.GetPlayerColor = function() return color end

	return true
end



























local STILL_SIDE, STILL_MAX = 512, 4
local STILL_SETTLE = 2    

Look.Stills = Look.Stills or {}

local function dropStill(st)
	if IsValid(st.ent) then st.ent:Remove() end

	st.ent, st.cam = nil, nil
end

local function stillSlot(key)
	local oldest

	for _, st in ipairs(Look.Stills) do
		if st.key == key then return st end
		if not oldest or st.seen < oldest.seen then oldest = st end
	end

	local st = oldest

	if #Look.Stills < STILL_MAX then
		local name = "mrp_look_still_" .. (#Look.Stills + 1)

		st = {
			rt = GetRenderTargetEx(name, STILL_SIDE, STILL_SIDE, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE,
				bit.bor(2, 256), 0, IMAGE_FORMAT_RGBA8888),
		}
		st.mat = CreateMaterial(name .. "_mat", "UnlitGeneric", {
			["$basetexture"] = st.rt:GetName(), ["$translucent"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1,
		})

		Look.Stills[#Look.Stills + 1] = st
	end

	dropStill(st)
	st.key, st.has, st.shots, st.seen, st.broken, st.done = key, false, 0, clock(), nil, nil

	return st
end

 
 
local function makeStill(st)
	local look, o = st.look, st.opts
	local ent = ClientsideModel(look.model, RENDERGROUP_OPAQUE)
	if not IsValid(ent) then return false end

	ent:SetNoDraw(true)
	ent:SetPos(vector_origin)
	ent:SetAngles(Angle(0, o.yaw or 0, 0))
	Look.Dress(ent, look)

	local seq = o.sequence and ent:LookupSequence(o.sequence)

	if seq and seq >= 0 then ent:ResetSequence(seq) end

	ent:SetCycle(0)
	ent:SetPlaybackRate(0)

	st.ent = ent
	st.settle = FrameNumber() + STILL_SETTLE

	return true
end

 
local function stillCam(st)
	local ent, o = st.ent, st.opts

	ent:SetCycle(0)
	ent:InvalidateBoneCache()
	ent:SetupBones()

	local bone = ent:LookupBone("ValveBiped.Bip01_Head1")
	local head = bone and ent:GetBonePosition(bone) or Vector(0, 0, 60)

	head.z = head.z - (o.drop or 8)

	 
	local yaw = faceYaw(ent) or (o.yaw or 0)
	local eye = head + Angle(0, yaw, 0):Forward() * (o.dist or 62) + Vector(0, 0, 4)

	ent:SetEyeTarget(eye)

	return { eye = eye, ang = (head - eye):Angle() }
end

local function shootStill(st)
	local ent = st.ent

	st.cam = st.cam or stillCam(st)

	 
	local masked = MRP.Draw.InMask and MRP.Draw.InMask()
	if masked then render.SetStencilEnable(false) end

	local clip = DisableClipping(true)

	render.PushRenderTarget(st.rt)
	render.SetWriteDepthToDestAlpha(false)

	local started = false
	local ok, err = pcall(function()
		render.OverrideAlphaWriteEnable(true, true)
		render.Clear(0, 0, 0, 0, true, true)

		cam.Start3D(st.cam.eye, st.cam.ang, st.opts.fov or 30, 0, 0, STILL_SIDE, STILL_SIDE, 5, 4096)
		started = true

		 
		render.SuppressEngineLighting(true)
		render.SetLightingOrigin(ent:GetPos())
		render.ResetModelLighting(0.25, 0.25, 0.27)
		render.SetModelLighting(BOX_TOP, 1, 1, 1)
		render.SetModelLighting(BOX_FRONT, 1.1, 1.1, 1.1)

		ent:SetCycle(0)
		ent:DrawModel()
	end)

	render.SuppressEngineLighting(false)
	if started then cam.End3D() end
	render.OverrideAlphaWriteEnable(false)
	render.SetWriteDepthToDestAlpha(true)
	render.PopRenderTarget()
	DisableClipping(clip)
	if masked then render.SetStencilEnable(true) end

	return ok, err
end

 
 
function Look.DrawStill(look, x, y, w, h, opts)
	if not istable(look) or not look.model then return false end

	opts = opts or {}

	local key = table.concat({ look.key or look.model, opts.sequence or "", opts.yaw or 0,
		opts.fov or 30, opts.dist or 62, opts.drop or 8 }, "|")
	local st = stillSlot(key)

	st.look, st.opts, st.seen = look, opts, clock()

	if not st.done and not st.broken and not IsValid(st.ent) then
		if makeStill(st) then
			st.born = clock()
		else
			st.broken = true
			ErrorNoHalt("[mrp_core] portrait fixe : modele client invalide (" .. tostring(look.model) .. ")\n")
		end
	end

	if IsValid(st.ent) and FrameNumber() >= st.settle then
		local age = clock() - st.born
		local due = st.shots == 0 or (st.shots == 1 and age > 0.6) or (st.shots == 2 and age > 2.5)

		if due and takeBudget() then
			local ok, err = shootStill(st)

			st.shots = st.shots + 1

			if ok then
				st.has = true
			else
				st.broken = true
				ErrorNoHalt("[mrp_core] portrait fixe : " .. tostring(err) .. "\n")
			end

			 
			if st.shots >= 3 or not ok then
				dropStill(st)
				st.done = true
			end
		end
	end

	if not st.has then return false end

	surface.SetDrawColor(255, 255, 255, 255)
	surface.SetMaterial(st.mat)
	surface.DrawTexturedRect(x, y, w, h)

	return true
end

 
 
timer.Create("MRP.Look.Stills", 1, 0, function()
	local now = clock()

	for _, st in ipairs(Look.Stills) do
		if IsValid(st.ent) and now - st.seen > 1 then
			dropStill(st)
			st.has, st.shots = false, 0
		end
	end
end)

