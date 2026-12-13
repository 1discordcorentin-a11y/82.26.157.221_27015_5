-- oink.industries
-- lua source: addons/mrp_bucheron/lua/entities/mrp_bucheron_scie/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Scie de tête"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.MRPBucheronKind = "mill"








function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "On")
	self:NetworkVar("Bool", 1, "Busy")
	self:NetworkVar("Int", 0, "Mode")
	self:NetworkVar("Int", 1, "Queue")
	self:NetworkVar("Int", 2, "Buffer")
	self:NetworkVar("Int", 3, "BufferProduct")
	self:NetworkVar("Float", 0, "Fuel")
	self:NetworkVar("Float", 1, "ProcStart")
	self:NetworkVar("Float", 2, "ProcEnd")
	self:NetworkVar("Float", 3, "CurQuality")
	self:NetworkVar("Entity", 0, "Output")
end

 
 
function ENT:Frame()
	local spec = MRP_Bucheron and MRP_Bucheron.MillSpecs and MRP_Bucheron.MillSpecs[self:GetModel()]
	if spec then
		local lat = Vector(spec.axis.y ~= 0 and 1 or 0, spec.axis.x ~= 0 and 1 or 0, 0) * spec.lateral
		return spec.axis, spec.half, lat + Vector(0, 0, spec.table), spec.side
	end

	local mins, maxs = self:OBBMins(), self:OBBMaxs()
	local center = (mins + maxs) * 0.5
	local axis, half, side

	if maxs.x - mins.x >= maxs.y - mins.y then
		axis, half, side = Vector(1, 0, 0), (maxs.x - mins.x) * 0.5, (maxs.y - mins.y) * 0.5
	else
		axis, half, side = Vector(0, 1, 0), (maxs.y - mins.y) * 0.5, (maxs.x - mins.x) * 0.5
	end

	return axis, half, Vector(center.x, center.y, maxs.z), side
end

 
function ENT:ExitPos()
	local axis, half, top = self:Frame()
	return self:LocalToWorld(Vector(top.x, top.y, 0) + axis * (half + 40) + Vector(0, 0, self:OBBMins().z))
end

