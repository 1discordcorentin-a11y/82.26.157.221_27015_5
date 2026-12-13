-- oink.industries
-- lua source: mw2tfa/atts/mw_base/sights/reticles/att_sight_1x.lua
 
 
ATTACHMENT.Base = "att_sight_reticle"

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.Zoom.ViewModelFovMultiplier = weapon.Zoom.ViewModelFovMultiplier * 0.85
    weapon.Zoom.FovMultiplier = 0.9
end
