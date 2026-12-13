-- oink.industries
-- lua source: mw2tfa/atts/ar/falpha/sights/attachment_vm_ar_falpha_irons.lua
 
 
ATTACHMENT.Base = "att_sight"

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    weapon.ViewModelOffsets.Aim.Angles = Angle(0, 0, 0)
    weapon.ViewModelOffsets.Aim.Pos = Vector(0, 1, 1.55)
end
