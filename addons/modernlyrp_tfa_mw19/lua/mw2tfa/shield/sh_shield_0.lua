-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/shield/sh_shield.lua
 
 
 
 
 
 

MW2TFA.Shield = MW2TFA.Shield or {}
local S = MW2TFA.Shield

S.Model = "models/modernlyrp/shields/bouclier_swat.mdl"

 
S.Mins = Vector(-0.9, -11.9, -23.9)
S.Maxs = Vector(3.1, 11.9, 12.3)

 
function S.DrawModelAt(m, pos, ang, flags)
	m:SetPos(pos)
	m:SetAngles(ang)
	m:SetupBones()
	m:DrawModel(flags)
end

S.Sounds = {
	Draw = "MW2TFA_Shield.Draw",
	Holster = "MW2TFA_Shield.Holster",
	AimIn = "MW2TFA_Shield.AimIn",
	AimOut = "MW2TFA_Shield.AimOut",
	BashHit = "MW2TFA_Shield.BashHit",
	BashMiss = "MW2TFA_Shield.BashMiss",
	BashBody = "MW2TFA_Shield.BashBody",
	Impact = "MW2TFA_Shield.Impact",
}

sound.Add({name = S.Sounds.Draw, channel = CHAN_ITEM, volume = 0.8, level = 65, pitch = {97, 103}, sound = "modernlyrp/shields/sortie.ogg"})
sound.Add({name = S.Sounds.Holster, channel = CHAN_ITEM, volume = 0.8, level = 65, pitch = {97, 103}, sound = "modernlyrp/shields/rangement.ogg"})
sound.Add({name = S.Sounds.AimIn, channel = CHAN_AUTO, volume = 0.55, level = 60, pitch = {98, 102}, sound = "modernlyrp/shields/visee_entree.ogg"})
sound.Add({name = S.Sounds.AimOut, channel = CHAN_AUTO, volume = 0.5, level = 60, pitch = {98, 102}, sound = "modernlyrp/shields/visee_sortie.ogg"})
sound.Add({name = S.Sounds.BashHit, channel = CHAN_AUTO, volume = 1, level = 75, pitch = {95, 105}, sound = "modernlyrp/shields/coup_impact.ogg"})
 
sound.Add({name = S.Sounds.BashBody, channel = CHAN_BODY, volume = 1, level = 80, pitch = {88, 98}, sound = {
	"physics/body/body_medium_impact_hard1.wav",
	"physics/body/body_medium_impact_hard2.wav",
	"physics/body/body_medium_impact_hard3.wav",
	"physics/body/body_medium_impact_hard4.wav",
	"physics/body/body_medium_impact_hard5.wav",
	"physics/body/body_medium_impact_hard6.wav"
}})
sound.Add({name = S.Sounds.BashMiss, channel = CHAN_AUTO, volume = 0.8, level = 65, pitch = {95, 105}, sound = "modernlyrp/shields/coup_vide.ogg"})
sound.Add({name = S.Sounds.Impact, channel = CHAN_AUTO, volume = 0.9, level = 80, pitch = {92, 108}, sound = {
	"physics/metal/metal_solid_impact_bullet1.wav",
	"physics/metal/metal_solid_impact_bullet2.wav",
	"physics/metal/metal_solid_impact_bullet3.wav",
	"physics/metal/metal_solid_impact_bullet4.wav"
}})

 
 
 

local SV = {FCVAR_ARCHIVE, FCVAR_REPLICATED}

S.CV = S.CV or {}
local CV = S.CV

CV.BashDamage = CreateConVar("mw2tfa_shield_bash_damage", "20", SV, "Bouclier : dégâts d'un coup de bouclier.", 0, 500)
CV.BashCooldown = CreateConVar("mw2tfa_shield_bash_cooldown", "1.1", SV, "Bouclier : secondes entre deux coups de bouclier.", 0.2, 30)
CV.BashPush = CreateConVar("mw2tfa_shield_bash_push", "320", SV, "Bouclier : force de recul infligée par un coup de bouclier.", 0, 2000)
CV.ExplosionScale = CreateConVar("mw2tfa_shield_explosion_scale", "0.35", SV, "Bouclier : part des dégâts d'explosion qui traverse le bouclier (0 = tout arrêté).", 0, 1)
CV.WalkSpeed = CreateConVar("mw2tfa_shield_walk_mult", "0.9", SV, "Bouclier : multiplicateur de vitesse de marche, bouclier en main.", 0.1, 1)
CV.RunSpeed = CreateConVar("mw2tfa_shield_run_mult", "0.8", SV, "Bouclier : multiplicateur de vitesse de course, bouclier en main.", 0.1, 1)
CV.AimSpeed = CreateConVar("mw2tfa_shield_aim_mult", "0.75", SV, "Bouclier : multiplicateur de vitesse en visée.", 0.1, 1)
CV.SniperPierce = CreateConVar("mw2tfa_shield_sniper_pierce", "1", SV, "Bouclier : les balles des fusils de précision et de tireur d'élite (AX50, Dragunov, HDR, Barrett, Kar98k, EBR-14, SKS) le traversent (0 = arrêtées).", 0, 1)
CV.Back = CreateConVar("mw2tfa_shield_back", "1", SV, "Bouclier : porté dans le dos (et protège le dos) quand une autre arme est en main.", 0, 1)
CV.BashShake = CreateConVar("mw2tfa_shield_bash_shake", "16", SV, "Bouclier : force de la secousse d'écran chez la personne frappée (0 = aucune).", 0, 30)
CV.ReloadTime = CreateConVar("mw2tfa_shield_reload_time", "1.5", SV, "Bouclier : multiplicateur de durée du rechargement (rechargement à une main ; prise en compte au prochain équipement).", 1, 4)

 
 
 
 

S.Poses = {
	 
	 
	idle = {pos = Vector(15, 0, -6.5), ang = Angle(0, 0, 0)},
	 
	 
	aim = {pos = Vector(14.4, -2.7, -19.3), ang = Angle(0, -10, 62)},
	crouchIdle = {pos = Vector(15, 0, -6.5), ang = Angle(0, 0, 0)},
	 
	crouchAim = {pos = Vector(14.4, -2.7, -19.3), ang = Angle(0, -10, 62)},
	 
	bash = {pos = Vector(9, -2, 2), ang = Angle(-6, -4, 0)},
	 
	bashBody = {pos = Vector(8, -1, 0), ang = Angle(0, 0, 0)},
	 
	stagger = {pos = Vector(-3, 11, -4), ang = Angle(12, 55, 18)},
	 
	 
	back = {pos = Vector(-8.5, 2.5, -16), ang = Angle(-6, 180, 0)},
}

 
 
 
 
 
S.BackBones = {origin = "ValveBiped.Bip01_Spine2", low = "ValveBiped.Bip01_Spine", high = "ValveBiped.Bip01_Spine4"}
S.BackOnTorso = {pos = Vector(-5.5, 0, 3.5), ang = Angle(0, 180, 0)}

S.PitchFollow = 1  
S.PitchClamp = 35

 
 
 
 
 
 
S.BodyPitchDown = 15
S.BodyHead = "ValveBiped.Bip01_Head1"  
S.BodyCrouchEye = 0.66  
S.BodyMargin = 1
 
 
S.BodyBones = {
	{"ValveBiped.Bip01_Head1", 5}, {"ValveBiped.Bip01_Spine4", 7.5}, {"ValveBiped.Bip01_Spine2", 8},
	{"ValveBiped.Bip01_Pelvis", 5.5}, {"ValveBiped.Bip01_L_Calf", 3}, {"ValveBiped.Bip01_R_Calf", 3},
	{"ValveBiped.Bip01_L_Foot", 2.5}, {"ValveBiped.Bip01_R_Foot", 2.5},
	{"ValveBiped.Bip01_R_Hand", 5, gun = true}, {"ValveBiped.Bip01_R_Forearm", 2.5, gun = true}}
S.BashTime = 0.32  
S.BashTwist = 16  
S.StaggerTime = 0.7

 
 
 
 

S.SubCategory = "Boucliers"

function S.SetupWeapon(SWEP, mgClass, class)
	AddCSLuaFile("mw2tfa/weapons/" .. mgClass .. ".lua")
	AddCSLuaFile("mw2tfa/events/" .. mgClass .. ".lua")

	if not MW2TFA.WeaponEvents[mgClass] then include("mw2tfa/events/" .. mgClass .. ".lua") end
	local MW = MW2TFA.Weapons[mgClass] or include("mw2tfa/weapons/" .. mgClass .. ".lua")

	SWEP.Base = "tfa_mw19_shield_base"
	MW2TFA.SetupWeapon(SWEP, MW, {Class = class, Category = MW2TFA.Category, KillIcon = "VGUI/entities/" .. mgClass, SubCategory = S.SubCategory})
	SWEP.PrintName = "Bouclier + " .. (MW.PrintName or mgClass)
	SWEP.Purpose = "Clic droit : viser par-dessus le bouclier. Clic gauche : tirer en visée, coup de bouclier sinon."
	SWEP.Instructions = SWEP.Purpose

	return MW
end

 
 
 

function S.IsShieldWeapon(wep)
	return IsValid(wep) and wep.IsMW2TFAShield == true
end

function S.GetActiveShield(ply)
	if not IsValid(ply) then return nil end
	local wep = ply:GetActiveWeapon()
	return S.IsShieldWeapon(wep) and wep or nil
end

 
function S.GetCarriedShield(ply)
	if not IsValid(ply) or not ply:Alive() then return nil end
	if S.GetActiveShield(ply) then return nil end

	for _, w in ipairs(ply:GetWeapons()) do
		if S.IsShieldWeapon(w) then return w end
	end
end

local function lerpVec(t, a, b)
	return Vector(Lerp(t, a.x, b.x), Lerp(t, a.y, b.y), Lerp(t, a.z, b.z))
end

local function lerpAng(t, a, b)
	return Angle(Lerp(t, a.p, b.p), Lerp(t, a.y, b.y), Lerp(t, a.r, b.r))
end

S.LerpVector = lerpVec
S.LerpAngle = lerpAng

 
function S.Pulse(start, length, now)
	if not start or start <= 0 then return 0 end
	local t = ((now or CurTime()) - start) / length
	if t <= 0 or t >= 1 then return 0 end
	 
	return t < 0.3 and math.sin(t / 0.3 * math.pi * 0.5) or math.cos((t - 0.3) / 0.7 * math.pi * 0.5)
end

 
function S.EyeHeight(ply, crouch)
	return Lerp(crouch, ply:GetViewOffset().z, ply:GetViewOffsetDucked().z)
end

 
function S.LocalPose(state)
	local P = S.Poses
	local idle = {pos = lerpVec(state.crouch, P.idle.pos, P.crouchIdle.pos), ang = lerpAng(state.crouch, P.idle.ang, P.crouchIdle.ang)}
	local aim = {pos = lerpVec(state.crouch, P.aim.pos, P.crouchAim.pos), ang = lerpAng(state.crouch, P.aim.ang, P.crouchAim.ang)}

	local pos = lerpVec(state.aim, idle.pos, aim.pos)
	local ang = lerpAng(state.aim, idle.ang, aim.ang)

	if state.bash > 0 then
		pos:Add(P.bash.pos * state.bash)
		ang:Add(P.bash.ang * state.bash)
	end

	if state.stagger > 0 then
		pos:Add(P.stagger.pos * state.stagger)
		ang:Add(P.stagger.ang * state.stagger)
	end

	return pos, ang
end

 
function S.PlayerFrame(ply, crouch, eyeAng, pitchFollow)
	eyeAng = eyeAng or ply:EyeAngles()
	local origin = ply:GetPos()
	origin.z = origin.z + S.EyeHeight(ply, crouch)

	local pitch = math.Clamp(math.NormalizeAngle(eyeAng.p) * (pitchFollow or S.PitchFollow), -S.PitchClamp, S.PitchClamp)
	return origin, Angle(pitch, eyeAng.y, 0)
end

 
local bottomCorners = {
	Vector(S.Mins.x, S.Mins.y, S.Mins.z), Vector(S.Mins.x, S.Maxs.y, S.Mins.z),
	Vector(S.Maxs.x, S.Mins.y, S.Mins.z), Vector(S.Maxs.x, S.Maxs.y, S.Mins.z)
}

local function liftAboveFeet(ply, pos, ang, below)
	 
	local floor = ply:GetPos().z - (below or 3.5)
	local low = math.huge

	for _, c in ipairs(bottomCorners) do
		local w = LocalToWorld(c, angle_zero, pos, ang)
		low = math.min(low, w.z)
	end

	if low < floor then
		pos.z = pos.z + (floor - low)
	end

	return pos
end

 
function S.StateOf(ply, wep)
	local now = CurTime()

	return {
		aim = wep.GetMWAimDelta and wep:GetMWAimDelta() or 0,
		crouch = ply:Crouching() and 1 or 0,
		bash = S.Pulse(wep.GetShieldBash and wep:GetShieldBash() or 0, S.BashTime, now),
		stagger = S.Pulse(wep.GetShieldStagger and wep:GetShieldStagger() or 0, S.StaggerTime, now),
	}
end

 
function S.BodyPose(ply, state, eyeAng)
	eyeAng = eyeAng or ply:EyeAngles()
	local origin = ply:GetPos()
	local id = ply:LookupBone(S.BodyHead)
	local head = id and ply:GetBoneMatrix(id)

	if head then
		origin.z = head:GetTranslation().z
	else
		local stand = ply:GetViewOffset().z
		origin.z = origin.z + Lerp(state.crouch, stand, stand * S.BodyCrouchEye)
	end

	local pitch = math.Clamp(math.NormalizeAngle(eyeAng.p) * S.PitchFollow, -S.PitchClamp, S.BodyPitchDown)
	local lp, la = S.LocalPose({aim = state.aim, crouch = 0, bash = state.bash, stagger = state.stagger})
	if state.bash > 0 then lp:Add(S.Poses.bashBody.pos * state.bash) end

	return LocalToWorld(lp, la, origin, Angle(pitch, eyeAng.y, 0))
end

 
 
function S.BodyPush(ply, state, pos, ang, eyeAng)
	local fwd = Angle(0, (eyeAng or ply:EyeAngles()).y, 0):Forward()
	local along = ang:Forward():Dot(fwd)
	if along < 0.3 then return 0 end

	local inner = S.Mins.x - S.BodyMargin
	local push = 0

	for _, b in ipairs(S.BodyBones) do
		if not b.gun or state.aim < 0.5 then
			local id = ply:LookupBone(b[1])
			local m = id and ply:GetBoneMatrix(id)

			if m then
				local l = WorldToLocal(m:GetTranslation(), angle_zero, pos, ang)
				local r = b[2]
				if l.y > S.Mins.y - r and l.y < S.Maxs.y + r and l.z > S.Mins.z - r and l.z < S.Maxs.z + r then
					push = math.max(push, (l.x + r - inner) / along)
				end
			end
		end
	end

	return push
end

 
 
function S.HeldTransform(ply, state, eyeAng, view, push)
	if view then
		local origin, frame = S.PlayerFrame(ply, state.crouch, eyeAng)
		local lp, la = S.LocalPose(state)
		local pos, ang = LocalToWorld(lp, la, origin, frame)
		 
		 
		return liftAboveFeet(ply, pos, ang, 3.5 + 15 * state.aim), ang
	end

	local pos, ang = S.BodyPose(ply, state, eyeAng)
	push = push or S.BodyPush(ply, state, pos, ang, eyeAng)
	if push > 0 then pos = pos + Angle(0, (eyeAng or ply:EyeAngles()).y, 0):Forward() * push end

	return liftAboveFeet(ply, pos, ang), ang
end

 
function S.TorsoFrame(ply)
	local B = S.BackBones
	local io, il, ih = ply:LookupBone(B.origin), ply:LookupBone(B.low), ply:LookupBone(B.high)
	local mo, ml, mh = io and ply:GetBoneMatrix(io), il and ply:GetBoneMatrix(il), ih and ply:GetBoneMatrix(ih)
	if not mo or not ml or not mh then return nil end

	local up = mh:GetTranslation() - ml:GetTranslation()
	if up:LengthSqr() < 1 then return nil end
	up:Normalize()

	local left = mo:GetUp()  
	left = left - up * left:Dot(up)
	if left:LengthSqr() < 0.01 then return nil end
	left:Normalize()

	return mo:GetTranslation(), left:Cross(up):AngleEx(up)
end

 
 
function S.BackTransform(ply)
	local origin, frame = S.TorsoFrame(ply)
	if origin then return LocalToWorld(S.BackOnTorso.pos, S.BackOnTorso.ang, origin, frame) end

	origin, frame = S.PlayerFrame(ply, ply:Crouching() and 1 or 0, nil, 0)
	return LocalToWorld(S.Poses.back.pos, S.Poses.back.ang, origin, frame)
end

 
function S.IntersectSegment(start, stop, pos, ang)
	local delta = stop - start
	if delta:LengthSqr() < 0.01 then return nil end

	return util.IntersectRayWithOBB(start, delta, pos, ang, S.Mins, S.Maxs)
end

 
function S.Staggered(wep)
	return S.Pulse(wep:GetShieldStagger(), S.StaggerTime) > 0.35
end

 
function S.ShieldsOf(ply)
	local wep = S.GetActiveShield(ply)

	if wep then
		local pos, ang = S.HeldTransform(ply, S.StateOf(ply, wep))
		return {{pos = pos, ang = ang, wep = wep}}
	end

	if S.CV.Back:GetBool() then
		local carried = S.GetCarriedShield(ply)

		if carried then
			local pos, ang = S.BackTransform(ply)
			return {{pos = pos, ang = ang, wep = carried, back = true}}
		end
	end

	return {}
end






S.PiercingWeapons = S.PiercingWeapons or {}
for _, c in ipairs({"tfa_mw19_alpha50", "tfa_mw19_delta", "tfa_mw19_hdromeo", "tfa_mw19_xmike109",
	"tfa_mw19_kilo98", "tfa_mw19_mike14", "tfa_mw19_sbeta"}) do
	S.PiercingWeapons[c] = true
end

 
function S.PiercesShield(wep, shooter)
	if not CV.SniperPierce:GetBool() then return false end

	if not (IsValid(wep) and wep:IsWeapon()) then
		wep = IsValid(shooter) and (shooter.Weapon or (shooter.GetActiveWeapon and shooter:GetActiveWeapon())) or nil
	end

	return IsValid(wep) and S.PiercingWeapons[wep:GetClass()] == true
end

 
 
function S.BulletStop(ply, start, dir, hitPos)
	local shields = S.ShieldsOf(ply)
	if #shields == 0 then return nil end

	if not start or start:DistToSqr(hitPos) < 1 then start = hitPos - dir * 4096 end
	local stop = hitPos + dir * 2

	for _, s in ipairs(shields) do
		if s.back or not S.Staggered(s.wep) then
			local hit = S.IntersectSegment(start, stop, s.pos, s.ang)
			if hit then return hit, s end
		end
	end
end

 
 
 
 
hook.Add("PostEntityFireBullets", "MW2TFA_Shield_Bullets", function(ent, data)
	local tr = data.Trace
	local ply = tr and tr.Entity
	if not IsValid(ply) or not ply:IsPlayer() then return end

	local dir = tr.Normal
	if not dir or dir:LengthSqr() == 0 then return end

	local hit, s = S.BulletStop(ply, tr.StartPos, dir, tr.HitPos)
	if not hit then return end

	if SERVER and S.HitFX then S.HitFX(ply, hit, -dir, s.back) end

	 
	if S.PiercesShield(data.Inflictor, ent) then return end

	return false
end)

 
 
 

hook.Add("SetupMove", "MW2TFA_Shield_Move", function(ply, mv)
	local wep = S.GetActiveShield(ply)
	if not wep then return end

	local mul = mv:KeyDown(IN_SPEED) and CV.RunSpeed:GetFloat() or CV.WalkSpeed:GetFloat()
	local aiming = wep.GetIronSights and wep:GetIronSights()
	local reloading = wep.GetStatus and TFA.Enum.ReloadStatus and TFA.Enum.ReloadStatus[wep:GetStatus()]

	if aiming or reloading then
		mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_SPEED)))
		mul = math.min(CV.WalkSpeed:GetFloat(), aiming and CV.AimSpeed:GetFloat() or 1)
	end

	mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * mul)
	mv:SetMaxSpeed(mv:GetMaxSpeed() * mul)
end)

 
 
local RELOAD_EVENTS = {[PLAYERANIMEVENT_RELOAD] = true, [PLAYERANIMEVENT_RELOAD_LOOP] = true, [PLAYERANIMEVENT_RELOAD_END] = true}

hook.Add("DoAnimationEvent", "MW2TFA_Shield_NoReloadGesture", function(ply, event)
	if RELOAD_EVENTS[event] and S.GetActiveShield(ply) then return ACT_INVALID end
end)

 
hook.Add("prone.CanEnter", "MW2TFA_Shield_NoProne", function(ply)
	if S.GetActiveShield(ply) then return false end
end)

