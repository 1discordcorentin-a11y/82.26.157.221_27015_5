-- oink.industries
-- lua source: mw2tfa/atts/dmr/romeo700/sights/attachment_vm_sn_romeo700_irons.lua
 
 
ATTACHMENT.Base = "att_sight"

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    
    weapon.ViewModelOffsets.Aim.Pos = Vector(0, 3, 0)
end

