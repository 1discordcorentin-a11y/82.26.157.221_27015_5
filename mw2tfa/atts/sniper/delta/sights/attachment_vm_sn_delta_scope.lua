-- oink.industries
-- lua source: mw2tfa/atts/sniper/delta/sights/attachment_vm_sn_delta_scope.lua
 
 
ATTACHMENT.Base = "att_optic_20x"
ATTACHMENT.Name = "Dragunov Scope"
ATTACHMENT.AttachmentBodygroups ={
    ["tag_rail"] = 0
}
ATTACHMENT.Model = Model("models/viper/mw/attachments/delta/attachment_vm_sn_delta_scope.mdl")
ATTACHMENT.Icon = Material("viper/mw/attachments/icons/delta/icon_attachment_sn_delta_scope.vmt")

ATTACHMENT.Optic = {
    HideModel = Model("models/viper/mw/attachments/delta/attachment_vm_sn_delta_scope_hid.mdl"),
    LensHideMaterial = Material("viper/MW/weapons/delta/weapon_vm_sn_delta_scope_lens.vmt"),
    LensBodygroup = "lens",
    FOV = 7, 
    ParallaxSize = 700,  
    Thermal = false
}

ATTACHMENT.Reticle = {
    Material = Material("viper/shared/reticles/po4x_crosshair_new.vmt"),
    Size = 1900,
    Color = Color(255, 255, 255, 255),
    Attachment = "reticle"
}

