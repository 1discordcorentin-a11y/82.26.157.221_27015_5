-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police/cl_pose.lua












local P = MRP_Police
local CFG = P.Config

local posed = {}           
local nextRefresh = 0
 
 
 
local nextScan = 0

local function apply(ply)
	for bone, ang in pairs(CFG.Pose) do
		local id = ply:LookupBone(bone)

		if id then ply:ManipulateBoneAngles(id, ang) end
	end

	posed[ply] = ply:GetModel()
end

local function clear(ply)
	if IsValid(ply) then
		for bone in pairs(CFG.Pose) do
			local id = ply:LookupBone(bone)

			if id then ply:ManipulateBoneAngles(id, angle_zero) end
		end
	end

	posed[ply] = nil
end

hook.Add("Think", "MRP_Police.Pose", function()
	local now = RealTime()

	if now < nextScan then return end
	nextScan = now + 0.1

	local refresh = now >= nextRefresh

	if refresh then nextRefresh = now + 0.5 end

	for ply in pairs(posed) do
		if not IsValid(ply) then
			posed[ply] = nil
		elseif not P.EstMenotte(ply) then
			clear(ply)
		end
	end

	for _, ply in player.Iterator() do
		if P.EstMenotte(ply) and (posed[ply] ~= ply:GetModel() or refresh) then
			apply(ply)
		end
	end
end)

 
 
 

local HAS_WORLD = file.Exists(CFG.WristModel, "GAME")
local cuffs

local function cuffsModel()
	if not HAS_WORLD then return nil end

	if not IsValid(cuffs) then
		cuffs = ClientsideModel(CFG.WristModel, RENDERGROUP_OPAQUE)

		if not IsValid(cuffs) then
			HAS_WORLD = false
			return nil
		end

		cuffs:SetNoDraw(true)
	end

	return cuffs
end

 
 
 
local function bone(ply, name)
	local id = ply:LookupBone(name)

	return id and ply:GetBonePosition(id) or nil
end

hook.Add("PostPlayerDraw", "MRP_Police.Cuffs", function(ply)
	if not P.EstMenotte(ply) then return end

	local rHand, lHand = bone(ply, "ValveBiped.Bip01_R_Hand"), bone(ply, "ValveBiped.Bip01_L_Hand")
	local rArm, lArm = bone(ply, "ValveBiped.Bip01_R_Forearm"), bone(ply, "ValveBiped.Bip01_L_Forearm")

	if not (rHand and lHand and rArm and lArm) then return end

	local mdl = cuffsModel()

	if not mdl then return end

	local y = lHand - rHand
	local span = y:Length()

	if span < 0.5 then return end

	y:Normalize()

	local x = (rHand - rArm) + (lHand - lArm)
	x = x - y * x:Dot(y)

	if x:LengthSqr() < 0.01 then return end

	x:Normalize()

	local m = Matrix()
	m:SetForward(x)
	m:SetRight(-y)
	m:SetUp(x:Cross(y))

	 
	 
	mdl:SetModelScale(math.Clamp(span / CFG.CuffsSpacing, 0.6, 1.1))
	mdl:SetPos((rHand + lHand) * 0.5 + x * CFG.CuffsForward)
	mdl:SetAngles(m:GetAngles())
	mdl:SetupBones()
	mdl:DrawModel()
end)

hook.Add("ShutDown", "MRP_Police.Pose", function()
	for ply in pairs(posed) do clear(ply) end
	if IsValid(cuffs) then cuffs:Remove() end
end)

