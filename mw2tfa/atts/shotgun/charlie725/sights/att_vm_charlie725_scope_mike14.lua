-- oink.industries
-- lua source: mw2tfa/atts/shotgun/charlie725/sights/att_vm_charlie725_scope_mike14.lua
 
 
ATTACHMENT.Base = "att_vm_scope_mike14"

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
        weapon.Animations.Reload = weapon.Animations.reload_scope
        weapon.Animations.Reload_Empty = weapon.Animations.reload_empty_scope
end
