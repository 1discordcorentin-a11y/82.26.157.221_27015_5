-- oink.industries
-- lua source: addons/mrp_bank/lua/weapons/mrp_bank_atm_card/shared.lua













AddCSLuaFile()

SWEP.PrintName = "Cartes bancaires"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "Clic droit : changer de carte. Utilisez-la à un distributeur."
SWEP.Category = "ModernlyRP"

SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 1
SWEP.SlotPos = 9
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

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

function SWEP:SetupDataTables()
	self:NetworkVar("String", 0, "Summary")    
	self:NetworkVar("Int", 0, "Selected")
end

function SWEP:Initialize()
	self:SetHoldType("normal")

	if SERVER then self.mrpCards = self.mrpCards or {} end
end

function SWEP:PrimaryAttack() end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.3)

	if not SERVER then return end

	local count = #(self.mrpCards or {})

	if count < 2 then return end

	self:SetSelected(self:GetSelected() % count + 1)
end

function SWEP:Reload() end

function SWEP:ShouldDrawViewModel() return false end

if CLIENT then
	function SWEP:DrawWorldModel() end

	 
	function SWEP:Cards()
		local raw = self:GetSummary()

		if raw ~= self.mrpSummaryRaw then
			self.mrpSummaryRaw = raw
			self.mrpSummary = util.JSONToTable(raw or "") or {}
		end

		return self.mrpSummary or {}
	end

	function SWEP:DrawHUD()
		if not MRP or not MRP.Draw then return end

		local cards = self:Cards()
		local sel = self:GetSelected()
		local card = cards[sel]

		if not card then return end

		







		local S = MRP.SH
		local w, h = S(240), S(142)
		local x, y = ScrW() - w - S(30), ScrH() - h - S(134)
		local r = S(MRP.Radius.LG)

		MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayBg)
		MRP.Draw.Outline(x, y, w, h, r, MRP.SH(1), MRP.Color.OverlayBorder)

		local ink = MRP.Color.OverlayText
		local soft = MRP.Color.OverlayMuted
		local logo = MRP.S(MRP.LogoSize.Min)

		MRP.Draw.Text("BANQUE", MRP.Font.HudMicro, x + S(16), y + S(15), soft)
		MRP.Logo.DrawMark(x + w - S(12) - logo, y + S(10), logo, nil, true)
		 
		MRP.Draw.RoundedBox(x + S(16), y + S(42), S(34), S(25), S(MRP.Radius.SM), MRP.Alpha(MRP.Color.Warning, 220))
		MRP.Draw.Text("•••• " .. tostring(card.d or "????"), MRP.Font.HudNumber, x + S(16), y + S(74), ink)
		MRP.Draw.Text(MRP.Upper(tostring(card.n or "")), MRP.Font.HudStrong, x + S(16), y + h - S(26), ink)

		if #cards > 1 then
			MRP.Draw.Text(("%d / %d  clic droit"):format(sel, #cards), MRP.Font.HudText,
				x + w - S(16), y + h - S(26), soft, TEXT_ALIGN_RIGHT)
		end
	end
end

