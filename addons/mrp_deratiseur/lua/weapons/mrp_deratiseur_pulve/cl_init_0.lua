-- oink.industries
-- lua source: addons/mrp_deratiseur/lua/weapons/mrp_deratiseur_pulve/cl_init.lua
include("shared.lua")

local B = MRP_Deratiseur

















 
local VM_POS, VM_ANG = Vector(0.1, 0.15, 0.935), Angle(90, 90, 0)
 
 
local VM_UP, VM_LEFT = 2.5, 1.5
 
local HAND_POS, HAND_ANG = Vector(4.436, -1.897, -1.02), Angle(-4.63, -4.84, 171.02)
 
local TRIGGER_PULL = 13

function SWEP:GetViewModelPosition(pos, ang)
	if not self.MRPHiddenVM then return pos, ang end
	return pos + ang:Up() * VM_UP - ang:Right() * VM_LEFT, ang
end

function SWEP:MRPSprayObject()
	local mdl = self.MRPSpray
	if IsValid(mdl) then return mdl end
	if not self.MRPSprayModel then return end

	mdl = ClientsideModel(self.MRPSprayModel, RENDERGROUP_OPAQUE)
	if not IsValid(mdl) then return end

	mdl:SetNoDraw(true)
	self.MRPSpray = mdl
	self.MRPTriggerBone = mdl:LookupBone("gachette")
	self.MRPBuseAtt = mdl:LookupAttachment("buse")
	return mdl
end

 
function SWEP:MRPDrawSpray(mdl, pos, ang)
	mdl:SetPos(pos)
	mdl:SetAngles(ang)

	local b = self.MRPTriggerBone
	if b and b >= 0 then
		self.MRPPull = math.Approach(self.MRPPull or 0, self:IsSpraying() and 1 or 0, FrameTime() * 9)
		mdl:ManipulateBoneAngles(b, Angle(TRIGGER_PULL * self.MRPPull, 0, 0))
	end

	mdl:SetupBones()
	mdl:DrawModel()

	local id = self.MRPBuseAtt
	local a = id and id > 0 and mdl:GetAttachment(id)
	return a and a.Pos
end

 
 
function SWEP:PreDrawViewModel()
	if self.MRPHiddenVM then render.SetBlend(0) end
end

function SWEP:ViewModelDrawn(vm)
	render.SetBlend(1)
	if not self.MRPHiddenVM then return end

	local bone = vm:LookupBone(B.HandsViewModel.bone)
	local m = bone and vm:GetBoneMatrix(bone)
	local mdl = self:MRPSprayObject()
	if not (m and mdl) then return end

	local pos, ang = LocalToWorld(VM_POS, VM_ANG, m:GetTranslation(), m:GetAngles())
	local buse = self:MRPDrawSpray(mdl, pos, ang)

	 
	if buse then self.MRPBuseView = WorldToLocal(buse, angle_zero, EyePos(), EyeAngles()) end
end

function SWEP:PostDrawViewModel()
	render.SetBlend(1)
end

function SWEP:DrawWorldModel()
	local owner = self:GetOwner()
	local mdl = IsValid(owner) and self:MRPSprayObject()

	if not mdl then
		self:DrawModel()
		return
	end

	local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
	local m = bone and owner:GetBoneMatrix(bone)
	if not m then return end

	local pos, ang = LocalToWorld(HAND_POS, HAND_ANG, m:GetTranslation(), m:GetAngles())
	self.MRPBuseWorld = self:MRPDrawSpray(mdl, pos, ang)
	self.MRPBuseWorldAt = CurTime()
end






local MAT = "particle/particle_smokegrenade"

local function reduced()
	local cv = GetConVar("mrp_fx_reduit")
	return cv and cv:GetBool()
end

 
local function mistColor()
	local c = MRP and MRP.Color and (MRP.Color.Poison or MRP.Color.Success) or color_white
	return c.r, c.g, c.b
end

function SWEP:MRPMistOrigin(ply)
	local aim, ang = ply:GetAimVector(), ply:EyeAngles()

	if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then
		local l = self.MRPBuseView
		if l then
			 
			 
			local fw = ply:GetFOV()
			if not fw or fw <= 0 then fw = 90 end
			local k = math.tan(math.rad(fw / 2)) / math.tan(math.rad(self.ViewModelFOV / 2))
			return ply:EyePos() + ang:Forward() * l.x - ang:Right() * (l.y * k) + ang:Up() * (l.z * k)
		end
		return ply:EyePos() + aim * 30 + ang:Right() * 8.6 + ang:Up() * 5.9
	end

	if self.MRPBuseWorld and CurTime() - (self.MRPBuseWorldAt or 0) < 0.25 then return self.MRPBuseWorld end
	return ply:EyePos() + aim * 20
end

function SWEP:ClientThink()
	if not self:IsSpraying() then return end
	if (self.mrpNextPuff or 0) > CurTime() then return end
	self.mrpNextPuff = CurTime() + (reduced() and 0.09 or 0.035)

	local ply = self:GetOwner()
	if not IsValid(ply) then return end

	local aim = ply:GetAimVector()
	local origin = self:MRPMistOrigin(ply)

	self.mrpEmitter = self.mrpEmitter or ParticleEmitter(origin)
	if not self.mrpEmitter then return end

	local range = (B and B.Num and B.Num("spray_range") or 260)
	local r, g, b = mistColor()

	local p = self.mrpEmitter:Add(MAT, origin)
	if not p then return end

	p:SetVelocity(aim * range * math.Rand(1.1, 1.6) + VectorRand() * 30)
	p:SetAirResistance(140)
	p:SetDieTime(math.Rand(0.6, 0.9))
	p:SetStartAlpha(110)
	p:SetEndAlpha(0)
	p:SetStartSize(2)
	p:SetEndSize(math.Rand(18, 28))
	p:SetRoll(math.Rand(0, 360))
	p:SetRollDelta(math.Rand(-1, 1))
	p:SetColor(r, g, b)
	p:SetGravity(Vector(0, 0, -20))
	p:SetCollide(true)
end

local function finish(self)
	if self.mrpEmitter then
		self.mrpEmitter:Finish()
		self.mrpEmitter = nil
	end
end

function SWEP:OnRemove()
	finish(self)
	if IsValid(self.MRPSpray) then self.MRPSpray:Remove() end
end

function SWEP:Holster()
	finish(self)
	return true
end

