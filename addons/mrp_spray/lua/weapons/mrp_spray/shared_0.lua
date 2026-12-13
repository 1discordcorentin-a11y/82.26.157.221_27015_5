-- oink.industries
-- lua source: addons/mrp_spray/lua/weapons/mrp_spray/shared.lua














SWEP.PrintName = "Bombe de peinture"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Purpose = "Peindre les murs de la ville."
SWEP.Instructions = "Clic gauche maintenu : peindre\nR : secouer la bombe\nClic droit maintenu : essuyer les coulures\nC : couleur"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.ViewModel = "models/weapons/z_city/c_spraypaint.mdl"
SWEP.WorldModel = "models/props/graffiti-swep-1.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 62
SWEP.HoldType = "slam"
SWEP.Slot = 5
SWEP.SlotPos = 3
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "none"

SWEP.Solvant = false

SWEP.Modeles = {
	"models/props/graffiti-swep-1.mdl",
	"models/props/graffiti-swep-2.mdl",
	"models/props/graffiti-swep-3.mdl",
}

 
SWEP.DureesSeq = { draw = 0.75, idle = 2, shake = 1.2, startsh = 0.27, stopsh = 0.27,
	wipe_in = 0.25, wipe = 0.6, wipe_out = 0.3, rag_out = 0.5, rag_in = 0.5 }

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "Peinture")
	self:NetworkVar("Float", 1, "Melange")
	self:NetworkVar("Bool", 0, "Pulverise")
	self:NetworkVar("Bool", 1, "Essuie")
	self:NetworkVar("Bool", 2, "Chiffon")
	self:NetworkVar("Int", 0, "Modele")
	self:NetworkVar("Int", 1, "Couleur")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	self.Etat = {}
	if self.InitServeur then self:InitServeur() end  
end

function SWEP:RGB()
	if self.Solvant then return MRP_Spray.SOLVANT end
	return MRP_Spray.CouleurDe(self:GetCouleur())
end

function SWEP:CheminModele()
	return self.Modeles[self:GetModele()] or self.Modeles[1]
end

 
 
function SWEP:PrimaryAttack() end
function SWEP:Reload() end
function SWEP:SecondaryAttack() end  

