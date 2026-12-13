-- oink.industries
-- lua source: addons/mrp_style/lua/mrp_style/sh_anim.lua




















MRP_Style = MRP_Style or {}

local S = MRP_Style

 
function S.Worn(ply, kind)
	return ply:GetNW2String(S.NW[kind], "")
end

 
function S.WornItem(ply, kind)
	local id = ply:GetNW2String(S.NW[kind], "")
	if id == "" then return nil end

	local item = S.ById[id]

	return item and item.kind == kind and item or nil
end






local EMPTY_HANDS = { normal = true, [""] = true }

function S.HandsEmpty(ply)
	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) then return true end

	local ht = wep.GetHoldType and wep:GetHoldType() or ""

	return EMPTY_HANDS[ht or ""] == true
end

local PRONE_NW = "mrp_prone.at"

 
 
 
function S.CanStyle(ply)
	if not ply:Alive() then return false end
	if ply:InVehicle() then return false end
	if ply:GetMoveType() ~= MOVETYPE_WALK then return false end
	if not ply:OnGround() then return false end
	if ply:Crouching() then return false end
	if ply:WaterLevel() >= 2 then return false end
	if ply:GetNW2Int(PRONE_NW, 0) ~= 0 then return false end

	if MRP_Emotes and MRP_Emotes.Current and MRP_Emotes.Current(ply) then return false end

	 
	if MRP_Boissons and MRP_Boissons.DrunkFactor and MRP_Boissons.DrunkFactor(ply) > 0 then return false end

	 
	if MRP_Muscu and MRP_Muscu.EnSerie and MRP_Muscu.EnSerie(ply) then return false end

	if CLIENT and MRP_Emotes and MRP_Emotes.IsDancing and MRP_Emotes.IsDancing(ply) then
		return false
	end

	return S.HandsEmpty(ply)
end

 
 
 
 
 
 
 
function S.State(ply, velocity)
	local speed = velocity and velocity:Length2D() or 0

	if speed < 4 then return "idle" end

	local walk = ply:GetWalkSpeed() or 160

	if speed <= walk + 15 then return "walk" end

	return "run"
end

 
 
 

local lookup = {}

local function sequence(ply, name)
	if not name then return -1 end

	local model = ply:GetModel() or ""
	local byName = lookup[model]

	if not byName then
		byName = {}
		lookup[model] = byName
	end

	local id = byName[name]

	if id == nil then
		id = ply:LookupSequence(name) or -1
		byName[name] = id
	end

	return id
end

S.Sequence = sequence

 
 
 
function S.NativeFor(ply, state)
	if state == "idle" then
		local item = S.WornItem(ply, "idle")
		if not item then return nil end

		 
		local name = item.idle or (item.layer and "idle_all_01")

		return ACT_MP_STAND_IDLE, sequence(ply, name)
	end

	if state == "run" then
		local run = S.WornItem(ply, "run")
		if run and run.run then return ACT_MP_RUN, sequence(ply, run.run) end

		return nil
	end

	local item = S.WornItem(ply, "walk")
	if not item then return nil end

	if state == "walk" then
		local name = item.walk or (item.layer and "walk_all")
		if not name then return nil end

		return ACT_MP_WALK, sequence(ply, name)
	end

	return nil
end








hook.Add("CalcMainActivity", "MRP_Style.Anim", function(ply, velocity)
	local act, seq = S.NativeFor(ply, S.State(ply, velocity))

	 
	if not act or not seq or seq < 0 then return end

	if not S.CanStyle(ply) then return end

	return act, seq
end)























































S.LayerKeys = { "lean", "chest", "head", "tilt", "twist", "roll", "hips", "bob", "nod", "shrug",
	"pump", "armsOut", "swing", "elbow", "jerk" }

local TAU = math.pi * 2

local function shape(x, jerk)
	if not jerk or jerk == 1 then return x end

	local a = math.abs(x) ^ jerk

	return x < 0 and -a or a
end









local function v(L, key, w) return (L[key] or 0) * w end

local function bone(pose, name)
	local p = pose[name]

	if not p then
		p = {}
		pose[name] = p
	end

	return p
end

 
local function turn(pose, name, pitch, yaw, roll)
	local p = bone(pose, name)
	local a = p.angBuf

	if not a then
		a = Angle()
		p.angBuf = a
	end

	a:SetUnpacked(pitch, yaw, roll)

	p.ang = (pitch ~= 0 or yaw ~= 0 or roll ~= 0) and a or nil
	p.move, p.ik, p.side, p.w = nil, nil, nil, nil
end

 
 
 
 
 
 
 
function S.LayerPose(L, c, w, pose)
	pose = pose or {}

	local j = L.jerk
	local arm = shape(math.sin(TAU * (c + 0.06)), j)
	local step = shape(math.cos(TAU * 2 * c), j)
	local side = shape(-math.cos(TAU * c), j)

	 
	local lean, chest, twist, roll = v(L, "lean", w), v(L, "chest", w), v(L, "twist", w) * arm, -v(L, "roll", w) * side

	local pelvis = bone(pose, "Pelvis")
	local move = pelvis.moveBuf

	if not move then
		move = Vector()
		pelvis.moveBuf = move
	end

	move:SetUnpacked(0, v(L, "hips", w) * side, v(L, "bob", w) * step)
	pelvis.move, pelvis.ang, pelvis.ik = move, nil, nil

	 
	turn(pose, "Spine", lean * 0.3, twist * 0.2, roll * 0.5)
	turn(pose, "Spine1", lean * 0.3, twist * 0.3, roll * 0.3)
	turn(pose, "Spine2", lean * 0.4 - chest * 0.6, twist * 0.5, roll * 0.2)
	turn(pose, "Spine4", -chest * 0.4, 0, 0)

	 
	local back = -(lean + 0) * 0.6 + chest * 0.5
	local nod = -v(L, "nod", w) * step
	local head = v(L, "head", w)

	turn(pose, "Neck1", (head + back) * 0.4, -twist * 0.45, -roll * 0.4)
	turn(pose, "Head1", (head + back) * 0.6 + nod, -twist * 0.45, v(L, "tilt", w) - roll * 0.4)

	 
	local shrug, pump = v(L, "shrug", w), v(L, "pump", w) * arm

	 
	turn(pose, "L_Clavicle", 0, 0, shrug - pump)
	turn(pose, "R_Clavicle", 0, 0, -(shrug + pump))

	 
	local out, swing, elbow = v(L, "armsOut", w), v(L, "swing", w) * arm, v(L, "elbow", w)

	turn(pose, "L_UpperArm", swing, 0, out)
	turn(pose, "R_UpperArm", -swing, 0, -out)
	turn(pose, "L_Forearm", -elbow, 0, 0)
	turn(pose, "R_Forearm", -elbow, 0, 0)

	 
	 
	if L.ik then
		for k = 1, 2 do
			local s = k == 1 and "L" or "R"
			local t = L.ik[s]

			if t then
				local upper = pose[s .. "_UpperArm"]
				upper.ang, upper.move, upper.ik, upper.side, upper.w = nil, nil, t, s == "L" and 1 or -1, w

				local fore = pose[s .. "_Forearm"]
				fore.ang, fore.move, fore.ik = nil, nil, nil
			end
		end
	end

	return pose
end

S.LayerBones = { "Pelvis", "Spine", "Spine1", "Spine2", "Spine4", "Neck1", "Head1",
	"L_Clavicle", "R_Clavicle", "L_UpperArm", "R_UpperArm", "L_Forearm", "R_Forearm",
	"L_Hand", "R_Hand" }





function S.LayerMap(ent)
	local n = ent:GetBoneCount()
	if not n or n <= 0 then return nil end

	local map = { model = ent:GetModel(), n = n, parent = {}, name = {}, idx = {} }

	for i = 0, n - 1 do map.parent[i] = ent:GetBoneParent(i) end

	for _, short in ipairs(S.LayerBones) do
		local i = ent:LookupBone("ValveBiped.Bip01_" .. short)

		if i then
			map.name[i] = short
			map.idx[short] = i
		end
	end

	return map
end

 
 
 




















local function rotateBetween(from, to, w)
	local a, b = from:GetNormalized(), to:GetNormalized()
	local axis = a:Cross(b)
	local len = axis:Length()

	if len < 1e-5 then return nil end

	local deg = math.deg(math.atan2(len, a:Dot(b))) * (w or 1)
	local ang = Angle(0, 0, 0)
	ang:RotateAroundAxis(axis / len, deg)

	local R = Matrix()
	R:SetAngles(ang)

	return R
end

local function localTranslation(parent, child)
	return (parent:GetInverse() * child):GetTranslation()
end

 
local function ikTarget(t, side, pelvis, shoulder, Y, scale)
	local left = Y * Vector(0, 1, 0)
	local half = math.abs((shoulder - pelvis):Dot(left))
	local lat = side * ((t.a or 0) * half + (t.b or 0) * scale)

	local target = pelvis + Y * Vector((t.x or 0) * scale, lat, (t.z or 0) * scale)
	local pole = t.pole or { 0, 1, 0 }
	local poleDir = Y * Vector(pole[1], side * pole[2], pole[3])

	return target, poleDir
end

 
local function solveElbow(S0, T, L1, L2, poleDir)
	local d = T - S0
	local dist = math.Clamp(d:Length(), math.abs(L1 - L2) + 0.01, L1 + L2 - 0.01)
	local dir = d:GetNormalized()

	local along = (L1 * L1 - L2 * L2 + dist * dist) / (2 * dist)
	local h = math.sqrt(math.max(L1 * L1 - along * along, 0))

	local p = poleDir - dir * poleDir:Dot(dir)
	if p:LengthSqr() < 1e-6 then p = Vector(0, 0, -1) end
	p:Normalize()

	return S0 + dir * along + p * h
end

 
local Y, Yi, R, T = Matrix(), Matrix(), Matrix(), Matrix()
local YAW, POS = Angle(), Vector()
local aim = {}    

 
 
 
 
 
 
 
 
 
function S.LayerApply(map, n, orig, pose, yaw, out, pool)
	YAW:SetUnpacked(0, yaw, 0)
	Y:Identity()
	Y:SetAngles(YAW)
	Yi:Set(Y)
	Yi:InvertTR()

	for k in pairs(aim) do aim[k] = nil end

	for i = 0, n - 1 do
		local o = orig[i]
		local m

		if o then
			local p = map.parent[i]

			if pool then
				m = pool[i]

				if not m then
					m = Matrix()
					pool[i] = m
				end
			else
				m = Matrix()
			end

			 
			 
			 
			 
			 
			 
			 
			local follow = false

			if p and p >= 0 and out[p] and orig[p] then
				T:Set(orig[p])

				if T:Invert() then
					T:Mul(o)

					local tx, ty, tz = T:GetField(1, 4), T:GetField(2, 4), T:GetField(3, 4)
					follow = tx * tx + ty * ty + tz * tz < 2304
				end
			end

			if follow then
				m:Set(out[p])
				m:Mul(T)
			else
				m:Set(o)
			end

			local name = map.name[i]
			local b = name and pose[name]

			if b then
				local px, py, pz = m:GetField(1, 4), m:GetField(2, 4), m:GetField(3, 4)

				if b.ang then
					 
					 
					 
					 
					R:Identity()
					R:SetAngles(b.ang)

					T:Set(Y)
					T:Mul(R)
					T:Mul(Yi)
					T:Mul(m)
					m:Set(T)

					POS:SetUnpacked(px, py, pz)
					m:SetTranslation(POS)
				end

				if b.move then
					 
					local mx, my, mz = b.move:Unpack()

					POS:SetUnpacked(
						px + Y:GetField(1, 1) * mx + Y:GetField(1, 2) * my + Y:GetField(1, 3) * mz,
						py + Y:GetField(2, 1) * mx + Y:GetField(2, 2) * my + Y:GetField(2, 3) * mz,
						pz + Y:GetField(3, 1) * mx + Y:GetField(3, 2) * my + Y:GetField(3, 3) * mz)
					m:SetTranslation(POS)
				end

				 
				 
				if b.ik then
					local side = name:sub(1, 1)
					local fi, hi = map.idx[side .. "_Forearm"], map.idx[side .. "_Hand"]
					local pel = map.idx.Pelvis

					if fi and hi and pel and out[pel] and orig[fi] and orig[hi] then
						local pos = Vector(px, py, pz)
						local scale = o:GetScale().x
						local elbow0 = m * localTranslation(o, orig[fi])
						local wrist0 = (m * (o:GetInverse() * orig[fi])) * localTranslation(orig[fi], orig[hi])

						local L1, L2 = (elbow0 - pos):Length(), (wrist0 - elbow0):Length()
						local target, poleDir = ikTarget(b.ik, b.side, out[pel]:GetTranslation(), pos, Y, scale)
						local elbow = solveElbow(pos, target, L1, L2, poleDir)

						local Rb = rotateBetween(elbow0 - pos, elbow - pos, b.w)

						if Rb then
							m = Rb * m
							m:SetTranslation(pos)
						end

						aim[fi] = { target = target, w = b.w }
					end
				end
			end

			local a = aim[i]

			if a then
				local hi = map.idx[name:sub(1, 1) .. "_Hand"]
				local epos = m:GetTranslation()
				local wrist = m * localTranslation(o, orig[hi])
				local Rb = rotateBetween(wrist - epos, a.target - epos, a.w)

				if Rb then
					m = Rb * m
					m:SetTranslation(epos)
				end
			end
		end

		out[i] = m
	end

	return out
end

