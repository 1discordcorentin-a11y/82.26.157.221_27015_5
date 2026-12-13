-- oink.industries
-- lua source: mw2tfa/atts/dmr/sbeta/perks/attachment_vm_sn_sbeta_perk_bolt.lua
 
 
ATTACHMENT.Base = "att_perk_bolt"

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.Animations.Reload_End_Empty.Fps = weapon.Animations.Reload_End_Empty.Fps * 1.5
end 
