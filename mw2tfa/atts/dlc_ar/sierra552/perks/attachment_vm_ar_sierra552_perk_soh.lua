-- oink.industries
-- lua source: mw2tfa/atts/dlc_ar/sierra552/perks/attachment_vm_ar_sierra552_perk_soh.lua
 
 
ATTACHMENT.Base = "att_perk_soh"
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.Animations.Reload = weapon.Animations.Reload_Fast
    weapon.Animations.Reload_Empty = weapon.Animations.Reload_Empty_Fast                
    weapon.Animations.Reload_Xmag = weapon.Animations.Reload_Xmag_Fast
    weapon.Animations.Reload_Empty_Xmag = weapon.Animations.Reload_Empty_Xmag_Fast
    weapon.Animations.reload_mmag = weapon.Animations.reload_mmag_fast
    weapon.Animations.reload_empty_mmag = weapon.Animations.reload_empty_mmag_fast
end
