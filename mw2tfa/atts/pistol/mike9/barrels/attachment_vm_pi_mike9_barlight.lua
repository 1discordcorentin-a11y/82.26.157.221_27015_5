-- oink.industries
-- lua source: mw2tfa/atts/pistol/mike9/barrels/attachment_vm_pi_mike9_barlight.lua
 
 
ATTACHMENT.Base = "att_barrel"
ATTACHMENT.Name = "Mk1 Competition"
ATTACHMENT.Model = Model("models/viper/mw/attachments/attachment_vm_pi_mike9_barlight.mdl")
ATTACHMENT.Icon = Material("viper/mw/attachments/icons/mike9/icon_attachment_pi_mike9_barlight.vmt")
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
    weapon.Cone.Hip = weapon.Cone.Hip * 0.85
    if weapon.Cone.TacStance then
        weapon.Cone.TacStance = weapon.Cone.TacStance * 0.85
    end
    weapon.Animations.Ads_In.Fps = weapon.Animations.Ads_In.Fps * 0.9
    weapon.Animations.Ads_Out.Fps = weapon.Animations.Ads_Out.Fps * 0.9
end
