-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_agent/cl_badge.lua

















local M = MRP_Agent

M.Mien = M.Mien or {}

 
 
 

local W, H = 620, 265
local K = 2
local LW = 190                  
local CX = LW                   
local CW = W - LW
local PAD = 20
local BAND = PAD + 30

local PAPER = MRP.Brand.Paper
local INK = MRP.Brand.Ink

local function font(role) return MRP.FontAt(role, K / MRP.S(1)) end

local function rect(x, y, w, h, col)
	surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
	surface.DrawRect(x * K, y * K, w * K, h * K)
end

local function text(str, role, x, y, col, alignX)
	draw.SimpleText(str, font(role), x * K, y * K, col, alignX or TEXT_ALIGN_LEFT)
end

local function fit(str, role, width) return MRP.Truncate(str or "", font(role), width * K) end

local ecussons = {}
local function ecusson(path)
	path = isstring(path) and path or M.EcussonDefaut
	if not ecussons[path] then ecussons[path] = Material(path, "smooth mips") end
	return ecussons[path]
end

 
 
 
local ratios = {}
local function ratioPNG(path)
	if ratios[path] then return ratios[path] end

	local r = 1
	local f = file.Open("materials/" .. path, "rb", "GAME")
	if f then
		f:Seek(16)
		local b = f:Read(8)
		f:Close()
		if b and #b == 8 then
			local w = ((b:byte(1) * 256 + b:byte(2)) * 256 + b:byte(3)) * 256 + b:byte(4)
			local h = ((b:byte(5) * 256 + b:byte(6)) * 256 + b:byte(7)) * 256 + b:byte(8)
			if w > 0 and h > 0 then r = w / h end
		end
	end

	ratios[path] = r
	return r
end

 
 
local function poserEcusson(mat, path, cx, cy, s)
	local r = ratioPNG(path)
	local dw, dh = s * math.min(1, r), s * math.min(1, 1 / r)

	surface.SetDrawColor(255, 255, 255, 255)
	surface.SetMaterial(mat)
	surface.DrawTexturedRect((cx - dw / 2) * K, (cy - dh / 2) * K, dw * K, dh * K)
end

 
 
 

local function cuir(b)
	rect(0, 0, LW, H, INK)

	 
	local seam = MRP.Alpha(PAPER, 26)
	rect(8, 8, LW - 16, 1, seam)
	rect(8, H - 9, LW - 16, 1, seam)
	rect(8, 8, 1, H - 16, seam)
	rect(LW - 9, 8, 1, H - 16, seam)

	local mat = ecusson(b and b.ecusson)
	local s = 124

	if mat and not mat:IsError() then poserEcusson(mat, (b and b.ecusson) or M.EcussonDefaut, LW / 2, 34 + s / 2, s) end

	local soft = MRP.Alpha(PAPER, 190)
	text("ROCKFORD", "SmallStrong", LW / 2, 176, PAPER, TEXT_ALIGN_CENTER)
	text("POLICE DEPARTMENT", "Micro", LW / 2, 196, soft, TEXT_ALIGN_CENTER)
end

local function papier()
	rect(CX, 0, CW, H, PAPER)
	MRP.Draw.GradientBox(CX * K, 0, CW * K, BAND * K, MRP.Grad.Brand, 0)
end

 
local function valeur(str, role, x, y, width, blank, barWidth)
	if blank then
		rect(x, y + 6, barWidth or width * 0.6, 10, MRP.Alpha(INK, 70))
		return
	end

	text(fit(str, role, width), role, x, y, INK)
end

local PHOTO = { x = CX + PAD, y = BAND + 14, w = 100, h = 134 }
local MX = PHOTO.x + PHOTO.w + 20
local MW = W - MX - PAD

local function face(b, photo, blank)
	local soft = MRP.Alpha(INK, 158)
	local onBrand = MRP.Color.TextOnBrand

	cuir(b)
	papier()

	text("CARTE PROFESSIONNELLE", "SmallStrong", CX + PAD, 17, onBrand)

	if not blank and (b.matricule or 0) > 0 then
		text(("MAT. %02d"):format(b.matricule), "SmallStrong", W - PAD, 17, onBrand, TEXT_ALIGN_RIGHT)
	end

	 
	rect(PHOTO.x - 1, PHOTO.y - 1, PHOTO.w + 2, PHOTO.h + 2, MRP.Alpha(INK, 64))

	if photo and (photo.version or 0) > 0 and photo.mat then
		surface.SetDrawColor(255, 255, 255, 255)
		surface.SetMaterial(photo.mat)
		surface.DrawTexturedRectUV(PHOTO.x * K, PHOTO.y * K, PHOTO.w * K, PHOTO.h * K, 0.13, 0, 0.87, 1)
	else
		rect(PHOTO.x, PHOTO.y, PHOTO.w, PHOTO.h, MRP.Alpha(INK, 20))
		MRP.Icon("user", (PHOTO.x + PHOTO.w / 2 - 20) * K, (PHOTO.y + PHOTO.h / 2 - 20) * K, 40 * K, soft)
	end

	 
	local y = PHOTO.y

	text("NOM", "Micro", MX, y, soft)
	valeur(string.upper(b.last or ""), "H3", MX, y + 17, MW, blank, 150)

	y = y + 50
	text("PRÉNOM", "Micro", MX, y, soft)
	valeur(b.first, "BodyStrong", MX, y + 17, MW, blank, 110)

	y = y + 46
	text("GRADE", "Micro", MX, y, soft)
	valeur(b.grade, "BodyStrong", MX, y + 17, MW, blank, 130)

	 
	local lineY = PHOTO.y + PHOTO.h + 12

	rect(CX, lineY, CW, 1, MRP.Alpha(INK, 50))

	 
	 
	text(b.matLabel or "MATRICULE", "Micro", PHOTO.x, lineY + 8, soft)
	valeur(b.matTexte or ((b.matricule or 0) > 0 and ("%02d"):format(b.matricule) or "à choisir"), "BodyStrong",
		PHOTO.x, lineY + 22, 100, blank, 30)

	text("UNITÉ", "Micro", MX, lineY + 8, soft)
	valeur(b.unite, "BodyStrong", MX, lineY + 22, MW, blank, 120)
end

local function dos(b)
	cuir(b)
	rect(CX, 0, CW, H, INK)

	local mat = ecusson(b and b.ecusson)
	local s = 150

	if mat and not mat:IsError() then poserEcusson(mat, (b and b.ecusson) or M.EcussonDefaut, CX + CW / 2, H / 2, s) end
end

 
 
 

local function newImage(name)
	local rt = GetRenderTargetEx(name, W * K, H * K, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE,
		4 + 8 + 16, 0, IMAGE_FORMAT_RGBA8888)

	local mat = CreateMaterial(name .. "_mat", "UnlitGeneric", {
		["$basetexture"] = rt:GetName(),
		["$vertexcolor"] = 1,
	})

	return rt, mat
end

local function paintInto(rt, fn)
	render.PushRenderTarget(rt)
		render.Clear(PAPER.r, PAPER.g, PAPER.b, 255, true, true)
		render.OverrideAlphaWriteEnable(true, false)

		cam.Start2D()
			local ok, err = pcall(fn)
		cam.End2D()

		render.OverrideAlphaWriteEnable(false)
	render.PopRenderTarget()

	if not ok then ErrorNoHalt("[mrp_agent] dessin du badge : " .. tostring(err) .. "\n") end
end

local function photoOf(ply)
	local I = MRP_Identite
	return I and I.PhotoOf and I.PhotoOf(ply) or nil
end

local images = {}    

local function cle(holder) return holder:SteamID64() or ("bot" .. holder:EntIndex()) end

local function image(holder, b, mode)
	if not IsValid(holder) then return nil end

	local key = cle(holder) .. ":" .. mode
	local e = images[key]

	if not e then
		e = {}
		e.rt, e.mat = newImage("mrp_agent_badge_" .. key:gsub(":", "_"))
		images[key] = e
	end

	 
	e.holder, e.b, e.mode = holder, b or { ecusson = M.EcussonDe(holder) }, mode
	e.seen = CurTime()

	if mode == "face" then photoOf(holder) end

	return e.ready and e.mat or nil
end

hook.Add("PreDrawHUD", "mrp_agent.badges", function()
	local now = CurTime()

	for key, e in pairs(images) do
		if (e.seen or 0) < now - 5 or not IsValid(e.holder) then
			images[key] = nil
		else
			local photo = e.mode == "face" and photoOf(e.holder) or nil
			local b = e.b
			local sig = table.concat({ e.mode, b.first or "", b.last or "", b.grade or "", b.matricule or 0, b.matTexte or "",
				b.unite or "", b.ecusson or "", photo and photo.version or 0, ScrH() }, "|")

			if sig ~= e.sig then
				e.sig = sig

				if e.mode == "face" then
					paintInto(e.rt, function() face(b, photo, false) end)
				elseif e.mode == "loin" then
					paintInto(e.rt, function() face(b, nil, true) end)
				else
					paintInto(e.rt, function() dos(b) end)
				end

				e.ready = true
			end
		end
	end
end)

local function drawImage(mat, x, y, w)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.SetMaterial(mat)
	surface.DrawTexturedRect(x, y, w, w * H / W)
end

 
 
 

local function ouvrir(titre, sous, holder, b)
	local frame = vgui.Create("MRPFrame")
	frame:SetTitle(titre)
	frame:SetSubtitle(sous)
	frame:SetVeil(false)
	frame:SetResponsiveSize(0.4, 0.5, 560, 300, 760, 900)

	local pad = frame:BodyPadding()

	local panel = vgui.Create("MRPPanel", frame.Body)
	panel:Dock(TOP)
	panel:SetVariant("ghost")
	panel.PerformLayout = function(self, w) self:SetTall(math.floor(w * H / W)) end
	panel.Paint = function(_, w)
		local mat = image(holder, b, "face")
		if mat then drawImage(mat, 0, 0, w) end
	end

	frame:SetTall(frame:HeaderHeight() + pad * 2 + math.floor((frame:GetWide() - pad * 2) * H / W))
	frame:Open()

	return frame
end

function M.OuvrirMonBadge()
	if not M.Mien.last then return MRP.Notify("Vous n'avez pas de badge.", "warning") end

	ouvrir("Badge de police", "Clic gauche pour le présenter", LocalPlayer(), M.Mien)
end

net.Receive("mrp_agent.BadgeMien", function()
	local b = MRP.Net.ReadTable(2000)
	if istable(b) then M.Mien = b end
end)

net.Receive("mrp_agent.BadgeVu", function()
	local holder = net.ReadEntity()
	local b = MRP.Net.ReadTable(2000)

	if not istable(b) or not b.last then return end

	ouvrir("Badge de police", ("%s %s, %s"):format(b.first or "", string.upper(b.last or ""), b.grade or ""), holder, b)
end)

 
 
 

function M.PeindreEnMain()
	local ply = LocalPlayer()
	if not IsValid(ply) or not M.Mien.last then return end

	local mat = image(ply, M.Mien, "face")
	if not mat then return end

	local w = MRP.S(W) * 0.75
	local margin = MRP.S(MRP.Space.XXL)

	drawImage(mat, ScrW() - w - margin, ScrH() - w * H / W - margin, w)
end

local WORLD_SCALE = 0.024

hook.Add("PostPlayerDraw", "mrp_agent.badge", function(ply)
	if not IsValid(ply) then return end

	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) or wep:GetClass() ~= M.Badge then return end

	local front = image(ply, nil, "loin")
	if not front then return end

	local id = ply:LookupAttachment("anim_attachment_RH")
	local at = id and id > 0 and ply:GetAttachment(id)
	local hand = at and at.Pos or (ply:GetPos() + Vector(0, 0, 48))

	local yaw = ply:EyeAngles().y
	local pos = hand + Angle(0, yaw, 0):Forward() * 6 + Vector(0, 0, 4)

	cam.Start3D2D(pos, Angle(0, yaw + 90, 90), WORLD_SCALE)
		drawImage(front, -W / 2, -H / 2, W)
	cam.End3D2D()

	local rear = image(ply, nil, "dos")

	if rear then
		cam.Start3D2D(pos, Angle(0, yaw - 90, 90), WORLD_SCALE)
			drawImage(rear, -W / 2, -H / 2, W)
		cam.End3D2D()
	end
end)

