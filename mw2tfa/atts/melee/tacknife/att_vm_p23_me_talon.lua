-- oink.industries
-- lua source: mw2tfa/atts/melee/tacknife/att_vm_p23_me_talon.lua
 
 
ATTACHMENT.Base = "tac_knife_v0"
ATTACHMENT.Name = "Talon Knife"
ATTACHMENT.Model = Model("models/zeron/talon.mdl")
ATTACHMENT.Icon = Material("zeron/weapons/tacknife/icons/cstalon.vmt")
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
	weapon.PrintName = "Talon Knife"
end

