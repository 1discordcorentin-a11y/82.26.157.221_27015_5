-- oink.industries
-- lua source: addons/mrp_basket/lua/mrp_basket/sh_sim.lua
































local B = MRP_Basket
local G = B.Geo

local S = {
	DT = 1 / 240,
	FPS = 40,
	DUREE = 3.4,           
	E_CERCLE = 0.42,       
	E_PANNEAU = 0.5,
	E_POTEAU = 0.5,
	E_SOL = 0.72,
	E_MUR = 0.55,
	FROT = 0.88,           
	CORDE = 0.25,          
	                       
}
B.SimConst = S

local sqrt, abs, min, max = math.sqrt, math.abs, math.min, math.max

local function boite(px, py, pz, x0, y0, z0, x1, y1, z1, r)
	local cx, cy, cz = min(max(px, x0), x1), min(max(py, y0), y1), min(max(pz, z0), z1)
	local dx, dy, dz = px - cx, py - cy, pz - cz
	local d2 = dx * dx + dy * dy + dz * dz
	if d2 >= r * r then return nil end
	local d = sqrt(d2)
	if d < 1e-6 then return 1, 0, 0, r end             
	return dx / d, dy / d, dz / d, r - d
end

 
local function rebond(vx, vy, vz, nx, ny, nz, e)
	local vn = vx * nx + vy * ny + vz * nz
	if vn >= 0 then return vx, vy, vz, 0 end
	local tx, ty, tz = vx - vn * nx, vy - vn * ny, vz - vn * nz
	local f = S.FROT
	return tx * f - e * vn * nx, ty * f - e * vn * ny, tz * f - e * vn * nz, -vn
end

function B.Simuler(x, y, z, vx, vy, vz, monde, libre)
	local R = G.BALL_R
	local g = B.Config.Gravite
	local dt = S.DT
	local out = { frames = { { x, y, z } }, evts = {}, panier = false, propre = true, duree = 0 }
	local touche = false
	local dernier = {}            
	local function evt(t, quoi, force)
		if force < 12 then return end
		if dernier[quoi] and t - dernier[quoi] < 0.08 then return end
		dernier[quoi] = t
		out.evts[#out.evts + 1] = { t, quoi, force }
	end

	local boardX0 = G.BX - G.BOARD_T - 1.5
	local consoleX1 = G.RIM_X - G.RIM_RI
	local repos = 0
	local pas = math.floor(S.DUREE / dt + 0.5)
	local parImage = math.floor(1 / (S.FPS * dt) + 0.5)
	local dansFilet = false

	 
	 
	 
	 
	local ix, iy, iz
	local function avance(k, avecMonde)
		local t = k * dt
		local ox, oy, oz = x, y, z
		vz = vz - g * dt
		x, y, z = x + vx * dt, y + vy * dt, z + vz * dt
		ix, iy, iz = x, y, z

		 
		if avecMonde then
			local f, nx, ny, nz = monde(ox, oy, oz, x, y, z)
			if f then
				x, y, z = ox + (x - ox) * f + nx * 0.05, oy + (y - oy) * f + ny * 0.05, oz + (z - oz) * f + nz * 0.05
				local force
				vx, vy, vz, force = rebond(vx, vy, vz, nx, ny, nz, S.E_MUR)
				evt(t, nz > 0.7 and "sol" or "mur", force)
			end
		end

		 
		local dx, dy = x - G.RIM_X, y
		local rho = sqrt(dx * dx + dy * dy)
		do
			local ux, uy = 1, 0
			if rho > 1e-6 then ux, uy = dx / rho, dy / rho end
			local qx, qy, qz = G.RIM_X + ux * G.RIM_R, uy * G.RIM_R, G.RIM_Z
			local ex, ey, ez = x - qx, y - qy, z - qz
			local d = sqrt(ex * ex + ey * ey + ez * ez)
			local lim = R + G.RIM_T
			if d < lim and d > 1e-6 then
				local nx, ny, nz = ex / d, ey / d, ez / d
				x, y, z = qx + nx * lim, qy + ny * lim, qz + nz * lim
				local force
				vx, vy, vz, force = rebond(vx, vy, vz, nx, ny, nz, S.E_CERCLE)
				evt(t, "cercle", force)
				if force > 0 then touche = true end
			end
		end

		 
		do
			local nx, ny, nz, p = boite(x, y, z, G.BX, -3.5, G.BOARD_Z0, consoleX1, 3.5, G.RIM_Z - G.RIM_T, R)
			if nx then
				x, y, z = x + nx * p, y + ny * p, z + nz * p
				local force
				vx, vy, vz, force = rebond(vx, vy, vz, nx, ny, nz, S.E_CERCLE)
				evt(t, "cercle", force)
				if force > 0 then touche = true end
			end
			nx, ny, nz, p = boite(x, y, z, boardX0, -G.BOARD_W2, G.BOARD_Z0, G.BX, G.BOARD_W2, G.BOARD_Z1, R)
			if nx then
				x, y, z = x + nx * p, y + ny * p, z + nz * p
				local force
				vx, vy, vz, force = rebond(vx, vy, vz, nx, ny, nz, S.E_PANNEAU)
				evt(t, "panneau", force)
				if force > 0 then touche = true end
			end
		end

		 
		if z < G.POLE_Z1 + R then
			local h = sqrt(x * x + y * y)
			local lim = G.POLE_R + R
			if h < lim and h > 1e-6 then
				local nx, ny = x / h, y / h
				x, y = nx * lim, ny * lim
				local force
				vx, vy, vz, force = rebond(vx, vy, vz, nx, ny, 0, S.E_POTEAU)
				evt(t, "poteau", force)
			end
		end

		 
		rho = sqrt((x - G.RIM_X) ^ 2 + y * y)
		if not out.panier and oz >= G.RIM_Z and z < G.RIM_Z and vz < 0 and rho < G.RIM_RI then
			out.panier, out.propre, out.tPanier = true, not touche, t
			evt(t, "filet", 100)
			dansFilet = true
		end
		 
		if dansFilet then
			if z > G.RIM_Z - G.NET_H and rho < G.RIM_RI + 1 then
				vx = vx * 0.97 - (x - G.RIM_X) * 0.6 * dt * 60
				vy = vy * 0.97 - y * 0.6 * dt * 60
				vz = vz * 0.992
			else
				dansFilet = false
			end
		end

		 
		if z < R then
			z = R
			if vz < 0 then
				local force = -vz
				vz = -vz * S.E_SOL
				if vz < 25 then vz = 0 end
				vx, vy = vx * 0.93, vy * 0.93
				evt(t, "sol", force)
			end
		end
		if z <= R + 0.01 and vz == 0 then
			vx, vy = vx * (1 - 3.0 * dt), vy * (1 - 3.0 * dt)        
		end

		if k % parImage == 0 then out.frames[#out.frames + 1] = { x, y, z } end
		out.duree = t

		 
		if z <= R + 0.01 and vz == 0 and vx * vx + vy * vy < 9 then
			repos = repos + dt
			if repos > 0.3 then return true end
		else
			repos = 0
		end
		return false
	end

	if not (monde and libre) then
		for k = 1, pas do
			if avance(k, monde ~= nil) then break end
		end
	else
		 
		 
		local px, py, pz, sDernier = {}, {}, {}, {}
		local k = 0
		while k < pas do
			local k1 = math.min(k + parImage, pas)
			local sx, sy, sz, svx, svy, svz = x, y, z, vx, vy, vz
			local sTouche, sRepos, sFilet = touche, repos, dansFilet
			local sPanier, sPropre, sTPanier, sDuree = out.panier, out.propre, out.tPanier, out.duree
			local nF, nE = #out.frames, #out.evts
			for q in pairs(sDernier) do sDernier[q] = nil end
			for q, v in pairs(dernier) do sDernier[q] = v end

			 
			local arret, n = false, 0
			for q = k + 1, k1 do
				arret = avance(q, false)
				px[n + 1], py[n + 1], pz[n + 1] = ix, iy, iz
				px[n + 2], py[n + 2], pz[n + 2] = x, y, z
				n = n + 2
				if arret then break end
			end

			 
			local cx, cy, cz = x - sx, y - sy, z - sz
			local L2 = cx * cx + cy * cy + cz * cz
			local e2 = 0
			for i = 1, n do
				local ax, ay, az = px[i] - sx, py[i] - sy, pz[i] - sz
				local u = 0
				if L2 > 1e-12 then u = min(max((ax * cx + ay * cy + az * cz) / L2, 0), 1) end
				local dx, dy, dz = ax - cx * u, ay - cy * u, az - cz * u
				local d2 = dx * dx + dy * dy + dz * dz
				if d2 > e2 then e2 = d2 end
			end

			 
			 
			 
			if e2 > S.CORDE * S.CORDE or not libre(sx, sy, sz, x, y, z, sqrt(e2)) then
				 
				x, y, z, vx, vy, vz = sx, sy, sz, svx, svy, svz
				touche, repos, dansFilet = sTouche, sRepos, sFilet
				out.panier, out.propre, out.tPanier, out.duree = sPanier, sPropre, sTPanier, sDuree
				for i = #out.frames, nF + 1, -1 do out.frames[i] = nil end
				for i = #out.evts, nE + 1, -1 do out.evts[i] = nil end
				for q in pairs(dernier) do dernier[q] = nil end
				for q, v in pairs(sDernier) do dernier[q] = v end
				arret = false
				for q = k + 1, k1 do
					arret = avance(q, true)
					if arret then break end
				end
			end
			if arret then break end
			k = k1
		end
	end
	if not out.panier then out.propre = false end
	return out
end

 
 
function B.VitesseDepart(lacet, elevation, v)
	local a, e = math.rad(lacet), math.rad(elevation)
	local c = math.cos(e)
	return math.cos(a) * c * v, math.sin(a) * c * v, math.sin(e) * v
end

 
 
 
 
 
function B.Aide(x, y, z, vx, vy, vz)
	local g = B.Config.Gravite
	local h = G.RIM_Z - z
	local disc = vz * vz - 2 * g * h
	if disc < 0 then return vx, vy, vz, false end
	local t = (vz + sqrt(disc)) / g                    
	if t <= 0 then return vx, vy, vz, false end
	local ex, ey = x + vx * t - G.RIM_X, y + vy * t
	local ecart = sqrt(ex * ex + ey * ey)
	if ecart > B.Config.Aimant then return vx, vy, vz, false, ecart end
	local dx, dy = G.RIM_X - x, -y
	local D = sqrt(dx * dx + dy * dy)
	if D < 1 then return vx, vy, vz, false, ecart end
	local th = math.atan2(vz, sqrt(vx * vx + vy * vy))
	local c, s = math.cos(th), math.sin(th)
	local den = 2 * c * c * (D * s / c - h)
	if den <= 0 then return vx, vy, vz, false, ecart end
	local v = sqrt(g * D * D / den)
	return dx / D * v * c, dy / D * v * c, s * v, true, ecart
end

