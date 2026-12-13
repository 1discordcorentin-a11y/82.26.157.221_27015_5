-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_weapon.lua




















































MRP = MRP or {}
MRP.Weapon = MRP.Weapon or {}

local Weapon = MRP.Weapon

local WHITE = Color(255, 255, 255, 255)

 
 
 

 
 
 
 
 
 
 
local function boneFrame(ent, name)
	if not isstring(name) or name == "" then return nil end

	local id = ent:LookupBone(name)

	 
	 
	if not id then
		local att = ent:LookupAttachment(name)

		if att and att > 0 then
			local frame = ent:GetAttachment(att)
			if frame then return frame.Pos, frame.Ang end
		end

		return nil
	end

	local matrix = ent:GetBoneMatrix(id)
	if not matrix then return nil end

	return matrix:GetTranslation(), matrix:GetAngles()
end

 
local function placePart(model, element, pos, ang)
	local offset = element.pos

	if offset then
		pos = pos + ang:Forward() * offset.x + ang:Right() * offset.y + ang:Up() * offset.z
	end

	local rot = element.angle

	if rot then
		ang = Angle(ang.p, ang.y, ang.r)
		ang:RotateAroundAxis(ang:Up(), rot.y)
		ang:RotateAroundAxis(ang:Right(), rot.p)
		ang:RotateAroundAxis(ang:Forward(), rot.r)
	end

	model:SetPos(pos)
	model:SetAngles(ang)
end

 
 
 
 
 
 
local function applyGroups(model, groups)
	for i = 0, model:GetNumBodyGroups() - 1 do
		model:SetBodygroup(i, 0)
	end

	for name, value in pairs(groups or {}) do
		local id = model:FindBodygroupByName(name)

		if id and id ~= -1 then model:SetBodygroup(id, value) end
	end
end

 
local function corners(mins, maxs)
	return {
		Vector(mins.x, mins.y, mins.z), Vector(maxs.x, mins.y, mins.z),
		Vector(mins.x, maxs.y, mins.z), Vector(maxs.x, maxs.y, mins.z),
		Vector(mins.x, mins.y, maxs.z), Vector(maxs.x, mins.y, maxs.z),
		Vector(mins.x, maxs.y, maxs.z), Vector(maxs.x, maxs.y, maxs.z),
	}
end

 
local function turnedBox(mins, maxs, ang)
	local lo, hi

	for _, corner in ipairs(corners(mins, maxs)) do
		local at = LocalToWorld(corner, angle_zero, vector_origin, ang)

		if not lo then
			lo, hi = Vector(at), Vector(at)
		else
			lo.x, lo.y, lo.z = math.min(lo.x, at.x), math.min(lo.y, at.y), math.min(lo.z, at.z)
			hi.x, hi.y, hi.z = math.max(hi.x, at.x), math.max(hi.y, at.y), math.max(hi.z, at.z)
		end
	end

	return lo, hi
end





















local DRESSE = Vector(0, 1, 0):AngleEx(Vector(1, 0, 0))

 
local function sharesBone(child, parent)
	for b = 0, child:GetBoneCount() - 1 do
		local name = child:GetBoneName(b)

		if isstring(name) and name ~= "" and name ~= "__INVALIDBONE__"
			and parent:LookupBone(name) then
			return true
		end
	end

	return false
end



















local function mwUtils()
	local U = MW2TFA and MW2TFA.Utils

	if U and U.ModelBones and U.ModelSpaceMatrix and U.IsDetachedBone and U.BoneMatrixForPart then return U end

	return nil
end

 
 
 
 
local function needsManual(U, model, carrier)
	local own = U.ModelBones(model:GetModel())
	local rootName = own and own[0] and own[0].name
	if not rootName then return false end

	local id = carrier:LookupBone(rootName)
	if not id then return false end

	if carrier:GetBoneName(id) == "__INVALIDBONE__" then return true end

	local bones = U.ModelBones(carrier:GetModel())
	local i = bones and bones.byName[rootName]

	return i ~= nil and U.IsDetachedBone(bones, i)
end

 
 
 
local function placeManual(U, part)
	local man = part.manual
	local model = part.model
	local bones = U.ModelBones(model:GetModel())
	if not bones or not IsValid(man.ent) then return false end

	local function try(i)
		local bone = bones[i]
		if not bone then return false end

		local m = U.BoneMatrixForPart(man.ent, bone.name, man.donor)
		local ms = m and U.ModelSpaceMatrix(bones, i)
		if not ms then return false end

		local o = m * ms:GetInverseTR()

		model:SetPos(o:GetTranslation())
		model:SetAngles(o:GetAngles())
		man.idx = i

		return true
	end

	if man.idx and try(man.idx) then return true end

	for i = 0, 255 do
		if not bones[i] then break end
		if try(i) then return true end
	end

	return false
end



















local STUDIO_AMBIENT_MIN = 0.10    
local STUDIO_AMBIENT_MAX = 0.55    
local STUDIO_KEY  = 1.35           
local STUDIO_FILL = 0.45           

 
 
 
 
 
local function studioLights(tint)
	local eye = EyeAngles()
	local fwd, right, up = eye:Forward(), eye:Right(), eye:Up()

	local key = fwd - up * 0.55 + right * 0.35
	local fill = fwd * 0.4 - right - up * 0.25

	key:Normalize()
	fill:Normalize()

	tint = tint or Vector(1, 1, 1)

	return {
		{ type = MATERIAL_LIGHT_DIRECTIONAL, color = tint * STUDIO_KEY, dir = key },
		{ type = MATERIAL_LIGHT_DIRECTIONAL, color = tint * STUDIO_FILL, dir = fill },
	}
end

 
 
 

local DISPLAY = {}
DISPLAY.__index = DISPLAY

 
 
 
 
 
 








local function skinDef(att)
	local atts = TFA and TFA.Attachments and TFA.Attachments.Atts
	local def = isstring(att) and atts and atts[att]
	if not istable(def) then return nil end
	if istable(def.Skin) then return def end

	 
	 
	local mw = def.MWClass and MW2TFA and MW2TFA.Atts and MW2TFA.Atts[def.MWClass]

	return (istable(mw) and istable(mw.Skin)) and mw or nil
end

local function normMat(m)
	return string.lower(string.Replace(m, "\\", "/"))
end

 
local function skinList(skin, ent)
	local key = skin.key .. "|" .. tostring(ent:GetModel())

	if ent.mrpSkinKey ~= key then
		local list = {}

		for i, m in ipairs(ent:GetMaterials()) do
			local r = skin.map[normMat(m)]
			if r then list[#list + 1] = { i - 1, Material(r) } end
		end

		ent.mrpSkinKey, ent.mrpSkinList = key, list
	end

	return ent.mrpSkinList
end

function Weapon.Display(class)
	local info = Weapon.Info(class)
	if not info or info.model == "" then return nil end

	local root = ClientsideModel(info.model, RENDERGROUP_OPAQUE)
	if not IsValid(root) then return nil end

	 
	 
	root:SetNoDraw(true)

	local self = setmetatable({
		class = class,
		info = info,
		root = root,
		parts = {},
		atts = {},
		pos = Vector(),
		ang = Angle(),
		scale = 1,
	}, DISPLAY)

	if info.mw then
		local mins, maxs = root:GetModelBounds()

		if mins and maxs then
			local size = maxs - mins

			if size.z > size.x and size.z > size.y then self.fix = DRESSE end
		end

		 
		 
		local stored = weapons.GetStored(class)
		local vm = stored and stored.ViewModel

		if isstring(vm) and vm ~= "" then self.donor = vm end
	end

	self:SetAttachments({})

	return self
end

 
function DISPLAY:GetName()
	return self.info.name
end

 
 
 
function DISPLAY:SetSkin(att)
	local def = skinDef(att)

	if not def then
		self.skin = nil
		return
	end

	local map = {}
	for k, v in pairs(def.Skin) do map[normMat(k)] = v end

	self.skin = { key = att, map = map }
end

 
function DISPLAY:DrawModelOf(ent)
	local list = self.skin and skinList(self.skin, ent)

	if list and #list > 0 then
		for _, o in ipairs(list) do render.MaterialOverrideByIndex(o[1], o[2]) end
		ent:DrawModel()
		render.MaterialOverrideByIndex()
	else
		ent:DrawModel()
	end
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
function DISPLAY:Size()
	local mins, maxs = self:Bounds()

	if not mins then return 0 end

	return (maxs - mins):Length()
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
function DISPLAY:Bounds()
	if self.fullMin then return self.fullMin, self.fullMax end
	if self.boundsMin then return self.boundsMin, self.boundsMax end

	local root = self.root
	if not IsValid(root) then return nil end

	local mins, maxs = root:GetModelBounds()

	if not mins or not maxs or (maxs - mins):Length() < 1 then
		mins, maxs = root:GetRenderBounds()
	end

	if not mins or not maxs or (maxs - mins):Length() < 1 then return nil end

	 
	 
	if self.fix then mins, maxs = turnedBox(mins, maxs, self.fix) end

	self.boundsMin, self.boundsMax = mins, maxs

	return mins, maxs
end

 
function DISPLAY:RootAngles()
	if not self.fix then return self.ang end

	local _, ang = LocalToWorld(vector_origin, self.fix, vector_origin, self.ang)

	return ang
end

 
 
 
 
 
 
 
 
function DISPLAY:SetAttachments(atts)
	local skin = nil
	for _, a in ipairs(istable(atts) and atts or {}) do
		if skinDef(a) then skin = a end
	end
	self:SetSkin(skin)

	atts = istable(atts) and atts or {}
	self.atts = atts

	local _, elements, state = Weapon.Elements(self.class, atts)

	self.studio = state and state.studio or false

	 
	 
	if state and state.bodygroups and IsValid(self.root) then
		applyGroups(self.root, state.bodygroups)
	end

	local keep = {}

	for _, element in ipairs(elements) do
		local part = self.parts[element.name]

		if part and IsValid(part.model) and part.model:GetModel() == element.model then
			part.element = element
		else
			if part and IsValid(part.model) then part.model:Remove() end

			local model = ClientsideModel(element.model, RENDERGROUP_OPAQUE)

			if IsValid(model) then
				model:SetNoDraw(true)

				 
				 
				 
				if not element.bonemerge and element.size then
					model:SetModelScale(element.size.x or 1, 0)
				end

				if isnumber(element.skin) then model:SetSkin(element.skin) end

				if istable(element.bodygroup) then
					for id, value in pairs(element.bodygroup) do
						if isnumber(id) and isnumber(value) then
							model:SetBodygroup(id, value)
						end
					end
				end

				part = { model = model, element = element }
				self.parts[element.name] = part
			else
				part = nil
			end
		end

		if part then keep[element.name] = true end
	end

	 
	 
	 
	for name, part in pairs(self.parts) do
		if not keep[name] then
			if IsValid(part.model) then part.model:Remove() end
			self.parts[name] = nil
		end
	end

	







	for _, part in pairs(self.parts) do
		local mw = part.element.mw

		if mw and IsValid(part.model) then
			applyGroups(part.model, mw.groups)

			if mw.lens then
				local id = part.model:FindBodygroupByName(mw.lens)

				if id and id ~= -1 then part.model:SetBodygroup(id, 1) end
			end
		end
	end

	 
	self.linked = false
	self.linkTries = 0
	self.measureLeft = 4
	self.tightFailed = nil
	self.order = nil

	return self
end

 
 
 
 
 
 
 
 
 
function DISPLAY:Link()
	self.linked = true
	self.order = nil

	for _, part in pairs(self.parts) do
		if part.element.mw and IsValid(part.model) then part.model:SetupBones() end
	end

	for _, part in pairs(self.parts) do
		local mw = part.element.mw

		if mw and IsValid(part.model) then
			 
			 
			local anchor = part.model:GetBoneName(0)

			if isstring(anchor) and anchor ~= "" and anchor ~= "__INVALIDBONE__" then
				part.anchor = anchor
			else
				 
				 
				self.linkTries = (self.linkTries or 0) + 1

				if self.linkTries < 60 then self.linked = false end
			end

			part.parent = nil

			for _, name in ipairs(mw.parents or {}) do
				local target = self.parts[name]

				if target and IsValid(target.model) and sharesBone(part.model, target.model) then
					part.parent = name

					break
				end
			end
		end
	end

	 
	 
	local U = mwUtils()

	for _, part in pairs(self.parts) do
		part.manual = nil

		if U and part.element.mw and part.element.bonemerge and IsValid(part.model) and not part.noManual then
			local target = part.parent and self.parts[part.parent]
			local carrier = (target and IsValid(target.model)) and target.model or self.root

			if IsValid(carrier) and needsManual(U, part.model, carrier) then
				part.manual = { ent = carrier, donor = carrier == self.root and self.donor or nil }
			end
		end
	end
end

 
function DISPLAY:GetAttachments()
	return self.atts
end

 
 
 
function DISPLAY:SetTransform(pos, ang, scale)
	if pos then self.pos = pos end
	if ang then self.ang = ang end

	if scale and scale ~= self.scale then
		self.scale = scale
		if IsValid(self.root) then self.root:SetModelScale(scale, 0) end
	end

	return self
end

 
 
 
 
 
 
function DISPLAY:Draw()
	if not IsValid(self.root) then return end

	if not self.studio then
		self:DrawParts()
	else
		




		local light = render.GetLightColor(self.pos)

		render.SuppressEngineLighting(true)
		render.ResetModelLighting(
			math.Clamp(light.x, STUDIO_AMBIENT_MIN, STUDIO_AMBIENT_MAX),
			math.Clamp(light.y, STUDIO_AMBIENT_MIN, STUDIO_AMBIENT_MAX),
			math.Clamp(light.z, STUDIO_AMBIENT_MIN, STUDIO_AMBIENT_MAX))
		render.SetLocalModelLights(studioLights())

		local ok, err = pcall(self.DrawParts, self)

		render.SetLocalModelLights()
		render.SuppressEngineLighting(false)

		 
		 
		if not ok and not self.failed then
			self.failed = true

			ErrorNoHalt("[mrp_core] vitrine d'arme " .. tostring(self.class) .. " : " .. tostring(err) .. "\n")
		end
	end

	 
	 
	 
	if (self.measureLeft or 0) > 0 then
		self.measureLeft = self.measureLeft - 1

		self:Measure()
		self.tightMin, self.tightMax = self:MeasureTight()
	elseif not self.tightMin and not self.tightFailed then
		self.tightMin, self.tightMax = self:MeasureTight()
		self.tightFailed = self.tightMin == nil
	end
end

 
 
 
function DISPLAY:DrawParts(rootOnly)
	local root = self.root

	root:SetPos(self.pos)
	root:SetAngles(self:RootAngles())
	root:SetupBones()
	self:DrawModelOf(root)

	if rootOnly then return end

	if not self.linked then self:Link() end

	 
	 
	local hl = self.highlight

	if hl and hl.until_ and RealTime() > hl.until_ then
		self.highlight = nil
		hl = nil
	end

	 
	 
	local glowing

	





	local order = self.order

	if not order then
		order = {}

		for _, part in pairs(self.parts) do
			if not part.parent then order[#order + 1] = part end
		end

		for _, part in pairs(self.parts) do
			if part.parent then order[#order + 1] = part end
		end

		self.order = order
	end

	for _, part in ipairs(order) do
		local model = part.model
		local element = part.element

		if IsValid(model) then
			local drawable = true

			if element.bonemerge and part.manual then
				 
				if IsValid(model:GetParent()) then model:SetParent(NULL) end
				if model:IsEffectActive(EF_BONEMERGE) then model:RemoveEffects(EF_BONEMERGE) end

				local U = mwUtils()

				if not U or not placeManual(U, part) then
					 
					 
					part.manual = nil
					part.noManual = true
				end
			end

			if element.bonemerge and not part.manual then
				













				local pos, ang = boneFrame(root, element.bone)

				if pos then
					model:SetPos(pos)
					model:SetAngles(ang)
				end

				 
				 
				 
				 
				local parent = self:ParentFor(element)

				if IsValid(parent) and model:GetParent() ~= parent then
					model:SetParent(parent)
				end

				if not model:IsEffectActive(EF_BONEMERGE) then
					model:AddEffects(EF_BONEMERGE)

					 
					 
					 
					model:AddEffects(EF_BONEMERGE_FASTCULL)
					model:SetMoveType(MOVETYPE_NONE)
					model:SetLocalPos(vector_origin)
					model:SetLocalAngles(angle_zero)
				end
			elseif not element.bonemerge then
				local pos, ang = boneFrame(root, element.bone)

				 
				 
				local U = element.mw and mwUtils()
				local m = U and U.BoneMatrixForPart(root, element.bone, self.donor)

				if m then pos, ang = m:GetTranslation(), m:GetAngles() end

				 
				 
				 
				if not pos then
					drawable = false
				elseif element.mw then
					 
					 
					local wpos, wang = LocalToWorld(element.mw.pos or vector_origin,
						element.mw.ang or angle_zero, pos, ang)

					model:SetPos(wpos)
					model:SetAngles(wang)
				else
					placePart(model, element, pos, ang)
				end
			end

			if drawable then
				if hl and hl.names[element.name] then
					glowing = glowing or {}
					glowing[#glowing + 1] = part
				else
					self:PaintPart(part)
				end
			end
		end
	end

	if not glowing then return end

	








	 
	local t = 0.45 + 0.55 * math.abs(math.sin(RealTime() * 4))

	local lit = {}

	for _, part in ipairs(glowing) do lit[part] = true end

	for _, part in ipairs(glowing) do
		self:PaintPart(part, t)

		local current = part

		while current and current.element.bonemerge do
			local carrier = self:ParentFor(current.element)
			local owner = nil

			if IsValid(carrier) and carrier ~= root then
				for _, other in pairs(self.parts) do
					if other.model == carrier then owner = other break end
				end
			end

			if owner then self:PaintPart(owner, lit[owner] and t or nil) end

			current = owner
		end

		if part.element.bonemerge then self:DrawModelOf(root) end
	end
end

 
 
 
 
 
 
 
 
function DISPLAY:PaintPart(part, t)
	local model = part.model
	local color = part.element.color

	if t then
		local hl = self.highlight.color

		render.SetColorModulation(
			1 + (hl.r / 255 - 1) * t * 0.9,
			(color and color.g / 255 or 1) * (1 - t * 0.75),
			(color and color.b / 255 or 1) * (1 - t * 0.75))
		render.SetBlend(1)

		if self.studio then
			render.SetLocalModelLights(studioLights(Vector(1 + t, 1 - t * 0.75, 1 - t * 0.75)))
		end
	elseif istable(color) then
		render.SetColorModulation(color.r / 255, color.g / 255, color.b / 255)
		render.SetBlend((color.a or 255) / 255)
	end

	model:SetupBones()
	self:DrawModelOf(model)

	if t or istable(color) then
		render.SetColorModulation(1, 1, 1)
		render.SetBlend(1)

		if t and self.studio then render.SetLocalModelLights(studioLights()) end
	end
end

 
 
 
 
 
 
 
function DISPLAY:ParentFor(element)
	 
	 
	if element.mw then
		local part = self.parts[element.name]
		local target = part and part.parent and self.parts[part.parent]

		if target and IsValid(target.model) then return target.model end

		return self.root
	end

	local rel = element.rel

	if isstring(rel) and rel ~= "" then
		local target = self.parts[rel]

		if target and IsValid(target.model)
			and target.element.bone and target.element.bone ~= "oof" then
			return target.model
		end
	end

	return self.root
end

 
 
 

 
 
 
 
 
 
 
 
 
 
 
function DISPLAY:SetHighlight(names, color, life)
	if not istable(names) or #names == 0 then
		self.highlight = nil

		return self
	end

	local set = {}

	for _, name in ipairs(names) do set[name] = true end

	self.highlight = {
		names = set,
		color = color or Color(255, 80, 80),
		until_ = life and (RealTime() + life) or nil,
	}

	return self
end

 
function DISPLAY:ClearHighlight()
	self.highlight = nil

	return self
end

















function DISPLAY:PartPos(name)
	local part = self.parts[name]
	if not part or not IsValid(self.root) then return nil end

	












	local bone = part.element.bone or part.anchor
	local pos = boneFrame(self.root, bone)

	 
	 
	if not pos and part.element.mw then
		local parent = self:ParentFor(part.element)

		if IsValid(parent) and parent ~= self.root then pos = boneFrame(parent, bone) end
	end

	 
	 
	 
	if not pos and part.element.bonemerge and IsValid(part.model) then
		local p = part.model:GetPos()

		if p ~= vector_origin then pos = p end
	end

	if not pos then return nil end

	 
	 
	 
	if pos:DistToSqr(self.pos) > 160 * 160 then return nil end

	return pos
end

 
function DISPLAY:PartsCenter(names)
	local sum, n = Vector(), 0

	for _, name in ipairs(istable(names) and names or {}) do
		local pos = self:PartPos(name)

		if pos then
			sum = sum + pos
			n = n + 1
		end
	end

	if n == 0 then return nil end

	return sum / n
end

 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
function DISPLAY:Measure()
	if not self.studio then
		self.fullMin, self.fullMax = nil, nil

		return
	end

	 
	self.fullMin, self.fullMax = nil, nil

	local mins, maxs = self:Bounds()

	if not mins or not maxs then return end

	mins, maxs = Vector(mins), Vector(maxs)

	for _, part in pairs(self.parts) do
		local model = part.model
		local matrix = IsValid(model) and model:GetBoneMatrix(0)
		local pmins, pmaxs

		if matrix then pmins, pmaxs = model:GetModelBounds() end

		if pmins and pmaxs then
			local origin, angles = matrix:GetTranslation(), matrix:GetAngles()

			for _, corner in ipairs(corners(pmins, pmaxs)) do
				local world = LocalToWorld(corner, angle_zero, origin, angles)
				local at = WorldToLocal(world, angle_zero, self.pos, self.ang)

				 
				 
				if at:LengthSqr() < 200 * 200 then
					mins.x, mins.y, mins.z = math.min(mins.x, at.x), math.min(mins.y, at.y), math.min(mins.z, at.z)
					maxs.x, maxs.y, maxs.z = math.max(maxs.x, at.x), math.max(maxs.y, at.y), math.max(maxs.z, at.z)
				end
			end
		end
	end

	self.fullMin, self.fullMax = mins, maxs
end

















local boneCache = {}

local function boneBoxes(model)
	local cached = boneCache[model]
	if cached ~= nil then return cached or nil end

	local ok, meshes, binds = pcall(util.GetModelMeshes, model, 0, 0)
	local boxes, any = {}, false

	for _, m in ipairs(ok and meshes or {}) do
		for _, v in ipairs(m.verticies or m.triangles or {}) do
			local w = v.weights and v.weights[1]
			local bone = w and w.bone or 0
			local bind = binds and binds[bone] and binds[bone].matrix
			local p = bind and (bind * v.pos) or v.pos

			if p then
				local box = boxes[bone]

				if not box then
					boxes[bone] = { Vector(p), Vector(p) }
					any = true
				else
					local lo, hi = box[1], box[2]

					lo.x, lo.y, lo.z = math.min(lo.x, p.x), math.min(lo.y, p.y), math.min(lo.z, p.z)
					hi.x, hi.y, hi.z = math.max(hi.x, p.x), math.max(hi.y, p.y), math.max(hi.z, p.z)
				end
			end
		end
	end

	boneCache[model] = any and boxes or false

	return any and boxes or nil
end

 
 
 
 
 
function DISPLAY:MeasureTight()
	local lo, hi

	local function add(ent)
		if not IsValid(ent) then return end

		local boxes = boneBoxes(ent:GetModel())
		if not boxes then return end

		for bone, box in pairs(boxes) do
			local matrix = ent:GetBoneMatrix(bone)

			if matrix then
				for _, corner in ipairs(corners(box[1], box[2])) do
					local at = WorldToLocal(matrix * corner, angle_zero, self.pos, self.ang)

					 
					if at:LengthSqr() < 200 * 200 then
						if not lo then
							lo, hi = Vector(at), Vector(at)
						else
							lo.x, lo.y, lo.z = math.min(lo.x, at.x), math.min(lo.y, at.y), math.min(lo.z, at.z)
							hi.x, hi.y, hi.z = math.max(hi.x, at.x), math.max(hi.y, at.y), math.max(hi.z, at.z)
						end
					end
				end
			end
		end
	end

	add(self.root)

	if self.studio then
		for _, part in pairs(self.parts) do add(part.model) end
	end

	if not lo or (hi - lo):Length() < 1 then return nil end

	return lo, hi
end

 
 
 
 
function DISPLAY:TightBounds()
	if self.tightMin then return self.tightMin, self.tightMax end

	return self:Bounds()
end

 
function DISPLAY:Remove()
	if IsValid(self.root) then self.root:Remove() end

	for name, part in pairs(self.parts) do
		if IsValid(part.model) then part.model:Remove() end
		self.parts[name] = nil
	end

	self.root = nil
end

 
 
 
 
 
function MRP.Weapon.DrawLit(display)
	render.SuppressEngineLighting(true)
	render.ResetModelLighting(0.55, 0.55, 0.6)
	render.SetModelLighting(BOX_TOP, 1, 1, 1)
	render.SetModelLighting(BOX_FRONT, 0.85, 0.85, 0.9)

	pcall(display.Draw, display)

	render.SuppressEngineLighting(false)
end

