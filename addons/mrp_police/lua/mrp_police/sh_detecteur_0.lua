-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police/sh_detecteur.lua



















local CLASS = "zgo2_sniffer"
local MODEL = "models/modernlyrp/police/detecteur_stups.mdl"
local VM = "models/sterling/c_enhanced_taser.mdl"

 
local HAND_POS = Vector(3.497, -1.046, -1.616)
local HAND_ANG = Angle(12.50, -1.17, -177.85)









if CLIENT then
	function MRP_Police.MasquerModeleVue()
		render.SetBlend(0)
	end

	function MRP_Police.RetablirModeleVue()
		render.SetBlend(1)
	end
end

local function habiller(swep)
	if swep.MRPHabille then return end
	swep.MRPHabille = true

	swep.ViewModel = VM
	swep.WorldModel = MODEL
	swep.UseHands = true
	swep.ViewModelFOV = 62
	swep.HoldType = "pistol"
	swep.PrintName = "Détecteur de stupéfiants"
	swep.Purpose = "Analyser l'air autour de soi à la recherche de stupéfiants."
	swep.Instructions = "Clic gauche : lancer une analyse."

	local deploy = swep.Deploy

	function swep:Deploy(...)
		local r = deploy and deploy(self, ...)

		self:SetHoldType("pistol")
		self:SendWeaponAnim(ACT_VM_IDLE)

		if r == nil then return true end
		return r
	end

	local init = swep.Initialize

	function swep:Initialize(...)
		if init then init(self, ...) end
		self:SetHoldType("pistol")
	end

	 
	 
	local think = swep.Think

	function swep:Think(...)
		if self:GetHoldType() ~= "pistol" then self:SetHoldType("pistol") end
		if think then return think(self, ...) end
	end

	 
	local primary = swep.PrimaryAttack

	function swep:PrimaryAttack(...)
		if primary then primary(self, ...) end
		self:SendWeaponAnim(ACT_VM_PRIMARYATTACK_1)

		 
		 
		self:SetNextPrimaryFire(CurTime() + 2.2)
		self:SetNextSecondaryFire(CurTime() + 2.2)
	end

	if SERVER then return end

	 
	 
	function swep:PreDrawViewModel()
		MRP_Police.MasquerModeleVue()
	end

	local function objet(self)
		local mdl = self.MRPDetecteur

		if not IsValid(mdl) then
			mdl = ClientsideModel(MODEL, RENDERGROUP_OPAQUE)
			if not IsValid(mdl) then return end

			mdl:SetNoDraw(true)
			self.MRPDetecteur = mdl
		end

		return mdl
	end

	function swep:ViewModelDrawn(vm)
		MRP_Police.RetablirModeleVue()

		local bone = vm:LookupBone("tasergun_root")
		local m = bone and vm:GetBoneMatrix(bone)
		local mdl = objet(self)

		if not (m and mdl) then return end

		mdl:SetPos(m:GetTranslation())
		mdl:SetAngles(m:GetAngles())
		mdl:SetupBones()
		mdl:DrawModel()
	end

	 
	 
	function swep:PostDrawViewModel()
		MRP_Police.RetablirModeleVue()
	end

	function swep:DrawWorldModel()
		local owner = self:GetOwner()

		if not IsValid(owner) then
			self:DrawModel()
			return
		end

		local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
		local m = bone and owner:GetBoneMatrix(bone)
		local mdl = objet(self)

		if not (m and mdl) then return end

		local pos, ang = LocalToWorld(HAND_POS, HAND_ANG, m:GetTranslation(), m:GetAngles())

		mdl:SetPos(pos)
		mdl:SetAngles(ang)
		mdl:SetupBones()
		mdl:DrawModel()
	end

	local remove = swep.OnRemove

	function swep:OnRemove(...)
		if IsValid(self.MRPDetecteur) then self.MRPDetecteur:Remove() end
		if remove then return remove(self, ...) end
	end
end







if CLIENT then
	local function aucunEffet()
		if zclib and zclib.Hook then zclib.Hook.Remove("RenderScreenspaceEffects", "zgo2_Sniffer") end
	end

	local function sansEffet()
		if not (zgo2 and zgo2.Sniffer) then return end

		if zgo2.Sniffer.ScreenEffect ~= aucunEffet then zgo2.Sniffer.ScreenEffect = aucunEffet end
	end

	 
	 
	sansEffet()
	timer.Create("MRP_Police.DetecteurEcran", 1, 120, sansEffet)
end

hook.Add("PreRegisterSWEP", "MRP_Police.Detecteur", function(swep, class)
	if class == CLASS then habiller(swep) end
end)

 
local stored = weapons.GetStored(CLASS)
if stored then habiller(stored) end

