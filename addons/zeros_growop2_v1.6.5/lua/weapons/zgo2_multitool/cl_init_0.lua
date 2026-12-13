-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/weapons/zgo2_multitool/cl_init.lua





include("shared.lua")
SWEP.Slot = 1
SWEP.SlotPos = 2
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function SWEP:PrimaryAttack()
	zgo2.Multitool.SecondaryAttack(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function SWEP:SecondaryAttack()
	zgo2.Multitool.SecondaryAttack(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function SWEP:Holster(swep)
	zgo2.Multitool.Holster(self)
end

