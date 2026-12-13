-- oink.industries
-- lua source: addons/mrp_hangar/lua/entities/mrp_hangar_presse/cl_init.lua
include("shared.lua")

















local SPEED = 0.8 * 4.3    
local BILL = 4.3
local NEAR = 1500          
local DIR = -1             
local ROT = {
	cyl1 = { 4.0, 1 }, cyl2 = { 4.0, -1 }, cyl3 = { 4.0, 1 }, volant = { 4.0, 1 },
	enc1 = { 1.5, -1 }, enc2 = { 1.5, -1 }, enc3 = { 1.8, 1 }, enc4 = { 1.25, -1 }, enc5 = { 1.5, 1 },
	transfert = { 3.4, 1 }, renvoi1 = { 1.4, 1 }, renvoi2 = { 1.4, 1 },
	froid1 = { 1.9, 1 }, froid2 = { 1.9, 1 }, froid3 = { 1.9, 1 }, bobine = { 11.0, 1 },
}
local LOOPS = {
	["models/modernlyrp/hangar/v2/presse1.mdl"] = { "modernlyrp/hangar/presse1_loop_01.wav", 66 },
	["models/modernlyrp/hangar/v2/presse2.mdl"] = { "modernlyrp/hangar/presse2_loop_01.wav", 70 },
	["models/modernlyrp/hangar/v2/presse3.mdl"] = { "modernlyrp/hangar/presse3_loop_01.wav", 74 },
}

 
local rigs = {}
local function rig(ent)
	local mdl = ent:GetModel()
	if rigs[mdl] then return rigs[mdl] end
	local r = { turn = {} }
	ent:SetupBones()
	for i = 0, ent:GetBoneCount() - 1 do
		local name = ent:GetBoneName(i) or ""
		local key = string.gsub(name, "^%a_", "")
		if ROT[key] then
			r.turn[#r.turn + 1] = { i, ROT[key][1], ROT[key][2] }
		elseif key == "succion" then
			r.suck = i
		end
	end
	rigs[mdl] = r
	return r
end

function ENT:Think()
	local on = self:GetRunning()
	local loop = LOOPS[self:GetModel()]

	 
	if self.MRPWas ~= nil and self.MRPWas ~= on then
		self:EmitSound(on and "modernlyrp/hangar/demarrage_01.ogg" or "modernlyrp/hangar/arret_01.ogg", 70, 100, 0.8)
	end
	self.MRPWas = on

	if on and loop and not self.MRPLoop then
		self.MRPLoop = CreateSound(self, loop[1])
		self.MRPLoop:SetSoundLevel(loop[2])
		 
		self.MRPLoop:PlayEx(0, 100)
		self.MRPLoop:ChangeVolume(0.7, 2.2)
	elseif not on and self.MRPLoop then
		self.MRPLoop:FadeOut(1.2)
		self.MRPLoop = nil
	end

	self:SetNextClientThink(CurTime() + 0.2)
	return true
end

function ENT:OnRemove()
	if self.MRPLoop then self.MRPLoop:Stop() end
end

 
local function animate(ent)
	local r = rig(ent)
	ent.MRPRun = (ent.MRPRun or 0) + SPEED * FrameTime()
	local run = ent.MRPRun
	for _, b in ipairs(r.turn) do
		ent:ManipulateBoneAngles(b[1], Angle(math.deg(run / b[2]) * b[3] * DIR % 360, 0, 0))
	end
	if r.suck then
		 
		local k = 0.5 - 0.5 * math.cos(run / BILL * math.pi * 2)
		ent:ManipulateBonePosition(r.suck, Vector(0, 0, -1.1 * k))
	end
end

 
 
ENT.PreviewAnimate = animate

function ENT:Draw()
	if self:GetRunning() and EyePos():DistToSqr(self:GetPos()) < NEAR * NEAR then
		animate(self)
	end
	self:DrawModel()
end

