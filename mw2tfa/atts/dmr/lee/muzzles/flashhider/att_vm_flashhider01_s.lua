-- oink.industries
-- lua source: mw2tfa/atts/dmr/lee/muzzles/flashhider/att_vm_flashhider01_s.lua
 
 
ATTACHMENT.Base = "att_muzzle"
ATTACHMENT.Name = "Flash Guard"
ATTACHMENT.Model = Model("models/viper/mw/attachments/attachment_vm_flashhider01.mdl")
ATTACHMENT.Icon = Material("viper/mw/attachments/icons/muzzle/icon_attachment_flashhider01.vmt")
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
    weapon.ParticleEffects.MuzzleFlash = "AC_muzzle_pistol_suppressed"
end

