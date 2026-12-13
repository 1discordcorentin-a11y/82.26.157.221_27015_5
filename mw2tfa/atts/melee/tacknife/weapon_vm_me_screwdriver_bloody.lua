-- oink.industries
-- lua source: mw2tfa/atts/melee/tacknife/weapon_vm_me_screwdriver_bloody.lua
 
 
ATTACHMENT.Base = "tac_knife_v0"
ATTACHMENT.Name = "Innocence Lost (Bloody)"
ATTACHMENT.Model = Model("models/zeron/weapon_vm_me_screwdriver_bloody.mdl")
 
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
	weapon.PrintName = "Innocence Lost (Bloody)"
end

