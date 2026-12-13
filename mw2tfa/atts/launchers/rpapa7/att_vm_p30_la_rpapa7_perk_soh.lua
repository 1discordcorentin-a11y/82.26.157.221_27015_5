-- oink.industries
-- lua source: mw2tfa/atts/launchers/rpapa7/att_vm_p30_la_rpapa7_perk_soh.lua
 
 
ATTACHMENT.Base = "att_perk_soh"
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
     
    weapon.Animations.Reload = weapon.Animations.Reload_Fast or weapon.Animations.Reload_Empty_Fast
    weapon.Animations.Reload_Empty = weapon.Animations.Reload_Empty_Fast
end

