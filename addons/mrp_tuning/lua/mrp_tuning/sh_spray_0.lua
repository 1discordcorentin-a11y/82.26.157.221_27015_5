-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_spray.lua































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

T.SprayClass = "mrp_tuning_spray"
 
T.SprayModel = "models/modernlyrp/tuning/pistolet_peinture_01.mdl"

 
T.SprayMuzzle = Vector(3.39, 0, 2.76)

if SERVER then util.PrecacheModel(T.SprayModel) end

 
if T.ToolClasses and not table.HasValue(T.ToolClasses, T.SprayClass) then
	table.insert(T.ToolClasses, T.SprayClass)
end

local SWEP = { Primary = {}, Secondary = {} }

SWEP.Base = T.WrenchClass
SWEP.PrintName = "Pistolet à peinture"
SWEP.Instructions = "Visez la carrosserie d'un devis de peinture accepté et maintenez le clic gauche : balayez tout le tour. Sur une voiture sans intervention, un clic ouvre la cabine de peinture partagée avec son propriétaire."
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 7

SWEP.ToolKind = "spray"
SWEP.ToolModel = T.SprayModel
SWEP.WorldModel = T.SprayModel

 
 
SWEP.ViewModel = "models/weapons/c_pistol.mdl"
SWEP.ViewModelFOV = 62
SWEP.HoldType = "pistol"

 
SWEP.Reach = 160







function SWEP:ProposeOn(ply, car)
	if not T.SessionOpen then return false end

	T.SessionOpen(ply, car)

	return true
end

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

if CLIENT then
	








	T.SprayTune = T.SprayTune or {
		direct = true,
		pos = Vector(3.17, -1.48, -0.65),
		ang = Angle(0, -8, 180),
		view = Vector(0, 0, 0),
	}

	SWEP.ToolTune = T.SprayTune

	





	function SWEP:OnToolDrawn(pos, ang, vm)
		local p = LocalToWorld(T.SprayMuzzle, angle_zero, pos, ang)

		if vm then
			local vs = render.GetViewSetup()
			local fov, fovvm = vs and vs.fov, vs and vs.fovviewmodel

			if fov and fovvm and fovvm > 1 and fovvm < 179 then
				local lp = WorldToLocal(p, angle_zero, vs.origin, vs.angles)
				local k = math.tan(math.rad(fov) / 2) / math.tan(math.rad(fovvm) / 2)

				lp.y = lp.y * k
				lp.z = lp.z * k
				p = LocalToWorld(lp, angle_zero, vs.origin, vs.angles)
			end
		end

		self.mrpNozzle = p
		self.mrpNozzleVM = vm
		self.mrpNozzleFrame = FrameNumber()
	end

	




	local SWEEP_PERIOD = 1.6

	function SWEP:GetViewModelPosition(pos, ang)
		local o = (self.ToolTune or T.SprayTune).view

		local target = self:GetWorking() and 1 or 0
		self.mrpWorkBlend = math.Approach(self.mrpWorkBlend or 0, target, FrameTime() * 3)

		local w = self.mrpWorkBlend
		local ease = w * w * (3 - 2 * w)

		if ease > 0 then
			local swing = math.sin(CurTime() * math.pi * 2 / SWEEP_PERIOD)

			ang:RotateAroundAxis(ang:Up(), swing * 3 * ease)
			pos = pos + ang:Forward() * (1.2 * ease) + ang:Up() * (0.6 * ease)
		end

		return pos + ang:Forward() * o.x - ang:Right() * o.y + ang:Up() * o.z, ang
	end

	local MIST = "particle/particle_smokegrenade"
	local emitters = {}
	local hiss = {}    
	local painters = {}    

	 
	local function sprayTrace(ply)
		local tr = util.TraceLine({
			start = ply:GetShootPos(),
			endpos = ply:GetShootPos() + ply:GetAimVector() * 160,
			filter = ply,
		})

		local ent = tr.Entity

		for _ = 1, 3 do
			if not IsValid(ent) then return nil end
			if ent.IsGlideVehicle then return ent, tr end

			ent = ent:GetParent()
		end
	end

	





	local function nozzleOf(ply, wep)
		local fp = ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer()

		if wep.mrpNozzle and wep.mrpNozzleVM == fp and FrameNumber() - (wep.mrpNozzleFrame or 0) <= 3 then
			return wep.mrpNozzle
		end

		if not fp and T.ToolPose then
			local pos, ang = T.ToolPose(wep, ply)
			if pos then return LocalToWorld(T.SprayMuzzle, angle_zero, pos, ang) end
		end

		return ply:GetShootPos() + ply:GetAimVector() * 24 - Vector(0, 0, 8)
	end

	




	hook.Add("Think", "mrp_tuning.Spray", function()
		local now = RealTime()

		 
		for ply, snd in pairs(hiss) do
			if not IsValid(ply) then snd:Stop() hiss[ply] = nil end
		end

		for ply, em in pairs(emitters) do
			if not IsValid(ply) then
				if em:IsValid() then em:Finish() end
				emitters[ply] = nil
			end
		end

		




		for ply in pairs(painters) do painters[ply] = nil end

		if MRP and MRP.EachOfClass then
			for _, wep in MRP.EachOfClass(T.SprayClass) do
				local ply = wep:GetOwner()
				if IsValid(ply) and ply:IsPlayer() and ply:GetActiveWeapon() == wep then painters[ply] = wep end
			end
		else
			for _, ply in player.Iterator() do
				local wep = ply:GetActiveWeapon()
				if IsValid(wep) and wep:GetClass() == T.SprayClass then painters[ply] = wep end
			end
		end

		 
		for ply, snd in pairs(hiss) do
			if not painters[ply] then snd:Stop() hiss[ply] = nil end
		end

		for ply, wep in pairs(painters) do
			 
			 
			local active = wep:GetWorking() and not ply:IsDormant()

			if active then
				local car, tr = sprayTrace(ply)

				if car then
					local next = car:GetNW2String("mrp_tuning.paintnext", "")
					local job = next ~= "" and T.ParsePaintJob(next)
					local c = job and job.primary and T.HexRGB(job.primary.a) or { 220, 220, 220 }

					if T.SprayReveal then T.SprayReveal(car, tr.HitPos, tr.HitNormal) end

					 
					 
					if (wep.mrpNextMist or 0) < now then
						wep.mrpNextMist = now + 0.03

						local from = nozzleOf(ply, wep)
						local em = emitters[ply]

						if not em or not em:IsValid() then
							em = ParticleEmitter(from)
							emitters[ply] = em
						else
							em:SetPos(from)    
						end

						local dir = (tr.HitPos - from):GetNormalized()

						





						local hit = tr.HitPos + tr.HitNormal * 2

						for _ = 1, 2 do
							local q = em:Add(MIST, hit)

							if q then
								q:SetVelocity(tr.HitNormal * math.Rand(10, 30) + VectorRand() * 22)
								q:SetDieTime(math.Rand(0.35, 0.6))
								q:SetStartAlpha(110)
								q:SetEndAlpha(0)
								q:SetStartSize(math.Rand(5, 8))
								q:SetEndSize(math.Rand(16, 24))
								q:SetColor(c[1], c[2], c[3])
								q:SetAirResistance(200)
								q:SetCollide(false)
							end
						end

						 
						for _ = 1, 1 do
							local p = em:Add(MIST, from + dir * 1.5)

							if p then
								p:SetVelocity(dir * math.Rand(180, 260) + VectorRand() * 18)
								p:SetDieTime(math.Clamp(from:Distance(tr.HitPos) / 220, 0.15, 0.6))
								p:SetStartAlpha(70)
								p:SetEndAlpha(0)
								p:SetStartSize(1.5)
								p:SetEndSize(math.Rand(14, 22))
								p:SetColor(c[1], c[2], c[3])
								p:SetAirResistance(120)
								p:SetCollide(true)
							end
						end
					end
				end

				if not hiss[ply] then
					hiss[ply] = CreateSound(ply, "ambient/gas/cannister_loop.wav")
					hiss[ply]:PlayEx(0.35, 140)
				end
			elseif hiss[ply] then
				hiss[ply]:Stop()
				hiss[ply] = nil
			end
		end
	end)
end

weapons.Register(SWEP, T.SprayClass)

