-- oink.industries
-- lua source: mw2tfa/atts/dmr/lee/muzzles/muzzlebrake/att_vm_muzzlebrake04_s.lua
 
 
ATTACHMENT.Base = "att_muzzle"
ATTACHMENT.Name = "Muzzle Brake"
ATTACHMENT.Model = Model("models/viper/mw/attachments/attachment_vm_muzzlebrake04.mdl")
ATTACHMENT.Icon = Material("viper/mw/attachments/icons/muzzle/icon_attachment_muzzlebrake04.vmt")
ATTACHMENT.VElement = {
	Bone = "tag_flash",
	Position = Vector(0, -0.6, 0.28),
	Angles = Angle(),
	Offsets = {}
	}
ATTACHMENT.AttachmentBodygroups = {
    ["tag_tip"] = 1,
    ["muzzle"] = 1,
    ["tip"] = 1
}
ATTACHMENT.Bodygroups = {
    ["tag_tip"] = 1,
    ["muzzle"] = 1,
    ["tip"] = 1
}
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)

    weapon.Animations.Ads_Out.Fps = weapon.Animations.Ads_Out.Fps * 0.93
    weapon.Recoil.Horizontal[1] =  weapon.Recoil.Horizontal[1] * 0.94
    weapon.Recoil.Horizontal[2] =  weapon.Recoil.Horizontal[2] * 0.94
    weapon.Recoil.Vertical[1] =  weapon.Recoil.Vertical[1] * 0.94
    weapon.Recoil.Vertical[2] =  weapon.Recoil.Vertical[2] * 0.94
    weapon.Animations.Ads_In.Fps = weapon.Animations.Ads_In.Fps * 0.93
end

