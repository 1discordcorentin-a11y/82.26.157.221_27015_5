-- oink.industries
-- lua source: addons/mrp_tresors/lua/mrp_tresors/sh_tools.lua



















local B = MRP_Tresors

B.HandsViewModel = { model = "models/weapons/cstrike/c_pist_p228.mdl", bone = "v_weapon.p228_Parent" }

 
 
 

 
 
local function digGestures(self)
	local t = self.ActivityTranslate
	if not t then return end
	t[ACT_MP_ATTACK_STAND_PRIMARYFIRE] = ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE
	t[ACT_MP_ATTACK_CROUCH_PRIMARYFIRE] = ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE
end













local SEQ_DOWN, SEQ_UP = "Attack_Charge_End", "Attack_Charge_Begin"

local function reverse(self, name, rate)
	local owner = self:GetOwner()
	local vm = IsValid(owner) and owner:GetViewModel()
	if not IsValid(vm) then return end
	local seq = vm:LookupSequence(name)
	if not seq or seq < 0 then return end
	vm:SendViewModelMatchingSequence(seq)
	vm:SetCycle(0.999)
	vm:SetPlaybackRate(-rate)
end

local function profile(self, heavy) return heavy and self.HeavyDig or self.QuickDig end

local function dig(self, heavy)
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	local p = profile(self, heavy)
	local e, b = self:SeqLength(SEQ_DOWN, p.rate), self:SeqLength(SEQ_UP, p.rate)
	local now = CurTime()
	self:SetHeavyHit(heavy)
	self:SetChopAt(0)
	 
	if self.SetUpAt then self:SetUpAt(now + e) end
	self:SetHitAt(now + e * p.hit)
	self:SetIdleAt(now + e + b)
	self:SetNextPrimaryFire(now + (e + b) * p.next)
	self:SetNextSecondaryFire(now + (e + b) * p.next)
	reverse(self, SEQ_DOWN, p.rate)
	owner:SetAnimation(PLAYER_ATTACK1)
end

weapons.Register({
	Base = "mrp_outil_base",
	Category = "ModernlyRP",
	Spawnable = true,
	AdminOnly = true,
	PrintName = "Pelle de fouille",
	Instructions = "Clic : pelletée sur la marque. Clic droit : pelletée appuyée.",
	ViewModel = "models/weapons/tfa_nmrih/v_me_spade.mdl",
	WorldModel = "models/weapons/tfa_nmrih/w_me_spade.mdl",
	Pack = "tfa_nmrih_spade",
	HoldType = "melee2",
	Reach = 96,
	QuickDig = { rate = 1.4, hit = 0.667, next = 0.95 },
	HeavyDig = { rate = 1.1, hit = 0.667, next = 0.95 },
	Primary = { ClipSize = -1, DefaultClip = -1, Automatic = true, Ammo = "none", Damage = 1 },
	Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = true, Ammo = "none", Damage = 3 },

	SetupDataTables = function(self)
		local base = weapons.GetStored("mrp_outil_base")
		if base and base.SetupDataTables then base.SetupDataTables(self) end
		self:NetworkVar("Float", 4, "UpAt")       
	end,

	Initialize = function(self)
		self:SetHoldType(self.HoldType)
		digGestures(self)
	end,

	PrimaryAttack = function(self) dig(self, false) end,
	SecondaryAttack = function(self) dig(self, true) end,

	Think = function(self)
		local up = self.GetUpAt and self:GetUpAt() or 0
		if up > 0 and CurTime() >= up then
			self:SetUpAt(0)
			reverse(self, SEQ_UP, profile(self, self:GetHeavyHit()).rate)
		end
		local base = weapons.GetStored("mrp_outil_base")
		if base and base.Think then return base.Think(self) end
	end,

	Holster = function(self)
		if self.SetUpAt then self:SetUpAt(0) end
		self:ResetState()
		return true
	end,

	OnStrike = function(self, tr, heavy)
		if SERVER and B.DigStrike then return B.DigStrike(self, tr, heavy) end
	end,
}, B.Classes.shovel)

 
 
 

local SWEP = {}

SWEP.Base = "weapon_base"
SWEP.Category = "ModernlyRP"
SWEP.PrintName = "Détecteur de métaux"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "Clic tenu : balayer le sol. Les bips s'accélèrent près d'une trouvaille."
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 4
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.UseHands = true
SWEP.HoldType = "pistol"
SWEP.ViewModelFOV = 62
SWEP.ViewModel = B.HandsViewModel.model
SWEP.WorldModel = B.Model("detector")
SWEP.MRPModel = SWEP.WorldModel

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = true, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "Scanning")     
	self:NetworkVar("Int", 0, "Niveau")        
end






B.DetectorLevels = { "Garrett ACE 200", "Garrett ACE 300", "Garrett ACE 400", "Garrett AT MAX" }

function B.ApplyDetectorLevel(ent, n)
	if not IsValid(ent) then return end
	n = math.Clamp(math.floor(tonumber(n) or 0), 0, 3)
	if ent.mrpTresorsLvl == n then return end
	ent.mrpTresorsLvl = n
	for _, name in ipairs({ "bobine", "boitier" }) do
		local id = ent:FindBodygroupByName(name)
		if id and id >= 0 then ent:SetBodygroup(id, math.min(n, ent:GetBodygroupCount(id) - 1)) end
	end
	if (ent:SkinCount() or 1) > n then ent:SetSkin(n) end
end

function SWEP:MRPLevel()
	return self.GetNiveau and self:GetNiveau() or 0
end

 
function SWEP:MRPSyncLevel()
	local owner = self:GetOwner()
	if SERVER and IsValid(owner) and B.Level and self.SetNiveau then
		self:SetNiveau(math.Clamp(B.Level(owner, "detecteur"), 0, 3))
	end
end

function SWEP:Equip()
	self:MRPSyncLevel()
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
	self:SendWeaponAnim(ACT_VM_DRAW)
	self:MRPSyncLevel()
	return true
end

 
 
function SWEP:FireAnimationEvent()
	return true
end

 
function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.1)
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

local function held(self)
	local owner = self:GetOwner()
	return IsValid(owner) and owner:GetActiveWeapon() == self and owner or nil
end

function SWEP:Think()
	local owner = held(self)
	local on = owner ~= nil and (owner:KeyDown(IN_ATTACK) or owner.mrpTresorsForceScan == true)
	if self:GetScanning() ~= on then self:SetScanning(on) end
end

 
function SWEP:IsScanning()
	local owner = held(self)
	if not owner then return false end
	if SERVER then return owner:KeyDown(IN_ATTACK) or owner.mrpTresorsForceScan == true end
	return self:GetScanning()
end

if CLIENT then
	




	B.Hold = B.Hold or {}
	local H = B.Hold
	 
	H.VM_POS = Vector(0.1, 0.15, 0.935)
	H.VM_ANG = Angle(90, 90, 0)
	 
	 
	H.VM_PITCH = 8
	H.VM_UP, H.VM_RIGHT, H.VM_FWD = 1, 2, 12
	 
	H.HAND_POS = Vector(4.4, -1.9, -1.0)
	H.HAND_ANG = Angle(-4.6, -4.8, 171)
	 
	 
	 
	H.ARM_DOWN = 38
	 
	H.SWEEP, H.SWEEP_VM, H.PERIOD = 17, 11, 1.5
	 
	H.COIL_REST = 37

	 
	 
	function SWEP:MRPSweep()
		local now = RealTime()
		local dt = math.min(now - (self.mrpSweepT or now), 0.1)
		self.mrpSweepT = now
		local on = self:IsScanning()
		self.mrpSweepAmp = math.Approach(self.mrpSweepAmp or 0, on and 1 or 0, dt * 3)
		if self.mrpSweepAmp > 0 then self.mrpSweepPhase = (self.mrpSweepPhase or 0) + dt * 2 * math.pi / H.PERIOD end
		return math.sin(self.mrpSweepPhase or 0) * self.mrpSweepAmp
	end

	function SWEP:MRPObject()
		local mdl = self.MRPDet
		if IsValid(mdl) then return mdl end
		mdl = ClientsideModel(self.MRPModel, RENDERGROUP_OPAQUE)
		if not IsValid(mdl) then return end
		mdl:SetNoDraw(true)
		self.MRPDet = mdl
		self.MRPCoilBone = mdl:LookupBone("bobine")
		self.MRPScreenAtt = mdl:LookupAttachment("ecran")
		self.MRPCoilAtt = mdl:LookupAttachment("bobine")
		return mdl
	end

	 
	function SWEP:MRPDraw(mdl, pos, ang, view)
		B.ApplyDetectorLevel(mdl, self:MRPLevel())
		mdl:SetPos(pos)
		mdl:SetAngles(ang)
		local b = self.MRPCoilBone
		if b and b >= 0 then
			 
			 
			mdl:ManipulateBoneAngles(b, Angle(math.Clamp(ang.p - H.COIL_REST, -40, 40), 0, 0))
		end
		mdl:SetupBones()
		mdl:DrawModel()
		if B.DrawDetectorScreen then B.DrawDetectorScreen(self, mdl, view) end
		local id = self.MRPCoilAtt
		local a = id and id > 0 and mdl:GetAttachment(id)
		return a and a.Pos
	end

	 
	function SWEP:GetViewModelPosition(pos, ang)
		ang = Angle(ang.p, ang.y, ang.r)
		local sweep = self:MRPSweep()
		pos = pos + ang:Up() * H.VM_UP + ang:Right() * H.VM_RIGHT + ang:Forward() * H.VM_FWD
		ang:RotateAroundAxis(ang:Right(), -H.VM_PITCH)
		ang:RotateAroundAxis(ang:Up(), -sweep * H.SWEEP_VM)
		return pos, ang
	end

	 
	 
	function SWEP:PreDrawViewModel()
		render.SetBlend(0)
	end

	function SWEP:ViewModelDrawn(vm)
		render.SetBlend(1)
		local bone = vm:LookupBone(B.HandsViewModel.bone)
		local m = bone and vm:GetBoneMatrix(bone)
		local mdl = self:MRPObject()
		if not (m and mdl) then return end
		local pos, ang = LocalToWorld(H.VM_POS, H.VM_ANG, m:GetTranslation(), m:GetAngles())
		self:MRPDraw(mdl, pos, ang, true)
	end

	function SWEP:PostDrawViewModel()
		render.SetBlend(1)
	end

	






	local LEFT = "ValveBiped.Bip01_L_UpperArm"
	local ZERO, ONE = Vector(0, 0, 0), Vector(1, 1, 1)

	hook.Add("PreDrawPlayerHands", "MRP_Tresors.UneMain", function(hands, vm, ply, wep)
		if not IsValid(wep) or wep:GetClass() ~= B.Classes.detector or not IsValid(hands) then return end
		local b = hands:LookupBone(LEFT)
		if b then
			hands:ManipulateBoneScale(b, ZERO)
			hands.mrpTresorsLeft = b
		end
	end)

	hook.Add("PostDrawPlayerHands", "MRP_Tresors.UneMain", function(hands)
		local b = IsValid(hands) and hands.mrpTresorsLeft
		if b then
			hands:ManipulateBoneScale(b, ONE)
			hands.mrpTresorsLeft = nil
		end
	end)

	function SWEP:DrawWorldModel()
		local owner = self:GetOwner()
		local mdl = self:MRPObject()
		if not mdl then return self:DrawModel() end
		if not IsValid(owner) then
			 
			B.ApplyDetectorLevel(self, self:MRPLevel())
			self:DrawModel()
			return
		end
		local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
		local m = bone and owner:GetBoneMatrix(bone)
		if not m then return end
		local pos, ang = LocalToWorld(H.HAND_POS, H.HAND_ANG, m:GetTranslation(), m:GetAngles())
		 
		 
		ang:RotateAroundAxis(ang:Forward(), -ang.r)
		self.MRPCoilWorld = self:MRPDraw(mdl, pos, ang, false)
	end

	function SWEP:OnRemove()
		if IsValid(self.MRPDet) then self.MRPDet:Remove() end
	end

	





	local ARM = "ValveBiped.Bip01_R_UpperArm"
	local chains = {}    

	local function chainOf(ply)
		local model = ply:GetModel() or ""
		local c = chains[model]
		if c then return c end
		local root = ply:LookupBone(ARM)
		if not root then return end
		local list, n = { root }, ply:GetBoneCount()
		local inside = { [root] = true }
		for i = 0, n - 1 do
			local p, guard = ply:GetBoneParent(i), 0
			while p and p >= 0 and not inside[p] and guard < 64 do
				p, guard = ply:GetBoneParent(p), guard + 1
			end
			if p and inside[p] and i ~= root then list[#list + 1] = i end
		end
		 
		local hand = ply:LookupBone("ValveBiped.Bip01_R_Hand")
		local ok = false
		for _, i in ipairs(list) do if i == hand then ok = true end end
		if not ok then return end
		c = { root = root, list = list }
		chains[model] = c
		return c
	end

	local function turn(mats, pivot, axis, deg)
		if deg == 0 then return end
		local q = Angle(0, 0, 0)
		q:RotateAroundAxis(axis, deg)
		local r = Matrix()
		r:Translate(pivot)
		r:Rotate(q)
		r:Translate(-pivot)
		for i, m in pairs(mats) do mats[i] = r * m end
	end

	local function build(ply)
		local w = ply:GetActiveWeapon()
		if not IsValid(w) or w:GetClass() ~= B.Classes.detector or not w.MRPSweep then return end
		local c = chainOf(ply)
		if not c then return end
		local rootM = ply:GetBoneMatrix(c.root)
		if not rootM then return end

		local mats = {}
		for _, i in ipairs(c.list) do
			local m = ply:GetBoneMatrix(i)
			if m then mats[i] = m end
		end

		local body = Angle(0, ply:GetRenderAngles().y, 0)
		local pivot = rootM:GetTranslation()
		turn(mats, pivot, body:Right(), -H.ARM_DOWN)
		turn(mats, pivot, Vector(0, 0, 1), -w:MRPSweep() * H.SWEEP)

		for i, m in pairs(mats) do ply:SetBoneMatrix(i, m) end
	end

	 
	 
	 
	for _, ply in player.Iterator() do
		local cbs = ply.GetCallbacks and ply:GetCallbacks("BuildBonePositions")
		for id, fn in pairs(istable(cbs) and cbs or {}) do
			local info = isfunction(fn) and debug.getinfo(fn, "S")
			if info and info.short_src and info.short_src:find("mrp_tresors/sh_tools", 1, true) then
				ply:RemoveCallback("BuildBonePositions", id)
			end
		end
	end

	





	local hooked = {}
	local vus = setmetatable({}, { __mode = "k" })
	local passage = 0
	hook.Add("Think", "MRP_Tresors.BrasDetecteur", function()
		passage = passage + 1
		for _, w in MRP.EachOfClass(B.Classes.detector) do
			local ply = w:GetOwner()
			if IsValid(ply) and ply:IsPlayer() and ply:Alive() and ply:GetActiveWeapon() == w then
				vus[ply] = passage
				if not hooked[ply] then
					hooked[ply] = ply:AddCallback("BuildBonePositions", function(ent) build(ent) end)
				end
			end
		end
		for ply, cb in pairs(hooked) do
			if vus[ply] ~= passage then
				if IsValid(ply) then ply:RemoveCallback("BuildBonePositions", cb) end
				hooked[ply] = nil
			end
		end
	end)
end

weapons.Register(SWEP, B.Classes.detector)

