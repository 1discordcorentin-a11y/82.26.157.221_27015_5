-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/weapons/tfa_mw19_base/sh_attack.lua
 
 
 
 
 
local BaseClass = baseclass.Get("tfa_bash_base")

local M = MW2TFA.Math
local U = MW2TFA.Utils
local CV = MW2TFA.CV

local cv_tfa_damage = GetConVar("sv_tfa_damage_multiplier")
local cv_tfa_damage_npc = GetConVar("sv_tfa_damage_multiplier_npc")
local cv_tfa_recoil = GetConVar("sv_tfa_recoil_multiplier")
local cv_tfa_spread = GetConVar("sv_tfa_spread_multiplier")

local function tfaMul(cv)
	return cv and cv:GetFloat() or 1
end

 
 
 
local function statMul(wep, stat, cv)
	local f = MW2TFA.StatMul

	if f then
		local ok, v = pcall(f, wep, stat)
		if ok and isnumber(v) and v == v and v >= 0 then return v end
	end

	return cv:GetFloat()
end

 
function SWEP:MW_TFAStatRatio(path, key)
	local raw = self.Primary_TFA and self.Primary_TFA[key]
	if not raw or raw == 0 then return 1 end

	local v = self:GetStatL(path)
	if not isnumber(v) then return 1 end

	return v / raw
end

if SERVER then
	util.AddNetworkString("mw2tfa_tracer")
	util.AddNetworkString("mw2tfa_tpshoot")
end

 
 
 

function SWEP:MW_GetConeDecreaseMul()
	local cone = self.MW.Cone

	if cone.DecreaseEveryShot then
		return math.max(1 - self:GetMWSprayRounds() * cone.DecreaseEveryShot, cone.MinDecreaseEveryShot or 0)
	end

	return 1
end

function SWEP:MW_GetConeMax()
	local cone = self.MW.Cone.Max * self:MW_GetConeDecreaseMul() / math.max(statMul(self, "accuracy", CV.Accuracy), 0.01)

	if self:GetMWBipodDeployed() then
		cone = cone * 0.25
	end

	return cone
end

function SWEP:MW_GetConeMin()
	local c = self.MW.Cone
	local tac = Lerp(self:GetMWTacStanceDelta(), c.Ads, c.TacStance or 1)
	local cone = Lerp(self:GetMWAimDelta(), c.Hip, tac) * self:MW_GetConeDecreaseMul() / math.max(statMul(self, "accuracy", CV.Accuracy), 0.01)

	if self:GetMWBipodDeployed() then
		cone = cone * 0.25
	end

	return cone
end

 
function SWEP:CalculateConeRecoil()
	if not self.MW then return BaseClass.CalculateConeRecoil(self) end

	local cone = self:GetMWCone() * tfaMul(cv_tfa_spread)
	return math.deg(math.atan(cone * 0.1)) / 45, 1
end

 
 
 

function SWEP:PrePrimaryAttack()
	if BaseClass.PrePrimaryAttack then
		BaseClass.PrePrimaryAttack(self)
	end

	if self.MW then
		self:SetMWSprayRounds(self:GetMWSprayRounds() + 1)
		self.MW_LastShotTime = CurTime()
	end
end

function SWEP:ShootBulletInformation(tableName)
	if not self.MW then return BaseClass.ShootBulletInformation(self, tableName) end

	self:UpdateConDamage()
	self.ConDamageMultiplier = (self:GetOwner():IsNPC() and tfaMul(cv_tfa_damage_npc) or tfaMul(cv_tfa_damage)) * self:MW_TFAStatRatio("Primary.Damage", "Damage")

	 
	self:MW_OnShot(1)

	if not IsFirstTimePredicted() and not game.SinglePlayer() then return end

	self:SetLastGunFire(CurTime())
	self:MW_Bullets()
end

 
local PEN_NEVER = {
	[MAT_FLESH] = true, [MAT_BLOODYFLESH] = true, [MAT_ALIENFLESH] = true, [MAT_ANTLION] = true
}

local PEN_HARD = {
	[MAT_CONCRETE] = true, [MAT_TILE] = true, [MAT_DIRT] = true, [MAT_SAND] = true,
	[MAT_SNOW] = true, [MAT_GRASS] = true
}

 
 
local PEN_DOOR = {
	func_door = true, func_door_rotating = true, prop_door_rotating = true
}

local cv_tfa_pen_power = GetConVar("sv_tfa_bullet_penetration_power_mul")

function SWEP:MW_CanPenetrate(tr, count)
	if count >= CV.PenMax:GetInt() then return false end

	local ent = tr.Entity
	if IsValid(ent) and (ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot()) then return false end
	if PEN_NEVER[tr.MatType] then return false end

	if PEN_HARD[tr.MatType] and not CV.PenHard:GetBool() then
		return IsValid(ent) and PEN_DOOR[ent:GetClass()] or false
	end

	return true
end

function SWEP:MW_Bullets(hitpos)
	if self.MW.Projectile ~= nil and not isvector(hitpos) then
		return self:MW_Projectiles()
	end

	local owner = self:GetOwner()
	local tbl = self.MW.Bullet
	if not tbl or not IsValid(owner) then return end

	self.lastHitEntity = NULL
	self:SetMWPenetrationCount(tbl.Penetration ~= nil and tbl.Penetration.MaxCount or 0)

	local cone = self:GetMWCone() * tfaMul(cv_tfa_spread) * self:MW_TFAStatRatio("Primary.Spread", "Spread")
	local spread = Vector(cone, cone, 0) * 0.1
	local dir = (owner:EyeAngles() + owner:GetViewPunchAngles() + self:MW_GetBreathingAngle()):Forward()

	if isvector(hitpos) then
		dir = (hitpos - owner:EyePos()):GetNormalized()
		spread = Vector()
	end

	local numBullets = tbl.NumBullets or 1

	if owner:IsPlayer() then
		owner:LagCompensation(true)
	end

	local bullet = {
		Attacker = owner,
		Src = owner:EyePos(),
		Dir = dir,
		Spread = spread,
		Num = 1,
		Damage = (tbl.Damage[1] or 1) * (self.ConDamageMultiplier or 1),
		 
		 
		HullSize = 0,
		 
		Distance = statMul(self, "far", CV.FarDamage) > 0 and 56756 or M.MetersToHU(tbl.Range or 200) * statMul(self, "range", CV.Range),
		Tracer = 0,
		Callback = function(attacker, tr, dmgInfo)
			if not IsValid(self) then return end

			self:MW_BulletCallback(tbl, attacker, tr, dmgInfo)

			if IsFirstTimePredicted() or game.SinglePlayer() then
				self:MW_FireTracer(tr.HitPos)
			end
		end
	}

	if numBullets == 1 then
		owner:FireBullets(bullet)
	else
		 
		 
		 
		local ang = dir:Angle()
		local right, up = ang:Right(), ang:Up()
		local seed = "MW2TFA_Pellet" .. CurTime()

		bullet.Spread = vector_origin

		for i = 1, numBullets do
			local x = util.SharedRandom(seed, -0.5, 0.5, i * 4) + util.SharedRandom(seed, -0.5, 0.5, i * 4 + 1)
			local y = util.SharedRandom(seed, -0.5, 0.5, i * 4 + 2) + util.SharedRandom(seed, -0.5, 0.5, i * 4 + 3)

			bullet.Dir = dir + right * (x * spread.x) + up * (y * spread.y)
			owner:FireBullets(bullet)
		end
	end

	if owner:IsPlayer() then
		owner:LagCompensation(false)
	end
end

 
 
 
 

 
MW2TFA.ProjectileClasses = MW2TFA.ProjectileClasses or {}

for mw, ent in pairs({
	mg_bullet = "mw2tfa_bullet",
	mg_sniper_bullet = "mw2tfa_sniper_bullet",
	mg_slug = "mw2tfa_slug",
	mg_warhead = "mw2tfa_warhead",
	mg_warhead_rpapa7 = "mw2tfa_warhead",  
	mg_arrow = "mw2tfa_arrow",  
	mg_arrow_bone = "mw2tfa_arrow"  
}) do
	MW2TFA.ProjectileClasses[mw] = ent
end

function SWEP:MW_Projectiles()
	if CLIENT then return end

	local owner = self:GetOwner()
	local tbl = self.MW.Projectile
	if not IsValid(owner) or not istable(tbl) then return end

	local class = MW2TFA.ProjectileClasses[tbl.Class] or tbl.Class
	if not class or not scripted_ents.GetStored(class) then class = "mw2tfa_bullet" end

	local pen = self.MW.Bullet and self.MW.Bullet.Penetration
	self:SetMWPenetrationCount(pen and pen.MaxCount or 0)
	self.lastHitEntity = NULL

	 
	local ang = owner:IsPlayer() and (owner:EyeAngles() + owner:GetViewPunchAngles()) or owner:GetAimVector():Angle()
	local eye = owner:EyePos()
	local src = LerpVector(self:GetMWAimDelta(), eye + ang:Up() * -3 + ang:Right() * 3, eye)

	 
	local cone = self:GetMWCone() * tfaMul(cv_tfa_spread) * self:MW_TFAStatRatio("Primary.Spread", "Spread")
	ang:RotateAroundAxis(ang:Right(), math.Rand(-cone, cone) * 5)
	ang:RotateAroundAxis(ang:Up(), math.Rand(-cone, cone) * 5)

	local proj = ents.Create(class)
	if not IsValid(proj) then return end

	proj.Weapon = self
	proj.Projectile = table.Copy(tbl)
	proj:SetPos(src)
	proj:SetAngles(ang)
	proj:SetOwner(owner)
	proj:Spawn()

	if tbl.Velocity ~= nil then
		proj:SetVelocity(ang:Forward() * tbl.Velocity)
	end
end

 
function SWEP:BulletCallback(attacker, tr, dmgInfo)
	if not self.MW then return end
	self:MW_BulletCallback(self.MW.Bullet, attacker, tr, dmgInfo)
end

 
 
function SWEP:MW_BulletCallback(tbl, attacker, tr, dmgInfo, depth, mfac)
	depth = depth or 0

	local owner = self:GetOwner()
	if not IsValid(owner) or not tbl then return end

	local projectile = self.MW.Projectile

	local dist = tr.HitPos:Distance(owner:GetShootPos())
	local effectiveRange = M.MetersToHU(tbl.EffectiveRange or 1)
	local dropoffStart = tbl.DropOffStartRange and M.MetersToHU(tbl.DropOffStartRange) or 0
	local numBullets = tbl.NumBullets or 1

	local damage = Lerp(math.Clamp((dist - dropoffStart) / math.max(effectiveRange, 1), 0, 1), tbl.Damage[1], tbl.Damage[2] or tbl.Damage[1])

	 
	if projectile == nil and dist > M.MetersToHU(tbl.Range or 200) * statMul(self, "range", CV.Range) then
		damage = damage * statMul(self, "far", CV.FarDamage)
	end

	damage = math.max(damage / numBullets, 1)

	if mfac then
		damage = damage * mfac
	end

	local ent = tr.Entity

	if IsValid(ent) then
		if ent:IsPlayer() then
			damage = damage * statMul(self, "pvp", CV.PvPDamage)
		elseif ent:IsNPC() or ent:IsNextBot() then
			damage = damage * statMul(self, "pve", CV.PvEDamage)
		end
	end

	damage = damage * (self.ConDamageMultiplier or 1)

	 
	local hsDmg = (tbl.HeadshotMultiplier or 1) * 2
	local leDmg = (tbl.LimbMultiplier or 1) * 0.75

	if IsValid(ent) and ent:EyePos() ~= ent:GetPos() and tr.HitGroup == HITGROUP_GENERIC and tr.HitPos.z > ent:EyePos().z then
		damage = damage * hsDmg
	elseif tr.HitGroup == HITGROUP_HEAD then
		dmgInfo:SetDamageCustom(1)
		damage = damage * 0.5 * hsDmg
	elseif tr.HitGroup == HITGROUP_LEFTARM or tr.HitGroup == HITGROUP_RIGHTARM then
		damage = damage * 4
	elseif tr.HitGroup == HITGROUP_LEFTLEG or tr.HitGroup == HITGROUP_RIGHTLEG then
		damage = damage * 4 * leDmg
	else
		damage = damage * (tbl.TorsoMultiplier or 1)
	end

	dmgInfo:SetDamage(damage)
	dmgInfo:SetInflictor(self)

	 
	if projectile == nil then
		dmgInfo:SetDamageType(DMG_BULLET)
	end

	dmgInfo:SetDamageForce(tr.Normal * ((tbl.Damage[2] or tbl.Damage[1]) * (tbl.PhysicsMultiplier or 1) * 200) / numBullets)

	local inWater = bit.band(util.PointContents(tr.HitPos), CONTENTS_WATER) == CONTENTS_WATER

	if not inWater then
		for _, att in pairs(self.m_CustomizationInUse or {}) do
			if isfunction(att.OnImpact) then
				local ok, err = pcall(att.OnImpact, att, self.MWProxy, dmgInfo, tr)
				if not ok then MW2TFA.Error("%s:OnImpact failed: %s", tostring(att.ClassName), tostring(err)) end
			end
		end
	end

	 
	if SERVER and self.SendHitMarker and IsValid(ent) then
		self:SendHitMarker(owner, tr, dmgInfo)
	end

	if self.CallAttFunc then
		self:CallAttFunc("CustomBulletCallback", attacker, tr, dmgInfo)
	end

	if mfac then return end

	 
	local world = IsValid(ent) and ent:IsWorld() or ent == game.GetWorld()
	local canRicochet = not tr.bFromRicochet and not inWater and (world or (IsValid(ent) and ent:Health() <= 0)) and not (IsValid(ent) and (ent:IsNPC() or ent:IsPlayer() or ent:IsNextBot()))

	if tbl.Ricochet and canRicochet and util.SharedRandom("MW2TFA_Ricochet", 1, math.Clamp(self:GetMaxClip1() / 10, 2, 4) + 0.999, self:Clip1() + self:Ammo1()) < 2 then
		self:MW_Ricochet(tr)
		return
	end

	if damage <= 1.9 or tr.HitTexture == "**displacement**" or inWater or tr.bFromRicochet or tr.HitSky then
		return
	end

	 
	 
	if tr.HitNoDraw and not (IsValid(ent) and not ent:IsWorld()) then
		return
	end

	if projectile == nil or projectile.Penetrate then
		self:MW_Penetrate(tbl, attacker, tr, dmgInfo)
	end
end












local function noop() end
local function noFalloff() return 1 end

function SWEP:MW_PenetrationPower(tbl)
	local pp = self:GetStatL("Primary.PenetrationPower")

	if not isnumber(pp) then
		 
		local num = tbl.NumBullets or 1
		local dmg = (self:GetStatL("Primary.Damage") or 20) / num
		local force = math.sqrt(math.max(dmg, 0) / 16) * 3 / math.sqrt(num) * self:GetAmmoForceMultiplier("Primary")
		pp = math.sqrt(force * 200)
	end

	return pp * tfaMul(cv_tfa_pen_power)
end

function SWEP:MW_Penetrate(tbl, attacker, tr, dmgInfo)
	if not self:MW_CanPenetrate(tr, 0) then return end

	local penetrate = self.MainBullet and self.MainBullet.Penetrate
	if not penetrate then return end

	local power = self:MW_PenetrationPower(tbl)
	local owner = self:GetOwner()

	local bullet = {
		PenetrationPower = power,
		InitialPenetrationPower = power,
		PenetrationCount = 0,
		InitialDamage = dmgInfo:GetDamage(),
		Damage = dmgInfo:GetDamage(),
		InitialForce = 1,
		Force = 1,
		InitialPosition = owner:GetShootPos(),
		CalculateFalloff = noFalloff,
		TracerName = "",
		Num = 1,
		Wep = self,
		Penetrate = penetrate,
		Ricochet = noop,
		HandleDoor = noop,
		MakeDoor = noop
	}

	 
	local dmgType = dmgInfo:GetDamageType()
	bullet:Penetrate(attacker, tr, dmgInfo, self, {})
	dmgInfo:SetDamageType(dmgType)
end

 
hook.Add("TFA_BulletPenetration", "MW2TFA.Penetration", function(bul, attacker, tr, dmgInfo)
	local wep = bul.Wep
	if not IsValid(wep) or not wep.MW or not wep.MW_BulletCallback then return end

	local mfac = bul.InitialPenetrationPower > 0 and bul.PenetrationPower / bul.InitialPenetrationPower or 1

	wep:MW_BulletCallback(wep.MW.Bullet, attacker, tr, dmgInfo, bul.PenetrationCount, mfac)

	if not wep:MW_CanPenetrate(tr, bul.PenetrationCount) then
		bul.Penetrate = noop
	end
end)

function SWEP:MW_Ricochet(tr)
	local owner = self:GetOwner()
	local finalDir = tr.HitNormal + VectorRand()

	if IsFirstTimePredicted() then
		local hurt = GetConVar("sbox_playershurtplayers")

		for _, e in ipairs(ents.FindInSphere(tr.HitPos, 1024)) do
			local living = e ~= owner and (e:IsNPC() or e:IsPlayer() or e:IsNextBot()) and e:Health() > 0

			if living then
				local dir = (e:WorldSpaceCenter() - tr.HitPos):GetNormalized()

				if tr.HitNormal:Dot(dir) >= 0.5 and e:IsLineOfSightClear(tr.HitPos) then
					local canTarget = e:IsNPC() or e:IsNextBot() or (e:IsPlayer() and ((hurt and hurt:GetInt() > 0) or e:Team() ~= owner:Team()))

					if canTarget then
						finalDir = dir + VectorRand() * 0.01
						break
					end
				end
			end
		end
	end

	if SERVER then
		sound.Play("^viper/shared/blt_ricco_0" .. math.random(1, 6) .. ".ogg", tr.HitPos, 85, math.random(95, 105), 1)
	end

	owner:FireBullets({
		Attacker = owner,
		Src = tr.HitPos,
		Dir = finalDir,
		Num = 1,
		Tracer = 0,
		Damage = self.MW.Bullet.Damage[1],
		Callback = function(attacker, tr2, dmgInfo)
			tr2.bFromRicochet = true

			if IsFirstTimePredicted() then
				local ed = EffectData()
				ed:SetScale(5000)
				ed:SetStart(tr2.StartPos)
				ed:SetOrigin(tr2.HitPos)
				ed:SetNormal(finalDir)
				ed:SetEntity(self)
				util.Effect("Tracer", ed)

				ed = EffectData()
				ed:SetOrigin(tr2.StartPos)
				ed:SetMagnitude(1)
				ed:SetScale(1)
				ed:SetNormal(tr2.HitNormal)
				ed:SetRadius(2)
				util.Effect("Sparks", ed)
			end

			if IsValid(self) then
				self:MW_BulletCallback(self.MW.Bullet, attacker, tr2, dmgInfo)
			end
		end
	})
end

 
 
 

local function doTracer(wep, hitpos)
	if not IsValid(wep) or not wep.MW or not wep.MW.Bullet then return end

	local name = wep.MW.Bullet.TracerName or MW2TFA.DefaultTracer(wep.MW)
	if not name or name == "" then return end

	 
	 
	local origin = wep:MW_GetTracerOrigin()
	local maxLen = M.MetersToHU(wep.MW.Bullet.Range or 200) * statMul(wep, "range", CV.Range)
	if origin:DistToSqr(hitpos) > maxLen * maxLen then
		hitpos = origin + (hitpos - origin):GetNormalized() * maxLen
	end

	util.ParticleTracerEx(name, origin, hitpos, false, wep:EntIndex(), -1)
end

function MW2TFA.DefaultTracer(mw)
	local sub = mw.SubCategory

	if sub == "Shotguns" then return "mgbase_tracer_slow" end
	if sub == "Sniper Rifles" then return "mgbase_tracer_fast" end
	if sub == "Pistols" or sub == "Submachine Guns" then return "mgbase_tracer_small" end

	return "mgbase_tracer"
end

function SWEP:MW_FireTracer(pos)
	if self.MW.Projectile ~= nil then return end

	if CLIENT then
		doTracer(self, pos)
	else
		local owner = self:GetOwner()

		net.Start("mw2tfa_tracer", true)
			net.WriteEntity(self)
			net.WriteVector(pos)

		if not (IsValid(owner) and owner:IsPlayer()) then
			net.SendPVS(self:GetPos())  
		elseif game.SinglePlayer() then
			net.Send(owner)
		else
			net.SendOmit(owner)
		end
	end
end

if CLIENT then
	net.Receive("mw2tfa_tracer", function()
		local wep = net.ReadEntity()
		local hitpos = net.ReadVector()
		doTracer(wep, hitpos)
	end)
end

 
 
 

 
 
 
function SWEP:MuzzleFlashCustom(spv)
	if not self.MW then return BaseClass.MuzzleFlashCustom(self, spv) end

	if SERVER then
		if game.SinglePlayer() then
			net.Start("mw2tfa_tpshoot", true)
				net.WriteEntity(self)
			net.SendPVS(self:GetPos())
		end

		return
	end

	self:MW_ThirdPersonShootEffects()
end

 
function SWEP:MuzzleSmoke() end
function SWEP:EjectionSmoke() end
function SWEP:MakeShell() end

if CLIENT then
	net.Receive("mw2tfa_tpshoot", function()
		local wep = net.ReadEntity()

		if IsValid(wep) and wep.MW_ThirdPersonShootEffects then
			wep:MW_ThirdPersonShootEffects()
		end
	end)
end

 
 
 

function SWEP:MW_GetRecoilDecreaseMul()
	local tbl = self.MW.Recoil

	if tbl.DecreaseEveryShot ~= nil then
		return math.max(1 - self:GetMWSprayRounds() * tbl.DecreaseEveryShot, tbl.MinDecreaseEveryShot or 0)
	end

	return 1
end

function SWEP:MW_CalculateRecoil()
	local tbl = self.MW.Recoil

	math.randomseed((tbl.Seed or 0) + self:GetMWSprayRounds())

	local cap = 30
	if self:GetMaxClip1() >= 0 then
		cap = math.min(self:GetMaxClip1() * 0.33, 30)
	end

	local vertical = math.min(self:GetMWSprayRounds(), cap) * (tbl.VerticalKick or 0.1) + math.Rand(tbl.Vertical[1], tbl.Vertical[2])
	local horizontal = math.Rand(tbl.Horizontal[1], tbl.Horizontal[2])
	local angles = Angle(-vertical, horizontal, horizontal * -0.3)

	local mul = Lerp(self:GetMWAimDelta(), 1, tbl.AdsMultiplier or 1) * self:MW_GetRecoilDecreaseMul() * (self:GetMWBipodDeployed() and 0.1 or 1)
	mul = mul * statMul(self, "recoil", CV.Recoil) * tfaMul(cv_tfa_recoil) * self:MW_TFAStatRatio("Primary.KickUp", "KickUp")

	return angles * mul
end

function SWEP:Recoil(recoil, ifp)
	if not self.MW then return BaseClass.Recoil(self, recoil, ifp) end
	if isstring(recoil) then return end  

	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	local punch = self:MW_CalculateRecoil()

	if owner:IsPlayer() then
		owner:ViewPunch(punch)

		if self.MW.Recoil.Punch and (IsFirstTimePredicted() or game.SinglePlayer()) then
			local p = punch * self.MW.Recoil.Punch
			local ang = owner:EyeAngles()
			ang:Add(p)
			ang.r = 0
			owner:SetEyeAngles(ang)
		end
	end

	local cone = self.MW.Cone
	local coneMult = self:GetMWTacStance() and (cone.TacStanceMultiplier or 1) or (cone.AdsMultiplier or 0)
	self:SetMWCone(math.min(self:GetMWCone() + cone.Increase * Lerp(self:GetMWAimDelta(), 10, 10 * coneMult), self:MW_GetConeMax()))

	if CLIENT and IsFirstTimePredicted() then
		self:MW_ShakeCamera()
		self:MW_ShakeViewModel()
	elseif SERVER and game.SinglePlayer() then
		self:CallOnClient("MW_ShakeCamera")
		self:CallOnClient("MW_ShakeViewModel")
	end
end

 
 
 

function SWEP:EmitGunfireSound(soundscript)
	if not self.MW then return BaseClass.EmitGunfireSound(self, soundscript) end

	local P = self.MW.Primary
	local snd = (self:GetMWAimDelta() > 0.5 and P.AdsSound ~= nil) and P.AdsSound or P.Sound

	if snd then
		self:EmitSoundNet(snd)
	end

	if P.TrailingSound then
		self:EmitSoundNet(P.TrailingSound)
	end

	self:MW_HandleReverb()
end

function SWEP:MW_HandleReverb()
	if not CV.Reverb:GetBool() then return end

	local tbl = self.MW.Reverb
	if not tbl or not tbl.Sounds then return end

	local layer, reflection

	if self.MW_ReverbOutside ~= false then
		layer = tbl.Sounds.Outside and tbl.Sounds.Outside.Layer
		reflection = tbl.Sounds.Outside and tbl.Sounds.Outside.Reflection
	else
		local inside = tbl.Sounds.Inside

		if istable(inside) then
			layer = inside.Layer
			reflection = inside.Reflection
		else
			layer = inside
		end
	end

	if layer and layer ~= "" then self:MW_EmitReverbSound(layer) end
	if reflection and reflection ~= "" then self:MW_EmitReverbSound(reflection) end
end

 
 
 
function SWEP:MW_EmitReverbSound(snd)
	if not game.SinglePlayer() then
		self:EmitSoundNet(snd)
		return
	end

	if SERVER and IsFirstTimePredicted() then
		self:CallOnClient("MW_PlayReverbLocal", snd)
	end
end

function SWEP:MW_PlayReverbLocal(snd)
	local ply = LocalPlayer()
	if IsValid(ply) and snd and snd ~= "" then
		ply:EmitSound(snd)
	end
end

 
local REVERB_RESOLUTION = 0.25
local REVERB_ROOMSIZE = 2048
local REVERB_TINYROOMSIZE = 320
local reverbSize = Vector(4, 4, 4)

local function roomIsBig(dist)
	return dist > REVERB_ROOMSIZE * REVERB_ROOMSIZE
end

 
 
 
local reverbRows = {}

for r = 0.5, 0.1, REVERB_RESOLUTION * -0.5 do
	local hCos = math.sin(r * math.pi)
	local row = {}

	for i = -1, 1, REVERB_RESOLUTION do
		row[#row + 1] = Vector(math.sin(i * math.pi) * hCos, math.cos(i * math.pi) * hCos, math.cos(r * math.pi))
	end

	reverbRows[#reverbRows + 1] = row
end

local reverbEnd = Vector()
local reverbResult = {}
local reverbTrace = { endpos = reverbEnd, mask = MASK_SHOT, mins = -reverbSize, maxs = reverbSize, output = reverbResult }

 
 
 
 
 
local REVERB_HOT_TIME = 3
local REVERB_IDLE_WAIT = 0.8

local function reverbWait(self)
	local start = CurTime()
	local hot = start - (self.MW_LastShotTime or -math.huge) < REVERB_HOT_TIME
	local endtime = start + (hot and 0.1 or REVERB_IDLE_WAIT)

	 
	while endtime >= CurTime() do
		if not hot and (self.MW_LastShotTime or -math.huge) > start then return end

		coroutine.yield()
	end
end

function SWEP:MW_ReverbJob()
	while true do
		local owner = self:GetOwner()

		if IsValid(owner) then
			reverbWait(self)

			local dist = 0
			local start = owner:EyePos()

			for _, row in ipairs(reverbRows) do
				for _, dir in ipairs(row) do
					if not IsValid(self) or not IsValid(owner) then break end

					reverbEnd:Set(dir)
					reverbEnd:Mul(32768)
					reverbEnd:Add(start)
					reverbTrace.start = start
					reverbTrace.filter = owner

					local tr = reverbResult
					util.TraceHull(reverbTrace)

					local d = start:DistToSqr(tr.HitPos)

					if tr.HitSky or roomIsBig(d) then
						dist = dist + REVERB_ROOMSIZE * REVERB_ROOMSIZE * 0.3
					elseif d <= REVERB_TINYROOMSIZE * REVERB_TINYROOMSIZE then
						dist = dist - REVERB_ROOMSIZE * REVERB_ROOMSIZE * 0.15
					else
						dist = dist - d * 0.4
					end

					if roomIsBig(dist) then break end
				end

				coroutine.wait(0)
			end

			coroutine.yield(roomIsBig(dist))
		else
			coroutine.yield(nil)
		end
	end
end

function SWEP:MW_UpdateReverb()
	if not CV.Reverb:GetBool() then return end

	if self.MW_ReverbCo == nil or coroutine.status(self.MW_ReverbCo) == "dead" then
		self.MW_ReverbCo = coroutine.create(function() self:MW_ReverbJob() end)
	end

	local ok, result = coroutine.resume(self.MW_ReverbCo)

	if ok and result ~= nil then
		self.MW_ReverbOutside = result
	end
end

 
function SWEP:MW_TriggerLogic()
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end

	local trigger = self.MW.Trigger
	local down = owner:KeyDown(IN_ATTACK)
	local status = self:GetStatus()
	local ready = TFA.Enum.ReadyStatus[status] or status == TFA.Enum.STATUS_SHOOTING

	local pressed = owner:KeyPressed(IN_ATTACK)

	 
	if pressed then
		self:MW_CallPressHook()
	end

	if self:MW_UsesSimpleTrigger() then
		return self:MW_SimpleTriggerLogic(trigger, down, pressed, ready)
	end

	if down and not self:GetMWTriggerDown() then
		if ready and CurTime() >= self:GetNextPrimaryFire() and not self:GetSprinting() and not self:IsSafety() then
			self:SetMWTriggerDown(true)
			self:MW_OnTriggerPressed()

			if trigger and trigger.PressedSound and (IsFirstTimePredicted() or game.SinglePlayer()) then
				self:MW_EmitFoleyNet(trigger.PressedSound)
			end
		end
	elseif not down and self:GetMWTriggerDown() then
		self:SetMWTriggerDown(false)

		if trigger and trigger.ReleasedSound and (IsFirstTimePredicted() or game.SinglePlayer()) then
			self:MW_EmitFoleyNet(trigger.ReleasedSound)
		end
	end
end

 
 
 
 
 
 
 
 
function SWEP:MW_SimpleTriggerLogic(trigger, down, pressed, ready)
	local now = CurTime()

	if pressed then
		self:SetMWClickTime(now)
	end

	local click = self:GetMWClickTime()

	if click > 0 then
		local _, memory = self:MW_TriggerRule()

		if self:IsSafety() or now - click > memory then
			self:SetMWClickTime(0)
		elseif ready and now >= self:GetNextPrimaryFire() then
			local nextFire = self:GetNextPrimaryFire()

			self.MW_SimpleFiring = true
			local ok, err = pcall(self.PrimaryAttack, self)
			self.MW_SimpleFiring = nil

			if not ok then ErrorNoHaltWithStack(err) end

			 
			if self:GetNextPrimaryFire() ~= nextFire or self:Clip1() <= 0 then
				self:SetMWClickTime(0)
				self:SetMWTriggerDown(true)
				self:MW_OnTriggerPressed()

				if trigger and trigger.PressedSound and (IsFirstTimePredicted() or game.SinglePlayer()) then
					self:MW_EmitFoleyNet(trigger.PressedSound)
				end
			end
		end
	end

	if not down and self:GetMWTriggerDown() then
		self:SetMWTriggerDown(false)

		if trigger and trigger.ReleasedSound and (IsFirstTimePredicted() or game.SinglePlayer()) then
			self:MW_EmitFoleyNet(trigger.ReleasedSound)
		end
	end
end

