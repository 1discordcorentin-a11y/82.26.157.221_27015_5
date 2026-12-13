-- oink.industries
-- lua source: mw2tfa/atts/shotgun/charlie725/perks/attachment_vm_sh_charlie725_perk_soh.lua
 
 
ATTACHMENT.Base = "att_perk_soh"
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.Animations.Reload = weapon.Animations.Reload_Fast
    weapon.Animations.Reload_Empty = weapon.Animations.Reload_Empty_Fast                
    weapon.Animations.reload_scope = weapon.Animations.reload_scope_fast
    weapon.Animations.reload_empty_scope = weapon.Animations.reload_empty_scope_fast
end
