-- oink.industries
-- lua source: addons/mrp_billard/lua/mrp_billard/sh_sim.lua

























MRP_Billard = MRP_Billard or {}

local B = MRP_Billard
local Sim = B.Sim or {}
B.Sim = Sim

local sqrt, abs, floor = math.sqrt, math.abs, math.floor

Sim.P = {
	Decel = 7,           
	Drag = 0.15,         
	Stop = 0.6,          
	EBall = 0.94,        
	ECush = 0.72,        
	CushFric = 0.07,     
	MaxTime = 30,        
	FPS = 30,            
	MaxSpeed = 360,      
	MaxSteps = 200000,
}

Sim.BALLS = 16       

 
Sim.EV_BILLE, Sim.EV_BANDE, Sim.EV_POCHE = 1, 2, 3

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
function Sim.Run(G, pos, vx0, vy0, yield)
	local P = Sim.P
	local R = G.R
	local D2 = (2 * R) * (2 * R)
	local nearX, nearY = G.L2 - R - 0.15, G.W2 - R - 0.15
	local farX, farY = G.L2 + 3, G.W2 + 3
	local segs, pockets = G.Segments, G.Pockets

	local ids, x, y, vx, vy, on = {}, {}, {}, {}, {}, {}
	local cue
	for n = 0, Sim.BALLS - 1 do
		local p = pos[n]
		if p then
			local i = #ids + 1
			ids[i], x[i], y[i], vx[i], vy[i], on[i] = n, p[1], p[2], 0, 0, true
			if n == 0 then cue = i end
		end
	end
	local N = #ids

	local res = { frames = {}, events = {}, pocketed = {}, pockets = {}, final = {}, rail = false, steps = 0 }
	if cue then
		local s = sqrt(vx0 * vx0 + vy0 * vy0)
		if s > P.MaxSpeed then vx0, vy0 = vx0 * P.MaxSpeed / s, vy0 * P.MaxSpeed / s end
		vx[cue], vy[cue] = vx0, vy0
	end

	local lastX, lastY = {}, {}
	local function record(t)
		local f = {}
		for i = 1, N do
			if on[i] and (abs(x[i] - (lastX[i] or 1e9)) > 0.004 or abs(y[i] - (lastY[i] or 1e9)) > 0.004) then
				f[ids[i]] = { x[i], y[i] }
				lastX[i], lastY[i] = x[i], y[i]
			end
		end
		local fr = res.frames
		if fr[#fr] and abs(fr[#fr][1] - t) < 1e-4 then
			for n, p in pairs(f) do fr[#fr][2][n] = p end
		else
			fr[#fr + 1] = { t, f }
		end
	end

	local events = res.events
	local function event(t, kind, a, b, force)
		if #events < 400 then events[#events + 1] = { t, kind, a, b, force } end
	end

	local function pocket(i, k, t)
		on[i] = false
		vx[i], vy[i] = 0, 0
		local n = ids[i]
		res.pocketed[#res.pocketed + 1] = n
		res.pockets[n] = k
		event(t, Sim.EV_POCHE, n, k, 0)
	end

	local t, step = 0, 0
	local frameDt = 1 / P.FPS
	local nextF = frameDt
	local hitSomething = false
	record(0)

	while true do
		local vm2 = 0
		for i = 1, N do
			if on[i] then
				local s2 = vx[i] * vx[i] + vy[i] * vy[i]
				if s2 > vm2 then vm2 = s2 end
			end
		end
		if vm2 < P.Stop * P.Stop or t > P.MaxTime or step > P.MaxSteps then break end

		local vm = sqrt(vm2)
		local dt = 0.3 * R / vm
		if dt > 1 / 240 then dt = 1 / 240 elseif dt < 1 / 2400 then dt = 1 / 2400 end

		local collided = false

		 
		for i = 1, N do
			if on[i] then
				local sx, sy = vx[i], vy[i]
				local s = sqrt(sx * sx + sy * sy)
				if s > 0 then
					local ns = s - (P.Decel + P.Drag * s) * dt
					if ns <= P.Stop * 0.5 then
						vx[i], vy[i] = 0, 0
					else
						local k = ns / s
						vx[i], vy[i] = sx * k, sy * k
					end
					x[i] = x[i] + vx[i] * dt
					y[i] = y[i] + vy[i] * dt
				end
			end
		end

		 
		for i = 1, N - 1 do
			if on[i] then
				local xi, yi = x[i], y[i]
				for j = i + 1, N do
					if on[j] then
						local dx, dy = x[j] - xi, y[j] - yi
						local d2 = dx * dx + dy * dy
						if d2 < D2 then
							local d = sqrt(d2)
							local nx, ny
							if d < 1e-6 then nx, ny, d = 1, 0, 0 else nx, ny = dx / d, dy / d end
							local rv = (vx[i] - vx[j]) * nx + (vy[i] - vy[j]) * ny
							if rv > 0 then
								local imp = (1 + P.EBall) * 0.5 * rv
								vx[i], vy[i] = vx[i] - imp * nx, vy[i] - imp * ny
								vx[j], vy[j] = vx[j] + imp * nx, vy[j] + imp * ny
								event(t, Sim.EV_BILLE, ids[i], ids[j], rv)
								collided = true
								if not hitSomething and (i == cue or j == cue) then
									hitSomething = true
									res.first = ids[i == cue and j or i]
								end
							end
							local push = (2 * R - d) * 0.5
							x[i], y[i] = x[i] - nx * push, y[i] - ny * push
							x[j], y[j] = x[j] + nx * push, y[j] + ny * push
							xi, yi = x[i], y[i]
						end
					end
				end
			end
		end

		 
		for i = 1, N do
			if on[i] and (abs(x[i]) > nearX or abs(y[i]) > nearY) then
				local px, py = x[i], y[i]
				for k = 1, #pockets do
					local pk = pockets[k]
					local dx, dy = px - pk.x, py - pk.y
					if dx * dx + dy * dy < pk.r * pk.r then
						pocket(i, k, t)
						collided = true
						break
					end
				end
				if on[i] then
					for s = 1, #segs do
						local sg = segs[s]
						local ax, ay, bx, by = sg[1][1], sg[1][2], sg[2][1], sg[2][2]
						local ex, ey = bx - ax, by - ay
						local u = ((x[i] - ax) * ex + (y[i] - ay) * ey) / (ex * ex + ey * ey)
						if u < 0 then u = 0 elseif u > 1 then u = 1 end
						local dx, dy = x[i] - (ax + ex * u), y[i] - (ay + ey * u)
						local d2 = dx * dx + dy * dy
						if d2 < R * R and d2 > 1e-12 then
							local d = sqrt(d2)
							local nx, ny = dx / d, dy / d
							local vn = vx[i] * nx + vy[i] * ny
							if vn < 0 then
								local tx, ty = vx[i] - vn * nx, vy[i] - vn * ny
								local keep = 1 - P.CushFric
								vx[i] = tx * keep - P.ECush * vn * nx
								vy[i] = ty * keep - P.ECush * vn * ny
								event(t, Sim.EV_BANDE, ids[i], s, -vn)
								collided = true
								if hitSomething then res.rail = true end
							end
							x[i], y[i] = x[i] + nx * (R - d), y[i] + ny * (R - d)
						end
					end
					 
					if abs(x[i]) > farX or abs(y[i]) > farY then
						local best, bd
						for k = 1, #pockets do
							local dx, dy = x[i] - pockets[k].x, y[i] - pockets[k].y
							local dd = dx * dx + dy * dy
							if not bd or dd < bd then best, bd = k, dd end
						end
						pocket(i, best, t)
					end
				end
			end
		end

		t = t + dt
		step = step + 1
		if collided then record(t) end
		if t >= nextF then
			record(t)
			nextF = (floor(t / frameDt) + 1) * frameDt
		end
		if yield and step % 2000 == 0 then yield() end
	end

	record(t)
	for i = 1, N do
		if on[i] then res.final[ids[i]] = { x[i], y[i] } end
	end
	res.dur, res.steps = t, step
	return res
end

 
 
 
 
 
function Sim.Rack(G, rand)
	rand = rand or math.random
	local R = G.R
	local gap = 0.004                                
	local dx = (2 * R + gap) * 0.8660254
	local apexX = G.L2 / 2
	local solids, stripes = { 2, 3, 4, 5, 6, 7 }, { 9, 10, 11, 12, 13, 14, 15 }
	local function take(t) return table.remove(t, rand(#t)) end
	local slots = {}
	local cornerA, cornerB = take(solids), take(stripes)
	if rand(2) == 1 then cornerA, cornerB = cornerB, cornerA end
	local rest = {}
	for _, n in ipairs(solids) do rest[#rest + 1] = n end
	for _, n in ipairs(stripes) do rest[#rest + 1] = n end
	local pos = {}
	for row = 0, 4 do
		for j = 0, row do
			local n
			if row == 0 then n = 1
			elseif row == 2 and j == 1 then n = 8
			elseif row == 4 and j == 0 then n = cornerA
			elseif row == 4 and j == 4 then n = cornerB
			else n = take(rest) end
			pos[n] = { apexX + row * dx, (j - row / 2) * (2 * R + gap) }
		end
	end
	pos[0] = { -G.L2 / 2, 0 }
	return pos
end

 
function Sim.FreeSpot(G, pos, px, py, skip)
	local R = G.R
	if abs(px) > G.L2 - R or abs(py) > G.W2 - R then return false end
	for n = 0, Sim.BALLS - 1 do
		local p = n ~= skip and pos[n]
		if p then
			local dx, dy = p[1] - px, p[2] - py
			if dx * dx + dy * dy < (2 * R + 0.02) * (2 * R + 0.02) then return false end
		end
	end
	return true
end

 
function Sim.Respot(G, pos, n)
	local x = G.L2 / 2
	while x < G.L2 - G.R do
		if Sim.FreeSpot(G, pos, x, 0, n) then
			pos[n] = { x, 0 }
			return
		end
		x = x + 0.25
	end
	pos[n] = { G.L2 / 2, 0 }
end

