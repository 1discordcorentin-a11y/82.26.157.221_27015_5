-- oink.industries
-- lua source: addons/mrp_printer/lua/entities/mrp_printer_rack/cl_init.lua
include("shared.lua")

function ENT:Draw()
	 
	if MRP_Printer.AnimateRack then MRP_Printer.AnimateRack(self) end

	self:DrawModel()

	if MRP_Printer.DrawRackScreen then MRP_Printer.DrawRackScreen(self) end
end

