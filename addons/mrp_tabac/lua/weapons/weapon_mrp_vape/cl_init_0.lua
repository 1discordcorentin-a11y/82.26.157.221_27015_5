-- oink.industries
-- lua source: addons/mrp_tabac/lua/weapons/weapon_mrp_vape/cl_init.lua








include("shared.lua")

local T = MRP_Tabac
local V = MRP_Tabac.Vape
local HANDS = "models/interactive_vape/c_vape_hands_v22.mdl"

 
function SWEP:UpdateLocalInhale(lift, active)
	if self:GetOwner() ~= LocalPlayer() then return end

	if not active then
		if self.IVLocalInhale then self:StopSound(V.InhaleSound) end
		self.IVLocalInhale = false
	elseif lift >= V.InhaleContact - 1e-5 and not self.IVLocalInhale then
		self.IVLocalInhale = true
		self:EmitSound(V.InhaleSound, 55, 100, 0.55)
	end
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.2)
end

function SWEP:Reload() end

function SWEP:Think()
	local p = self:GetOwner()
	if p ~= LocalPlayer() then return end

	local active = IsValid(p) and p:Alive() and (p:GetActiveWeapon() == self or self:GetInMouth())
		and self:GetDrawing() and not self:GetInserting()

	 
	if not active or self:GetInMouth() or p:ShouldDrawLocalPlayer() then
		self:UpdateLocalInhale(self:GetInMouth() and 1 or (self:GetMouthLift() or 0), active)
	end
end

function SWEP:Holster()
	if V.MouthBusy(self) then return false end

	self:UpdateLocalInhale(0, false)
	self.IVLift, self.IVButton = 0, 0
	return true
end

function SWEP:OnRemove()
	self:UpdateLocalInhale(0, false)

	for _, key in ipairs({ "IVModel", "IVCart", "IVWorldHands", "IVHands" }) do
		if IsValid(self[key]) then self[key]:Remove() end
	end
end

function SWEP:PreDrawViewModel() return true end
function SWEP:DrawHUD() end

 
 
 
function SWEP:DrawProp(pos, ang, scale, hands, buttonActive, worldPose)
	if not IsValid(self.IVModel) then
		self.IVModel = ClientsideModel(self.WorldModel, RENDERGROUP_BOTH)
		if not IsValid(self.IVModel) then return end
		self.IVModel:SetNoDraw(true)
	end

	local m = self.IVModel
	scale = scale or 1
	if buttonActive == nil then buttonActive = self:GetButtonPressed() end

	local lift, side, carried = V.PodMotion(self)

	m:SetSkin(self:GetSkin())
	m:SetPos(pos)
	m:SetAngles(ang)
	m:SetModelScale(scale, 0)
	m:SetupBones()
	V.DrawModel(m, not carried, self:GetLiquid(), false, buttonActive)

	if not carried then return end

	if not IsValid(self.IVCart) then
		self.IVCart = ClientsideModel("models/interactive_vape/cartridge.mdl", RENDERGROUP_BOTH)
		if not IsValid(self.IVCart) then return end
		self.IVCart:SetNoDraw(true)
	end

	local cart = self.IVCart
	local cp, ca = LocalToWorld(Vector(side * scale, 0, (V.PodBase + lift) * scale), Angle(0, 0, 0), pos, ang)

	if IsValid(hands) then
		local bone = hands:LookupBone("IV.Cartridge")
		local matrix = bone and hands:GetBoneMatrix(bone)

		if matrix then
			cp, ca = matrix:GetTranslation(), matrix:GetAngles()

			if worldPose and hands.IVCartTransform then
				cp, ca = hands.IVCartTransform:GetTranslation(), hands.IVCartTransform:GetAngles()
			elseif worldPose and hands.IVOffsets then
				cp = cp + (hands.IVOffsets.L or Vector(0, 0, 0))
			end
		end
	end

	cart:SetPos(cp)
	cart:SetAngles(ca)
	cart:SetModelScale(scale, 0)
	cart:SetupBones()
	V.DrawModel(cart, true, self:GetLiquid(), true)
end

function SWEP:DrawFirstPerson()
	local a = EyeAngles()
	local p = self:GetOwner()

	self.IVBob = self.IVBob or {}
	local bob = V.StepBob(self.IVBob, p:GetVelocity():Length2D(), p:OnGround(), FrameTime())

	 
	local pos, ang = LocalToWorld(Vector(16.5 + bob.x, -5.4 + bob.y, -5 + bob.z), Angle(bob.pitch, 90 + bob.yaw, bob.roll), EyePos(), a)

	if not IsValid(self.IVHands) then
		self.IVHands = ClientsideModel(HANDS, RENDERGROUP_BOTH)
		if IsValid(self.IVHands) then self.IVHands:SetNoDraw(true) end
	end

	local hands = self.IVHands

	if IsValid(hands) then
		local inserting = self:GetInserting()
		local lifting = self:GetDrawing() and not inserting
		local dt = math.Clamp(FrameTime(), 0, 0.1)

		self.IVButton, self.IVLift = V.HandMotion(self.IVButton or 0, self.IVLift or 0, lifting, dt)

		local mouthLift, attached, handVisible, withdraw = V.MouthState(self)
		if mouthLift then self.IVLift, self.IVButton = mouthLift, 0 end
		if inserting then self.IVLift, self.IVButton = 0, 0 end

		self:UpdateLocalInhale(self:GetInMouth() and 1 or self.IVLift, lifting)

		local name = inserting and "insert" or (self.IVLift > 0 and "raise" or (self.IVButton > 0 and "press" or "idle"))
		local sequence = hands:LookupSequence(name)
		if hands:GetSequence() ~= sequence then hands:ResetSequence(sequence) end

		local cycle

		if inserting then
			cycle = math.Clamp((CurTime() - self:GetInsertAt()) / V.InsertSeconds, 0, 1)
		else
			cycle = name == "press" and self.IVButton or self.IVLift
		end

		hands:SetCycle(cycle)
		hands:SetPlaybackRate(0)

		local hp, ha = LocalToWorld(Vector(bob.x, bob.y, bob.z), Angle(bob.pitch, bob.yaw, bob.roll), EyePos(), a)
		hands:SetPos(hp)
		hands:SetAngles(ha)
		hands:InvalidateBoneCache()
		hands:SetupBones()

		local bone = hands:LookupBone("IV.Device")
		local matrix = bone and hands:GetBoneMatrix(bone)
		if matrix then pos, ang = matrix:GetTranslation(), matrix:GetAngles() end

		local transfer = V.MouthTransferBlend(self)

		if transfer then
			local mp, ma = V.MouthDevicePose(p, true)
			pos, ang = LerpVector(transfer, pos, mp), LerpAngle(transfer, ang, ma)

			if matrix and handVisible ~= false then
				 
				local target = Matrix()
				target:SetTranslation(pos)
				target:SetAngles(ang)

				local root = Matrix()
				root:SetTranslation(hp)
				root:SetAngles(ha)
				root = target * matrix:GetInverse() * root

				if attached then root:SetTranslation(root:GetTranslation() - a:Up() * (8 * (withdraw or 0))) end

				hands:SetPos(root:GetTranslation())
				hands:SetAngles(root:GetAngles())
				hands:InvalidateBoneCache()
				hands:SetupBones()
			end
		end

		if handVisible ~= false then hands:DrawModel() end
	end

	self:DrawProp(pos, ang, 0.85, hands, (self.IVButton or 0) >= 0.85)
end

function SWEP:DrawWorldModel()
	local p = self:GetOwner()

	if not IsValid(p) then
		V.DrawModel(self, true, self:GetLiquid(), false, false)
		return
	end

	if p == LocalPlayer() and not p:ShouldDrawLocalPlayer() then return end

	local _, attached = V.MouthState(self)

	if attached then
		local pos, ang = V.MouthDevicePose(p, false)
		self:DrawProp(pos, ang, V.HandScale, nil, false, true)
		return
	end

	 
	if T.EnMainABord(p, self) then
		V.PrepareAbord(p, self)

		local bone = p:LookupBone("ValveBiped.Bip01_R_Hand")
		local mat = bone and p:GetBoneMatrix(bone)

		if mat then
			local m = V.AbordDevice(mat)
			self:DrawProp(m:GetTranslation(), m:GetAngles(), V.HandScale, nil, self:GetButtonPressed(), true)
		end

		return
	end

	local hands = V.PrepareThirdPerson(p, self)

	if IsValid(hands) then
		local bone = hands:LookupBone("IV.Device")
		local matrix = bone and hands:GetBoneMatrix(bone)

		if matrix then
			local offset = hands.IVOffsets and hands.IVOffsets.R or Vector(0, 0, 0)
			self:DrawProp(matrix:GetTranslation() + offset, matrix:GetAngles(), V.HandScale, hands, self:GetButtonPressed(), true)
			return
		end
	end

	local bone = p:LookupBone("ValveBiped.Bip01_R_Hand")
	local mat = bone and p:GetBoneMatrix(bone)

	if mat then
		local pos, ang = LocalToWorld(Vector(2, 0, -2), Angle(0, 0, 180), mat:GetTranslation(), mat:GetAngles())
		self:DrawProp(pos, ang)
	end
end

 
 
 
 
hook.Remove("HUDPaint", "mrp_tabac.VapeVue")
hook.Add("PostDrawEffects", "mrp_tabac.VapeVue", function()
	if render.GetRenderTarget() then return end  
	local p = LocalPlayer()
	if not IsValid(p) or T.HorsJeu(p) or GetViewEntity() ~= p or p:ShouldDrawLocalPlayer() then return end

	local w = p:GetActiveWeapon()
	local mouthOnly = false

	if not V.IsWeapon(w) then
		w = p:GetNWEntity("mrp_tabac.Vape")
		if not V.IsWeapon(w) then return end

		local _, attached = V.MouthState(w)
		if not attached then return end
		mouthOnly = true
	end

	cam.Start3D(EyePos(), EyeAngles(), V.HandFOV, 0, 0, ScrW(), ScrH(), 0.5, 128)
	render.ClearDepth()
	cam.IgnoreZ(false)

	if mouthOnly then
		local pos, ang = V.MouthDevicePose(p, true)
		w:DrawProp(pos, ang, V.HandScale, nil, false)
	else
		w:DrawFirstPerson()
	end

	cam.End3D()
end)

