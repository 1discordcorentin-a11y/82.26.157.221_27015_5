-- oink.industries
-- lua source: addons/mrp_police/lua/weapons/mrp_balisage/cl_init.lua
include("shared.lua")






local B = MRP_Balisage

function SWEP:Initialize()
	self:SetHoldType("normal")
	self.mrpIdx = self.mrpIdx or 1
	self.mrpRot = self.mrpRot or 0
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.3)
	if not IsFirstTimePredicted() then return end

	if self.mrpPos then
		net.Start("mrp_balisage.Place")
			net.WriteUInt(self.mrpIdx or 1, 2)
			net.WriteUInt(self.mrpRot or 0, 3)
		net.SendToServer()
	elseif self.mrpWhy then
		surface.PlaySound("buttons/button10.wav")
	end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.2)
	if not IsFirstTimePredicted() then return end

	self.mrpIdx = (self.mrpIdx or 1) % #B.Objets + 1
	if MRP.Sticker then MRP.Sticker.Mark("mrp_balisage.objet") end
	surface.PlaySound("buttons/lightswitch2.wav")
end

 
function SWEP:Reload()
	if not IsFirstTimePredicted() then return end
	if (self.mrpNextRot or 0) > CurTime() then return end

	self.mrpNextRot = CurTime() + 0.25
	self.mrpRot = ((self.mrpRot or 0) + 1) % (360 / B.RotStep)
end

function SWEP:Think()
	local ply = self:GetOwner()
	if ply ~= LocalPlayer() then return end

	if B.CountOf(ply) >= B.Max() then
		self.mrpPos, self.mrpAng = nil, nil
		self.mrpWhy = ("Vos %d objets sont posés : reprenez-en un (%s maintenu dessus)."):format(B.Max(), MRP.Keys.Bind("+use"))
		return
	end

	local pos, ang = B.Placement(ply, self.mrpIdx or 1, self.mrpRot or 0)
	self.mrpPos, self.mrpAng, self.mrpWhy = pos, pos and ang or nil, not pos and ang or nil
end

function SWEP:DrawHUD()
	if B.DrawMenu then B.DrawMenu(self) end
end

function SWEP:DrawWorldModel() end

function SWEP:OnRemove()
	if B.ClearGhost then B.ClearGhost() end
end

function SWEP:Holster()
	if B.ClearGhost then B.ClearGhost() end
	return true
end

