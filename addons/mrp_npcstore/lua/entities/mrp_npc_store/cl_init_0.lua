-- oink.industries
-- lua source: addons/mrp_npcstore/lua/entities/mrp_npc_store/cl_init.lua
include("shared.lua")













 
 
function ENT:SyncPlate(held)
	if not MRP.World then return end

	if held == self.mrpHeld then return end

	self.mrpHeld = held

	if held then
		MRP.World.Detach(self)
	else
		MRP.World.Attach(self, {
			icon = "food",
			update = function(plate, ent) ent:UpdatePlate(plate) end,
		})
	end
end

function ENT:Initialize()
	self:SyncPlate(self:GetNW2Bool("mrp_npcstore_held", false))

	self:SetNW2VarProxy("mrp_npcstore_held", function(ent, _, _, new)
		if IsValid(ent) and ent.SyncPlate then ent:SyncPlate(new == true) end
	end)
end

function ENT:Think()
	 
	self:SyncPlate(self:GetNW2Bool("mrp_npcstore_held", false))
end

function ENT:OnRemove()
	if MRP.World then MRP.World.Detach(self) end
end

 
function ENT:UpdatePlate(plate)
	local title = self:GetStoreTitle()

	plate.title = title ~= "" and title or "Épicerie"

	local state = self:GetStoreState()

	if state == self.STATE_ROBBED then
		plate.tone = "danger"
		plate.subtitle = "Braquage en cours"
		plate.progress = self:StateFraction()
		plate.progressLabel = MRP.Clock(self:StateRemaining())
	elseif state == self.STATE_CLOSED then
		plate.tone = "warning"
		plate.subtitle = "Rouvre dans " .. MRP.Clock(self:StateRemaining())
		plate.progress = nil
		plate.progressLabel = nil
	elseif not self:IsOpenHours() then
		 
		 
		 
		 
		local opens = self:OpensAtLabel()

		plate.tone = "warning"
		plate.subtitle = opens and ("Fermé, ouvre à " .. opens) or "Fermé"
		plate.progress = nil
		plate.progressLabel = nil
	else
		plate.tone = "default"
		plate.subtitle = nil
		plate.progress = nil
		plate.progressLabel = nil
	end
end

function ENT:Draw()
	self:DrawModel()
end

