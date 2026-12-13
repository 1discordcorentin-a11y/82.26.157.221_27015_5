-- oink.industries
-- lua source: mw2tfa/atts/pistol/mike9/grips/attachment_vm_pi_mike9_pstlgrpcust.lua
 
 
ATTACHMENT.Base = "att_pistolgrip"
ATTACHMENT.Name = "XRK Pro Grip"
ATTACHMENT.Model = Model("models/viper/mw/attachments/attachment_vm_pi_mike9_pstlgrpcust.mdl")
ATTACHMENT.Icon = Material("viper/mw/attachments/icons/mike9/icon_attachment_pi_mike9_pstlgrpcust.vmt")

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.Animations.Ads_Out.Fps = weapon.Animations.Ads_Out.Fps * 0.95
    weapon.Animations.Ads_In.Fps = weapon.Animations.Ads_In.Fps * 0.95
    weapon.Recoil.AdsMultiplier = weapon.Recoil.AdsMultiplier * 0.9
end
