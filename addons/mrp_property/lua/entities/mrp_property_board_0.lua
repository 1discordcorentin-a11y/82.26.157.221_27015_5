-- oink.industries
-- lua source: addons/mrp_property/lua/entities/mrp_property_board.lua









AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Panneau de propriété"
ENT.Author = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.DarkRPCanLockpick = false

 
 
ENT.Model = "models/hunter/plates/plate1x1.mdl"

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "PropertyId")
end

 
 
 
 
 
 
hook.Add("ShouldCollide", "MRP_Property.Board", function(a, b)
	local board, other

	if a:GetClass() == "mrp_property_board" then board, other = a, b
	elseif b:GetClass() == "mrp_property_board" then board, other = b, a
	else return end

	if other:IsPlayer() then return false end
	if other.isDoor and other:isDoor() then return false end
end)

if SERVER then
	function ENT:Initialize()
		self:SetModel(self.Model)
		self:SetCustomCollisionCheck(true)
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetUseType(SIMPLE_USE)
		self:DrawShadow(false)

		local phys = self:GetPhysicsObject()

		if IsValid(phys) then phys:EnableMotion(false) end
	end

	function ENT:Use(activator)
		if not IsValid(activator) or not activator:IsPlayer() then return end
		if not MRP_Property or not MRP_Property.Get then return end

		local prop = MRP_Property.Get(self:GetPropertyId())

		if prop then MRP_Property.OpenFor(activator, prop) end
	end

	 
	function ENT:OnTakeDamage() end

	return
end

function ENT:Initialize()
	self:SetCustomCollisionCheck(true)
end

function ENT:Draw()
	if MRP_Property and MRP_Property.DrawSign then MRP_Property.DrawSign(self) end
end

ENT.DrawTranslucent = ENT.Draw

