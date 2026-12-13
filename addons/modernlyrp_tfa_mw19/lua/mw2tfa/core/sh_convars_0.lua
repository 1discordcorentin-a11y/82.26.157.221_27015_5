-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/core/sh_convars.lua
 
 
 

local SV = {FCVAR_ARCHIVE, FCVAR_REPLICATED}

MW2TFA.CV = MW2TFA.CV or {}
local CV = MW2TFA.CV

CV.PvPDamage = CreateConVar("mw2tfa_sv_pvpdamage", "1", SV, "MW2019 (TFA): player damage multiplier.", 0, 10)
CV.PvEDamage = CreateConVar("mw2tfa_sv_pvedamage", "1", SV, "MW2019 (TFA): NPC/NextBot damage multiplier.", 0, 10)
CV.Recoil = CreateConVar("mw2tfa_sv_recoil", "1", SV, "MW2019 (TFA): recoil multiplier.", 0, 10)
CV.Range = CreateConVar("mw2tfa_sv_range", "1", SV, "MW2019 (TFA): bullet range multiplier.", 0, 10)
CV.FarDamage = CreateConVar("mw2tfa_sv_far_damage", "0.25", SV, "MW2019 (TFA): beyond the MW bullet range, bullets keep going and deal this fraction of the minimum damage (0 = MW behaviour: they vanish).", 0, 1)
CV.Accuracy = CreateConVar("mw2tfa_sv_accuracy", "1", SV, "MW2019 (TFA): accuracy multiplier (higher = tighter).", 0.01, 10)
CV.FullPenetration = CreateConVar("mw2tfa_sv_full_penetration", "1", SV, "MW2019 (TFA): every bullet can penetrate (MW default: every other bullet).", 0, 1)
 
CV.PenMax = CreateConVar("mw2tfa_sv_pen_max", "1", SV, "MW2019 (TFA): most obstacles a bullet can go through, whatever the weapon (0 = none).", 0, 13)
CV.PenHard = CreateConVar("mw2tfa_sv_pen_hard", "0", SV, "MW2019 (TFA): bullets can go through concrete, brick, tile and earth (0 = never).", 0, 1)
CV.Breathing = CreateConVar("mw2tfa_sv_breathing", "1", SV, "MW2019 (TFA): scope breathing sway.", 0, 1)
CV.FirstDraws = CreateConVar("mw2tfa_sv_firstdraws", "1", SV, "MW2019 (TFA): play the first-draw animation.", 0, 1)
CV.TacStance = CreateConVar("mw2tfa_sv_tacstance", "1", SV, "MW2019 (TFA): allow the tactical (canted) stance.", 0, 1)
CV.CustomizationLimit = CreateConVar("mw2tfa_sv_customization_limit", "0", SV, "MW2019 (TFA): max non-cosmetic attachments per weapon (0 = no limit).", 0)
CV.Reverb = CreateConVar("mw2tfa_sv_reverb", "1", SV, "MW2019 (TFA): indoor/outdoor gunfire echo layers.", 0, 1)
 
 
 
CV.FoleyRange = CreateConVar("mw2tfa_sv_foley_range", "900", SV, "MW2019 (TFA): other players hear reload/bolt/handling sounds up to this distance (units, 52 = 1 m; 0 = nobody).", 0, 10000)
CV.FoleyVolume = CreateConVar("mw2tfa_sv_foley_volume", "0.35", SV, "MW2019 (TFA): volume of those sounds right next to the weapon; it fades out up to the range.", 0, 1)
 
 
 
CV.TriggerSimple = CreateConVar("mw2tfa_sv_trigger_simple", "1", SV, "MW2019 (TFA): semi-auto fires on every click as soon as the fire rate allows (a click made too early is kept), with no trigger delay (0 = MW behaviour).", 0, 1)
CV.TriggerMemory = CreateConVar("mw2tfa_sv_trigger_memory", "0.35", SV, "MW2019 (TFA): with the simple trigger, how long (seconds) a click made before the gun can fire is kept.", 0, 1)
CV.TriggerDelayAuto = CreateConVar("mw2tfa_sv_trigger_delay_auto", "1", SV, "MW2019 (TFA): automatic weapons keep their trigger delay (PKM, MG34, ...; 0 = they fire on the press).", 0, 1)
CV.KeepAttachmentsOnDrop = CreateConVar("mw2tfa_sv_darkrp_keepatts", "1", SV, "MW2019 (TFA): keep attachments when a weapon is dropped and picked up again (DarkRP).", 0, 1)

if CLIENT then
	CV.LaserWeaponColor = CreateClientConVar("mw2tfa_cl_laser_weaponcolor", "0", true, false, "MW2019 (TFA): lasers use your weapon colour.", 0, 1)
	CV.VMFov = CreateClientConVar("mw2tfa_cl_vmfov", "1", true, false, "MW2019 (TFA): viewmodel FOV multiplier.", 0.1, 2)
	CV.VMFovADS = CreateClientConVar("mw2tfa_cl_vmfov_ads", "1", true, false, "MW2019 (TFA): viewmodel FOV multiplier while aiming.", 0.1, 2)
	CV.SensitivityADS = CreateClientConVar("mw2tfa_cl_sensitivity_ads", "1", true, true, "MW2019 (TFA): mouse sensitivity multiplier while aiming.", 0.01, 5)
	CV.Debug = CreateClientConVar("mw2tfa_cl_debug", "0", false, false, "MW2019 (TFA): print debug information.", 0, 2)
	 
	CV.ManualRechamber = CreateClientConVar("mw2tfa_cl_manualrechamber", "0", true, true, "MW2019 (TFA): pump / bolt action only while the trigger is released.", 0, 1)
end

