-- oink.industries
-- lua source: addons/mrp_style/lua/mrp_style/cl_anim.lua






















local S = MRP_Style

S.Layers = S.Layers or {}

local Layers = S.Layers

local FADE = 0.25
local FULL_SPEED = 110    

CreateClientConVar("mrp_style_show", "1", true, false,
	"Voir les démarches et postures des autres joueurs (0 : animations d'origine)", 0, 1)

local maps = {}

local function mapFor(ent)
	local model = ent:GetModel() or ""
	local map = maps[model]

	if map then return map end

	map = S.LayerMap(ent)
	if not map then return nil end

	 
	 
	 
	 
	local roots = 0

	for i = 0, map.n - 1 do
		if map.parent[i] < 0 then roots = roots + 1 end
	end

	if roots > 4 then return nil end

	maps[model] = map

	return map
end

local function approach(cur, target, dt)
	if target > cur then return math.min(target, cur + dt / FADE) end

	return math.max(target, cur - dt / FADE)
end

 
 
 
local bufA, bufB, bufC = {}, {}, {}
local poolB, poolC = {}, {}
local poseW, poseI = {}, {}

local function build(ent, count)
	local d = Layers[ent]
	if not d then return end

	local now = RealTime()
	local dt = math.Clamp(now - (d.last or now), 0, 0.1)
	d.last = now

	local walkItem, idleItem, walkOn, idleOn, speedW

	if d.forced then
		local f = d.forced
		walkItem = f.kind == "walk" and f or nil
		idleItem = f.kind == "idle" and f or nil
		walkOn, idleOn, speedW = walkItem ~= nil, idleItem ~= nil, 1
	else
		walkItem, idleItem = S.WornItem(ent, "walk"), S.WornItem(ent, "idle")

		local vel = ent:GetVelocity()
		local state = S.CanStyle(ent) and S.State(ent, vel)

		walkOn = state == "walk" and walkItem ~= nil and walkItem.layer ~= nil
		idleOn = state == "idle" and idleItem ~= nil and idleItem.layer ~= nil
		speedW = math.Clamp(vel:Length2D() / FULL_SPEED, 0, 1)
	end

	 
	if walkItem and walkItem.layer then d.walk = walkItem end
	if idleItem and idleItem.layer then d.idle = idleItem end

	if d.forced then
		d.ww, d.wi = walkOn and 1 or 0, idleOn and 1 or 0
	else
		d.ww = approach(d.ww, walkOn and 1 or 0, dt)
		d.wi = approach(d.wi, idleOn and 1 or 0, dt)
	end

	 
	d.speed = Lerp(math.min(1, dt * 8), d.speed or 0, speedW)

	local ww = d.ww * d.speed
	local wi = d.wi

	if (ww <= 0.01 or not d.walk) and (wi <= 0.01 or not d.idle) then return end

	local map = mapFor(ent)
	if not map then return end

	local n = math.min(count, map.n)

	for i = 0, n - 1 do bufA[i] = ent:GetBoneMatrix(i) end

	local yaw = d.forced and ent:GetAngles().y or ent:GetRenderAngles().y
	local cycle = ent:GetCycle() % 1
	local cur = bufA

	if ww > 0.01 and d.walk then
		S.LayerApply(map, n, cur, S.LayerPose(d.walk.layer, cycle, ww, poseW), yaw, bufB, poolB)
		cur = bufB
	end

	if wi > 0.01 and d.idle then
		S.LayerApply(map, n, cur, S.LayerPose(d.idle.layer, cycle, wi, poseI), yaw, bufC, poolC)
		cur = bufC
	end

	for i = 0, n - 1 do
		if cur[i] then ent:SetBoneMatrix(i, cur[i]) end
		bufA[i], bufB[i], bufC[i] = nil, nil, nil
	end
end

local function attach(ent, forced)
	local d = Layers[ent]

	if not d then
		d = { ww = 0, wi = 0, speed = 0 }
		d.cb = ent:AddCallback("BuildBonePositions", build)
		Layers[ent] = d
	end

	d.forced = forced

	return d
end

local function detach(ent)
	local d = Layers[ent]
	if not d then return end

	if IsValid(ent) and d.cb then ent:RemoveCallback("BuildBonePositions", d.cb) end

	Layers[ent] = nil
end

 
function S.LayerPreview(ent, item)
	if item and item.layer then
		attach(ent, item)
	else
		detach(ent)
	end
end

local function wants(ply)
	local walk, idle = S.WornItem(ply, "walk"), S.WornItem(ply, "idle")

	return (walk and walk.layer) or (idle and idle.layer)
end

local nextScan = 0

hook.Add("Think", "MRP_Style.Layer", function()
	for ent in pairs(Layers) do
		if not IsValid(ent) then Layers[ent] = nil end
	end

	local now = RealTime()
	if now < nextScan then return end
	nextScan = now + 0.5

	local lp = LocalPlayer()
	if not IsValid(lp) then return end

	local origin = lp:GetPos()
	local range = S.AnimDistance() ^ 2
	local show = GetConVar("mrp_style_show")
	local others = not show or show:GetBool()

	for _, ply in player.Iterator() do
		local want = wants(ply) and not ply:IsDormant()
			and (ply == lp or (others and ply:GetPos():DistToSqr(origin) <= range))

		if want and not Layers[ply] then
			attach(ply)
		elseif not want and Layers[ply] then
			detach(ply)
		end
	end
end)






table.Empty(maps)

for ent, d in pairs(Layers) do
	if IsValid(ent) and d.cb then
		ent:RemoveCallback("BuildBonePositions", d.cb)
		d.cb = ent:AddCallback("BuildBonePositions", build)
	end

	d.ww, d.wi, d.speed = d.ww or d.w or 0, d.wi or 0, d.speed or 0
end

for ent, d in pairs(S.Drivers or {}) do
	if IsValid(ent) and d.cb then ent:RemoveCallback("BuildBonePositions", d.cb) end
	if IsValid(d.anim) then d.anim:Remove() end
end

S.Drivers = nil

