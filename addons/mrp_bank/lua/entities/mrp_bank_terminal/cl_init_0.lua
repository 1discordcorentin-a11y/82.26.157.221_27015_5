-- oink.industries
-- lua source: addons/mrp_bank/lua/entities/mrp_bank_terminal/cl_init.lua
include("shared.lua")

function ENT:Draw(flags)
	self:DrawModel(flags)

	if MRP_Bank and MRP_Bank.DrawTerminal then MRP_Bank.DrawTerminal(self) end
end

function ENT:DrawTranslucent(flags)
	if MRP_Bank and MRP_Bank.DrawTerminalHolo then MRP_Bank.DrawTerminalHolo(self) end
end

