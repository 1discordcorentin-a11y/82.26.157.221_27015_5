-- oink.industries
-- lua source: mw2tfa/atts/ar/scharlie/perks/attachment_vm_ar_scharlie_perk_soh.lua
 
 
ATTACHMENT.Base = "att_perk_soh"
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.Animations.Reload = weapon.Animations.Reload_Fast
    weapon.Animations.Reload_Empty = weapon.Animations.Reload_Empty_Fast                
    weapon.Animations.Reload_XmagLrg = weapon.Animations.Reload_XmagLrg_Fast
    weapon.Animations.Reload_Empty_XmagLrg = weapon.Animations.Reload_Empty_XmagLrg_Fast
    weapon.Animations.Reload_Xmag = weapon.Animations.Reload_Xmag_Fast
    weapon.Animations.Reload_Empty_Xmag = weapon.Animations.Reload_Empty_Xmag_Fast
    weapon.Animations.Reload_DMR = weapon.Animations.Reload_DMR_Fast
    weapon.Animations.Reload_Empty_DMR = weapon.Animations.Reload_Empty_DMR_Fast
end
