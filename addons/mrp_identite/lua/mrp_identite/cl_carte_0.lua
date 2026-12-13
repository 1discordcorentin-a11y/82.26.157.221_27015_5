-- oink.industries
-- lua source: addons/mrp_identite/lua/mrp_identite/cl_carte.lua



























local I = MRP_Identite

 
 
I.Own = I.Own or {}

 
 
 
 
 
 

local W, H = 420, 265
local K = 2
local PAD = 22
local GRID = 21
local BAND = PAD + 30

local PAPER = MRP.Brand.Paper
local INK = MRP.Brand.Ink

 
local function font(role)
	return MRP.FontAt(role, K / MRP.S(1))
end

 
 
 
 
 
 
 
 

local photos = {}    

local function photoSig(ply)
	local parts = { ply:GetModel(), ply:GetSkin() }

	for i = 0, ply:GetNumBodyGroups() - 1 do
		parts[#parts + 1] = ply:GetBodygroup(i)
	end

	return table.concat(parts, ":")
end

local function shootPhoto(ply, photo)
	local ent = ClientsideModel(ply:GetModel(), RENDERGROUP_OTHER)

	if not IsValid(ent) then return false end

	ent:SetNoDraw(true)
	ent:SetPos(vector_origin)
	ent:SetAngles(angle_zero)
	ent:SetSkin(ply:GetSkin())

	for i = 0, ent:GetNumBodyGroups() - 1 do
		ent:SetBodygroup(i, ply:GetBodygroup(i))
	end

	 
	local seq = ent:LookupSequence("idle_all_01")

	ent:SetSequence(seq and seq > 0 and seq or 0)
	ent:SetCycle(0)
	ent:SetPlaybackRate(0)
	ent:SetupBones()

	local bone = ent:LookupBone("ValveBiped.Bip01_Head1")
	local head = bone and ent:GetBonePosition(bone) or Vector(0, 0, 64)

	 
	 
	 
	render.PushRenderTarget(photo.rt)
		render.Clear(214, 210, 206, 255, true, true)

		cam.Start3D(head + Vector(22, 0, 1), Angle(0, 180, 0), 36, 0, 0, 256, 256)
			render.SuppressEngineLighting(true)
			render.SetLightingOrigin(head)
			render.ResetModelLighting(1.4, 1.4, 1.4)
			render.SetColorModulation(1, 1, 1)
			render.SetBlend(1)

			ent:DrawModel()

			render.SuppressEngineLighting(false)
		cam.End3D()
	render.PopRenderTarget()

	ent:Remove()

	return true
end

 
local function photoOf(ply)
	if not IsValid(ply) then return nil end

	local key = ply:SteamID64() or ("bot" .. ply:EntIndex())
	local photo = photos[key]

	if not photo then
		photo = { rt = GetRenderTarget("mrp_identite_photo_" .. key, 256, 256), version = 0, nextCheck = 0 }
		photo.mat = CreateMaterial("mrp_identite_photo_mat_" .. key, "UnlitGeneric", {
			["$basetexture"] = photo.rt:GetName(),
		})
		photos[key] = photo
	end

	photo.ply = ply
	photo.seen = CurTime()

	return photo
end

 
I.PhotoOf = photoOf

 
 
 
 
 
 

local function rect(x, y, w, h, col)
	surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
	surface.DrawRect(x * K, y * K, w * K, h * K)
end

local function text(str, role, x, y, col, alignX)
	draw.SimpleText(str, font(role), x * K, y * K, col, alignX or TEXT_ALIGN_LEFT)
end

 
local function fit(str, role, width)
	return MRP.Truncate(str or "", font(role), width * K)
end

local function paper()
	rect(0, 0, W, H, PAPER)

	surface.SetDrawColor(INK.r, INK.g, INK.b, 12)

	for gx = GRID, W - 1, GRID do surface.DrawRect(gx * K, BAND * K, K, (H - BAND) * K) end
	for gy = BAND + GRID, H - 1, GRID do surface.DrawRect(0, gy * K, W * K, K) end

	MRP.Draw.GradientBox(0, 0, W * K, BAND * K, MRP.Grad.Brand, 0)
end

 
local function value(str, role, x, y, width, blank, barWidth)
	local on = INK

	if blank then
		rect(x, y + 6, barWidth or width * 0.6, 10, MRP.Alpha(on, 70))
		return
	end

	text(fit(str, role, width), role, x, y, on)
end

 
local function mrz(card, width)
	local function clean(s)
		s = string.upper(s or "")
		s = s:gsub("[ÉÈÊË]", "E"):gsub("[ÀÂÄ]", "A"):gsub("[ÎÏ]", "I"):gsub("[ÔÖ]", "O")
			:gsub("[ÙÛÜ]", "U"):gsub("Ç", "C"):gsub("[^A-Z]", "<")
		return s
	end

	local line = ("IDMRP%s<<%s"):format(clean(card.last), clean(card.first))

	 
	surface.SetFont(font("Mono"))

	local cw = surface.GetTextSize("<") / K
	local n = math.max(1, math.floor(width / math.max(cw, 1)))

	return (line .. string.rep("<", n)):sub(1, n)
end

local PHOTO = { x = PAD, y = BAND + 14, w = 100, h = 134 }
local MX = PAD + PHOTO.w + 20           
local MW = W - MX - PAD                 

local function paintFront(card, photo, blank)
	local soft = MRP.Alpha(INK, 158)
	local onBrand = MRP.Color.TextOnBrand

	paper()

	 
	text("CARTE D'IDENTITÉ", "SmallStrong", PAD, 17, onBrand)

	if not blank and card.serial then
		text("N° " .. MRP.StreamerHide(card.serial), "SmallStrong", W - PAD, 17, onBrand, TEXT_ALIGN_RIGHT)
	end

	 
	rect(PHOTO.x - 1, PHOTO.y - 1, PHOTO.w + 2, PHOTO.h + 2, MRP.Alpha(INK, 64))

	if photo and photo.version > 0 then
		surface.SetDrawColor(255, 255, 255, 255)
		surface.SetMaterial(photo.mat)
		 
		surface.DrawTexturedRectUV(PHOTO.x * K, PHOTO.y * K, PHOTO.w * K, PHOTO.h * K,
			0.13, 0, 0.87, 1)
	else
		rect(PHOTO.x, PHOTO.y, PHOTO.w, PHOTO.h, MRP.Alpha(INK, 20))
		MRP.Icon("user", (PHOTO.x + PHOTO.w / 2 - 20) * K, (PHOTO.y + PHOTO.h / 2 - 20) * K,
			40 * K, soft)
	end

	 
	 
	 
	local y = PHOTO.y

	text("1. NOM", "Micro", MX, y, soft)
	value(string.upper(card.last or ""), "H3", MX, y + 17, MW, blank, 150)

	y = y + 50
	text("2. PRÉNOM", "Micro", MX, y, soft)
	value(card.first, "BodyStrong", MX, y + 17, MW, blank, 110)

	y = y + 46
	text("3. SEXE", "Micro", MX, y, soft)
	value(card.sex, "BodyStrong", MX, y + 17, 60, blank, 16)

	text("4. DÉLIVRÉE LE", "Micro", MX + 80, y, soft)
	value(card.at and card.at > 0 and os.date("%d/%m/%Y", card.at) or "", "BodyStrong",
		MX + 80, y + 17, MW - 80, blank, 90)

	 
	local lineY = PHOTO.y + PHOTO.h + 14

	rect(0, lineY, W, 1, MRP.Alpha(INK, 50))

	if not blank and card.last then
		text(mrz(card, W - PAD * 2), "Mono", PAD, lineY + 10, soft)
	end
end

local function paintBack()
	paper()

	local lh = MRP.LogoSize.Min
	local lw = MRP.Logo.WordWidth(lh)

	MRP.Logo.DrawWord((W - lw) / 2 * K, (BAND + (H - BAND - lh) / 2) * K, lh * K, nil, false)
end

 
 
 

local cards = {}     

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

	if not ok then ErrorNoHalt("[mrp_identite] dessin de la carte : " .. tostring(err) .. "\n") end
end

 
 
 
 
local function cardImage(holder, card, blank)
	if not IsValid(holder) then return nil end

	local key = (holder:SteamID64() or ("bot" .. holder:EntIndex())) .. (blank and ":loin" or "")
	local entry = cards[key]

	if not entry then
		entry = {}
		entry.rt, entry.mat = newImage("mrp_identite_carte_" .. key:gsub(":", "_"))
		cards[key] = entry
	end

	entry.holder, entry.card, entry.blank = holder, card or {}, blank
	entry.seen = CurTime()

	 
	photoOf(holder)

	return entry.ready and entry.mat or nil
end

local back

 
local function backImage()
	if not back then
		back = {}
		back.rt, back.mat = newImage("mrp_identite_dos")
	end

	return back.ready and back.mat or nil
end

hook.Add("PreDrawHUD", "MRP_Identite.Images", function()
	local now = CurTime()

	if back and back.screen ~= ScrH() then
		back.screen = ScrH()
		paintInto(back.rt, paintBack)
		back.ready = true
	end

	 
	for key, photo in pairs(photos) do
		if (photo.seen or 0) < now - 5 or not IsValid(photo.ply) then
			photos[key] = nil
		elseif photo.nextCheck < now then
			photo.nextCheck = now + 2

			local sig = photoSig(photo.ply)

			if sig ~= photo.sig and shootPhoto(photo.ply, photo) then
				photo.sig = sig
				photo.version = photo.version + 1
			end
		end
	end

	for key, entry in pairs(cards) do
		if (entry.seen or 0) < now - 5 or not IsValid(entry.holder) then
			cards[key] = nil
		else
			local photo = photoOf(entry.holder)
			local c = entry.card
			local sig = table.concat({ c.first or "", c.last or "", c.sex or "", c.at or 0,
				c.serial or "", photo.version, ScrH() }, "|")

			if sig ~= entry.sig then
				entry.sig = sig
				paintInto(entry.rt, function() paintFront(c, photo, entry.blank) end)
				entry.ready = true
			end
		end
	end
end)

 
local function drawImage(mat, x, y, w)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.SetMaterial(mat)
	surface.DrawTexturedRect(x, y, w, w * H / W)
end

 
 
 

local function cardPanel(parent, holder, card)
	local panel = vgui.Create("MRPPanel", parent)
	panel:Dock(TOP)
	panel:SetVariant("ghost")
	panel:SetTall(MRP.S(H))

	panel.PerformLayout = function(self, w)
		self:SetTall(math.floor(w * H / W))
	end

	panel.Paint = function(_, w)
		local mat = cardImage(holder, card, false)

		if mat then drawImage(mat, 0, 0, w) end
	end

	return panel
end

 
 
 
local function fichierPanel(parent, fichier)
	local lines = {}

	if fichier.wanted then
		lines[#lines + 1] = { "RECHERCHÉ" .. (fichier.reason and fichier.reason ~= ""
			and (" : " .. fichier.reason) or ""), MRP.Font.BodyStrong, MRP.Color.Wanted }
	else
		lines[#lines + 1] = { "Aucun avis de recherche", MRP.Font.Body, MRP.Color.Text }
	end

	if #fichier.casier == 0 then
		lines[#lines + 1] = { "Casier vierge", MRP.Font.Body, MRP.Color.TextMuted }
	else
		for _, r in ipairs(fichier.casier) do
			lines[#lines + 1] = { ("%s - %s - %d min"):format(os.date("%d/%m/%Y", r.t or 0),
				r.chefs ~= "" and r.chefs or "sans chef", r.minutes or 0),
				MRP.Font.Small, MRP.Color.TextMuted }
		end
	end

	local lineH = MRP.S(24)
	local panel = vgui.Create("MRPPanel", parent)
	panel:Dock(TOP)
	panel:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	panel:SetTall(MRP.S(36) + lineH * #lines)

	local paintBase = panel.Paint

	panel.Paint = function(self, w, h)
		if paintBase then paintBase(self, w, h) end

		local pad = MRP.S(MRP.Space.MD)

		draw.SimpleText("FICHIER", MRP.Font.Micro, pad, pad, MRP.Color.TextMuted)

		for i, l in ipairs(lines) do
			draw.SimpleText(MRP.Truncate(l[1], l[2], w - pad * 2), l[2], pad,
				pad + MRP.S(14) + (i - 1) * lineH, l[3])
		end
	end

	return panel
end

local function openWindow(title, subtitle, holder, card)
	local frame = vgui.Create("MRPFrame")
	frame:SetTitle(title)
	frame:SetSubtitle(subtitle)

	frame:SetVeil(false)

	 
	 
	 
	frame:SetResponsiveSize(0.32, 0.5, 460, 300, 620, 900)

	local pad = frame:BodyPadding()
	local tall = frame:HeaderHeight() + pad * 2 + math.floor((frame:GetWide() - pad * 2) * H / W)

	cardPanel(frame.Body, holder, card)

	if card.fichier then
		local fp = fichierPanel(frame.Body, card.fichier)
		local _, top = fp:GetDockMargin()

		tall = tall + top + fp:GetTall()
	end

	frame:SetTall(tall)
	frame:Open()

	return frame
end

 
function I.OpenOwn()
	if not I.Own.last then
		return MRP.Notify("Vous n'incarnez aucun personnage.", "warning")
	end

	openWindow("Carte d'identité", "Clic gauche pour la présenter", LocalPlayer(), I.Own)
end

net.Receive("mrp_identite.Own", function()
	local data = MRP.Net.ReadTable(2000)

	if istable(data) then I.Own = data end
end)

net.Receive("mrp_identite.Show", function()
	local holder = net.ReadEntity()
	local card = MRP.Net.ReadTable(8000)

	if not istable(card) then return end

	openWindow(card.fichier and "Contrôle d'identité" or "Carte d'identité",
		("%s %s"):format(card.first or "", string.upper(card.last or "")), holder, card)
end)

 
 
 

function I.PaintHeld()
	local ply = LocalPlayer()

	if not IsValid(ply) or not I.Own.last then return end

	local mat = cardImage(ply, I.Own, false)

	if not mat then return end

	local w = MRP.S(W) * 0.9
	local margin = MRP.S(MRP.Space.XXL)

	drawImage(mat, ScrW() - w - margin, ScrH() - w * H / W - margin, w)
end

 
 
 
 
 
 
 
 

 
 
local WORLD_SCALE = 0.026

hook.Add("PostPlayerDraw", "MRP_Identite.WorldCard", function(ply)
	if not IsValid(ply) then return end

	local wep = ply:GetActiveWeapon()

	if not IsValid(wep) or wep:GetClass() ~= I.Class then return end

	local front = cardImage(ply, nil, true)

	if not front then return end

	local id = ply:LookupAttachment("anim_attachment_RH")
	local at = id and id > 0 and ply:GetAttachment(id)
	local hand = at and at.Pos or (ply:GetPos() + Vector(0, 0, 48))

	local yaw = ply:EyeAngles().y
	local pos = hand + Angle(0, yaw, 0):Forward() * 6 + Vector(0, 0, 4)    

	cam.Start3D2D(pos, Angle(0, yaw + 90, 90), WORLD_SCALE)
		drawImage(front, -W / 2, -H / 2, W)
	cam.End3D2D()

	local rear = backImage()

	if rear then
		cam.Start3D2D(pos, Angle(0, yaw - 90, 90), WORLD_SCALE)
			drawImage(rear, -W / 2, -H / 2, W)
		cam.End3D2D()
	end
end)

