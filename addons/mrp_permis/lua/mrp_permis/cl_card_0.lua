-- oink.industries
-- lua source: addons/mrp_permis/lua/mrp_permis/cl_card.lua




























MRP_Permis = MRP_Permis or {}

 
 
 
MRP_Permis.State = MRP_Permis.State or { cats = {}, drive = true }

 
 
 
 
 
 

local W, H = 420, 265
local K = 2
local PAD = 22
local GRID = 21
local BAND = PAD + 30

local PAPER = MRP.Brand.Paper
local INK = MRP.Brand.Ink

 
function MRP_Permis.CardSize() return W, H end

 
local function font(role)
	return MRP.FontAt(role, K / MRP.S(1))
end

 
 
 

local photos = {}    

 
 
hook.Remove("PreDrawHUD", "MRP_Permis.Portraits")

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

local function photoKey(ply)
	return ply:SteamID64() or ("bot" .. ply:EntIndex())
end

 
local function photoOf(ply)
	if not IsValid(ply) then return nil end

	local key = photoKey(ply)
	local photo = photos[key]

	if not photo then
		photo = { rt = GetRenderTarget("mrp_permis_photo_" .. key, 256, 256), version = 0, nextCheck = 0 }
		photo.mat = CreateMaterial("mrp_permis_photo_mat_" .. key, "UnlitGeneric", {
			["$basetexture"] = photo.rt:GetName(),
		})
		photos[key] = photo
	end

	photo.ply = ply
	photo.seen = CurTime()

	return photo
end

 
 
 
 
 
 

local function rect(x, y, w, h, col)
	surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
	surface.DrawRect(x * K, y * K, w * K, h * K)
end

local function text(str, role, x, y, col, alignX, alignY)
	draw.SimpleText(str, font(role), x * K, y * K, col, alignX or TEXT_ALIGN_LEFT, alignY)
end

local function textWidth(str, role)
	surface.SetFont(font(role))

	return surface.GetTextSize(str or "") / K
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
	if blank then
		rect(x, y + 6, barWidth or width * 0.6, 10, MRP.Alpha(INK, 70))
		return
	end

	text(fit(str, role, width), role, x, y, INK)
end

 
local function mrz(card, width)
	local function clean(s)
		s = string.upper(s or "")
		s = s:gsub("[ÉÈÊË]", "E"):gsub("[ÀÂÄ]", "A"):gsub("[ÎÏ]", "I"):gsub("[ÔÖ]", "O")
			:gsub("[ÙÛÜ]", "U"):gsub("Ç", "C"):gsub("[^A-Z0-9]", "<")
		return s
	end

	local letters = {}

	for _, cat in ipairs(card.cats or {}) do letters[#letters + 1] = clean(cat.id) end

	local line = ("PCMRP%s<<%s<<%s"):format(clean(card.name), table.concat(letters, "<"),
		MRP.Streamer() and "<<<<" or clean(card.serial))

	surface.SetFont(font("Mono"))

	local cw = surface.GetTextSize("<") / K
	local n = math.max(1, math.floor(width / math.max(cw, 1)))

	return (line .. string.rep("<", n)):sub(1, n)
end

local PHOTO = { x = PAD, y = BAND + 14, w = 100, h = 134 }
local MX = PAD + PHOTO.w + 20           
local MW = W - MX - PAD                 

 
local function firstDate(cats)
	local first

	for _, cat in ipairs(cats or {}) do
		if (cat.at or 0) > 0 and (not first or cat.at < first) then first = cat.at end
	end

	return first
end

 
 
 
 
 
local function categories(cats, x, y, width, blank)
	local n = math.max(1, #cats)
	local col = math.min(128, width / n)
	local box = 28
	local room = col - box - 12

	for i, cat in ipairs(cats) do
		local cx = x + (i - 1) * col

		rect(cx, y, box, box, INK)

		if blank then
			rect(cx + box + 6, y + 10, math.min(40, room), 8, MRP.Alpha(INK, 70))
		else
			text(cat.id, "BodyStrong", cx + box / 2, y + box / 2, PAPER, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

			local date = cat.at and cat.at > 0 and os.date("%d/%m/%y", cat.at) or ""

			if textWidth(cat.name, "Micro") <= room then
				text(cat.name, "Micro", cx + box + 6, y - 2, INK)
			end

			if date ~= "" and textWidth(date, "Micro") <= room then
				text(date, "Micro", cx + box + 6, y + 13, MRP.Alpha(INK, 158))
			end
		end
	end
end

local function paintFront(card, photo, blank)
	local soft = MRP.Alpha(INK, 158)
	local onBrand = MRP.Color.TextOnBrand

	paper()

	 
	text("PERMIS DE CONDUIRE", "SmallStrong", PAD, 17, onBrand)

	if not blank and card.serial and card.serial ~= "" then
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
	value(card.name, "H3", MX, y + 17, MW, blank, 150)

	y = y + 50
	text("2. DÉLIVRÉ LE", "Micro", MX, y, soft)

	local at = firstDate(card.cats)

	value(at and os.date("%d/%m/%Y", at) or "", "BodyStrong", MX, y + 17, MW, blank, 90)

	y = y + 46
	text("3. CATÉGORIES", "Micro", MX, y, soft)
	categories(card.cats or {}, MX, y + 16, MW, blank)

	 
	local lineY = PHOTO.y + PHOTO.h + 14

	rect(0, lineY, W, 1, MRP.Alpha(INK, 50))

	if not blank and card.name and card.name ~= "" then
		text(mrz(card, W - PAD * 2), "Mono", PAD, lineY + 10, soft)
	end
end

local function paintBack()
	paper()

	text("PERMIS DE CONDUIRE", "SmallStrong", PAD, 17, MRP.Color.TextOnBrand)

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

	if not ok then ErrorNoHalt("[mrp_permis] dessin de la carte : " .. tostring(err) .. "\n") end
end

 
 
 
 
 
local function cardImage(holder, card, blank)
	if not IsValid(holder) then return nil end

	local key = photoKey(holder) .. (blank and "_loin" or "")
	local entry = cards[key]

	if not entry then
		entry = {}
		entry.rt, entry.mat = newImage("mrp_permis_carte_" .. key)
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
		back.rt, back.mat = newImage("mrp_permis_dos")
	end

	return back.ready and back.mat or nil
end

local function cardSig(card, photo)
	local parts = { card.name or "", card.serial or "", photo and photo.version or 0, ScrH() }

	for _, cat in ipairs(card.cats or {}) do
		parts[#parts + 1] = (cat.id or "") .. ":" .. (cat.name or "") .. ":" .. (cat.at or 0)
	end

	return table.concat(parts, "|")
end

hook.Add("PreDrawHUD", "MRP_Permis.Images", function()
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
			local sig = cardSig(entry.card, photo) .. (entry.blank and "|loin" or "")

			if sig ~= entry.sig then
				entry.sig = sig
				paintInto(entry.rt, function() paintFront(entry.card, photo, entry.blank) end)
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

 
 
 

 
function MRP_Permis.OwnCategories()
	local out = {}

	for _, cat in ipairs(MRP_Permis.State.cats or {}) do
		if cat.got then
			out[#out + 1] = { id = cat.id, name = cat.name, at = cat.at }
		end
	end

	return out
end

 
 
 
 
 
function MRP_Permis.Serial(ply)
	if not IsValid(ply) then return "" end

	local id = ply:SteamID64() or ""

	if #id < 9 then return id end

	local tail = string.sub(id, -9)

	return ("%s %s %s"):format(string.sub(tail, 1, 3), string.sub(tail, 4, 6), string.sub(tail, 7, 9))
end

 
function MRP_Permis.CardOf(wep)
	local cats = {}

	if not IsValid(wep) then return cats end

	for _, piece in ipairs(string.Explode(",", wep:GetNWString("mrp_permis_cats", ""))) do
		local bits = string.Explode("|", piece)

		if bits[1] and bits[1] ~= "" then
			cats[#cats + 1] = { id = bits[1], name = bits[2] or "",
				at = tonumber(bits[3]) or 0 }
		end
	end

	return cats
end

 
local function ownCard()
	local ply = LocalPlayer()

	return {
		name = IsValid(ply) and ply:Nick() or "",
		serial = MRP_Permis.Serial(ply),
		cats = MRP_Permis.OwnCategories(),
	}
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

 
 
 
 
local function openWindow(title, subtitle, holder, card, lines, empty)
	local frame = vgui.Create("MRPFrame")
	frame:SetTitle(title)
	frame:SetSubtitle(subtitle or "")
	frame:SetVeil(false)
	frame:SetResponsiveSize(0.32, 0.5, 460, 300, 620, 900)

	local pad = frame:BodyPadding()
	local tall = frame:HeaderHeight() + pad * 2

	if empty then
		local state = vgui.Create("MRPEmptyState", frame.Body)
		state:Dock(TOP)
		state:SetIcon("license")
		state:SetTitle("Aucun permis")
		state:SetDescription("Cette personne n'a obtenu aucun permis de conduire.")
		state:SetTall(MRP.S(150))

		tall = tall + state:GetTall()
	else
		cardPanel(frame.Body, holder, card)

		tall = tall + math.floor((frame:GetWide() - pad * 2) * H / W)
	end

	for _, l in ipairs(lines or {}) do
		local item = vgui.Create("MRPListItem", frame.Body)
		item:Dock(TOP)
		item:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
		item:SetLabel(l[1])
		item:SetIcon(l[3])
		item:SetMeta(l[2] or "")
		if l[4] then item:SetMetaColor(l[4]) end

		tall = tall + MRP.S(MRP.Space.XS) + item:GetTall()
	end

	frame:SetTall(tall)
	frame:Open()

	return frame
end

 
local function pointsLines(points, max, susp)
	local out = {}

	if points then
		out[#out + 1] = { ("Points : %d / %d"):format(points, max or points),
			points <= 3 and "Presque épuisés" or "Permis valide", "star",
			points <= 3 and MRP.Color.Warning or MRP.Color.Success }
	end

	if (susp or 0) > 0 then
		out[#out + 1] = { "Permis suspendu", ("Encore %s de jeu"):format(MRP_Permis.Duration(susp * 60)),
			"lock", MRP.Color.Danger }
	end

	return out
end

 
function MRP_Permis.OpenCard()
	local card = ownCard()

	if #card.cats == 0 then
		return MRP.Notify("Vous n'avez aucun permis.", "warning")
	end

	local state = MRP_Permis.State

	openWindow("Permis de conduire", "Clic gauche pour le présenter", LocalPlayer(), card,
		pointsLines(state.points, state.max, state.susp))
end

net.Receive("mrp_permis.Show", function()
	local holder = net.ReadEntity()
	local data = MRP.Net.ReadTable(8000)

	if not istable(data) then return end

	 
	 
	local name = isstring(data.name) and MRP.Cut(data.name, 64) or ""
	local cats = istable(data.cats) and data.cats or {}
	local check = istable(data.check) and data.check or nil

	local card = { name = name, serial = MRP_Permis.Serial(holder), cats = cats }
	local lines = {}

	 
	if check then
		if check.exempt then
			lines[#lines + 1] = { "Métier dispensé", "Conduit sans permis, en règle", "shield",
				MRP.Color.Success }
		end

		for _, l in ipairs(pointsLines(check.points, check.max, check.susp)) do
			lines[#lines + 1] = l
		end

		if check.driving then
			local need = check.need and ("Demande le permis " .. check.need) or "Ne demande aucun permis"

			lines[#lines + 1] = { "Au volant", check.legal and (need .. " - en règle")
				or (need .. " - en infraction"), "gauge",
				check.legal and MRP.Color.Success or MRP.Color.Danger }
		end
	end

	openWindow(check and "Contrôle de permis" or "Permis de conduire", name, holder, card,
		lines, check and #cats == 0)
end)

 
 
 

function MRP_Permis.PaintHeldCard()
	local ply = LocalPlayer()

	if not IsValid(ply) then return end

	local card = ownCard()

	if #card.cats == 0 then return end

	local mat = cardImage(ply, card, false)

	if not mat then return end

	local w = MRP.S(W) * 0.9
	local margin = MRP.S(MRP.Space.XXL)

	drawImage(mat, ScrW() - w - margin, ScrH() - w * H / W - margin, w)
end

 
 
 
 
 
 
 
 

local WORLD_SCALE = 0.026

hook.Add("PostPlayerDraw", "MRP_Permis.WorldCard", function(ply)
	if not IsValid(ply) then return end

	local wep = ply:GetActiveWeapon()

	if not IsValid(wep) or wep:GetClass() ~= "mrp_permis_carte" then return end

	local front = cardImage(ply, { cats = MRP_Permis.CardOf(wep) }, true)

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

