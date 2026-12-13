-- oink.industries
-- lua source: mw2tfa/atts/dmr/kilo98/perks/attachment_vm_sn_kilo98_perk_soh.lua
 
 
ATTACHMENT.Base = "att_perk_soh"

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.Animations.Reload = weapon.Animations.reload_fast
    weapon.Animations.Reload_Empty = weapon.Animations.reload_empty_fast
    weapon.Animations.reload_start_scope = weapon.Animations.reload_start_fast_scope
    weapon.Animations.reload_loop_scope = weapon.Animations.reload_loop_fast_scope
    weapon.Animations.reload_end_scope = weapon.Animations.reload_end_fast_scope
end
