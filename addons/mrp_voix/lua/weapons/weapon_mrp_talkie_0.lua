-- oink.industries
-- lua source: addons/mrp_voix/lua/weapons/weapon_mrp_talkie.lua






























SWEP.PrintName    = "Talkie-walkie"
SWEP.Author       = "ModernlyRP"
SWEP.Instructions = "Clic gauche : choisir son canal."
SWEP.Category     = "ModernlyRP"

SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.Slot    = 1
SWEP.SlotPos = 7

SWEP.ViewModel    = "models/realistic_police/radio/c_radio.mdl"
SWEP.WorldModel   = "models/realistic_police/radio/w_radio.mdl"
SWEP.ViewModelFOV = 62
SWEP.UseHands     = true

SWEP.DrawAmmo      = false
SWEP.DrawCrosshair = false

SWEP.Primary.ClipSize    = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = "none"

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

 
SWEP.ScreenKind = "radio"

function SWEP:Initialize()
	self:SetHoldType("normal")
end

 
 
 

 
function SWEP:Transmitting()
	local owner = self:GetOwner()
	return IsValid(owner) and MRP_Talkie ~= nil and owner:GetNW2Bool(MRP_Talkie.NW_TX, false)
end

 
function SWEP:PlayAnim(act)
	self:SendWeaponAnim(act)

	local vm = IsValid(self:GetOwner()) and self:GetOwner():GetViewModel()
	local len = IsValid(vm) and vm:SequenceDuration() or 0.5

	self.mrpAnimEnds = CurTime() + len
	self.mrpAnim = act
end

function SWEP:Deploy()
	self.mrpRaised = false
	self:PlayAnim(ACT_VM_DRAW)
	return true
end

function SWEP:Holster()
	self.mrpRaised = false
	return true
end






function SWEP:Think()
	if CLIENT then return end

	local tx = self:Transmitting()
	local now = CurTime()
	local busy = self.mrpAnimEnds and now < self.mrpAnimEnds

	if tx and not self.mrpRaised then
		 
		 
		if busy and self.mrpAnim == ACT_VM_DRAW then return end

		self.mrpRaised = true
		self:PlayAnim(ACT_VM_PRIMARYATTACK)
	elseif not tx and self.mrpRaised then
		if busy and self.mrpAnim == ACT_VM_PRIMARYATTACK then return end

		self.mrpRaised = false
		self:PlayAnim(ACT_VM_IDLE_LOWERED)
	elseif not busy and self.mrpAnim ~= nil then
		 
		local loop = self.mrpRaised and ACT_VM_DRAW_DEPLOYED or ACT_VM_IDLE

		if self.mrpAnim ~= loop then
			self:SendWeaponAnim(loop)
			self.mrpAnim = loop
			self.mrpAnimEnds = nil
		end
	end
end

 
 
 

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.5)

	if CLIENT and IsFirstTimePredicted() and MRP_Talkie and MRP_Talkie.OpenMenu then
		MRP_Talkie.OpenMenu()
	end
end

function SWEP:SecondaryAttack() end

 
 
 

if CLIENT then
	 
	local SCREEN_W, SCREEN_H = 2.47, 1.09
	local LIFT = 0.13    
	local TEXT_LIFT = 0.02    
	local PAD = 0.12

	 
	local BG_SCALE = 0.01
	local BG_RADIUS = 6

	 
	 
	local LABEL_H, FREQ_H = 0.27, 0.52

	 
	function SWEP:ScreenText(owner)
		local T = MRP_Talkie
		if not T or not T.Enabled() then return nil end

		local chan = T.ChannelOf(owner)
		if chan then return T.LabelOf(chan), T.FreqOf(chan), owner:GetNW2Bool(T.NW_TX, false) end

		local scan = T.ScanOf(owner)
		if scan then return "Scan " .. T.LabelOf(scan), T.FreqOf(scan), false end

		return nil
	end

	





	local function line(origin, dx, dy, ang, text, font, height, x, y, alignX, alignY, col)
		surface.SetFont(font)
		local fh = select(2, surface.GetTextSize("0")) or 16
		local scale = height / math.max(fh, 1)

		cam.Start3D2D(origin + dx * x + dy * y, ang, scale)
			draw.SimpleText(text, font, 0, 0, col, alignX, alignY)
		cam.End3D2D()
	end

	function SWEP:PostDrawViewModel(vm, _, owner)
		if not IsValid(vm) or not IsValid(owner) then return end

		local label, freq, tx = self:ScreenText(owner)
		if not label then return end    

		






		local bone = vm:LookupBone("r.con_screen")
		if not bone then return end

		local m = vm:GetBoneMatrix(bone)
		if not m then return end

		





		local a = m:GetAngles()
		local dx, dy = -a:Up(), -a:Forward()
		local ang = dx:AngleEx(dx:Cross(-dy))
		local face = m:GetTranslation() + a:Right() * LIFT
		local origin = face + a:Right() * TEXT_LIFT

		




		cam.Start3D2D(face, ang, BG_SCALE)
			MRP.Draw.RoundedBox(0, 0, SCREEN_W / BG_SCALE, SCREEN_H / BG_SCALE,
				BG_RADIUS, MRP.Brand.Peach)
		cam.End3D2D()

		local ink = MRP.Color.OverlayInk

		line(origin, dx, dy, ang, MRP.Upper(label), MRP.Font.WorldMicro, LABEL_H,
			PAD, PAD * 0.7, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, ink)

		if tx then
			line(origin, dx, dy, ang, "TX", MRP.Font.WorldMicro, LABEL_H,
				SCREEN_W - PAD, PAD * 0.7, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP, ink)
		end

		line(origin, dx, dy, ang, freq, MRP.Font.WorldValue, FREQ_H,
			SCREEN_W - PAD, SCREEN_H - PAD * 0.5, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM, ink)
	end
end

