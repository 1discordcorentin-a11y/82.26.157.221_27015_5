-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/entities/mrp_fentanyl_station/cl_init.lua
include("shared.lua")

local F = MRP_Fentanyl

 
local IDLE_THINK = 0.1

function ENT:Initialize()
	if F and F.AttachPlate then F.AttachPlate(self) end
end

local function drawModel(ent)
	ent:DrawModel(ent.mrpFlags)
end












local function draw(self, flags, translucent)
	 
	 
	if not F or not self.GetPrec then return self:DrawModel(flags) end

	if not translucent then
		if F.FitRenderBounds then F.FitRenderBounds(self) end
		if F.AnimateStation then F.AnimateStation(self) end
		if F.DrawDryerTrays then F.DrawDryerTrays(self) end
	end

	 
	self.mrpFlags = flags
	if F.DrawWithFallback then F.DrawWithFallback(self, drawModel) else self:DrawModel(flags) end
	if F.DrawAnimated then F.DrawAnimated(self, flags, translucent) end

	if translucent then
		if F.DrawDisplay then F.DrawDisplay(self) end
		 
		if F.DrawSocketHints then F.DrawSocketHints(self) end
	end
end

function ENT:Draw(flags)
	draw(self, flags, false)
end

function ENT:DrawTranslucent(flags)
	draw(self, flags, true)
end







function ENT:Think()
	local now = CurTime()
	local busy = false

	if F and self.GetPrec then
		if F.TickAnimSounds then busy = F.TickAnimSounds(self) end

		if F.StationFX and now >= (self.mrpFxT or 0) then
			self.mrpFxT = now + IDLE_THINK * 0.95
			F.StationFX(self)
		end
	end

	self:SetNextClientThink(busy and now or now + IDLE_THINK)
	return true
end

 
 
 
 
function ENT:OnRemove(fullUpdate)
	if fullUpdate then return end
	MRP.World.Detach(self)
	if F and F.RemoveFallback then F.RemoveFallback(self) end
	if F and F.StopFX then F.StopFX(self) end
	if F and F.StopAnim then F.StopAnim(self) end
end

