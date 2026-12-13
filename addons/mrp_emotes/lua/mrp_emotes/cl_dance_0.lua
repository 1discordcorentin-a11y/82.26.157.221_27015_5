-- oink.industries
-- lua source: addons/mrp_emotes/lua/mrp_emotes/cl_dance.lua






























MRP_Emotes = MRP_Emotes or {}

 
 
 






MRP_Emotes.MyDances = MRP_Emotes.MyDances or {}
MRP_Emotes.AllDances = MRP_Emotes.AllDances or false

 
function MRP_Emotes.HasDance(pose)
	if not MRP_Emotes.Sellable(pose) then return true end
	if pose.free or MRP_Emotes.AllDances then return true end

	return MRP_Emotes.MyDances[pose.id] == true
end

net.Receive("mrp_emotes.Owned", function()
	MRP_Emotes.AllDances = net.ReadBool()

	table.Empty(MRP_Emotes.MyDances)

	for _ = 1, net.ReadUInt(MRP_Emotes.Bits) do
		local pose = MRP_Emotes.Get(net.ReadUInt(MRP_Emotes.Bits))

		if pose then MRP_Emotes.MyDances[pose.id] = true end
	end

	hook.Run("MRP.DancesChanged")
end)

 
 
 

local function formatGold(ug)
	if MRP_Gold and MRP_Gold.Format then return MRP_Gold.Format(ug) end

	return ("%.4f G"):format(ug / 1e6)
end

 
function MRP_Emotes.PriceLabel(pose)
	local money = MRP_Emotes.PriceFor(LocalPlayer(), pose, "money")
	local gold = MRP_Emotes.Price(pose, "gold")

	if money and gold then
		return ("%s ou %s"):format(MRP.Money(money), formatGold(gold))
	end

	if gold then return formatGold(gold) end
	if money then return MRP.Money(money) end

	return nil
end

 
 
 
function MRP_Emotes.OpenPurchase(pose)
	if not MRP_Emotes.Sellable(pose) then return end

	local choices = {}
	local money = MRP_Emotes.PriceFor(LocalPlayer(), pose, "money")
	local gold = MRP_Emotes.Price(pose, "gold")

	if money then
		choices[#choices + 1] = {
			label = ("Payer %s"):format(MRP.Money(money)),
			data = { gold = false, price = money },
		}
	end

	if gold then
		choices[#choices + 1] = {
			label = ("Payer %s"):format(formatGold(gold)),
			data = { gold = true, price = gold },
		}
	end

	if #choices == 0 then return end

	local tier = MRP_Emotes.Tiers[pose.tier or ""]
	local subtitle = tier and ("Danse %s. Achetée une fois, elle est à vous sur tous vos personnages.")
		:format(tier.name:lower())
		or "Émote. Achetée une fois, elle est à vous sur tous vos personnages."

	MRP.Choose(("Acheter « %s »"):format(pose.name), choices, function(_, _, data)
		net.Start("mrp_emotes.Buy")
			net.WriteUInt(pose.index, MRP_Emotes.Bits)
			net.WriteBool(data.gold)
			net.WriteUInt(data.price, 32)
		net.SendToServer()
	end, { subtitle = subtitle })
end

 
 
 






MRP_Emotes.DanceDrivers = MRP_Emotes.DanceDrivers or {}

local Drivers = MRP_Emotes.DanceDrivers


















local maps = {}

local function boneMap(ent, anim)
	local model = ent:GetModel() or ""
	local map = maps[model]

	if map then return map end

	 
	 
	 
	 
	ent:SetupBones()

	local parents, complete = MRP.BoneParents(ent)
	if not parents then return nil end

	local n = parents.n

	map = { model = model, n = n, bone = {}, parent = {}, complete = complete }

	for i = 0, n - 1 do
		map.bone[i] = false
		map.parent[i] = parents[i]
	end

	local found = 0

	for _, short in ipairs(MRP_Emotes.DanceBones) do
		local name = "ValveBiped.Bip01_" .. short
		local i, j = ent:LookupBone(name), anim:LookupBone(name)

		if i and j then
			map.bone[i] = j
			found = found + 1
		end
	end

	 
	 
	if found == 0 then return nil end

	map.found = found
	if complete then maps[model] = map end

	return map
end

 
 
 
local function weight(d, now)
	if d.stop then
		return d.exit > 0 and math.Clamp(1 - (now - d.stop) / d.exit, 0, 1) or 0
	end

	return d.enter > 0 and math.Clamp((now - d.start) / d.enter, 0, 1) or 1
end

 
 
local orig, danced = {}, {}












local function prepare(ent, d)
	local anim = d.anim
	if not IsValid(anim) then return end

	local now = d.sys and SysTime() or CurTime()
	local yaw = d.yaw

	if d.follow then
		yaw = ent:IsPlayer() and ent:EyeAngles().y or ent:GetAngles().y
	end

	anim:SetPos(ent:GetPos())
	anim:SetAngles(Angle(0, yaw, 0))
	anim:SetCycle(((now - d.start) % d.dur) / d.dur)
	anim:InvalidateBoneCache()
	anim:SetupBones()

	d.pret = FrameNumber()
end

 
 
 
local function build(ent, count)
	local d = Drivers[ent]
	if not d then return end

	local anim = d.anim
	if not IsValid(anim) then return end

	local now = d.sys and SysTime() or CurTime()
	local w = weight(d, now)

	if w <= 0 then return end

	 
	 
	if not d.pret or FrameNumber() - d.pret > 2 then return end

	 
	 
	 
	local map = d.map
	if not map or map.model ~= ent:GetModel() then return end

	local n = math.min(count, map.n)

	for i = 0, n - 1 do orig[i] = ent:GetBoneMatrix(i) end

	










	local scale = ent:GetModelScale() or 1
	if scale <= 0 then scale = 1 end

	local scaled = math.abs(scale - 1) > 0.001

	if scaled then
		local inv = Vector(1 / scale, 1 / scale, 1 / scale)

		for i = 0, n - 1 do
			if orig[i] then orig[i]:Scale(inv) end
		end
	end

	MRP_Emotes.Retarget(n, map, orig, function(j) return anim:GetBoneMatrix(j) end, danced,
		d.pose.move and ent:GetPos() or nil, ent:GetPos(), scale)

	local up = scaled and Vector(scale, scale, scale) or nil

	for i = 0, n - 1 do
		local o, new = orig[i], danced[i]

		if o and new then
			if w < 1 then
				 
				 
				local m = Matrix()
				m:SetTranslation(LerpVector(w, o:GetTranslation(), new:GetTranslation()))
				m:SetAngles(LerpAngle(w, o:GetAngles(), new:GetAngles()))
				if up then m:Scale(up) end

				ent:SetBoneMatrix(i, m)
			else
				if up then new = Matrix(new) new:Scale(up) end

				ent:SetBoneMatrix(i, new)
			end
		end
	end

	for i = 0, n - 1 do orig[i], danced[i] = nil, nil end
end

 
 
 
 
 
 
 
function MRP_Emotes.DanceStart(ent, pose, start, opts)
	if not (IsValid(ent) and MRP_Emotes.IsDance(pose)) then return false end

	MRP_Emotes.DanceRemove(ent)

	opts = opts or {}

	




	if not file.Exists(MRP_Emotes.DanceModel, "GAME") then return false end

	local anim = ClientsideModel(MRP_Emotes.DanceModel, RENDERGROUP_OTHER)
	if not IsValid(anim) then return false end

	local seq = anim:LookupSequence(pose.seq)

	if not seq or seq < 0 then
		anim:Remove()

		return false
	end

	anim:SetNoDraw(true)
	anim:ResetSequence(seq)
	anim:SetPlaybackRate(0)

	local d = {
		pose = pose,
		anim = anim,
		dur = math.max(anim:SequenceDuration(seq), 0.05),
		start = start or (opts.sys and SysTime() or CurTime()),
		enter = pose.enterTime or pose.enter or 0.25,
		exit = pose.exitTime or pose.exit or 0.3,
		sys = opts.sys,
		follow = opts.follow or pose.move,
		yaw = ent:IsPlayer() and ent:EyeAngles().y or ent:GetAngles().y,
	}

	d.map = boneMap(ent, anim)
	d.cb = ent:AddCallback("BuildBonePositions", build)
	Drivers[ent] = d

	return true
end

 
function MRP_Emotes.DanceStop(ent)
	local d = Drivers[ent]
	if not d or d.stop then return end

	d.stop = d.sys and SysTime() or CurTime()
end

 
function MRP_Emotes.DanceRemove(ent)
	local d = Drivers[ent]
	if not d then return end

	if IsValid(ent) and d.cb then ent:RemoveCallback("BuildBonePositions", d.cb) end
	if IsValid(d.anim) then d.anim:Remove() end

	Drivers[ent] = nil
end

 
function MRP_Emotes.IsDancing(ent)
	return Drivers[ent] ~= nil
end







hook.Add("PreRender", "MRP_Emotes.DancePrepare", function()
	if not next(Drivers) then return end

	for ent, d in pairs(Drivers) do
		if IsValid(ent) then prepare(ent, d) end
	end
end)

hook.Add("Think", "MRP_Emotes.DanceCleanup", function()
	if not next(Drivers) then return end

	for ent, d in pairs(Drivers) do
		if not IsValid(ent) then
			if IsValid(d.anim) then d.anim:Remove() end

			Drivers[ent] = nil
		elseif d.stop and weight(d, d.sys and SysTime() or CurTime()) <= 0 then
			MRP_Emotes.DanceRemove(ent)
		elseif IsValid(d.anim) and (not d.map or not d.map.complete or d.map.model ~= ent:GetModel()) then
			 
			 
			d.map = boneMap(ent, d.anim)
		end
	end
end)






for ent, d in pairs(Drivers) do
	if IsValid(ent) then
		if d.cb then ent:RemoveCallback("BuildBonePositions", d.cb) end

		d.cb = ent:AddCallback("BuildBonePositions", build)
	end
end

table.Empty(maps)

for ent, d in pairs(Drivers) do
	if IsValid(ent) and IsValid(d.anim) then d.map = boneMap(ent, d.anim) end
end

