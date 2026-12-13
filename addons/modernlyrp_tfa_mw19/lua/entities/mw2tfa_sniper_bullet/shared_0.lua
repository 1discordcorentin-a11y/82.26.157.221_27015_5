-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/entities/mw2tfa_sniper_bullet/shared.lua
 
 
ENT.Base = "mw2tfa_bullet"
ENT.Type = "anim"

ENT.Spawnable = false
ENT.AdminOnly = false

game.AddParticles("particles/mw19_attachments.pcf")
PrecacheParticleSystem("bullet_sniper_smoke")
PrecacheParticleSystem("bullet_sniper_tracer")

