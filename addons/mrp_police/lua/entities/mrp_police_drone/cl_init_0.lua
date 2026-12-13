-- oink.industries
-- lua source: addons/mrp_police/lua/entities/mrp_police_drone/cl_init.lua
include("shared.lua")











local MOTOR_SOUND = "vehicles/tank_turret_loop1.wav"
local LED_MAT = Material("sprites/light_glow02_add")
local LED_LOCAL = Vector(-1.6, 0, 3.5)      
local LED_DIST = 700 * 700

 
 
 
local LED_PILOTED = Color(40, 132, 254)

function ENT:Initialize()
	self.Motor = CreateSound(self, MOTOR_SOUND)

	if self.Motor then
		self.Motor:SetSoundLevel(58)
	end
end

function ENT:Think()
	local motor = self.Motor
	if not motor then return end

	local powered = self:GetState() == MRP_Drone.STATE_PILOTED

	if not powered then
		if motor:IsPlaying() then motor:FadeOut(0.3) end
		return
	end

	local speed = self:GetVelocity():Length2D()
	local ratio = math.Clamp(speed / 220, 0, 1)

	if not motor:IsPlaying() then
		motor:PlayEx(0.05, 90)
	end

	 
	 
	motor:ChangePitch(85 + ratio * 70, 0.15)
	motor:ChangeVolume(0.06 + ratio * 0.34, 0.15)
end

function ENT:OnRemove()
	if self.Motor then self.Motor:Stop() end
end

local function isMine(ent)
	return MRP_Drone.GetPiloted(LocalPlayer()) == ent
end

function ENT:Draw(flags)
	if isMine(self) then return end

	self:DrawModel(flags)

	if EyePos():DistToSqr(self:GetPos()) > LED_DIST then return end

	 
	 
	local state = self:GetState()
	local col

	if state == MRP_Drone.STATE_PILOTED then
		col = LED_PILOTED
	elseif state == MRP_Drone.STATE_LOST and CurTime() % 0.8 < 0.4 then
		col = MRP.Color.Danger
	end

	if not col then return end

	render.SetMaterial(LED_MAT)
	render.DrawSprite(self:LocalToWorld(LED_LOCAL), 3, 3, col)
end

