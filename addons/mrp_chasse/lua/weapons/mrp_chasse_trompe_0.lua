-- oink.industries
-- lua source: addons/mrp_chasse/lua/weapons/mrp_chasse_trompe.lua



















AddCSLuaFile()

local C = MRP_Chasse

SWEP.PrintName = "Trompe de chasse"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Instructions = "Clic gauche : l'appel (le gibier s'arrête et tend l'oreille). Clic droit : le ralliement, entendu de loin."
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 0
SWEP.SlotPos = 6
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.ViewModel = "models/weapons/c_arms.mdl"
 
 
SWEP.WorldModel = "models/modernlyrp/metiers/chasse/trompe_v2.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 62
SWEP.HoldType = "passive"

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

local DUREE = { appel = 2.6, ralliement = 3.6 }

local function modele() return C and C.Models and C.Models.trompe end

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "SonneFin")    
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

 
local function repos(self)
	local owner = self:GetOwner()
	local vm = IsValid(owner) and owner:GetViewModel()
	if not IsValid(vm) then return end
	local seq = vm:LookupSequence("fists_idle_01")
	if seq and seq >= 0 then vm:SendViewModelMatchingSequence(seq) end
end

function SWEP:Deploy()
	self:SetSonneFin(0)
	self:SetHoldType("passive")
	repos(self)
	return true
end

function SWEP:Holster()
	self:SetSonneFin(0)
	return true
end

function SWEP:Sonner(genre)
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	local d = DUREE[genre]
	self:SetNextPrimaryFire(CurTime() + d + 0.2)
	self:SetNextSecondaryFire(CurTime() + d + 0.2)
	if SERVER then
		local ok = (genre == "appel") and C.Appeau(owner) or (genre == "ralliement" and C.Ralliement(owner))
		if not ok then
			 
			self:SetNextPrimaryFire(CurTime() + 0.5)
			self:SetNextSecondaryFire(CurTime() + 0.5)
			return
		end
		self:SetSonneFin(CurTime() + d)
		self:SetHoldType("camera")
	end
end

function SWEP:PrimaryAttack() self:Sonner("appel") end
function SWEP:SecondaryAttack() self:Sonner("ralliement") end
function SWEP:Reload() end

function SWEP:Think()
	if SERVER and self:GetSonneFin() > 0 and CurTime() > self:GetSonneFin() then
		self:SetSonneFin(0)
		self:SetHoldType("passive")
	end
end

if CLIENT then
	 
	function SWEP:Levee()
		local cible = CurTime() < self:GetSonneFin() and 1 or 0
		self.mrpLevee = Lerp(math.min(FrameTime() * 7, 1), self.mrpLevee or 0, cible)
		return self.mrpLevee
	end

	local function obtenir(self, cle)
		local mdl = modele()
		 
	 
	if not (mdl and file.Exists(mdl, "GAME")) then return nil end
		local m = self[cle]
		if not IsValid(m) then
			m = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
			if not IsValid(m) then return nil end
			m:SetNoDraw(true)
			self[cle] = m
		end
		return m
	end

	













	local R_CERCEAU, Y_TUBES = 9, -1.0
	local function incl(yaw, tilt)
		local a = Angle(0, yaw, 0)
		a:RotateAroundAxis(Vector(0, 1, 0), tilt)
		return a
	end
	local OBJ = {
		bas = { pos = Vector(19, -9, -2.6), ang = incl(90, 50) },
		haut = { pos = Vector(3.2, -0.6, -2.6), ang = incl(-75, 0) },
	}
	 
	local PRISE = {
		R = { bas = 200, haut = 255, a = 2.4, b = 1.1 },
		L = { bas = -20, a = 2.4, b = 1.1 },
	}
	local GAUCHE_LACHE = Vector(6, 9, -26)  
	local COUDE = { R = Vector(0, -1, -1.4), L = Vector(0, 1, -1.4) }
	local OUVERTURE = { 0, 20, 10 }
	C.TrompeReglage = { OBJ = OBJ, PRISE = PRISE, COUDE = COUDE, OUVERTURE = OUVERTURE, GAUCHE_LACHE = GAUCHE_LACHE }

	 
	 
	local function priseA(phi, pr, gauche)
		local r = math.rad(phi)
		local t = Vector(-math.sin(r), 0, math.cos(r))
		return {
			centre = Vector(R_CERCEAU + R_CERCEAU * math.cos(r), Y_TUBES, R_CERCEAU * math.sin(r)),
			phalanges = gauche and -t or t,
			doigts = Vector(0, -1, 0),
			a = pr.a, b = pr.b,
		}
	end

	function SWEP:ObjetVue(vm)
		local t = self.mrpLevee or 0
		return LocalToWorld(LerpVector(t, OBJ.bas.pos, OBJ.haut.pos), LerpAngle(t, OBJ.bas.ang, OBJ.haut.ang), vm:GetPos(), vm:GetAngles())
	end

	 
	 
	function SWEP:GetViewModelPosition(pos, ang) return pos, ang end

	function SWEP:PriseMains(vm)
		local t = self.mrpLevee or 0
		local op, oa = self:ObjetVue(vm)
		local vp, va = vm:GetPos(), vm:GetAngles()
		local out = {}
		local pr = PRISE.R
		local wr, ar = C.Prise.Main(op, oa, priseA(Lerp(t, pr.bas, pr.haut), pr, false), false)
		out.R = { poignet = wr, ang = ar, coude = LocalToWorld(COUDE.R, angle_zero, vector_origin, va), doigts = OUVERTURE }
		local pl = PRISE.L
		local wl, al = C.Prise.Main(op, oa, priseA(pl.bas, pl, true), true)
		if t > 0.01 then
			local loin = LocalToWorld(GAUCHE_LACHE, angle_zero, vp, va)
			local k = math.Clamp(t * 1.6, 0, 1)
			wl = LerpVector(k, wl, loin)
			al = LerpAngle(k, al, va)
		end
		out.L = { poignet = wl, ang = al, coude = LocalToWorld(COUDE.L, angle_zero, vector_origin, va), doigts = OUVERTURE }
		return out
	end

	function SWEP:PreDrawViewModel(vm)
		self:Levee()
		if C.Prise then C.Prise.Brancher(vm) end
	end

	function SWEP:ViewModelDrawn(vm)
		local mdl = obtenir(self, "mrpVue")
		if not mdl then return end
		local p, a = self:ObjetVue(vm)
		mdl:SetPos(p)
		mdl:SetAngles(a)
		mdl:SetupBones()
		mdl:DrawModel()
	end

	





	local MILIEU_BAS = Vector(9, Y_TUBES, -3.08)  
	local PRISE_SONNE = Vector(0.54, Y_TUBES, -3.08)  
	local ANG_MONDE = incl(90, 18)  
	local AUX_LEVRES = Vector(2.5, 0, -3.6)  

	 
	function SWEP:PoseMonde(owner)
		if not (C.Prise and C.Prise.Monde) then return nil end
		if CurTime() < self:GetSonneFin() then
			 
			 
			if C.Prise.Visage then return C.Prise.Visage(owner, vector_origin, AUX_LEVRES, OBJ.haut.ang) end
			return C.Prise.Monde(owner, PRISE_SONNE, OBJ.haut.ang, true)
		end
		return C.Prise.Monde(owner, MILIEU_BAS, ANG_MONDE, false)
	end

	function SWEP:DrawWorldModel(flags)
		local owner = self:GetOwner()
		local m = obtenir(self, "mrpMonde")
		if not m then return end
		local pos, ang
		if IsValid(owner) then pos, ang = self:PoseMonde(owner) end
		m:SetPos(pos or self:GetPos())
		m:SetAngles(ang or self:GetAngles())
		m:SetupBones()
		m:DrawModel(flags)
	end

	function SWEP:OnRemove()
		if IsValid(self.mrpVue) then self.mrpVue:Remove() end
		if IsValid(self.mrpMonde) then self.mrpMonde:Remove() end
	end

	function SWEP:Holster()
		if IsValid(self.mrpVue) then self.mrpVue:Remove() end
		return true
	end

	 
	 
	net.Receive("mrp_chasse.Trompe", function()
		local genre = net.ReadUInt(2)
		local pos = net.ReadVector()
		local qui = net.ReadEntity()
		local portee = net.ReadFloat()
		local snd = C.Sons and C.Sons[genre == 1 and "trompe_appel" or "trompe_ralliement"]
		if not snd then return end

		local lp = LocalPlayer()
		local d = lp:GetPos():Distance(pos)
		if qui == lp or d < 120 then
			 
			 
			lp:EmitSound(snd, 0, 100, 1, CHAN_STATIC)
		else
			 
			 
			local k = math.Clamp(1 - d / math.max(portee, 1), 0, 1)
			local vol = (C.Num and C.Num("trompe_volume") or 0.7) * k * k
			if vol < 0.01 then return end
			if d < 900 then
				sound.Play(snd, pos, 90, 100, vol)
			else
				lp:EmitSound(snd, 0, 100, vol, CHAN_STATIC)
			end
		end

		if genre == 2 and qui ~= lp and d > 900 and MRP.Notify then
			local dir = pos - lp:GetPos()
			local cap = (math.deg(math.atan2(dir.y, dir.x)) + 360) % 360
			local noms = { "à l'est", "au nord-est", "au nord", "au nord-ouest", "à l'ouest", "au sud-ouest", "au sud", "au sud-est" }
			local ou = noms[math.floor((cap + 22.5) / 45) % 8 + 1]
			MRP.Notify(("Une trompe sonne le ralliement, %d m %s."):format(math.Round(d * 0.01905), ou), "info")
		end
	end)
end

