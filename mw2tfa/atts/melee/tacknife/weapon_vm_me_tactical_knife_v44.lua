-- oink.industries
-- lua source: mw2tfa/atts/melee/tacknife/weapon_vm_me_tactical_knife_v44.lua
 
 
ATTACHMENT.Base = "tac_knife_v0"
ATTACHMENT.Name = "Prisoner 627"
ATTACHMENT.Model = Model("models/zeron/weapon_vm_me_tactical_knife_v44.mdl")
ATTACHMENT.Icon = Material("zeron/weapons/tacknife/icons/icon_weapon_me_tactical_knife_v44.vmt")
local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)
	weapon.PrintName = "Prisoner 627"
end

