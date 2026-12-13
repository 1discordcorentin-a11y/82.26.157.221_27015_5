-- oink.industries
-- lua source: addons/mrp_combat/lua/mrp_combat/cl_legs.lua
























local M = MRP_Combat
local V = M.View

local L = M.Legs or {}
M.Legs = L

 
local BACK, BACK_FROM, BACK_TO = 24, 15, 70

 
local MIN_DROP = 8

local TINY = Vector(0.001, 0.001, 0.001)

 
 
 

local function smooth(u)
	u = math.Clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

 
function L.Kick(ply)
	local def, t, clip = M.CurrentMove(ply, CurTime())
	if not def or not def.fpv then return nil end

	local imp = clip.events and clip.events.impact or clip.dur * 0.4
	imp = math.max(imp, 0.05)

	local env

	if t < imp then
		env = smooth(t / imp)
	else
		env = 1 - smooth((t - imp) / math.max(clip.dur - imp, 0.05))
	end

	return def, env
end

 
 
 

function L.Wanted(ply)
	if not IsValid(ply) or not ply:Alive() or ply:InVehicle() then return false end
	if GetViewEntity() ~= ply or ply:GetObserverMode() ~= OBS_MODE_NONE then return false end
	if ply:GetMoveType() == MOVETYPE_NOCLIP then return false end

	 
	 
	if not ply:OnGround() and (ply:Crouching() or ply:KeyDown(IN_DUCK)) then return false end
	if not M.Holding(ply) then return false end
	if M.InSuplex(ply) or M.KnockedOut(ply) then return false end
	if MRP_Medic and MRP_Medic.IsDown and MRP_Medic.IsDown(ply) then return false end

	 
	 
	 
	local TP = MRP_ViewFX and MRP_ViewFX.ThirdPerson
	if TP and ((TP.frac or 0) > 0.002 or TP.wanted) then return false end

	 
	if V and ((V.frac or 0) > 0.002 or V.Active() or (V.Victim and V.Victim())) then return false end

	return true
end

 
 
 

 
 
 
local HIDE = {}

local function hiddenBones(ent)
	local model = ent:GetModel() or ""
	local list = HIDE[model]
	if list ~= nil then return list or nil end

	 
	 
	if ent:GetBoneCount() <= 1 then return nil end

	local top = ent:LookupBone("ValveBiped.Bip01_Spine") or ent:LookupBone("ValveBiped.Bip01_Spine1")
	if not top then HIDE[model] = false return nil end

	list = { top = top }

	for i = 0, ent:GetBoneCount() - 1 do
		local p = i

		while p and p >= 0 do
			if p == top then
				list[#list + 1] = i
				break
			end

			p = ent:GetBoneParent(p)
		end
	end

	





	local head = ent:LookupBone("ValveBiped.Bip01_Head1")
	if #list < 2 or (head and not table.HasValue(list, head)) then return nil end

	HIDE[model] = list

	return list
end

local tmp = Matrix()







local bones = {}

function L.Read(ply, shift)
	ply:SetupBones()

	local n = ply:GetBoneCount()

	for i = 0, n - 1 do
		local m = ply:GetBoneMatrix(i)

		if m then m:SetTranslation(m:GetTranslation() + shift) end
		bones[i] = m or false
	end

	for i = n, #bones do bones[i] = nil end

	return n
end








local function write(ent, i, m)
	if ent:GetBoneMatrix(i) then ent:SetBoneMatrix(i, m) end
end

local function build(ent, count)
	local ply = LocalPlayer()
	if not IsValid(ply) or ply:GetModel() ~= ent:GetModel() then return end

	for i = 0, count - 1 do
		local m = bones[i]
		if m then write(ent, i, m) end
	end

	 
	local hide = hiddenBones(ent)
	local base = hide and bones[hide.top]

	if base then
		for _, b in ipairs(hide) do
			if b < count then
				tmp:Set(base)
				tmp:Scale(TINY)
				write(ent, b, tmp)
			end
		end
	end
end

local function dress(ent, ply)
	ent:SetSkin(ply:GetSkin())

	for i = 0, ply:GetNumBodyGroups() - 1 do ent:SetBodygroup(i, ply:GetBodygroup(i)) end

	ent:SetMaterial(ply:GetMaterial())

	 
	for i = 0, #(ply:GetMaterials() or {}) - 1 do
		local s = ply:GetSubMaterial(i) or ""
		if ent:GetSubMaterial(i) ~= s then ent:SetSubMaterial(i, s) end
	end

	ent:SetColor(ply:GetColor())
end

local function colorOf() local p = LocalPlayer() return IsValid(p) and p:GetPlayerColor() or Vector(1, 1, 1) end

local function ensure(ply)
	local model = ply:GetModel()
	local ent = L.Ent

	if IsValid(ent) and ent:GetModel() == model then return ent end
	if IsValid(ent) then ent:Remove() end

	ent = ClientsideModel(model, RENDERGROUP_OPAQUE)
	if not IsValid(ent) then return nil end

	ent:SetNoDraw(true)
	ent:DrawShadow(false)
	ent:SetRenderBounds(Vector(-64, -64, -16), Vector(64, 64, 96))
	ent.GetPlayerColor = colorOf
	ent:AddCallback("BuildBonePositions", build)
	ent.mrpDressAt = 0

	L.Ent = ent

	return ent
end

 
 
 

hook.Add("PostDrawOpaqueRenderables", "MRP_Combat.Legs", function(depth, skybox, sky3d)
	if depth or skybox or sky3d then return end

	local ply = LocalPlayer()

	if not L.Wanted(ply) then
		if IsValid(L.Ent) then L.Ent:Remove() end
		return
	end

	 
	if EyePos():DistToSqr(ply:EyePos()) > 24 * 24 then return end
	 
	if MRP.Cam and MRP.Cam.HidesPlayers and MRP.Cam.HidesPlayers() then return end

	local ent = ensure(ply)
	if not ent then return end

	 
	local pelvis = ply:LookupBone("ValveBiped.Bip01_Pelvis")
	local pp = pelvis and ply:GetBonePosition(pelvis)
	if pp and ply:EyePos().z - pp.z < MIN_DROP then return end

	local now = RealTime()

	if now >= ent.mrpDressAt then
		dress(ent, ply)
		ent.mrpDressAt = now + 0.5
	end

	 
	 
	local ang = ply:EyeAngles()
	local _, kick = L.Kick(ply)
	local down = math.Clamp((ang.p - BACK_FROM) / (BACK_TO - BACK_FROM), 0, 1) * (1 - (kick or 0))

	L.Read(ply, Angle(0, ang.y, 0):Forward() * (-BACK * down))

	





	 
	local hide = hiddenBones(ply)
	if not hide or not bones[hide.top] then return end

	ent:SetPos(ply:GetPos())
	ent:InvalidateBoneCache()
	ent:DrawModel()
end)

hook.Add("ShutDown", "MRP_Combat.Legs", function()
	if IsValid(L.Ent) then L.Ent:Remove() end
end)

 
if IsValid(L.Ent) then L.Ent:Remove() end

 
 
 

 
 
 
function L.View(ply, origin, angles, fov)
	if not L.Wanted(ply) then return nil end

	local def, env = L.Kick(ply)
	if not def or env <= 0.001 then return nil end

	local a = Angle(angles.p + def.fpv.p * env, angles.y + def.fpv.y * env, angles.r + def.fpv.r * env)

	return { origin = origin, angles = a, fov = fov }
end

