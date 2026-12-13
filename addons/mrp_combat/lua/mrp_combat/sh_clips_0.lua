-- oink.industries
-- lua source: addons/mrp_combat/lua/mrp_combat/sh_clips.lua









































MRP_Combat = MRP_Combat or {}

local M = MRP_Combat

local sqrt, floor, min, max, abs = math.sqrt, math.floor, math.min, math.max, math.abs
local sin, cos, acos, rad = math.sin, math.cos, math.acos, math.rad

 
M.Bones = {
	"Pelvis", "Spine", "Spine1", "Spine2", "Spine4", "Neck1", "Head1",
	"R_Clavicle", "R_UpperArm", "R_Forearm", "R_Hand",
	"L_Clavicle", "L_UpperArm", "L_Forearm", "L_Hand",
	"R_Thigh", "R_Calf", "R_Foot", "R_Toe0",
	"L_Thigh", "L_Calf", "L_Foot", "L_Toe0",
}
M.Torso = { "Spine", "Spine1", "Spine2", "Spine4", "Neck1", "Head1" }







M.FingersR = { "R_Finger01", "R_Finger02", "R_Finger1", "R_Finger11", "R_Finger12",
	"R_Finger2", "R_Finger21", "R_Finger22", "R_Finger3", "R_Finger31", "R_Finger32",
	"R_Finger4", "R_Finger41", "R_Finger42" }









M.OpenHand = { axis = "z", finger = 62, thumb = -20 }

 
 
local ROLE = {}
for k, name in ipairs(M.Bones) do
	if name == "Pelvis" then ROLE[k] = 1
	elseif name == "Spine" or name == "Spine1" or name == "Spine2" then ROLE[k] = 2
	elseif k >= 16 then ROLE[k] = 4
	else ROLE[k] = 3 end
end
M.BoneRole = ROLE

 
 
local PITCH_SHARE = { [2] = 0.2, [3] = 0.45, [4] = 0.7 }

 
 
local TWIST_SHARE = { [2] = 1 / 3, [3] = 2 / 3, [4] = 1 }
local PITCH_MAX = 40

 
 
 

local function qmul(ax, ay, az, aw, bx, by, bz, bw)
	return aw * bx + ax * bw + ay * bz - az * by,
		aw * by - ax * bz + ay * bw + az * bx,
		aw * bz + ax * by - ay * bx + az * bw,
		aw * bw - ax * bx - ay * by - az * bz
end

local function qrot(x, y, z, w, vx, vy, vz)
	local tx = 2 * (y * vz - z * vy)
	local ty = 2 * (z * vx - x * vz)
	local tz = 2 * (x * vy - y * vx)

	return vx + w * tx + (y * tz - z * ty),
		vy + w * ty + (z * tx - x * tz),
		vz + w * tz + (x * ty - y * tx)
end

local function qnorm(x, y, z, w)
	local l = sqrt(x * x + y * y + z * z + w * w)
	if l < 1e-9 then return 0, 0, 0, 1 end

	return x / l, y / l, z / l, w / l
end

 
local function qslerp(ax, ay, az, aw, bx, by, bz, bw, t)
	if t <= 0 then return ax, ay, az, aw end
	if t >= 1 then return bx, by, bz, bw end

	local d = ax * bx + ay * by + az * bz + aw * bw

	if d < 0 then
		bx, by, bz, bw, d = -bx, -by, -bz, -bw, -d
	end

	if d > 0.9995 then
		return qnorm(ax + (bx - ax) * t, ay + (by - ay) * t, az + (bz - az) * t, aw + (bw - aw) * t)
	end

	local th = acos(d)
	local s = sin(th)
	local wa, wb = sin((1 - t) * th) / s, sin(t * th) / s

	return ax * wa + bx * wb, ay * wa + by * wb, az * wa + bz * wb, aw * wa + bw * wb
end

 
local function qyawpitch(yaw, pitch)
	local hy, hp = rad(yaw) * 0.5, rad(pitch) * 0.5
	local zy, wy = sin(hy), cos(hy)
	local yp, wp = sin(hp), cos(hp)

	 
	return -zy * yp, wy * yp, zy * wp, wy * wp
end

 
local function qfrom(r11, r12, r13, r21, r22, r23, r31, r32, r33)
	local tr = r11 + r22 + r33
	local x, y, z, w

	if tr > 0 then
		local s = sqrt(tr + 1) * 2
		w = 0.25 * s
		x = (r32 - r23) / s
		y = (r13 - r31) / s
		z = (r21 - r12) / s
	elseif r11 > r22 and r11 > r33 then
		local s = sqrt(1 + r11 - r22 - r33) * 2
		w = (r32 - r23) / s
		x = 0.25 * s
		y = (r12 + r21) / s
		z = (r13 + r31) / s
	elseif r22 > r33 then
		local s = sqrt(1 + r22 - r11 - r33) * 2
		w = (r13 - r31) / s
		x = (r12 + r21) / s
		y = 0.25 * s
		z = (r23 + r32) / s
	else
		local s = sqrt(1 + r33 - r11 - r22) * 2
		w = (r21 - r12) / s
		x = (r13 + r31) / s
		y = (r23 + r32) / s
		z = 0.25 * s
	end

	return qnorm(x, y, z, w)
end

M.Q = { mul = qmul, rot = qrot, slerp = qslerp, yawpitch = qyawpitch, from = qfrom, norm = qnorm }

 
 
 

M.Clips = M.Clips or {}

local function decode(name, def, scale)
	local raw = util.Base64Decode(def.data or "")
	if not raw then
		ErrorNoHalt("[mrp_combat] animation illisible : " .. tostring(name) .. "\n")
		return nil
	end

	local nb = def.nb
	local add = def.kind == "add"
	local stride = (add and 0 or 3) + nb * 4
	local count = floor(#raw / 2)

	if count < stride * def.n then
		ErrorNoHalt(("[mrp_combat] animation tronquee : %s (%d/%d)\n"):format(name, count, stride * def.n))
		return nil
	end

	local v = {}
	local byte = string.byte
	local qs, ps = 1 / scale.q, 1 / scale.pos

	for f = 0, def.n - 1 do
		local base = f * stride

		for j = 1, stride do
			local o = (base + j - 1) * 2 + 1
			local lo, hi = byte(raw, o, o + 1)
			local x = lo + hi * 256
			if x >= 32768 then x = x - 65536 end

			local isPos = not add and j <= 3
			v[base + j] = x * (isPos and ps or qs)
		end
	end

	return {
		name = name, kind = def.kind, fps = def.fps, n = def.n, dur = def.dur,
		loop = def.loop, nb = nb, stride = stride, add = add, v = v,
		events = def.events or {},
	}
end

 
function M.LoadClips()
	local data = M.ClipData or {}
	local scale = M.ClipScale or { pos = 64, q = 32767 }
	local n = 0

	table.Empty(M.Clips)

	for name, def in pairs(data) do
		local clip = decode(name, def, scale)

		if clip then
			M.Clips[name] = clip
			n = n + 1
		end
	end

	 
	if SERVER and M.PublishClips then M.PublishClips() end

	return n
end

 
function M.Clip(name)
	return M.Clips[name]
end

 
 
 
 
function M.Sample(clip, t, out)
	local f

	if clip.loop then
		t = t % clip.dur
	end

	f = max(0, min(t * clip.fps, clip.n - 1))

	local i0 = floor(f)
	local i1 = min(i0 + 1, clip.n - 1)
	local u = f - i0
	local v, stride = clip.v, clip.stride
	local b0, b1 = i0 * stride, i1 * stride
	local j = 1

	if not clip.add then
		for k = 1, 3 do
			out[k] = v[b0 + k] + (v[b1 + k] - v[b0 + k]) * u
		end
		j = 4
	end

	for _ = 1, clip.nb do
		local ax, ay, az, aw = v[b0 + j], v[b0 + j + 1], v[b0 + j + 2], v[b0 + j + 3]
		local bx, by, bz, bw = v[b1 + j], v[b1 + j + 1], v[b1 + j + 2], v[b1 + j + 3]

		if ax * bx + ay * by + az * bz + aw * bw < 0 then
			bx, by, bz, bw = -bx, -by, -bz, -bw
		end

		out[j], out[j + 1], out[j + 2], out[j + 3] = qnorm(
			ax + (bx - ax) * u, ay + (by - ay) * u, az + (bz - az) * u, aw + (bw - aw) * u)
		j = j + 4
	end

	return out
end

 
function M.Fade(t, dur, enter, exit)
	if t < 0 or t >= dur then return 0 end

	local w = 1

	if enter > 0 and t < enter then w = t / enter end
	if exit > 0 and t > dur - exit then w = min(w, (dur - t) / exit) end

	return w * w * (3 - 2 * w)
end

 
 
 









function M.NewPose()
	return {
		ok = {}, qx = {}, qy = {}, qz = {}, qw = {}, px = {}, py = {}, pz = {}, s = {},
		changed = {},
	}
end

 
local T = { w = {}, mode = {}, qx = {}, qy = {}, qz = {}, qw = {}, pw = 0, px = 0, py = 0, pz = 0 }
local D = { w = {}, qx = {}, qy = {}, qz = {}, qw = {} }
local X = { w = {}, qx = {}, qy = {}, qz = {}, qw = {} }
local S = {}

local function target(i, mode, x, y, z, w, weight)
	if weight <= 0 then return end

	local tw = T.w[i]

	if not tw or tw <= 0 then
		T.mode[i], T.w[i] = mode, weight
		T.qx[i], T.qy[i], T.qz[i], T.qw[i] = x, y, z, w

		return
	end

	 
	T.qx[i], T.qy[i], T.qz[i], T.qw[i] = qslerp(T.qx[i], T.qy[i], T.qz[i], T.qw[i], x, y, z, w, weight)
	T.w[i] = tw + (1 - tw) * weight
	T.mode[i] = mode
end

local atan2, deg = math.atan2, math.deg

local function layer(map, L, O)
	local clip = L.clip
	M.Sample(clip, L.t, S)

	local w = L.w
	local parts = L.parts or (clip.kind == "full" and "full" or "upper")
	local doUpper, doLower = parts ~= "lower", parts ~= "upper"

	local ax, ay, az, aw = qyawpitch(L.yaw or 0, 0)

	 
	local cx, cy, cz, cw = S[4], S[5], S[6], S[7]

	if doLower and map[1] then
		local x, y, z, ww = qmul(ax, ay, az, aw, cx, cy, cz, cw)
		target(map[1], 1, x, y, z, ww, w)

		local sc = L.scale or 1
		local rx, ry, rz = qrot(ax, ay, az, aw, S[1] * sc, S[2] * sc, S[3] * sc)
		local pw = T.pw

		rx, ry, rz = (L.ox or 0) + rx, (L.oy or 0) + ry, (L.oz or 0) + rz

		if pw <= 0 then
			T.px, T.py, T.pz, T.pw = rx, ry, rz, w
		else
			T.px = T.px + (rx - T.px) * w
			T.py = T.py + (ry - T.py) * w
			T.pz = T.pz + (rz - T.pz) * w
			T.pw = pw + (1 - pw) * w
		end
	end

	local pitch = parts == "upper" and max(-PITCH_MAX, min(PITCH_MAX, L.pitch or 0)) or 0

	





	local twist = 0
	local pel = map[1]

	if parts == "upper" and O and pel and O.ok[pel] then
		local qx, qy, qz, qw = qmul(ax, ay, az, aw, cx, cy, cz, cw)

		 
		 
		 
		local gx, gy, gz, gw = O.qx[pel], O.qy[pel], O.qz[pel], O.qw[pel]
		local pw = T.w[pel] or 0

		if pw > 0 then
			gx, gy, gz, gw = qslerp(gx, gy, gz, gw, T.qx[pel], T.qy[pel], T.qz[pel], T.qw[pel], pw)
		end

		 
		local dx, dy, dz, dw = qmul(gx, gy, gz, gw, -qx, -qy, -qz, qw)
		twist = deg(atan2(2 * (dw * dz + dx * dy), 1 - 2 * (dy * dy + dz * dz)))
		twist = max(-70, min(70, twist))
	end

	for k = 2, #M.Bones do
		local i = map[k]
		local role = ROLE[k]
		local j = 4 + (k - 1) * 4

		if role == 2 then
			 
			cx, cy, cz, cw = qmul(cx, cy, cz, cw, S[j], S[j + 1], S[j + 2], S[j + 3])

			if i and doUpper then
				local fx, fy, fz, fw = ax, ay, az, aw
				local share = TWIST_SHARE[k]

				if pitch ~= 0 or twist ~= 0 then
					fx, fy, fz, fw = qyawpitch((L.yaw or 0) + twist * (1 - share), pitch * PITCH_SHARE[k])
				end

				local x, y, z, ww = qmul(fx, fy, fz, fw, cx, cy, cz, cw)
				target(i, 1, x, y, z, ww, w)
			end
		elseif i and ((role == 3 and doUpper) or (role == 4 and doLower)) then
			target(i, 2, S[j], S[j + 1], S[j + 2], S[j + 3], w)
		end
	end
end









local function reyaw(map, L, O)
	local pel = map[1]
	if not (pel and O.ok[pel]) then return end

	local qx, qy, qz, qw = O.qx[pel], O.qy[pel], O.qz[pel], O.qw[pel]
	local fx, fy = qrot(qx, qy, qz, qw, 0, 0, 1)
	local d = (L.reyaw - deg(atan2(fy, fx)) + 180) % 360 - 180

	local zx, zy, zz, zw = qyawpitch(d, 0)
	local x, y, z, w = qmul(zx, zy, zz, zw, qx, qy, qz, qw)
	target(pel, 1, x, y, z, w, L.w)

	local ox, oy = L.ox or O.px[pel], L.oy or O.py[pel]
	local rx, ry = qrot(zx, zy, zz, zw, O.px[pel] - ox, O.py[pel] - oy, 0)
	rx, ry = ox + rx, oy + ry

	local pw = T.pw

	if pw <= 0 then
		T.px, T.py, T.pz, T.pw = rx, ry, O.pz[pel], L.w
	else
		T.px = T.px + (rx - T.px) * L.w
		T.py = T.py + (ry - T.py) * L.w
		T.pz = T.pz + (O.pz[pel] - T.pz) * L.w
		T.pw = pw + (1 - pw) * L.w
	end
end

local function openWeight(t, a, b)
	if t <= a or t >= b then return 0 end

	local u = min((t - a) / 0.08, (b - t) / 0.1, 1)

	return u * u * (3 - 2 * u)
end

 
local function openHand(rig, O, w)
	local parent, oh = rig.parent, M.OpenHand

	for _, f in ipairs(rig.fingersR) do
		local i = f.i
		local p = parent[i]

		if O.ok[i] and p and p >= 0 and O.ok[p] then
			local lx, ly, lz, lw = qmul(-O.qx[p], -O.qy[p], -O.qz[p], O.qw[p], O.qx[i], O.qy[i], O.qz[i], O.qw[i])
			local h = rad(f.thumb and oh.thumb or oh.finger) * 0.5
			local sn, cs = sin(h), cos(h)
			local rx, ry, rz = 0, 0, 0

			if oh.axis == "x" then rx = sn elseif oh.axis == "y" then ry = sn else rz = sn end

			local x, y, z, ww = qmul(lx, ly, lz, lw, rx, ry, rz, cs)
			target(i, 2, x, y, z, ww, w)
		end
	end
end

local function additive(tmap, A)
	M.Sample(A.clip, A.t, S)

	for k = 1, #M.Torso do
		local i = tmap[k]

		if i then
			local j = (k - 1) * 4 + 1
			D.qx[i], D.qy[i], D.qz[i], D.qw[i] = qslerp(0, 0, 0, 1, S[j], S[j + 1], S[j + 2], S[j + 3], A.w or 1)
			D.w[i] = true
		end
	end
end

 
 
 
 
 
 
 
 
 
 
 
function M.Compose(rig, O, layers, add, N)
	local n, parent = rig.n, rig.parent

	for i = 0, n - 1 do
		T.w[i] = 0
		D.w[i] = nil
		N.changed[i] = false
	end
	T.pw = 0

	for _, L in ipairs(layers) do
		if L.w > 0 then
			if L.clip then
				layer(rig.map, L, O)
			elseif L.reyaw then
				reyaw(rig.map, L, O)
			end
		end
	end

	 
	if rig.fingersR then
		for _, L in ipairs(layers) do
			local ev = L.clip and L.w > 0 and L.clip.events

			if ev and ev.openR0 then
				local w = L.w * openWeight(L.t, ev.openR0, ev.openR1 or ev.openR0 + 0.5)
				if w > 0 then openHand(rig, O, w) end
			end
		end
	end

	local hasAdd = add and add.clip and (add.w or 1) > 0

	if hasAdd then
		additive(rig.tmap, add)
		for i = 0, n - 1 do X.w[i] = nil end
	end

	for i = 0, n - 1 do
		local p = parent[i]
		local okp = p and p >= 0 and O.ok[p]
		local has = O.ok[i]

		if has then
			local tw = T.w[i]
			local pChanged = okp and N.changed[p]
			local qx, qy, qz, qw = O.qx[i], O.qy[i], O.qz[i], O.qw[i]
			local px, py, pz = O.px[i], O.py[i], O.pz[i]
			local changed = false

			 
			local lx, ly, lz

			if okp then
				local cx, cy, cz, cw = -O.qx[p], -O.qy[p], -O.qz[p], O.qw[p]
				lx, ly, lz = qrot(cx, cy, cz, cw, px - O.px[p], py - O.py[p], pz - O.pz[p])
			end

			if tw > 0 then
				changed = true

				if T.mode[i] == 1 then
					qx, qy, qz, qw = qslerp(qx, qy, qz, qw, T.qx[i], T.qy[i], T.qz[i], T.qw[i], tw)
				elseif okp then
					 
					local cx, cy, cz, cw = -O.qx[p], -O.qy[p], -O.qz[p], O.qw[p]
					local ox, oy, oz, ow = qmul(cx, cy, cz, cw, qx, qy, qz, qw)
					local bx, by, bz, bw = qslerp(ox, oy, oz, ow, T.qx[i], T.qy[i], T.qz[i], T.qw[i], tw)
					qx, qy, qz, qw = qmul(N.qx[p], N.qy[p], N.qz[p], N.qw[p], bx, by, bz, bw)
				end
			elseif pChanged then
				 
				changed = true
				local cx, cy, cz, cw = -O.qx[p], -O.qy[p], -O.qz[p], O.qw[p]
				local ox, oy, oz, ow = qmul(cx, cy, cz, cw, qx, qy, qz, qw)
				qx, qy, qz, qw = qmul(N.qx[p], N.qy[p], N.qz[p], N.qw[p], ox, oy, oz, ow)
			end

			 
			 
			if p == nil or p < 0 or not okp then
				if T.pw > 0 and tw > 0 and T.mode[i] == 1 and rig.map[1] == i then
					px = px + (T.px - px) * T.pw
					py = py + (T.py - py) * T.pw
					pz = pz + (T.pz - pz) * T.pw
				end
			elseif changed or pChanged then
				local rx, ry, rz = qrot(N.qx[p], N.qy[p], N.qz[p], N.qw[p], lx, ly, lz)
				px, py, pz = N.px[p] + rx, N.py[p] + ry, N.pz[p] + rz
				changed = true
			end

			





			if hasAdd then
				local ex, ey, ez, ew = 0, 0, 0, 1

				if okp and X.w[p] then
					ex, ey, ez, ew = X.qx[p], X.qy[p], X.qz[p], X.qw[p]

					if tw > 0 and T.mode[i] == 1 then
						qx, qy, qz, qw = qmul(ex, ey, ez, ew, qx, qy, qz, qw)
					end
				end

				if D.w[i] and okp then
					local px_, py_, pz_, pw_ = N.qx[p], N.qy[p], N.qz[p], N.qw[p]
					local ax, ay, az, aw = qmul(px_, py_, pz_, pw_, D.qx[i], D.qy[i], D.qz[i], D.qw[i])
					ax, ay, az, aw = qmul(ax, ay, az, aw, -px_, -py_, -pz_, pw_)
					qx, qy, qz, qw = qmul(ax, ay, az, aw, qx, qy, qz, qw)
					ex, ey, ez, ew = qmul(ax, ay, az, aw, ex, ey, ez, ew)
					changed = true
				end

				X.w[i] = ew < 0.999999
				X.qx[i], X.qy[i], X.qz[i], X.qw[i] = ex, ey, ez, ew
			end

			N.qx[i], N.qy[i], N.qz[i], N.qw[i] = qx, qy, qz, qw
			N.px[i], N.py[i], N.pz[i] = px, py, pz
			N.s[i] = O.s[i] or 1
			N.changed[i] = changed
		end
	end

	return N
end

M.LoadClips()

