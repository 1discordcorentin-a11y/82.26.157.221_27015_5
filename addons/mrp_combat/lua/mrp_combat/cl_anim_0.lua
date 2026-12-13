-- oink.industries
-- lua source: addons/mrp_combat/lua/mrp_combat/cl_anim.lua





















local M = MRP_Combat

local Clamp = math.Clamp

M.Hooked = M.Hooked or {}

 
 
 
 

 
 
 

local O, N = M.NewPose(), M.NewPose()
local mat = Matrix()

local function build(ent, count)
	if not IsValid(ent) then return end

	local L, add = M.BuildLayers(ent, CurTime())
	if not L then return end

	local r = M.Rigs[M.RigKey(ent)]
	if not r or r.n ~= ent:GetBoneCount() then return end

	local n = M.ReadPose(ent, r, O, count)

	M.Compose(r, O, L, add, N)

	for i = 0, n - 1 do
		if N.changed[i] then
			ent:SetBoneMatrix(i, M.ToMatrix(mat, N.qx[i], N.qy[i], N.qz[i], N.qw[i], N.px[i], N.py[i], N.pz[i], N.s[i]))
		end
	end
end

 
M._build = build

 
 
 

local SX_MINS, SX_MAXS = Vector(-150, -150, -10), Vector(150, 150, 130)










local nextState = 0

hook.Add("Think", "MRP_Combat.Anim", function()
	for _, ply in player.Iterator() do
		if not M.Hooked[ply] and not ply:IsDormant() then
			M.Hooked[ply] = ply:AddCallback("BuildBonePositions", build)
		end
	end

	 
	 
	local now = RealTime()
	if now < nextState then return end
	nextState = now + 0.1

	for _, ply in player.Iterator() do
		if not ply:IsDormant() then
			 
			if M.Rigs[M.RigKey(ply)] == nil then M.RigFor(ply) end

			




			local sx = M.InSuplex(ply)

			if sx and not ply.mrpCombatBounds then
				ply.mrpCombatBounds = { ply:GetRenderBounds() }
				ply:SetRenderBounds(SX_MINS, SX_MAXS)
			elseif not sx and ply.mrpCombatBounds then
				ply:SetRenderBounds(ply.mrpCombatBounds[1], ply.mrpCombatBounds[2])
				ply.mrpCombatBounds = nil
			end
		end
	end
end)

hook.Add("EntityRemoved", "MRP_Combat.Anim", function(ent)
	M.Hooked[ent] = nil
end)

 
 
 















local function readHead(ent)
	local V = M.View
	if not (V and V.koRag == ent and ent.mrpHeads) then return end

	local m = ent:GetBoneMatrix(ent.mrpHeads[1])
	if not m then return end

	ent.mrpHeadPos, ent.mrpHeadAng = m:GetTranslation(), m:GetAngles()
end

 
hook.Add("MRP.RagdollDraw", "MRP_Combat.KO", function(rag)
	local V = M.View
	if V and V.koRag == rag then return false end
end)

 
hook.Add("MRP.RagdollBones", "MRP_Combat.KO", readHead)

local HEADS = {}

 
function M.HeadBones(ent)
	local model = ent:GetModel() or ""
	local list = HEADS[model]
	if list then return list end

	local head = ent:LookupBone("ValveBiped.Bip01_Head1")
	if not head then return nil end

	list = { head }

	for i = 0, ent:GetBoneCount() - 1 do
		local p = ent:GetBoneParent(i)

		while p and p >= 0 do
			if p == head then
				list[#list + 1] = i
				break
			end

			p = ent:GetBoneParent(p)
		end
	end

	HEADS[model] = list

	return list
end







local function corpseOf(ply)
	local c = IsValid(ply) and ply:IsPlayer() and ply:GetNW2Entity("mrp_combat.corpse")
	return IsValid(c) and c or nil
end

hook.Add("CreateClientsideRagdoll", "MRP_Combat.Corpse", function(owner, rag)
	if corpseOf(owner) and IsValid(rag) then rag:SetNoDraw(true) end
end)

timer.Create("MRP_Combat.Corpse", 0.25, 0, function()
	for _, ply in player.Iterator() do
		if not ply:Alive() and corpseOf(ply) then
			local rag = ply:GetRagdollEntity()
			if IsValid(rag) and not rag:GetNoDraw() then rag:SetNoDraw(true) end
		end
	end
end)





for ent, id in pairs(M.Hooked) do
	if IsValid(ent) then
		ent:RemoveCallback("BuildBonePositions", id)
		M.Hooked[ent] = ent:AddCallback("BuildBonePositions", build)
	else
		M.Hooked[ent] = nil
	end
end

table.Empty(M.Rigs)

 
 
 

local function receive(d)
	if not (istable(d) and istable(d.data)) then return end

	M.ClipData = d.data
	M.ClipScale = d.scale or M.ClipScale
	M.LoadClips()
end

receive(MRP.Sync.Get("mrp_combat.clips"))
MRP.Sync.OnChange("mrp_combat.clips", "MRP_Combat", receive)

