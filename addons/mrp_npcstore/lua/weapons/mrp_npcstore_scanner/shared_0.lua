-- oink.industries
-- lua source: addons/mrp_npcstore/lua/weapons/mrp_npcstore_scanner/shared.lua


















AddCSLuaFile()

local K = MRP_NPCStore and MRP_NPCStore.Clerk

local MODEL = "models/modernlyrp/commerce/v2/scannette.mdl"
local HANDS_VM = "models/weapons/c_pistol.mdl"
local VIEW_FALLBACK = "models/weapons/c_medkit.mdl"
local WORLD_FALLBACK = "models/weapons/w_medkit.mdl"

local hasModel = util.IsValidModel(MODEL)

SWEP.PrintName = "Scanner de caisse"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Instructions = "Clic gauche : scanner. Clic droit : prix. Recharger : annuler la vente."
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.ViewModel = hasModel and HANDS_VM or VIEW_FALLBACK
SWEP.WorldModel = hasModel and MODEL or WORLD_FALLBACK
SWEP.UseHands = true
SWEP.ViewModelFOV = 56
SWEP.HoldType = "pistol"

SWEP.Slot = 1
SWEP.SlotPos = 4
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

 
SWEP.SKIN_READY, SWEP.SKIN_OK, SWEP.SKIN_ERROR = 0, 1, 2

 
local SCAN_DELAY = 0.25
 
local LASER_TIME = 0.18
local FLICK_TIME = 0.3

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "ScanTime")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
	self:SendWeaponAnim(ACT_VM_DRAW)

	return true
end

 
function SWEP:SetScanResult(ok)
	self:SetSkin(ok and self.SKIN_OK or self.SKIN_ERROR)
	self.mrpSkinReset = CurTime() + 0.6
end

function SWEP:Think()
	if self.mrpSkinReset and CurTime() > self.mrpSkinReset then
		self.mrpSkinReset = nil
		self:SetSkin(self.SKIN_READY)
	end
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + SCAN_DELAY)

	local owner = self:GetOwner()

	if not IsValid(owner) then return end

	self:SetScanTime(CurTime())

	local S = MRP_NPCStore

	if SERVER and S and S.ScanFor then
		local ok = S.ScanFor(owner)

		if ok ~= nil then self:SetScanResult(ok) end
	end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.6)

	local S = MRP_NPCStore

	if SERVER and S and S.PricesFor then S.PricesFor(self:GetOwner()) end
end

function SWEP:Reload()
	if (self.mrpNextReload or 0) > CurTime() then return end

	self.mrpNextReload = CurTime() + 1

	local S = MRP_NPCStore

	if SERVER and S and S.CancelSaleFor then S.CancelSaleFor(self:GetOwner()) end
end

function SWEP:LaserOn()
	local t = self:GetScanTime()

	return t > 0 and CurTime() - t < LASER_TIME
end

if CLIENT then
	 
	local HIDE = "!mrp_npcstore_scanner_hide"

	CreateMaterial("mrp_npcstore_scanner_hide", "VertexLitGeneric", {
		["$basetexture"] = "tools/toolsinvisible",
		["$no_draw"] = 1,
	})

	local function laserGroup(ent)
		local id = ent:FindBodygroupByName("laser")

		return id and id >= 0 and id or nil
	end

	 
	 
	 
	 
	local function scanLight(self, ent, dir)
		if not self:LaserOn() or not IsValid(ent) then return end

		local att = ent:GetAttachment(ent:LookupAttachment("laser"))
		local d = att and DynamicLight(self:EntIndex())

		if not d then return end

		d.pos = att.Pos + dir * 6
		d.r, d.g, d.b = 255, 36, 28
		d.brightness = 1
		d.size = 48
		d.decay = 1500
		d.dietime = CurTime() + 0.05
	end

	function SWEP:ScannerModel()
		if IsValid(self.mrpScanner) then return self.mrpScanner end

		local mdl = ClientsideModel(MODEL, RENDERGROUP_VIEWMODEL)

		if not IsValid(mdl) then return end

		mdl:SetNoDraw(true)
		self.mrpScanner = mdl

		return mdl
	end

	function SWEP:DropScanner(vm)
		if IsValid(self.mrpScanner) then self.mrpScanner:Remove() end

		self.mrpScanner = nil

		if IsValid(vm) then vm:SetMaterial("") end
	end

	function SWEP:PreDrawViewModel(vm)
		if hasModel and vm:GetModel() == HANDS_VM then vm:SetMaterial(HIDE) end
	end

	function SWEP:PostDrawViewModel(vm)
		if not hasModel or vm:GetModel() ~= HANDS_VM then return end

		vm:SetMaterial("")

		local mdl = self:ScannerModel()

		if not mdl then return end

		if mdl:GetParent() ~= vm then
			mdl:SetParent(vm)
			mdl:AddEffects(EF_BONEMERGE)
		end

		mdl:SetSkin(self:GetSkin())

		local id = laserGroup(mdl)

		if id then mdl:SetBodygroup(id, self:LaserOn() and 1 or 0) end

		mdl:SetupBones()
		mdl:DrawModel()

		scanLight(self, mdl, EyeAngles():Forward())
	end

	function SWEP:DrawWorldModel()
		if hasModel then
			local id = laserGroup(self)

			if id then self:SetBodygroup(id, self:LaserOn() and 1 or 0) end
		end

		self:DrawModel()

		local owner = self:GetOwner()

		if hasModel and IsValid(owner) then scanLight(self, self, owner:GetAimVector()) end
	end

	 
	function SWEP:GetViewModelPosition(pos, ang)
		local t = self:GetScanTime()
		local k = t > 0 and (CurTime() - t) / FLICK_TIME or 1

		if k < 1 then
			local s = math.sin(k * math.pi)

			ang:RotateAroundAxis(ang:Right(), -2.5 * s)
			pos = pos + ang:Forward() * (0.6 * s)
		end

		return pos, ang
	end

	function SWEP:Holster()
		local owner = self:GetOwner()

		self:DropScanner(IsValid(owner) and owner:GetViewModel() or nil)

		return true
	end

	function SWEP:OnRemove()
		local owner = self:GetOwner()

		self:DropScanner(IsValid(owner) and owner.GetViewModel and owner:GetViewModel() or nil)
	end

	function SWEP:DrawHUD()
		if not MRP or not MRP.Draw or not MRP.SH then return end

		local SH = MRP.SH
		local text = "Clic gauche : scanner   -   Clic droit : prix   -   " .. MRP.Keys.Bind("+reload") .. " : annuler"

		MRP.Draw.Text(text, MRP.Font.HudMicro, ScrW() / 2, ScrH() - SH(28), MRP.Color.OverlayMuted,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	end
else
	function SWEP:Holster()
		return true
	end
end

 
function SWEP:OnDrop()
	if SERVER then self:Remove() end
end

SWEP.mrpClerkTool = true
SWEP.mrpK = K

