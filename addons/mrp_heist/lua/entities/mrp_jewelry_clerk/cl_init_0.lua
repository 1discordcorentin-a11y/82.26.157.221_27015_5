-- oink.industries
-- lua source: addons/mrp_heist/lua/entities/mrp_jewelry_clerk/cl_init.lua
include("shared.lua")







local J = MRP_Jewelry

local function plateText(ent)
	local mood = ent:GetMood()

	if mood == J.CLERK_AWAY then return nil end
	if mood == J.CLERK_HELD then return "Mains en l'air", "warning" end
	if mood == J.CLERK_HIDE then return "Cachée derrière le comptoir", "danger" end

	 
	local H = MRP_Heist

	if H and H.IsRobberJob and H.IsRobberJob(LocalPlayer()) then
		return "Arme en main, tenez {touche:+use} pour la braquer", "default"
	end

	return "Bijouterie", "default"
end

function ENT:Initialize()
	self.mrpAttached = false
end

function ENT:Think()
	local want = plateText(self) ~= nil

	if want and not self.mrpAttached then
		self.mrpAttached = true

		MRP.World.Attach(self, {
			icon = "sparkle",
			maxDist = 320,
			update = function(plate, ent)
				plate.title = J.Clerk and J.Clerk(ent).Nom or "Bijouterie"
				plate.subtitle, plate.tone = plateText(ent)
			end,
		})
	elseif not want and self.mrpAttached then
		self.mrpAttached = false
		MRP.World.Detach(self)
	end

	self:SetNextClientThink(CurTime() + 0.25)

	return true
end

function ENT:OnRemove()
	MRP.World.Detach(self)
end

function ENT:Draw()
	if self:GetMood() == J.CLERK_AWAY then return end

	self:DrawModel()
end

 
function ENT:DrawTranslucent()
	if self:GetMood() ~= J.CLERK_AWAY then return end
	if not (MRP.Pose and MRP.Pose.IsOpen and MRP.Pose.IsOpen()) then return end

	render.SetBlend(MRP.PoseUI and MRP.PoseUI.GhostAlpha or 0.55)
	self:DrawModel()
	render.SetBlend(1)
end

