-- oink.industries
-- lua source: mw2tfa/atts/mw_base/sights/optics/att_optic_1point5x.lua
 
 
ATTACHMENT.Base = "att_optic"

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.Zoom.ViewModelFovMultiplier = weapon.Zoom.ViewModelFovMultiplier * 0.65
    weapon.Zoom.FovMultiplier = 0.7
end
