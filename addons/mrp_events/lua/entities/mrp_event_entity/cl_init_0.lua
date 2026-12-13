-- oink.industries
-- lua source: addons/mrp_events/lua/entities/mrp_event_entity/cl_init.lua
include("shared.lua")
















function ENT:Initialize()
	MRP.World.Attach(self, {
		icon = "star",
		maxDist = MRP_Events.MarkerRange(),
		update = function(plate, ent) ent:UpdatePlate(plate) end,
	})
end

function ENT:OnRemove()
	if MRP.World then MRP.World.Detach(self) end
end

function ENT:UpdatePlate(plate)
	local title = self:GetPlateTitle()

	plate.title = title ~= "" and title or "Événement"
	plate.icon = self:GetPlateIcon() ~= "" and self:GetPlateIcon() or "star"
	plate.tone = MRP_Events.ToneName(self:GetTone())

	local sub = self:GetPlateSub()

	if IsValid(self:GetSearcher()) then
		local mine = self:GetSearcher() == LocalPlayer()

		plate.subtitle = mine and "Fouille en cours" or
			("Fouillé par " .. self:GetSearcher():Nick())
		plate.progress = self:SearchFraction()
		plate.progressLabel = nil

		return
	end

	if self:GetCanBreak() and self:GetLife() < self:GetMaxLife() then
		plate.tone = "warning"
		plate.subtitle = sub ~= "" and sub or nil
		plate.progress = self:LifeFraction()
		plate.progressLabel = self:GetLife() .. " PV"

		return
	end

	local left = self:Remaining()

	 
	 
	 
	if left and left <= 20 then
		plate.tone = "danger"
		plate.subtitle = sub ~= "" and sub or nil
		plate.progress = nil
		plate.progressLabel = nil
		plate.subtitle = ("Disparaît dans %d s"):format(math.ceil(left))

		return
	end

	plate.subtitle = sub ~= "" and sub or nil
	plate.progress = nil
	plate.progressLabel = nil
end

function ENT:Draw()
	self:DrawModel()
end

