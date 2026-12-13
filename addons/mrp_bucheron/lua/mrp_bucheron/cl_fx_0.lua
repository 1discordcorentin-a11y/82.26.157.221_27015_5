-- oink.industries
-- lua source: addons/mrp_bucheron/lua/mrp_bucheron/cl_fx.lua
















local B = MRP_Bucheron

local UP = Vector(0, 0, 1)

local function fx() return MRP.Fx end

local function burst(pos, kind, opts)
	local f = fx()
	if f and f.Burst then f.Burst(pos, kind, opts) end
end

local function floatText(pos, text, opts)
	local f = fx()
	if f and f.FloatText then f.FloatText(pos, text, opts) end
end

local function treeLength(tree)
	if not tree.mrpFxLen then
		local mins, maxs = tree:GetModelBounds()
		tree.mrpFxLen = math.max(150, (maxs.z - mins.z) * B.TreeType(tree).scale)
	end
	return tree.mrpFxLen
end

 
local function landing(tree, yaw)
	local base = B.TrunkPos(tree)
	local p = base + Angle(0, yaw, 0):Forward() * treeLength(tree) * 0.75
	local tr = util.TraceLine({ start = p + UP * 120, endpos = p - UP * 400, mask = MASK_SOLID_BRUSHONLY })
	return tr.Hit and tr.HitPos or p
end

 
 
 

local trees, nextScan = {}, 0

hook.Add("Think", "MRP_Bucheron.Fx", function()
	local me = LocalPlayer()
	if not IsValid(me) then return end
	local now = CurTime()

	if now > nextScan then
		nextScan = now + 1
		trees = ents.FindByClass(B.Classes.tree)
	end

	local eye = me:EyePos()
	for _, tree in ipairs(trees) do
		if IsValid(tree) and tree:GetPos():DistToSqr(eye) < 1800 * 1800 then
			local s = tree:GetState()
			local base = B.TrunkPos(tree)
			local cut = base + UP * B.CutHeight

			if s == B.T_STANDING then
				local p = tree:GetProgress()
				local step = p > 0.88 and 2 or (p > 0.7 and 1 or 0)
				local was = tree.mrpFxCrack or 0
				if step > was then
					floatText(cut + UP * 20, step == 2 and "CRAC !" or "Crac…", { ton = step == 2 and "ko" or nil })
				end
				tree.mrpFxCrack = step

				 
				if now - tree:GetLastCut() < 0.15 and (tree.mrpFxChip or 0) < now then
					tree.mrpFxChip = now + 0.35
					local cutter = tree:GetCutter()
					local toward = IsValid(cutter) and (cutter:GetPos() - base) or (eye - base)
					toward.z = 0
					toward:Normalize()
					burst(cut + toward * (B.TreeType(tree).radius + 2), "copeaux", { n = 6 })
				end

				 
				if B.Rares and B.Rares[tree:GetNW2String(B.NW_RARE, "")] and (tree.mrpFxRare or 0) < now then
					tree.mrpFxRare = now + 4
					burst(base + UP * treeLength(tree) * 0.7, "feuilles", { n = 5 })
				end
			elseif s == B.T_FALLING and tree.mrpFxSeen ~= B.T_FALLING then
				floatText(cut + UP * 30, "Ça tombe !", { ton = "ko" })
				local f = fx()
				if f and f.Shake and me:GetPos():DistToSqr(base) < 600 * 600 then f.Shake(0.3, 0.4) end
			elseif s == B.T_STUMP and tree.mrpFxSeen ~= B.T_STUMP and now - tree:GetStateStart() < 1 then
				local land = landing(tree, tree:GetFallYaw())
				burst(land + UP * 20, "feuilles", { n = 24 })
				burst(land, "poussiere", { n = 14 })
				burst(cut, "eclats", { n = 10 })
				local f = fx()
				if f and f.Shake and me:GetPos():DistToSqr(land) < 900 * 900 then f.Shake(0.6, 0.6) end
			end

			if s ~= B.T_STANDING then tree.mrpFxCrack = 0 end
			tree.mrpFxSeen = s
		end
	end
end)

 
 
 

local function stake(pos, col, size)
	 
	render.DrawBeam(pos, pos + UP * 34 * size, 3 * size, 0, 1, col)
	render.DrawBeam(pos + UP * 30 * size, pos + UP * 34 * size + Vector(6, 0, 0) * size, 6 * size, 0, 1, col)
	local a, b = Vector(14, 14, 1) * size, Vector(14, -14, 1) * size
	render.DrawBeam(pos - a, pos + a, 2, 0, 1, col)
	render.DrawBeam(pos - b, pos + b, 2, 0, 1, col)
end

local function dashed(from, to, col)
	local n = 10
	for i = 0, n - 1, 2 do
		render.DrawBeam(LerpVector(i / n, from, to), LerpVector((i + 1) / n, from, to), 3, 0, 1, col)
	end
end

local beam = Material("sprites/physbeama")

hook.Add("PostDrawTranslucentRenderables", "MRP_Bucheron.Mark", function(depth, sky)
	if depth or sky then return end
	local me = LocalPlayer()
	if not IsValid(me) or not B.IsLumberjack(me) then return end
	if not B.Flag or not B.Flag("mark_enabled") then return end

	render.SetMaterial(beam)
	local eye = me:EyePos()
	local aimed = B.HoldingSaw() and B.AimedTree and B.AimedTree(me) or nil

	for _, tree in ipairs(trees) do
		if IsValid(tree) and tree:GetState() == B.T_STANDING and tree:GetPos():DistToSqr(eye) < 900 * 900 then
			local mark = tree:GetNW2Float(B.NW_MARK, -1)
			if mark >= 0 then
				local spot = landing(tree, mark)
				local ok = false

				 
				if tree == aimed then
					local base = B.TrunkPos(tree)
					local yaw = (base - me:GetPos()):Angle().y
					ok = math.abs(math.AngleDifference(yaw, mark)) <= B.Num("mark_tolerance")
					local col = ok and MRP.Alpha(MRP.Color.Success, 230) or MRP.Alpha(MRP.Color.OverlayText, 140)
					dashed(base + UP * 6, landing(tree, yaw) + UP * 6, col)
				end

				stake(spot, ok and MRP.Alpha(MRP.Color.Success, 240) or MRP.Alpha(MRP.Color.Primary, 220), ok and 1.2 or 1)
			end
		end
	end
end)

