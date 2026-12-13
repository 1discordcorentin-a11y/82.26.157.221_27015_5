-- oink.industries
-- lua source: mw2tfa/atts/pistol/golf21/sights/att_vm_pi_golf21_minireddot02.lua
 
 
ATTACHMENT.Base = "att_vm_minireddot02"
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    
    weapon.ViewModelOffsets.Aim.Pos = weapon.ViewModelOffsets.Aim.Pos + Vector(0, 0, -0.45)
end
