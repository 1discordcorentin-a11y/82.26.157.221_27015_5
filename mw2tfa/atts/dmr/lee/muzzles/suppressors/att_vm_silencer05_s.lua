-- oink.industries
-- lua source: mw2tfa/atts/dmr/lee/muzzles/suppressors/att_vm_silencer05_s.lua
 
 
ATTACHMENT.Base = "att_vm_silencer02"
ATTACHMENT.Model = Model("models/viper/mw/attachments/attachment_vm_silencer_east02.mdl")
ATTACHMENT.Icon = Material("viper/mw/attachments/icons/muzzle/icon_attachment_silencer_east02.vmt")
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

