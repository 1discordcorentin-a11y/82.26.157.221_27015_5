-- oink.industries
-- lua source: addons/vip_appartements/lua/entities/aptinst_shell.lua
AddCSLuaFile()






ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Appartement (instance)"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Style")
	self:NetworkVar("String", 1, "OwnerID")    
	self:NetworkVar("String", 2, "OwnerName")
	self:NetworkVar("Int", 0, "InstanceID")
	self:NetworkVar("Bool", 0, "Night")        
end

function ENT:CanTool() return false end
function ENT:CanProperty() return false end

function ENT:BuildPhysics()
	local style = self:GetStyle()
	if self.PhysStyle == style or style == "" then return end
	local convexes = AptInst.GetCollision(style)
	if not convexes or #convexes == 0 then return end
	self.PhysStyle = style

	self:PhysicsInitMultiConvex(convexes)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_NONE)
	self:EnableCustomCollisions(true)
	local phys = self:GetPhysicsObject()
	if IsValid(phys) then
		phys:EnableMotion(false)
		phys:SetMass(50000)
	end
	local mins, maxs = AptInst.GetBounds(style)
	self:SetCollisionBounds(mins, maxs)
	if CLIENT then self:SetRenderBounds(mins, maxs) end
end

function ENT:Initialize()
	self:SetModel("models/hunter/blocks/cube025x025x025.mdl")
	self:DrawShadow(false)
	self:AddEFlags(EFL_FORCE_CHECK_TRANSMIT)
	if SERVER then self:BuildPhysics() end
end

function ENT:Think()
	 
	if CLIENT and self.PhysStyle ~= self:GetStyle() then
		self:BuildPhysics()
	end
	if SERVER then
		self:NextThink(CurTime() + 1)
		return true
	end
end

 
function ENT:ToLocal(pos)
	return pos - self:GetPos()
end

function ENT:ContainsPoint(pos, pad)
	local mins, maxs = AptInst.GetBounds(self:GetStyle())
	pad = pad or 0
	local lp = pos - self:GetPos()
	return lp.x >= mins.x - pad and lp.y >= mins.y - pad and lp.z >= mins.z - pad
		and lp.x <= maxs.x + pad and lp.y <= maxs.y + pad and lp.z <= maxs.z + pad
end

if SERVER then
	function ENT:UpdateTransmitState()
		return TRANSMIT_ALWAYS
	end
else
	function ENT:Draw()
		 
	end
end

