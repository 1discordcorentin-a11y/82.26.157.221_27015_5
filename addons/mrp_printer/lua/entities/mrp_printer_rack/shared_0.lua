-- oink.industries
-- lua source: addons/mrp_printer/lua/entities/mrp_printer_rack/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Rack d'imprimantes"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE





function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")

	for i = 1, MRP_Printer.RackSlots do
		self:NetworkVar("Entity", i, "Slot" .. i)
	end

	self:NetworkVar("Int", 0, "HP")
	self:NetworkVar("Int", 1, "MaxHP")
end

function ENT:GetSlot(i)
	local fn = self["GetSlot" .. i]
	return fn and fn(self) or NULL
end

 
function ENT:Printers()
	local out = {}

	for i = 1, MRP_Printer.RackSlots do
		local p = self:GetSlot(i)
		if IsValid(p) then out[#out + 1] = { slot = i, ent = p } end
	end

	return out
end









function ENT:EntityDamage()
	return true
end

