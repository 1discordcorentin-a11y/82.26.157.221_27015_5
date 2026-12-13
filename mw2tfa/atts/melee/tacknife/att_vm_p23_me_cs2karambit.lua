-- oink.industries
-- lua source: mw2tfa/atts/melee/tacknife/att_vm_p23_me_cs2karambit.lua
 
 
ATTACHMENT.Base = "tac_knife_v0"
ATTACHMENT.Name = "CS2 Karambit"
ATTACHMENT.Model = Model("models/zeron/cs2karambit.mdl")
ATTACHMENT.Icon = Material("zeron/weapons/tacknife/icons/cskarambit.vmt")
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
	weapon.PrintName = "Karambit (CS2)"
end

