-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police/sh_taser.lua











local CLASS = "dsr_taser"
local HOLD = "pistol"

local function habiller(swep)
	if swep.MRPHabille then return end
	swep.MRPHabille = true

	swep.HoldType = HOLD

	local init = swep.Initialize

	function swep:Initialize(...)
		if init then init(self, ...) end
		self:SetHoldType(HOLD)
	end

	local deploy = swep.Deploy

	function swep:Deploy(...)
		self:SetHoldType(HOLD)

		if deploy then return deploy(self, ...) end

		return true
	end

	local think = swep.Think

	function swep:Think(...)
		if self:GetHoldType() ~= HOLD then self:SetHoldType(HOLD) end
		if think then return think(self, ...) end
	end
end

hook.Add("PreRegisterSWEP", "MRP_Police.Taser", function(swep, class)
	if class == CLASS then habiller(swep) end
end)

 
local stored = weapons.GetStored(CLASS)
if stored then habiller(stored) end

