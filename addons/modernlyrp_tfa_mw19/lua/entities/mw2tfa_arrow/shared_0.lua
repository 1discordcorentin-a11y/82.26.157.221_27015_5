-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/entities/mw2tfa_arrow/shared.lua
 
 
 
 
ENT.Base = "base_entity"
ENT.Type = "anim"

ENT.Spawnable = false
ENT.AdminOnly = false

 
ENT.Models = {
	mg_arrow = "models/viper/mw/attachments/crossbow/attachment_vm_sn_crossbow_mag.mdl",
	mg_arrow_bone = "models/viper/mw/attachments/crossbow/attachment_vm_sn_crossbow_magskull.mdl"
}

game.AddParticles("particles/mw19_attachments.pcf")
PrecacheParticleSystem("arrow_trail")

sound.Add({
	name = "MW19_Crossbow.Hit",
	channel = CHAN_BODY,
	volume = 1,
	level = 85,
	pitch = {95, 105},
	sound = {"viper/shared/bullet_small_crossbow_bolt_swt_01.ogg", "viper/shared/bullet_small_crossbow_bolt_swt_02.ogg", "viper/shared/bullet_small_crossbow_bolt_swt_03.ogg"}
})

sound.Add({
	name = "MW19_Crossbow.HitBody",
	channel = CHAN_BODY,
	volume = 1,
	level = 85,
	pitch = {95, 105},
	sound = {"viper/shared/bullet_flesh_plr_head_01.ogg", "viper/shared/bullet_flesh_plr_head_02.ogg", "viper/shared/bullet_flesh_plr_head_03.ogg"}
})

sound.Add({
	name = "MW19_Crossbow.Bone",
	channel = CHAN_BODY,
	volume = 1,
	level = 80,
	pitch = {95, 105},
	sound = {"@viper/shared/bone.ogg"}
})

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Nailed")
	self:NetworkVar("Bool", 1, "Whistle")
end

