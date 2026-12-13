-- oink.industries
-- lua source: addons/mrp_combat/lua/weapons/mrp_combat_poings/cl_init.lua
include("shared.lua")











local GUARD = { up = 1.6, back = 2.5, tilt = 7, inward = 4 }
local KICK = { down = 5, back = 2 }

local function guardOf(wep)
	local M = MRP_Combat
	return M and M.GuardWeight and M.GuardWeight(wep, CurTime()) or 0
end

function SWEP:GetViewModelPosition(pos, ang)
	local M = MRP_Combat
	if not M then return pos, ang end

	local g = guardOf(self)

	if g > 0 then
		ang = Angle(ang.p, ang.y, ang.r)
		ang:RotateAroundAxis(ang:Right(), GUARD.tilt * g)
		pos = pos + ang:Up() * (GUARD.up * g) - ang:Forward() * (GUARD.back * g)
	end

	local L = M.Legs
	local _, env = L and L.Kick and L.Kick(self:GetOwner())

	if env and env > 0 then
		pos = pos - ang:Up() * (KICK.down * env) - ang:Forward() * (KICK.back * env)
	end

	return pos, ang
end









local ARMS = {}

local function armBones(vm)
	local model = vm:GetModel() or ""
	local list = ARMS[model]
	if list ~= nil then return list or nil end

	list = {}

	for side, name in pairs({ [1] = "ValveBiped.Bip01_L_UpperArm", [-1] = "ValveBiped.Bip01_R_UpperArm" }) do
		local top = vm:LookupBone(name)

		if top then
			for i = 0, vm:GetBoneCount() - 1 do
				local p = i

				while p and p >= 0 do
					if p == top then
						list[#list + 1] = { i, side }
						break
					end

					p = vm:GetBoneParent(p)
				end
			end
		end
	end

	ARMS[model] = #list > 0 and list or false

	return ARMS[model] or nil
end

local function squeeze(vm)
	local ply = LocalPlayer()
	local wep = IsValid(ply) and ply:GetActiveWeapon()
	if not IsValid(wep) or wep:GetClass() ~= "mrp_combat_poings" or vm:GetOwner() ~= ply then return end

	local g = guardOf(wep)
	if g <= 0 then return end

	local list = armBones(vm)
	if not list then return end

	local right = vm:GetAngles():Right() * (GUARD.inward * g)

	for _, e in ipairs(list) do
		local m = vm:GetBoneMatrix(e[1])

		if m then
			m:SetTranslation(m:GetTranslation() + right * e[2])
			vm:SetBoneMatrix(e[1], m)
		end
	end
end

 
 
function SWEP:PreDrawViewModel(vm)
	local view = MRP_Combat and MRP_Combat.View
	if view and (view.Active() or (view.Victim and view.Victim())) then return true end

	if IsValid(vm) and not vm.mrpCombatSqueeze then
		vm.mrpCombatSqueeze = vm:AddCallback("BuildBonePositions", squeeze)
	end
end

 
function SWEP:DrawWorldModel() end

function SWEP:DrawWorldModelTranslucent() end

 
function SWEP:DoDrawCrosshair()
	local view = MRP_Combat and MRP_Combat.View
	if view and (view.Active() or (view.Victim and view.Victim())) then return true end
end

