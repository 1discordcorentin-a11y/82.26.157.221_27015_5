-- oink.industries
-- lua source: mw2tfa/atts/sniper/hdromeo/perks/attachment_vm_sn_hdromeo_perk_bolt.lua
 
 
ATTACHMENT.Base = "att_perk_bolt"

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.Animations.Rechamber.Fps = weapon.Animations.Rechamber.Fps * 1.1
end
