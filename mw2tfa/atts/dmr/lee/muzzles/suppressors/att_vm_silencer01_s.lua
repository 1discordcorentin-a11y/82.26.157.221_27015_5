-- oink.industries
-- lua source: mw2tfa/atts/dmr/lee/muzzles/suppressors/att_vm_silencer01_s.lua
 
 
ATTACHMENT.Base = "att_muzzle"
ATTACHMENT.Name = "Lightweight Suppressor"
ATTACHMENT.Model = Model("models/viper/mw/attachments/attachment_vm_silencer_east01.mdl")
ATTACHMENT.Icon = Material("viper/mw/attachments/icons/muzzle/icon_attachment_silencer_east01.vmt")
ATTACHMENT.VElement = {
	Bone = "tag_flash",
	Position = Vector(0, -0.9, 0.28),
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

    weapon.Bullet.DropOffStartRange = weapon.Bullet.DropOffStartRange * 1.02
    weapon.Bullet.EffectiveRange = weapon.Bullet.EffectiveRange * 1.02
    weapon:doSuppressorStats()
end

