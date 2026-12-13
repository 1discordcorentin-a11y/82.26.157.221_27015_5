-- oink.industries
-- lua source: mw2tfa/atts/lmg/kilo121/perks/attachment_vm_lm_kilo121_perk_soh.lua
 
 
ATTACHMENT.Base = "att_perk_soh"

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.Animations.Reload = weapon.Animations.Reload_fast
    weapon.Animations.Reload_Empty = weapon.Animations.Reload_empty_fast                
end
