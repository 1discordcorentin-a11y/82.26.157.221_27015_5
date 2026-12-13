-- oink.industries
-- lua source: addons/mrp_style/lua/mrp_style/cl_preview.lua















local S = MRP_Style

local PREVIEW = {}

local REST_YAW = 25         

local FOCUS = {
	 
	 
	body = { dist = 175, z = 34 },
	face = { dist = 34, bone = "ValveBiped.Bip01_Head1", up = 2 },
}

function PREVIEW:Init()
	self:SetFOV(30)
	self:SetAnimated(true)
	self:SetCursor("sizewe")

	self.m_yaw = REST_YAW
	self.m_zoom = 1
	self.m_focus = FOCUS.body
	self.m_look = Vector(0, 0, 36)
	self.m_dist = 175
	self.m_state = "idle"
	self.m_try = {}
end

function PREVIEW:CopyPlayer(ply)
	if not IsValid(ply) then return end

	local model = ply:GetModel()
	if not isstring(model) or model == "" then return end

	if self.m_model ~= model then
		self:SetModel(model)
		self.m_model = model

		 
		self.m_seqName, self.m_face, self.m_layer = nil, nil, nil
	end

	local ent = self.Entity
	if not IsValid(ent) then return end

	ent:SetSkin(ply:GetSkin())

	for i = 0, ply:GetNumBodyGroups() - 1 do ent:SetBodygroup(i, ply:GetBodygroup(i)) end
	for i = 0, 31 do
		local sub = ply:GetSubMaterial(i)
		ent:SetSubMaterial(i, sub ~= "" and sub or nil)
	end

	ent:SetMaterial(ply:GetMaterial())

	local col = ply:GetPlayerColor()
	ent.GetPlayerColor = function() return col end
end

 
 
 
 
function PREVIEW:SetShow(state, try)
	self.m_state = state or "idle"
	self.m_try = try or {}
	self.m_focus = state == "face" and FOCUS.face or FOCUS.body
end

function PREVIEW:Item(kind)
	local t = self.m_try[kind]

	if t == false then return nil end
	if t then return t end

	return S.WornItem(LocalPlayer(), kind)
end

function PREVIEW:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	self.m_grab = gui.MouseX()
	self:MouseCapture(true)
end

function PREVIEW:OnMouseReleased()
	self.m_grab = nil
	self:MouseCapture(false)
end

function PREVIEW:OnMouseWheeled(delta)
	self.m_zoom = math.Clamp(self.m_zoom - delta * 0.1, 0.45, 2.4)
	return true
end

 
function PREVIEW:Wanted()
	local ent = self.Entity

	if self.m_state == "run" then
		local item = self:Item("run")

		return (item and item.run) or "run_all_01"
	end

	if self.m_state == "walk" then
		local item = self:Item("walk")

		if item and item.layer then return "walk_all" end

		return (item and item.walk) or "walk_all"
	end

	local item = self:Item("idle")

	local name = item and item.idle or "idle_all_01"

	if ent:LookupSequence(name) < 0 then name = "idle_all_01" end

	return name
end

function PREVIEW:LayoutEntity(ent)
	if self.m_grab then
		local x = gui.MouseX()
		self.m_yaw = self.m_yaw + (x - self.m_grab) / math.max(1, self:GetWide()) * 300
		self.m_grab = x
	end

	ent:SetAngles(Angle(0, self.m_yaw, 0))

	local native = self:Wanted()

	if native ~= self.m_seqName then
		local seq = ent:LookupSequence(native)
		if seq and seq >= 0 then ent:ResetSequence(seq) end

		self.m_seqName = native
	end

	 
	 
	 
	local walking = self.m_state == "walk" or self.m_state == "run"

	ent:SetPoseParameter("move_x", walking and 1 or 0)
	ent:SetPoseParameter("move_y", 0)
	ent:SetPlaybackRate(1)
	self:RunAnimation()

	 
	local shown

	if self.m_state == "walk" then
		shown = self:Item("walk")
	elseif self.m_state ~= "run" then
		shown = self:Item("idle")
	end

	local layer = shown and shown.layer and shown or nil

	if layer ~= self.m_layer then
		S.LayerPreview(ent, layer)
		self.m_layer = layer
	end

	 
	local face = self:Item("face")

	if face ~= self.m_face then
		S.ApplyFace(ent, face, self.m_face)
		self.m_face = face
	elseif face then
		S.ApplyFace(ent, face)
	end

	 
	local f = self.m_focus
	local target = Vector(0, 0, f.z or 36)

	if f.bone then
		local b = ent:LookupBone(f.bone)
		local p = b and ent:GetBonePosition(b)

		if p then target = Vector(0, 0, p.z + (f.up or 0)) end
	end

	local k = math.min(1, FrameTime() * 8)

	self.m_look = LerpVector(k, self.m_look, target)
	self.m_dist = Lerp(k, self.m_dist, f.dist * self.m_zoom)

	self:SetLookAt(self.m_look)
	self:SetCamPos(self.m_look + Vector(self.m_dist, 0, self.m_dist * 0.08))

	ent:SetEyeTarget(self:GetCamPos())
end

function PREVIEW:OnRemove()
	if IsValid(self.Entity) then
		S.LayerPreview(self.Entity, nil)
		self.Entity:Remove()
	end
end

vgui.Register("MRPStylePreview", PREVIEW, "DModelPanel")

