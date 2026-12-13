-- oink.industries
-- lua source: addons/mrp_bank/lua/weapons/mrp_bank_convoy_card/shared.lua












AddCSLuaFile()

SWEP.PrintName = "Carte Brinks"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "Clic gauche sur un digicode : présenter la carte. Elle n'ouvre que sur le site d'une mission en cours."
SWEP.Category = "ModernlyRP"

SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 1
SWEP.SlotPos = 8
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

local REACH = 95
local PRESENT = 0.45    
local LED = 1.6         

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "BadgeAt")
	self:NetworkVar("Bool", 0, "BadgeOk")
end

function SWEP:Initialize()
	self:SetHoldType("normal")
end

 
function SWEP:SetBadge(ok)
	self:SetBadgeOk(ok == true)
	self:SetBadgeAt(CurTime())
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1.2)

	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	owner:SetAnimation(PLAYER_ATTACK1)

	if CLIENT and IsFirstTimePredicted() then self.mrpPresentAt = RealTime() end
	if not SERVER then return end

	local tr = util.TraceLine({
		start = owner:GetShootPos(),
		endpos = owner:GetShootPos() + owner:GetAimVector() * REACH,
		filter = owner,
	})

	if MRP_Bank and MRP_Bank.Badge and MRP_Bank.Badge.Present then
		MRP_Bank.Badge.Present(owner, tr.Entity)
	end
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

function SWEP:ShouldDrawViewModel() return false end

if not CLIENT then return end

 
 
 

 
function SWEP:LedState()
	local at = self:GetBadgeAt()
	if at <= 0 or CurTime() - at > LED then return 0 end

	return self:GetBadgeOk() and 1 or 2
end

 
function SWEP:PresentFrac()
	local at = self.mrpPresentAt
	if not at then return 0 end

	local t = (RealTime() - at) / PRESENT
	if t >= 1 then return 0 end

	return math.sin(t * math.pi)
end

local function validModel(path)
	return path and util.IsValidModel(path)
end

local function cardModel(self, which)
	local cfg = MRP_Bank and MRP_Bank.ConvoyCardModel
	local path = cfg and cfg[which]

	if not validModel(path) then return nil end

	local key = "mrpCard_" .. which
	local mdl = self[key]

	if not IsValid(mdl) then
		mdl = ClientsideModel(path, RENDERGROUP_OPAQUE)
		if not IsValid(mdl) then return nil end

		mdl:SetNoDraw(true)
		self[key] = mdl
	end

	return mdl
end

function SWEP:OnRemove()
	if IsValid(self.mrpCard_view) then self.mrpCard_view:Remove() end
	if IsValid(self.mrpCard_world) then self.mrpCard_world:Remove() end
end

function SWEP:Holster()
	self:OnRemove()
	return true
end

 
 
 

function SWEP:DrawWorldModel(flags)
	local owner = self:GetOwner()
	local mdl = cardModel(self, "world")

	if not IsValid(owner) or not mdl then return end

	local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
	if not bone then return end

	local m = owner:GetBoneMatrix(bone)
	if not m then return end

	local pos, ang = LocalToWorld(Vector(4, -2.5, 0), Angle(0, 0, 180), m:GetTranslation(), m:GetAngles())

	mdl:SetPos(pos)
	mdl:SetAngles(ang)
	mdl:SetSkin(self:LedState())
	mdl:SetupBones()
	mdl:DrawModel(flags)
end

 
 
 

 
local function serial(ply)
	return ("BR-%05d"):format(tonumber(util.CRC(ply:SteamID64() or ply:Nick())) % 100000)
end








local FIELD_SCALE = 0.0044
local FIELD_INK = Color(15, 15, 20)
local FIELD_FONT = "MRPBankConvoyCardField"

surface.CreateFont(FIELD_FONT, { font = "Roboto", size = 40, weight = 700, extended = true })

local function drawFields(mdl, ply)
	local fields = {
		{ "nom", string.sub(MRP.Upper and MRP.Upper(ply:Nick()) or string.upper(ply:Nick()), 1, 22) },
		{ "matricule", nil },
	}

	for _, f in ipairs(fields) do
		local id = mdl:LookupAttachment(f[1])
		local att = id and id > 0 and mdl:GetAttachment(id)

		if att then
			cam.Start3D2D(att.Pos + att.Ang:Up() * 0.01, att.Ang, FIELD_SCALE)
				draw.SimpleText(f[2] or ("BR-%05d"):format(tonumber(util.CRC(ply:SteamID64() or ply:Nick())) % 100000),
					FIELD_FONT, 8, 4, FIELD_INK)
			cam.End3D2D()
		end
	end
end

local function ledColor(state)
	if state == 1 then return MRP.Color.Success end
	if state == 2 then return MRP.Color.Danger end

	return MRP.Color.OverlayTrack or MRP.Color.OverlayMuted
end

function SWEP:DrawHUD()
	if not MRP or not MRP.Draw then return end

	local ply = self:GetOwner()
	if not IsValid(ply) then return end

	local state = self:LedState()
	local push = self:PresentFrac()
	local mdl = cardModel(self, "view")

	if mdl then
		local eye, ang = EyePos(), EyeAngles()
		local pos = eye + ang:Forward() * (13 + push * 6) + ang:Right() * (6 - push * 4) - ang:Up() * (5 - push * 2)

		cam.Start3D(eye, ang)
			mdl:SetPos(pos)
			mdl:SetAngles(ang + Angle(0, 180 - push * 25, 0))
			mdl:SetSkin(state)
			mdl:SetupBones()
			mdl:DrawModel()
			drawFields(mdl, ply)
		cam.End3D()

		return
	end

	




	local S = MRP.SH
	local w, h = S(240), S(142)
	local x, y = ScrW() - w - S(30), ScrH() - h - S(134) - push * S(40)
	local r = S(MRP.Radius.LG)

	MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayBg)
	MRP.Draw.Outline(x, y, w, h, r, S(1), state == 0 and MRP.Color.OverlayBorder or ledColor(state))

	local ink, soft = MRP.Color.OverlayText, MRP.Color.OverlayMuted
	local brand = MRP_Bank and MRP_Bank.ConvoyCardModel and MRP_Bank.ConvoyCardModel.brand or "BRINKS"

	MRP.Draw.Text(brand, MRP.Font.HudStrong, x + S(16), y + S(16), ink)
	MRP.Draw.Text("TRANSPORT DE FONDS", MRP.Font.HudMicro, x + S(16), y + S(38), soft)

	 
	MRP.Draw.RoundedBox(x + S(16), y + S(58), S(34), S(25), S(MRP.Radius.SM), MRP.Alpha(MRP.Color.Warning, 220))
	MRP.Draw.RoundedBox(x + w - S(30), y + S(16), S(12), S(12), MRP.Radius.Pill, ledColor(state))

	MRP.Draw.Text(serial(ply), MRP.Font.HudNumber, x + S(16), y + S(92), ink)
	MRP.Draw.Text(MRP.Upper(ply:Nick()), MRP.Font.HudText, x + S(16), y + h - S(24), soft)
end

