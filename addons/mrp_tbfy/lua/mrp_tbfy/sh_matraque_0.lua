-- oink.industries
-- lua source: addons/mrp_tbfy/lua/mrp_tbfy/sh_matraque.lua



























MRP_TBFY = MRP_TBFY or {}

local CLASSE = "weapon_r_baton"
local DELAI = 3           
local DOS = 100           

 
local function deDos(attaquant, cible)
	local ecart = math.NormalizeAngle(attaquant:EyeAngles().y - cible:EyeAngles().y)

	return math.abs(ecart) <= DOS
end

 
local function definition()
	local textes = MRP_TBFY.Armes and MRP_TBFY.Armes[CLASSE] or {}
	local base = weapons.GetStored("mrp_outil_base")

	local SWEP = {
		Base = "mrp_outil_base",
		PrintName = textes.name or "Matraque",
		Instructions = textes.instructions or "",
		Category = "ModernlyRP",
		Spawnable = true,
		AdminOnly = true,

		ViewModel = "models/weapons/tfa_nmrih/v_me_pipe_lead.mdl",
		WorldModel = "models/weapons/tfa_nmrih/w_me_pipe_lead.mdl",
		Pack = "tfa_nmrih_lpipe",          
		HoldType = "melee",
		Reach = 80,
		SwingSound = "Weapon_Melee.PipeLeadLight",

		 
		Quick = { seq = "Attack_Quick", rate = 1.5, hit = 0.32, next = 0.6 },
		Heavy = nil,
	}

	function SWEP:PrimaryAttack()
		local owner = self:GetOwner()
		if not IsValid(owner) then return end

		self:SetNextPrimaryFire(CurTime() + DELAI)

		if not owner:RKS_CanKO() then
			if SERVER then TBFY_Notify(owner, 1, 4, "This job can't use this SWEP.") end
			return
		end

		base.PrimaryAttack(self)

		 
		self:SetNextPrimaryFire(CurTime() + DELAI)
	end

	 
	function SWEP:OnStrike(tr)
		local owner, cible = self:GetOwner(), tr.Entity

		if not IsValid(cible) or not cible:IsPlayer() or not cible:Alive() then return end
		if cible.RKSKnockedOut then return true end
		if not owner:RKS_CanKO() then return true end
		if not deDos(owner, cible) then return true end

		if cible:RKSImmune() then
			TBFY_Notify(owner, 1, 4, "This job can't be knocked out.")
			return true
		end

		cible:EmitSound("physics/body/body_medium_impact_hard" .. math.random(1, 6) .. ".wav")
		cible:RKSKnockout(owner)

		return true
	end

	return SWEP
end

function MRP_TBFY.PoserMatraque()
	if not weapons.GetStored("mrp_outil_base") then return end

	weapons.Register(definition(), CLASSE)
end

