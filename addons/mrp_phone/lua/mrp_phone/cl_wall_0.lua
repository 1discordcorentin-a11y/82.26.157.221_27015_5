-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/cl_wall.lua












local P = MRP_Phone
local Draw = MRP.Draw

local sin, cos = math.sin, math.cos






local RINGS = 9

local function blob(cx, cy, radius, col)
	local a = col.a / RINGS * 1.35

	for i = RINGS, 1, -1 do
		local t = i / RINGS
		Draw.Circle(cx, cy, radius * t, MRP.Alpha(col, a * (1.15 - t * 0.5)))
	end
end

 
local function paintWall(x, y, w, h, wall, url, t)
	t = t or RealTime()

	Draw.GradientBox(x, y, w, h, wall.grad)

	if url and url ~= "" then
		 
		local photo = string.match(url, "^photo:(.+)$")
		local mat = photo and (P.PhotoMaterial and P.PhotoMaterial(photo)) or (not photo and MRP.Image(url))

		if mat and not mat:IsError() then
			 
			local iw, ih = mat:Width(), mat:Height()
			local ratio = (iw > 0 and ih > 0) and iw / ih or 1
			local dw, dh = w, w / ratio
			if dh < h then dh = h dw = h * ratio end

			 
			Draw.Image(mat, x + (w - dw) / 2, y + (h - dh) / 2, dw, dh, color_white)

			return
		end
	end

	if wall.animated and wall.blobs then
		local B = MRP.Phone.Blob
		local speed = B.Speed

		for i, col in ipairs(wall.blobs) do
			local ph = i * 2.1
			local u = 0.5 + sin(t * speed * (1 + i * 0.37) + ph) * (0.28 + B.Drift)
			local v = 0.5 + cos(t * speed * (0.8 + i * 0.29) + ph * 1.7) * (0.30 + B.Drift)
			local r = w * B.Size * (0.42 + 0.08 * sin(t * speed * 2 + ph))

			blob(x + w * u, y + h * v, r, col)
		end
	end
end

















P.CacheCvar = P.CacheCvar or CreateClientConVar("mrp_phone_cache", "1", true, false,
	"Fond et icones du telephone gardes en texture (1) ou dessines a chaque image (0)")








local blitBuf = { { x = 0, y = 0, u = 0, v = 0 }, { x = 0, y = 0, u = 0, v = 0 },
	{ x = 0, y = 0, u = 0, v = 0 }, { x = 0, y = 0, u = 0, v = 0 } }

function P.Blit(mat, x, y, w, h, u0, v0, u1, v1)
	local b = blitBuf
	b[1].x, b[1].y, b[1].u, b[1].v = x, y, u0, v0
	b[2].x, b[2].y, b[2].u, b[2].v = x + w, y, u1, v0
	b[3].x, b[3].y, b[3].u, b[3].v = x + w, y + h, u1, v1
	b[4].x, b[4].y, b[4].u, b[4].v = x, y + h, u0, v1

	surface.SetDrawColor(255, 255, 255, 255)
	surface.SetMaterial(mat)
	surface.DrawPoly(b)
end

local WALL_RTS_MAX = 3
local wallRTs, wallRTCount = {}, 0

local function wallTexture(w, h)
	local k = w * 65536 + h
	local e = wallRTs[k]
	if e then return e end
	if wallRTCount >= WALL_RTS_MAX then return nil end

	local name = "mrp_phone_wall_" .. w .. "x" .. h
	local rt = GetRenderTargetEx(name, w, h, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE,
		bit.bor(4, 8, 256), 0, IMAGE_FORMAT_RGBA8888)   

	e = {
		rt = rt,
		mat = CreateMaterial(name, "UnlitGeneric", {
			["$basetexture"] = rt:GetName(),
			["$vertexcolor"] = 1,
			["$vertexalpha"] = 1,
			["$ignorez"] = 1,
		}),
		next = 0,
	}

	wallRTs[k] = e
	wallRTCount = wallRTCount + 1

	return e
end

 
 
 
 
 
function P.DrawWall(x, y, w, h, wall, url, t)
	wall = wall or P.Wall()

	if t ~= nil or x ~= 0 or y ~= 0 or w < 200 or h < 200 or w % 1 ~= 0 or h % 1 ~= 0
		or not P.CacheCvar:GetBool() or render.GetRenderTarget() ~= nil then
		return paintWall(x, y, w, h, wall, url, t)
	end

	local e = wallTexture(w, h)
	if not e then return paintWall(x, y, w, h, wall, url, t) end

	local now = RealTime()

	if e.wall ~= wall or e.url ~= url or now >= e.next then
		e.wall, e.url = wall, url
		e.next = now + (wall.animated and 1 / 30 or 1)

		 
		 
		local alpha = surface.GetAlphaMultiplier()
		surface.SetAlphaMultiplier(1)

		 
		 
		local clip = DisableClipping(true)
		local masked = MRP.Draw.InMask and MRP.Draw.InMask()
		if masked then render.SetStencilEnable(false) end

		render.PushRenderTarget(e.rt)
		render.Clear(0, 0, 0, 255, true, true)
		cam.Start2D()
			paintWall(0, 0, w, h, wall, url, now)
		cam.End2D()
		render.PopRenderTarget()

		if masked then render.SetStencilEnable(true) end
		DisableClipping(clip)

		surface.SetAlphaMultiplier(alpha)
	end

	P.Blit(e.mat, x, y, w, h, 0, 0, 1, 1)
end

 
 
 
 
function P.OwnWallURL()
	if not P.VIP then return nil end

	local photo = cookie.GetString("mrp_phone_photowall", "")
	if photo ~= "" and P.PhotoMaterial and P.PhotoMaterial(photo) then return "photo:" .. photo end

	return P.Prefs.url
end

