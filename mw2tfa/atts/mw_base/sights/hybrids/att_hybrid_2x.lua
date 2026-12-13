-- oink.industries
-- lua source: mw2tfa/atts/mw_base/sights/hybrids/att_hybrid_2x.lua
 
 
ATTACHMENT.Base = "att_hybrid"

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.Animations.Ads_In.Fps = weapon.Animations.Ads_In.Fps * 0.97
    weapon.Animations.Ads_Out.Fps = weapon.Animations.Ads_Out.Fps * 0.97
    weapon.Zoom.ViewModelFovMultiplier = weapon.Zoom.ViewModelFovMultiplier * 0.5
    weapon.Zoom.FovMultiplier = 0.6
end
