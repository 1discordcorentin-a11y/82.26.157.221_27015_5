-- oink.industries
-- lua source: mw2tfa/atts/dmr/kilo98/perks/attachment_vm_sn_kilo98_perk_bolt.lua
 
 
ATTACHMENT.Base = "att_perk_bolt"

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.Animations.rechamber_scope.Fps = weapon.Animations.rechamber_scope.Fps * 1.5
     
    weapon.Animations.reload_end_scope.Fps = weapon.Animations.reload_end_scope.Fps * 1.5
     
    weapon.Animations.reload_end_fast_scope.Fps = weapon.Animations.reload_end_fast_scope.Fps * 1.5
end 
