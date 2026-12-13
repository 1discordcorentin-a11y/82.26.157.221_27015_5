-- oink.industries
-- lua source: addons/vip_appartements/lua/entities/aptinst_terminal/shared.lua











ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Interphone de résidence"
ENT.Category = "Appartements"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH

 
ENT.Model = "models/keypad/wall_keypad.mdl"

function ENT:SetupDataTables()
	self:NetworkVar("Vector", 0, "ZoneCenter")
end

 
 
if CLIENT then
	function ENT:Initialize()
		self:SetModel(self.Model)
		self:AttachPlate()
	end

	 
	 
	function ENT:AttachPlate()
		MRP.World.Attach(self, {
			icon = "home",
			offset = 6,
			maxDist = 220,
			update = function(plate)
				plate.title = AptInst.Cfg.ResidenceName()
				plate.subtitle = "Entrez dans le cercle"
			end,
		})
	end

	function ENT:OnRemove()
		MRP.World.Detach(self)
	end

	function ENT:Draw()
		self:DrawModel()
	end

	 
	 

	function ENT:Think()
		 
		 
		local center = self:GetZoneCenter()
		if center ~= self.AptBoundsCenter then
			self.AptBoundsCenter = center
			local r = 50
			local a, b = self:GetPos(), center
			self:SetRenderBoundsWS(
				Vector(math.min(a.x, b.x) - r, math.min(a.y, b.y) - r, math.min(a.z, b.z) - 4),
				Vector(math.max(a.x, b.x) + r, math.max(a.y, b.y) + r, math.max(a.z, b.z) + 16))
		end
	end

	function ENT:DrawTranslucent()
		if LocalPlayer():GetNW2Int("AptInstID", 0) ~= 0 or not AptInst.Zone then return end
		AptInst.Zone.Draw(self:GetZoneCenter(), AptInst.Cfg.ZoneRadius())
	end
end

