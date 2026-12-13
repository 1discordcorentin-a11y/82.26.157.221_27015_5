-- oink.industries
-- lua source: addons/mrp_spray/lua/weapons/mrp_spray/cl_init.lua












include("shared.lua")

local S = MRP_Spray

SWEP.DecalageVue = Vector(0, 0, 0)
SWEP.IconOverride = "entities/mrp_spray.png"
SWEP.BounceWeaponIcon = false

 
local BUSE_OS = Vector(-0.6, 0.1, 8.0)
local BUSE_PROP = Vector(-0.33, 0.11, 9.42)

 
local MAIN_POS = Vector(3.5, -1.8, 0)
local MAIN_ANG = Angle(0, 0, 180)

local OS_CHIFFON = { "rag", "rag_tail" }
local ECHELLE_NULLE, ECHELLE_UN = Vector(0, 0, 0), Vector(1, 1, 1)

local icone = Material("entities/mrp_spray.png", "smooth")

function SWEP:DrawWeaponSelection(x, y, w, h, alpha)
	local t = math.min(w, h)
	surface.SetDrawColor(255, 255, 255, alpha)
	surface.SetMaterial(icone)
	surface.DrawTexturedRect(x + (w - t) / 2, y + (h - t) / 2, t, t)
end

function SWEP:GetViewModelPosition(pos, ang)
	local d = self.DecalageVue
	if d.x == 0 and d.y == 0 and d.z == 0 then return pos, ang end
	return pos + ang:Forward() * d.x + ang:Right() * d.y + ang:Up() * d.z, ang
end

 
 
 

local materiaux = {}

local function materiauCouleur(col)
	local k = col.r .. "_" .. col.g .. "_" .. col.b
	if not materiaux[k] then
		materiaux[k] = CreateMaterial("mrp_spray_bombe_" .. k, "VertexLitGeneric", {
			["$basetexture"] = "modernlyrp/spray/blanc",
			["$color2"] = ("[%f %f %f]"):format(col.r / 255, col.g / 255, col.b / 255),
			["$model"] = 1,
		})
	end
	return materiaux[k]
end

local indexCouleur = {}  

local function teindre(ent, col)
	local mdl = ent:GetModel()
	local idx = indexCouleur[mdl]
	if idx == nil then
		idx = false
		for i, m in ipairs(ent:GetMaterials()) do
			if string.find(m, "graffiti-swep/color", 1, true) then idx = i - 1 break end
		end
		indexCouleur[mdl] = idx
	end
	if idx then ent:SetSubMaterial(idx, "!" .. materiauCouleur(col):GetName()) end
end

function SWEP:PreDrawViewModel(vm)
	vm:SetSkin(self:GetModele() - 1)  
	teindre(vm, self:RGB())
	local chiffon = self:GetChiffon()
	for _, nom in ipairs(OS_CHIFFON) do
		local b = vm:LookupBone(nom)
		if b then vm:ManipulateBoneScale(b, chiffon and ECHELLE_UN or ECHELLE_NULLE) end
	end
end

 
function SWEP:PostDrawViewModel(vm)
	vm:SetSkin(0)
	vm:SetSubMaterial()
	for _, nom in ipairs(OS_CHIFFON) do
		local b = vm:LookupBone(nom)
		if b then vm:ManipulateBoneScale(b, ECHELLE_UN) end
	end
end

 

function SWEP:ModeleMain()
	local chemin = self:CheminModele()
	if not IsValid(self.ModeleCl) then
		self.ModeleCl = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
		if not IsValid(self.ModeleCl) then return end
		self.ModeleCl:SetNoDraw(true)
	elseif self.ModeleCl:GetModel() ~= chemin then
		self.ModeleCl:SetModel(chemin)
	end
	return self.ModeleCl
end

function SWEP:OnRemove()
	if IsValid(self.ModeleCl) then self.ModeleCl:Remove() end
	if S.FermerPalette then S.FermerPalette() end
end

function SWEP:Holster()
	if S.FermerPalette then S.FermerPalette() end
	return true
end

function SWEP:DrawWorldModel()
	local mdl = self:ModeleMain()
	if not IsValid(mdl) then self:DrawModel() return end

	local owner = self:GetOwner()
	local pos, ang = self:GetPos(), self:GetAngles()
	if IsValid(owner) then
		local b = owner:LookupBone("ValveBiped.Bip01_R_Hand")
		local m = b and owner:GetBoneMatrix(b)
		if m then pos, ang = LocalToWorld(MAIN_POS, MAIN_ANG, m:GetTranslation(), m:GetAngles()) end
	end
	mdl:SetPos(pos)
	mdl:SetAngles(ang)
	mdl:SetupBones()
	teindre(mdl, self:RGB())
	mdl:DrawModel()
end

 

local emetteur

function SWEP:PosBuse()
	local owner = self:GetOwner()
	if owner == LocalPlayer() and not owner:ShouldDrawLocalPlayer() then
		local vm = owner:GetViewModel()
		local b = IsValid(vm) and vm:LookupBone("spray")
		local m = b and vm:GetBoneMatrix(b)
		if m then return LocalToWorld(BUSE_OS, angle_zero, m:GetTranslation(), m:GetAngles()) end
	elseif IsValid(self.ModeleCl) then
		return self.ModeleCl:LocalToWorld(BUSE_PROP)
	end
end

 
 
function SWEP:Brume()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	 
	if owner ~= LocalPlayer() and owner:GetPos():DistToSqr(EyePos()) > 2000 * 2000 then return end
	if (self.ProchaineParticule or 0) > CurTime() then return end
	self.ProchaineParticule = CurTime() + 0.025

	local depart = owner:GetShootPos()
	local tr = util.TraceLine({ start = depart, endpos = depart + owner:GetAimVector() * S.PORTEE, filter = owner })
	local pos = self:PosBuse() or (depart + owner:GetAimVector() * 12)
	local dir = (tr.HitPos - pos):GetNormalized()

	if not emetteur or not emetteur:IsValid() then emetteur = ParticleEmitter(pos) end
	emetteur:SetPos(pos)
	local col = self:RGB()
	local p = emetteur:Add("particle/particle_smokegrenade", pos)
	if p then
		p:SetVelocity(dir * math.Rand(250, 350) + owner:GetVelocity() + VectorRand() * 10)
		p:SetDieTime(math.Rand(0.25, 0.4))
		p:SetStartAlpha(self.Solvant and 70 or 120)
		p:SetEndAlpha(0)
		p:SetStartSize(0.5)
		p:SetEndSize(math.Rand(5, 9))
		p:SetRoll(math.Rand(0, 360))
		p:SetColor(col.r, col.g, col.b)
		p:SetAirResistance(300)
		p:SetCollide(true)
	end
end

 

function SWEP:DrawHUD()
	if S.DessinerJauge then S.DessinerJauge(self) end
end

