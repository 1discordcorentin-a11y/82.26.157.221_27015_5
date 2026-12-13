-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_paintstudio.lua














































































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning
local S = function(v) return MRP.S(v) end


























local F = {
	Title       = "H2",
	Section     = "H3",
	Body        = "Body",
	BodyStrong  = "BodyStrong",
	Small       = "Small",
	SmallStrong = "SmallStrong",
	Caption     = "Small",
}

 
 
local COMPACT = { height = 48, role = F.BodyStrong, pad = 16, icon = 22 }

 
local SWATCH_SIZE = 68

local function compact(b, tall)
	local base = vgui.GetControlTable("MRPButton")

	b.PaintContent = function(pnl, x, y, w, h, _def, textCol, enabled)
		return base.PaintContent(pnl, x, y, w, h, COMPACT, textCol, enabled)
	end

	b.SizeToLabel = function(pnl, extra)
		surface.SetFont(MRP.Font[COMPACT.role])
		local tw = surface.GetTextSize(pnl:GetLabel())
		local w = tw + S(COMPACT.pad) * 2 + S(extra or 0)

		if pnl:GetIcon() then w = w + S(COMPACT.icon) + S(MRP.Space.SM) end

		pnl:SetWide(w)

		return pnl
	end

	b:SetTall(S(tall or COMPACT.height))

	return b
end

 
local RECAP = "recap"

 
 
local STEP_H, STEP_MIN_W = 56, 128

local finishCode    
local codeColor     

 
 
local STICKERS = "stickers"

 
 
 
local SESSION_LIGHT = "day"












local PREVIEW_EVERY = 1 / 45
local PREVIEW_RESTORE = 0.12

 
 
local colorMemo, colorMemoN = {}, 0

local function memoColor(key, r, g, b)
	local c = colorMemo[key]
	if c then return c end

	if colorMemoN > 512 then colorMemo, colorMemoN = {}, 0 end

	c = Color(r, g, b)
	colorMemo[key] = c
	colorMemoN = colorMemoN + 1

	return c
end

 
local function hsv255(h, s, v)
	h = (h % 1) * 6

	local i = math.floor(h)
	local f = h - i
	local p, q, t = v * (1 - s), v * (1 - s * f), v * (1 - s * (1 - f))
	local r, g, b

	if i == 0 then r, g, b = v, t, p
	elseif i == 1 then r, g, b = q, v, p
	elseif i == 2 then r, g, b = p, v, t
	elseif i == 3 then r, g, b = p, q, v
	elseif i == 4 then r, g, b = t, p, v
	else r, g, b = v, p, q end

	return r * 255, g * 255, b * 255
end






local RAINBOW_BANDS = 12

local function drawRainbow(x, y, w, h)
	local t = RealTime() * 0.25

	for i = 0, RAINBOW_BANDS - 1 do
		local r, g, b = hsv255(t + i / RAINBOW_BANDS, 0.8, 1)
		local x0 = math.floor(x + i * w / RAINBOW_BANDS)
		local x1 = math.floor(x + (i + 1) * w / RAINBOW_BANDS)

		surface.SetDrawColor(r, g, b, 255)
		surface.DrawRect(x0, y, x1 - x0 + 1, h)
	end
end










local stickerMats = {}

local function stickerMaterial(def)
	local c = stickerMats[def.id]

	if not c then
		c = {
			mat = CreateMaterial("mrp_tuning_stickerui_" .. def.id, "UnlitGeneric", {
				["$basetexture"] = def.texture,
				["$translucent"] = 1,
				["$vertexcolor"] = 1,
				["$vertexalpha"] = 1,
			}),
			next = 0,
		}
		stickerMats[def.id] = c
	end

	local now = RealTime()

	if now >= c.next then
		local tex = c.mat and c.mat:GetTexture("$basetexture")
		c.ok = c.mat ~= nil and not c.mat:IsError() and tex ~= nil and not tex:IsError()
		c.next = now + (c.ok and 30 or 5)
	end

	return c.ok and c.mat or nil
end

local function drawChecker(x, y, w, h)
	local a, b = MRP.Color.OverlayInk, MRP.Color.OverlayRaise
	local cell = math.max(4, math.floor(S(9)))

	surface.SetDrawColor(a.r, a.g, a.b, 255)
	surface.DrawRect(x, y, w, h)
	surface.SetDrawColor(b.r, b.g, b.b, 255)

	for cy = 0, math.ceil(h / cell) - 1 do
		local y0 = y + cy * cell

		for cx = cy % 2, math.ceil(w / cell) - 1, 2 do
			local x0 = x + cx * cell
			surface.DrawRect(x0, y0, math.min(cell, x + w - x0), math.min(cell, y + h - y0))
		end
	end
end

 
 
local function drawStickerArt(def, hex, x, y, w, h)
	drawChecker(x, y, w, h)

	local mat = stickerMaterial(def)

	if not mat then
		local s = math.min(w, h) * 0.4
		MRP.Icon("image", x + (w - s) / 2, y + (h - s) / 2, s, MRP.Color.OverlayMuted)

		return
	end

	local pad = math.floor(math.min(w, h) * 0.08)
	local ratio = def.ratio or 1
	local sw = math.min(w - pad * 2, (h - pad * 2) * ratio)
	local sh = sw / ratio
	local r, g, b = 255, 255, 255

	if def.tint then
		local col = colorMemo["st" .. tostring(hex)]

		if not col then
			local c = T.HexRGB(hex or "f4f4f2") or { 244, 244, 242 }
			col = memoColor("st" .. tostring(hex), c[1], c[2], c[3])
		end

		r, g, b = col.r, col.g, col.b
	end

	surface.SetDrawColor(r, g, b, 255)
	surface.SetMaterial(mat)
	surface.DrawTexturedRect(math.floor(x + (w - sw) / 2), math.floor(y + (h - sh) / 2), math.floor(sw), math.floor(sh))
	draw.NoTexture()
end

 
 
 
local function swatchMeta(look)
	if look.locked then return look.locked, MRP.Color.TextMuted end
	if look.unlock then return "À débloquer", MRP.Color.Accent end
	if look.voucher then return "Bon de pose", MRP.Color.Success end
	if look.owned then return "Débloqué", MRP.Color.Success end

	return look.price or "", MRP.Color.TextSoft
end

 
 
 






local LAYER_INFO = {
	skin = {
		short = "Livrée",
		help = "Une livrée prévue par le modèle, à la place d'une peinture : elle couvre toute la caisse.",
		look = "Toute la caisse : tournez la voiture. Une livrée remplace la couleur principale, la secondaire et le nacrage.",
	},
	primary = {
		short = "Principale",
		help = "La teinte de la carrosserie et sa finition : choisissez une famille, puis une teinte.",
		look = "Toute la caisse : tournez la voiture pour juger les reflets.",
	},
	secondary = {
		short = "Secondaire",
		help = "La seconde teinte prévue par le modèle (bas de caisse, toit ou bandeaux selon la voiture).",
		look = "Les éléments de la seconde teinte, souvent le bas de caisse ou le toit.",
	},
	pearl = {
		short = "Nacrage",
		help = "Un reflet coloré posé sur la peinture principale, sans en changer la teinte.",
		look = "Tournez la voiture : le reflet vit dans la brillance et sur les arêtes.",
	},
	rims = {
		short = "Jantes", view = "wheel",
		help = "La couleur et la finition des jantes ; le pneu reste noir.",
		look = "Vue sur la roue avant : seule la jante change.",
	},
	seats = {
		short = "Sièges", view = "seats",
		help = "La couleur du cuir des sièges, et du cuir assorti de l'habitacle ; les flancs et les coutures restent d'origine.",
		look = "Vue plongeante sur l'habitacle, par la vitre : le cuir change, le reste ne bouge pas.",
	},
	pattern = {
		short = "Motif",
		help = "Un motif ou une livrée posé sur la couleur principale, dans la teinte de votre choix.",
		look = "Le capot et les flancs ; la peinture principale se voit autour du dessin.",
	},
	glass = {
		short = "Vitres", view = "glass",
		help = "La teinte des vitres, en trois niveaux. Les phares et les feux ne sont jamais teintés.",
		look = "Vue de profil : comparez les vitres, du léger à la limousine.",
	},
	neon = {
		short = "Néons", view = "neon", night = true,
		help = "Un halo coloré au sol, sous la caisse.",
		look = "Vue basse, studio de nuit : le halo s'étale sur le sol.",
	},
	 
	 
	headlight = {
		short = "Phares", view = "headlights", sessionView = "headlamp", night = true,
		help = "La teinte du faisceau et des optiques avant.",
		look = "Vue avant, studio de nuit : les phares s'allument et éclairent le sol.",
	},
	smoke = {
		short = "Fumée", view = "smoke",
		help = "La couleur de la fumée des burns et des dérapages.",
		look = "Vue arrière : les roues patinent et la fumée s'élève.",
	},
	 
	stickers = {
		short = "Stickers",
		help = "Des vinyles posés sur la carrosserie : un par emplacement, six au plus par voiture. Chaque pose se paie.",
		look = "La caméra cadre l'emplacement choisi : survolez un sticker pour l'essayer, cliquez pour le poser.",
	},
}

 
local FAMILY_LOOK = {
	classic   = "Reflets nets : tournez la voiture sous l'éclairage studio.",
	metallic  = "Tournez la voiture : les reflets glissent sur la caisse, teintés par la couleur.",
	matte     = "Aucun reflet : jugez la teinte en éclairage jour.",
	satin     = "Un reflet doux et large : regardez le capot et le toit.",
	chrome    = "Tournez la voiture : le studio s'y reflète comme dans un miroir.",
	brushed   = "Le reflet s'étire le long des stries : tournez lentement.",
	chameleon = "Tournez la voiture : la teinte bascule aux angles rasants.",
	carbon    = "Approchez-vous : le tissage se voit sous le vernis.",
}

 
local GROUP_HELP = {
	camo   = "Camouflages : la caisse fait le fond, votre teinte les taches.",
	art    = "Motifs graphiques, répétés sur toute la zone choisie.",
	wild   = "Formes libres : flammes, jets de peinture, veines de marbre.",
	livery = "Livrées : un dessin par face, la couleur principale reste visible autour.",
}

 
local PATTERN_HELP = {
	ka = "De grandes taches en lobes, en deux valeurs de votre teinte.",
	kd = "Le camouflage numérique : des pixels francs, en amas.",
	kt = "Les rayures du tigre : de longues langues effilées, couchées.",
	gh = "Un nid d'abeille au filet fin, des alvéoles allumées par grappes.",
	gc = "De larges chevrons pointés vers l'avant, doublés d'un filet.",
	gt = "Une mosaïque de triangles, en éclats de cinq valeurs.",
	gl = "Des filets en diagonale : un trait franc, trois filets fins.",
	gk = "Des courbes de niveau, comme une carte de relief.",
	gd = "Le drapeau à damier des arrivées de course.",
	of = "Des flammes de hot-rod qui partent de l'avant, sur le capot et les flancs.",
	os = "Des jets de peinture lancés, avec leurs traînées et leurs gouttes.",
	om = "De fines veines de marbre qui serpentent sur la caisse.",
	vr = "Deux larges bandes du bouclier avant au bouclier arrière.",
	vl = "Une bande à mi-porte sur toute la longueur, soulignée d'un filet.",
	vb = "Le bas de caisse plein, qui se dissout vers le haut en trame de points.",
	vp = "Une lame large à l'arrière, effilée en pointe vers la roue avant.",
}

 
 
 

local MEMO_FILE = "mrp_tuning_paint.json"
local memo

local function loadMemo()
	if memo then return memo end

	memo = util.JSONToTable(file.Read(MEMO_FILE, "DATA") or "") or {}
	memo.fav = istable(memo.fav) and memo.fav or {}
	memo.recent = istable(memo.recent) and memo.recent or {}

	return memo
end

local function saveMemo()
	file.Write(MEMO_FILE, util.TableToJSON(loadMemo()))
end

 
local function pushRecent(kind, value)
	local m = loadMemo()
	local list = m.recent[kind] or {}

	for i = #list, 1, -1 do if list[i] == value then table.remove(list, i) end end

	table.insert(list, 1, value)
	while #list > 12 do table.remove(list) end

	m.recent[kind] = list
	saveMemo()
end

local function isFav(kind, value)
	local list = loadMemo().fav[kind] or {}

	return table.HasValue(list, value)
end

local function toggleFav(kind, value)
	local m = loadMemo()
	local list = m.fav[kind] or {}

	if table.HasValue(list, value) then
		table.RemoveByValue(list, value)
	else
		table.insert(list, 1, value)
	end

	m.fav[kind] = list
	saveMemo()
end

 
 
 








local patternMats = {}

local function patternMaterial(id)
	local now = RealTime()
	local c = patternMats[id]

	if c and now < c.expires then return c.mat end

	local mat

	if T.PatternPreviewMaterial then
		local ok, m = pcall(T.PatternPreviewMaterial, id)

		if ok and type(m) == "IMaterial" and not m:IsError() then
			local tex = m:GetTexture("$basetexture")
			if not (tex and tex:IsError()) then mat = m end
		end
	end

	patternMats[id] = { mat = mat, expires = now + (mat and 30 or 5) }

	return mat
end

 
 
 
local function drawPattern(look, x, y, w, h)
	local mat = patternMaterial(look.pattern)

	if look.base then
		surface.SetDrawColor(look.base.r, look.base.g, look.base.b, 255)
		surface.DrawRect(x, y, w, h)
	end

	if not mat then
		if not look.base then
			surface.SetDrawColor(MRP.Color.SurfaceHover.r, MRP.Color.SurfaceHover.g, MRP.Color.SurfaceHover.b, 255)
			surface.DrawRect(x, y, w, h)
		end

		local s = math.min(w, h) * 0.36
		MRP.Icon("image", x + (w - s) / 2, y + (h - s) / 2, s, MRP.Color.TextMuted)

		return
	end

	local tint, opacity

	if look.tintOf then tint, opacity = look.tintOf() end

	if tint then
		surface.SetDrawColor(tint.r, tint.g, tint.b, 255 * (opacity or 1))
	else
		surface.SetDrawColor(255, 255, 255, 255)
	end

	surface.SetMaterial(mat)

	 
	 
	if look.livery or w <= 0 then
		surface.DrawTexturedRect(x, y, w, h)
	elseif h <= w then
		surface.DrawTexturedRectUV(x, y, w, h, 0, 0, 1, h / w)
	else
		surface.DrawTexturedRectUV(x, y, w, h, 0, 0, w / h, 1)
	end

	draw.NoTexture()
end

 
 
 









local SWATCH = {}

function SWATCH:Init()
	self:SetText("")
	self.m_selected = false
end

 
 
 
 
 
 
 
function SWATCH:Setup(look)
	self.m_look = look

	if look.unlock then
		self:MRPTooltip(look.label .. " : " .. look.unlock .. ". Survolez pour l'essayer.")

		return
	end

	local meta = swatchMeta(look)
	self:MRPTooltip(look.tip or (look.label .. (meta ~= "" and (" - " .. meta) or "")))
end

function SWATCH:SetSelected(v) self.m_selected = v end






function SWATCH:PaintChip(x, y, w, h)
	local look = self.m_look
	local r = S(MRP.Radius.SM)

	if look.pattern then
		MRP.Draw.Clip(x, y, w, h, r, drawPattern, look, x, y, w, h)
	elseif look.rainbow then
		MRP.Draw.Clip(x, y, w, h, r, drawRainbow, x, y, w, h)
	elseif look.sticker then
		 
		 
		MRP.Draw.Clip(x, y, w, h, r, drawStickerArt, look.sticker, look.hexOf and look.hexOf() or look.hex, x, y, w, h)
	elseif look.colors and look.colors[1] then
		








		local t = S(MRP.Stroke.Hair)

		MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Color.Border)
		MRP.Draw.RoundedBox(x + t, y + t, w - t * 2, h - t * 2, math.max(r - t, 0), look.colors[1])

		return
	end

	MRP.Draw.Outline(x, y, w, h, r, S(MRP.Stroke.Hair), MRP.Color.Border)
end

function SWATCH:PaintBadges(w, h)
	local look = self.m_look
	if look.list then return end

	 
	 
	if look.unlock then
		 
		 
		 
		local s = math.min(S(16), math.floor(w * 0.42))
		local cx, cy = w - S(4) - s / 2, S(4) + s / 2

		MRP.Draw.Circle(cx, cy, s / 2, MRP.Color.BorderStrong)
		MRP.Draw.Circle(cx, cy, s / 2 - S(MRP.Stroke.Hair), MRP.Color.Surface)
		MRP.Icon("lock", w - s - S(4) + s * 0.2, S(4) + s * 0.2, s * 0.6, MRP.Color.Text)

		return
	end

	if look.owned then
		local s = S(16)
		MRP.Draw.RoundedBox(w - s - S(6), S(6), s, s, s / 2, MRP.Color.Success)
		MRP.Icon("check", w - s - S(4), S(8), s - S(4), MRP.Color.Base)
	end
end

function SWATCH:Paint(w, h)
	local look = self.m_look
	if not look then return end

	local hover = self:IsHovered()
	local r = S(MRP.Radius.MD)

	if look.list then
		if self.m_selected then
			MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.SurfaceHover)
			MRP.Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Thin), MRP.Color.Text)
		else
			MRP.PaintSurface(self, 0, 0, w, h, hover and "elevated" or "surface", r)
		end

		local pad = S(MRP.Space.XS)
		local size = h - pad * 2

		self:PaintChip(pad, pad, size, size)

		local x = pad * 2 + size
		local meta, metaCol = swatchMeta(look)
		local metaW = MRP.TextWidth(meta, MRP.Font[F.SmallStrong]) + pad

		if look.locked or look.unlock then
			local s = S(16)
			MRP.Icon("lock", w - pad - metaW - s, (h - s) / 2, s, metaCol)
			metaW = metaW + s + pad
		end

		MRP.Draw.Text(meta, MRP.Font[F.SmallStrong], w - pad, h / 2, metaCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(MRP.Truncate(look.label, MRP.Font[F.Body], w - x - metaW - pad), MRP.Font[F.Body], x, h / 2,
			look.locked and MRP.Color.TextMuted or MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		return
	end

	if look.card then
		 
		 
		MRP.PaintSurface(self, 0, 0, w, h, (hover or self.m_selected) and "elevated" or "surface", r)

		local pad = S(MRP.Space.XS)
		local nameH = draw.GetFontHeight(MRP.Font[F.SmallStrong])
		local metaH = draw.GetFontHeight(MRP.Font[F.Caption])
		local imgH = h - pad * 3 - nameH - metaH

		self:PaintChip(pad, pad, w - pad * 2, imgH)

		local y = pad * 2 + imgH
		MRP.Draw.Text(MRP.Truncate(look.label, MRP.Font[F.SmallStrong], w - pad * 2), MRP.Font[F.SmallStrong], pad, y,
			look.locked and MRP.Color.TextMuted or MRP.Color.Text)

		local meta, metaCol = swatchMeta(look)
		if look.unlock then meta = meta .. " - Boutique" end
		MRP.Draw.Text(MRP.Truncate(meta, MRP.Font[F.Caption], w - pad * 2), MRP.Font[F.Caption], pad, y + nameH, metaCol)

		if self.m_selected then
			MRP.Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Medium), MRP.Color.Text)
		elseif hover then
			MRP.Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Thin), MRP.Color.BorderStrong)
		end

		if look.locked then
			local s = S(22)
			MRP.Draw.RoundedBox((w - s) / 2 - S(6), pad + (imgH - s) / 2 - S(6), s + S(12), s + S(12), S(MRP.Radius.SM),
				MRP.Alpha(MRP.Color.Surface, 220))
			MRP.Icon("lock", (w - s) / 2, pad + (imgH - s) / 2, s, MRP.Color.Text)
		end

		self:PaintBadges(w, h)

		return
	end

	local pad = S(3)

	if self.m_selected then
		MRP.Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Medium), MRP.Color.Text)
	elseif hover then
		MRP.Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Thin), MRP.Color.BorderStrong)
	end

	local inset = pad + S(2)
	self:PaintChip(inset, inset, w - inset * 2, h - inset * 2)

	self:PaintBadges(w, h)

	if look.locked then
		local s = S(18)
		MRP.Icon("lock", (w - s) / 2, (h - s) / 2, s, MRP.Color.Text)
	end
end

vgui.Register("MRPTuningSwatch", SWATCH, "DButton")






local INFO = {}

function INFO:Init()
	self.m_lines = {}
	self:SetMouseInputEnabled(false)
	self:SetTall(S(60))
end

 
function INFO:SetLines(lines)
	self.m_lines = lines
	self.m_wrapped = nil
	self:InvalidateLayout()
end

function INFO:Wrap(w)
	local pad = S(MRP.Space.SM)
	local out = {}

	for _, l in ipairs(self.m_lines) do
		local indent = l.icon and (S(18) + S(MRP.Space.XS)) or 0

		for i, text in ipairs(MRP.WrapText(l.text, MRP.Font[l.role or F.Small], w - pad * 2 - indent)) do
			out[#out + 1] = { text = text, role = l.role or F.Small, color = l.color, icon = i == 1 and l.icon or nil,
				indent = indent }
		end
	end

	return out
end

function INFO:PerformLayout(w)
	if w <= 0 then return end

	self.m_wrapped = self:Wrap(w)

	local pad = S(MRP.Space.SM)
	local tall = pad * 2

	for _, l in ipairs(self.m_wrapped) do tall = tall + draw.GetFontHeight(MRP.Font[l.role]) end

	if math.abs(tall - self:GetTall()) > 0.5 then
		self:SetTall(tall)

		local parent = self:GetParent()
		if IsValid(parent) then parent:InvalidateLayout() end
	end
end

function INFO:Paint(w, h)
	MRP.PaintSurface(self, 0, 0, w, h, "surface", S(MRP.Radius.MD))

	local pad = S(MRP.Space.SM)
	local y = pad

	for _, l in ipairs(self.m_wrapped or {}) do
		local font = MRP.Font[l.role]
		local lh = draw.GetFontHeight(font)

		if l.icon then
			local s = S(18)
			MRP.Icon(l.icon, pad, y + (lh - s) / 2, s, l.color or MRP.Color.TextSoft)
		end

		MRP.Draw.Text(l.text, font, pad + l.indent, y, l.color or MRP.Color.Text)
		y = y + lh
	end
end

vgui.Register("MRPTuningInfoCard", INFO, "Panel")

 
 
 

local STUDIO = {}

 
local function playerLevel()
	local ply = LocalPlayer()
	local ok, lvl = pcall(function() return ply.getLevel and ply:getLevel() or nil end)

	return ok and tonumber(lvl) or nil
end





function STUDIO:Vip()
	if self.m_session then return self.m_session.vip == true end

	return T.Client.vip == true
end

 
function STUDIO:Class()
	if self.m_session then return self.m_session.class end

	local vehicle = IsValid(self.m_atelier) and self.m_atelier:Vehicle()

	return vehicle and vehicle.class or nil
end

function STUDIO:Level()
	if self.m_session then return self.m_session.level end

	return playerLevel()
end

 
function STUDIO:Owned(slotID, code)
	if self.m_session then return (self.m_session.owned or {})[T.PartKey(slotID, code)] or 0 end

	return T.Stock(slotID, code)
end









function STUDIO:UnlockOwner()
	local s = self.m_session

	if s then
		if s.self then return LocalPlayer() end

		local o = s.owner
		return (IsValid(o) and o:IsPlayer()) and o or nil
	end

	 
	if self.m_mode == "mechanic" then
		return (T.Client.extra and T.Client.extra.self) and LocalPlayer() or nil
	end

	return LocalPlayer()
end

 
function STUDIO:UnlockKnown()
	if not (T.UnlocksReady and T.HasUnlock) then return nil end

	local o = self:UnlockOwner()

	return (o and T.UnlocksReady(o)) and o or nil
end

 
function STUDIO:UnlockMine()
	return self:UnlockOwner() == LocalPlayer()
end

 
function STUDIO:CategoryLocked(id)
	if not (id and T.UnlockByID and T.UnlockByID[id]) then return false end

	local o = self:UnlockKnown()

	return o ~= nil and not T.HasUnlock(o, id)
end

 
 
 
 
 
function STUDIO:UnlockLock(layerID, code)
	if not (T.UnlockOfCode and code) or code == "1" then return nil end

	local id = T.UnlockOfCode(layerID, code)
	if not id then return nil end

	local o = self:UnlockKnown()
	if not o or T.HasUnlock(o, id) then return nil end

	if self:Fitted()[layerID] == code then return nil end

	return T.UnlockWhy(id, layerID, code), id
end

 
function STUDIO:UnlockKey()
	local o = self:UnlockKnown()
	if not o then return "?" end

	local out = {}

	for i, c in ipairs(T.Unlocks or {}) do out[i] = T.HasUnlock(o, c.id) and "1" or "0" end

	return table.concat(out)
end

 
function STUDIO:CheckUnlocks()
	 
	if self.m_unlockKey == nil then return end

	local key = self:UnlockKey()
	if key == self.m_unlockKey then return end

	self.m_unlockKey = key
	self:Refresh()
end

 
 
 
 
function STUDIO:PoseState(layerID, code)
	if self:UnlockLock(layerID, code) then return "à débloquer" end

	local layer = T.PaintLayerByID[layerID]

	if layer and self:Owned(layer.slot, code) > 0 then
		return (T.UnlockOfCode and T.UnlockOfCode(layerID, code)) and "bon de pose" or "débloqué"
	end

	return self:Price(layerID, code)
end






function STUDIO:UnlockBanner(list, id)
	local c = T.UnlockByID and T.UnlockByID[id]
	if not c then return end

	local mine = self:UnlockMine()
	local how = mine and "Survolez pour l'essayer sur la voiture. La pose demande la catégorie, débloquée une fois pour toutes sur votre compte ; la pose est ensuite offerte."
		or "Survolez pour la montrer au client. C'est lui qui débloque la catégorie, sur son compte ; la pose est ensuite offerte."

	if c.kind == "patterns" then how = how .. " Le pack « Tous les motifs premium » la comprend." end

	local card = list:Add("MRPTuningInfoCard")
	card:SetLines({
		{ text = T.UnlockWhy(id), role = F.SmallStrong, color = MRP.Color.Accent, icon = "lock" },
		{ text = how, role = F.Small, color = MRP.Color.TextSoft },
	})

	if mine and MRP_Shop and isfunction(MRP_Shop.Open) then
		local shop = list:Add("MRPButton")
		shop:SetButtonSize("sm")
		compact(shop)
		shop:SetVariant("ghost")
		shop:SetIcon("bag")
		shop:SetLabel("Ouvrir la Boutique")
		shop:SizeToLabel()
		shop:MRPTooltip("La Boutique en jeu (aussi dans Échap > Boutique en jeu).")
		shop.DoClick = function() MRP_Shop.Open() end
	end
end

 
function STUDIO:Role()
	return self.m_session and self.m_session.role or nil
end

 
 
function STUDIO:CanCompose()
	local s = self.m_session
	if not s then return true end

	return s.role == "mech"
end

 
 
function STUDIO:CanEdit()
	if self:CanCompose() then return true end

	local s = self.m_session

	return s ~= nil and s.role == "client"
end











function STUDIO:CanSuggest()
	local s = self.m_session

	return s ~= nil and s.role == "client" and T.SessionSuggest ~= nil
end

 
 
function STUDIO:OnClientSuggest(layerID, code, name)
	if not self:CanCompose() or not T.PaintLayerByID[layerID] then return end

	self.m_suggest = { layer = layerID, code = code, name = name, at = RealTime() }

	if MRP.Notify then MRP.Notify("Le client propose : " .. name .. ". « Ajouter au projet » en haut de l'étape.", "info") end

	if self.m_layer ~= RECAP and self.m_layer ~= STICKERS then self:BuildContent() end
end

 
function STUDIO:BuildSuggestCard(list)
	local sg = self.m_suggest
	if not sg or RealTime() - sg.at > 120 then self.m_suggest = nil return end

	local layer = T.PaintLayerByID[sg.layer]
	if not layer then return end

	local card = list:Add("MRPTuningInfoCard")
	card:SetLines({
		{ text = "Le client propose : " .. sg.name, role = F.BodyStrong, icon = "star" },
		{ text = layer.name .. " : à vous de l'ajouter au projet, ou de continuer à chercher.", role = F.Small, color = MRP.Color.TextSoft },
	})

	local row = list:Add("Panel")
	row:SetTall(S(COMPACT.height))

	local add = vgui.Create("MRPButton", row)
	add:Dock(LEFT)
	add:SetButtonSize("sm")
	compact(add)
	add:SetVariant("secondary")
	add:SetIcon("check")
	add:SetLabel("Ajouter au projet")
	add:SizeToLabel()
	add.DoClick = function()
		self.m_suggest = nil
		self:SetCart(sg.layer, sg.code)
		self:BuildContent()
	end

	local skip = vgui.Create("MRPButton", row)
	skip:Dock(LEFT)
	skip:DockMargin(S(MRP.Space.XS), 0, 0, 0)
	skip:SetButtonSize("sm")
	compact(skip)
	skip:SetVariant("ghost")
	skip:SetLabel("Ignorer")
	skip:SizeToLabel()
	skip.DoClick = function()
		self.m_suggest = nil
		self:BuildContent()
	end
end

 
function STUDIO:Fitted()
	if self.m_session then return table.Copy(self.m_session.fitted or {}) end

	local fitted = T.ClientFitted(self.m_vehicle) or {}
	local codes = {}

	 
	for _, layer in ipairs(T.JobLayers or T.PaintLayers) do
		local v = fitted[layer.slot]
		if v and v ~= 1 then codes[layer.id] = tostring(v) end
	end

	return codes
end

 
 
function STUDIO:Result(extraLayer, extraCode)
	local codes = self:Fitted()

	for layer, code in pairs(self.m_cart) do
		codes[layer] = code ~= "1" and code or nil
	end

	if extraLayer then codes[extraLayer] = extraCode ~= "1" and extraCode or nil end

	return codes
end

function STUDIO:CarEntity()
	 
	if self.m_session then
		local car = self.m_session.ent
		return IsValid(car) and car or nil
	end

	return IsValid(self.Viewer) and self.Viewer:GetEntity() or nil
end

 
 
function STUDIO:Layers()
	local out = {}
	local car = self:CarEntity()

	for _, layer in ipairs(T.PaintLayers) do
		local ok

		if layer.needs == "skins" then
			 
			ok = IsValid(car) and (car:SkinCount() or 1) > 1
		else
			ok = not layer.needs or (IsValid(car) and T.ModelHasZone and T.ModelHasZone(car, layer.needs))
		end

		if ok then out[#out + 1] = layer end
	end

	return out
end

function STUDIO:Init()
	self.m_cart = {}           
	self.m_layer = "primary"
	self.m_family = {}         
	self.m_two = {}            
	self.m_listView = false
	self.m_before = false
	self.m_hover = nil         
	self.m_autoNight = nil     
	self.m_session = nil       
	self.m_cartBy = {}         
	self.m_visited = {}        
	self.m_swatches = {}       
	self.m_pending = nil       
	self.m_lastPreview = 0
	self.m_stickerPlace = nil  
	self.m_stickerHex = "f4f4f2"  
	self.m_stickerFree = false    
end

function STUDIO:Setup(atelier)
	self.m_atelier = atelier
	self.m_vehicle = atelier.m_vehicle
	self.m_mode = atelier:Mode()

	local vehicle = atelier:Vehicle()

	self:SetTitle("Cabine de peinture")
	self:SetSubtitle(vehicle and (vehicle.name .. " : survolez pour essayer, cliquez pour ajouter au projet") or "")

	local body = self.Body

	 
	 
	 
	 
	self.StepBar = vgui.Create("Panel", body)
	self.StepBar:Dock(TOP)
	self.StepBar:DockMargin(0, 0, 0, S(MRP.Space.MD))
	self.StepBar:SetTall(S(STEP_H))
	self.m_wideSteps = true

	 
	local right = vgui.Create("MRPPanel", body)
	right:Dock(RIGHT)
	right:SetWide(S(900))    
	right:DockMargin(S(MRP.Space.MD), 0, 0, 0)
	right:SetVariant("ghost")
	self.Right = right

	 
	local left = vgui.Create("Panel", body)
	left:Dock(FILL)

	self:BuildViewBar(left)

	self.Viewer = vgui.Create("MRPTuningViewer", left)
	self.Viewer:Dock(FILL)
	if self.Viewer.SetStudio then self.Viewer:SetStudio(true) end
	self.Viewer:SetVehicleClass(vehicle and vehicle.class or "")
	 
	if self.Viewer.SetKeptSkin and T.VehicleKeptSkin then self.Viewer:SetKeptSkin(T.VehicleKeptSkin(vehicle)) end

	 
	if vehicle and self.Viewer.SetKitGroups and T.VehicleKeptGroups then
		local _, _, equip = T.Compose(T.ClientFitted(vehicle.id))

		self.Viewer:SetKeptGroups(T.VehicleKeptGroups(vehicle))
		self.Viewer:SetKitGroups(equip.bodygroups)
	end
	self.Viewer:SetView("overview", true)

	self:SetLighting("studio")

	self:BuildColumn(right)

	 
	 
	timer.Simple(0, function()
		if not IsValid(self) then return end

		 
		 
		local first = self:Steps()[1]
		if first and first.id == "skin" and self.m_layer == "primary" then self.m_layer = "skin" end

		self:GoLayer(self.m_layer, true)
	end)
end










function STUDIO:BuildViewBar(left)
	local bar = vgui.Create("Panel", left)
	bar:Dock(BOTTOM)
	bar:SetTall(S(COMPACT.height))
	bar:DockMargin(0, S(MRP.Space.SM), 0, 0)
	self.ViewBar = bar

	local leftList, rightList = {}, {}

	local function tool(list, label, icon, tip, fn, variant)
		local b = vgui.Create("MRPButton", bar)
		compact(b)
		b:SetVariant(variant or "ghost")
		b:SetIcon(icon)
		b:SetLabel(label)
		b.m_fullLabel = label
		b:MRPTooltip(tip)
		b.DoClick = fn
		list[#list + 1] = b

		return b
	end

	self.LightButtons = {}

	for _, l in ipairs({
		{ "studio", "Studio", "camera", "Lumière blanche et neutre : la vraie teinte, reflets nets." },
		{ "day", "Jour", "sun", "Lumière du jour, un peu chaude : la voiture comme dans la rue." },
		{ "night", "Nuit", "moon", "Studio sombre : néons et phares ressortent." },
	}) do
		self.LightButtons[l[1]] = tool(leftList, l[2], l[3], l[4], function() self:SetLighting(l[1]) end)
	end

	tool(leftList, "Recadrer", "refresh", "Revenir à la vue de l'étape ouverte.", function() self:RecenterView() end)

	 
	 
	if self.OrgLivery and self:OrgLivery() then
		self.OrgButton = tool(rightList, "Couleurs de l'orga", "users",
			"Mettre au projet les couleurs de véhicule de votre organisation. Rien n'est payé avant de valider.",
			function() self:ApplyOrgLivery() end, "outline")
	end

	if self.CanPhoto and self:CanPhoto() then
		self.PhotoButton = tool(rightList, "Photo", "image", "Photographier la voiture telle qu'elle est ici et l'envoyer sur le Discord du serveur.",
			function() self:TakePhoto() end, "outline")
	end

	local before
	before = tool(rightList, "Voir avant", "eye", "Comparer avec la voiture telle qu'elle est aujourd'hui.", function()
		self.m_before = not self.m_before
		before.m_fullLabel = self.m_before and "Voir après" or "Voir avant"
		before:SetVariant(self.m_before and "secondary" or "outline")
		bar:InvalidateLayout()
		self:UpdatePreview()
	end, "outline")
	self.BeforeButton = before

	bar.PerformLayout = function(_, w, h)
		local gap = S(MRP.Space.XS)
		local font = MRP.Font[COMPACT.role]

		local function width(b, iconOnly)
			if iconOnly then return h end

			surface.SetFont(font)
			local tw = surface.GetTextSize(b.m_fullLabel or "")

			return tw + S(COMPACT.pad) * 2 + S(COMPACT.icon) + S(MRP.Space.SM)
		end

		local function total(list, iconOnly)
			local t = 0
			for _, b in ipairs(list) do t = t + width(b, iconOnly) + gap end
			return t
		end

		local iconL = total(leftList, false) + total(rightList, false) > w
		local iconR = iconL and total(leftList, true) + total(rightList, false) > w

		local x = 0

		for _, b in ipairs(leftList) do
			local bw = width(b, iconL)
			b:SetLabel(iconL and "" or b.m_fullLabel)
			b:SetPos(x, 0)
			b:SetSize(bw, h)
			x = x + bw + gap
		end

		x = w

		for i = #rightList, 1, -1 do
			local b = rightList[i]
			local bw = width(b, iconR)
			b:SetLabel(iconR and "" or b.m_fullLabel)
			x = x - bw
			b:SetPos(x, 0)
			b:SetSize(bw, h)
			x = x - gap
		end
	end
end

 
 
function STUDIO:BuildColumn(parent)
	 
	 
	if not IsValid(self.StepBar) then
		self.StepBar = vgui.Create("Panel", parent)
		self.StepBar:Dock(TOP)
		self.StepBar:SetTall(S(STEP_H))
	end

	 
	self.Cart = vgui.Create("Panel", parent)
	self.Cart:Dock(BOTTOM)
	self.Cart:DockMargin(0, S(MRP.Space.XS), 0, 0)

	self.Content = vgui.Create("MRPScrollPanel", parent)
	self.Content:Dock(FILL)
	self.Content:DockMargin(0, S(MRP.Space.XS), 0, 0)
	self.Content:SetItemSpacing(MRP.Space.XS)
end

 
 
 

local ROLE_NAME = { mech = "mécanicien", client = "client", spectator = "spectateur" }






function STUDIO:BuildSessionBar(parent)
	local bar = vgui.Create("Panel", parent)
	bar:Dock(TOP)
	bar:DockMargin(0, 0, 0, S(MRP.Space.XS))
	self.SessionBar = bar

	 
	local who = vgui.Create("Panel", bar)
	who:Dock(TOP)
	who:SetTall(S(24))
	who.Paint = function(_, w, h)
		local s = self.m_session
		if not s then return end

		local x = 0
		local dot = S(6)
		local me = LocalPlayer():EntIndex()

		for _, m in ipairs(s.members) do
			 
			local p = m.idx ~= me and s.pointers and s.pointers[m.idx] or nil
			local focus = p and p.focus or nil
			local focusName = focus == STICKERS and "Stickers" or (focus and T.PaintLayerByID[focus] and T.PaintLayerByID[focus].name) or nil

			






			local ply = Entity(m.idx)
			local speaking = IsValid(ply) and ply:IsPlayer() and ply:IsSpeaking()
			local roleCol = m.role == "mech" and MRP.Color.Primary or (m.role == "client" and MRP.Color.Info or MRP.Color.TextMuted)

			local text = (m.idx == me and "Vous" or m.name) .. " - " .. (speaking and "parle" or (ROLE_NAME[m.role] or m.role))
				.. (focusName and (" - " .. focusName) or "")
			local tw = MRP.TextWidth(text, MRP.Font[F.Caption])
			local mark = speaking and dot * 2 or dot
			local cw = tw + mark + S(MRP.Space.XS) * 3

			if x + cw > w then
				MRP.Draw.Text("…", MRP.Font[F.Caption], x, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				break
			end

			MRP.Draw.RoundedBox(x, S(2), cw, h - S(4), S(MRP.Radius.Pill), speaking and MRP.Color.Elevated or MRP.Color.Surface)

			if speaking then
				MRP.Draw.Outline(x, S(2), cw, h - S(4), S(MRP.Radius.Pill), S(MRP.Stroke.Hair), roleCol)

				local vol = math.Clamp(ply:VoiceVolume() * 2.5, 0.25, 1)
				local bw = math.max(1, math.floor(mark / 5))
				local t = RealTime() * 9
				local maxH = h - S(10)

				for i = 0, 2 do
					local bh = math.max(S(3), maxH * vol * (0.55 + 0.45 * math.abs(math.sin(t + i * 1.7))))
					MRP.Draw.RoundedBox(x + S(MRP.Space.XS) + i * bw * 2, (h - bh) / 2, bw, bh, bw / 2, roleCol)
				end
			else
				MRP.Draw.RoundedBox(x + S(MRP.Space.XS), (h - dot) / 2, dot, dot, dot / 2, roleCol)
			end

			MRP.Draw.Text(text, MRP.Font[F.Caption], x + S(MRP.Space.XS) * 2 + mark, h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT,
				TEXT_ALIGN_CENTER)

			x = x + cw + S(MRP.Space.XXS)
		end

		 
		if s.role == "mech" and not s.self and not s.clientIn and x < w then
			MRP.Draw.Text(s.invited and "client invité…" or "client absent", MRP.Font[F.Caption], x + S(MRP.Space.XS), h / 2,
				MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	 
	 
	local row = vgui.Create("Panel", bar)
	row:Dock(TOP)
	row:SetTall(S(COMPACT.height))
	row:DockMargin(0, S(MRP.Space.XXS), 0, 0)
	self.SessionActions = row

	local reacts = vgui.Create("Panel", bar)
	reacts:Dock(TOP)
	reacts:SetTall(S(COMPACT.height))
	reacts:DockMargin(0, S(MRP.Space.XXS), 0, 0)
	self.SessionReacts = reacts

	self:BuildSessionActions()
end

function STUDIO:BuildSessionActions()
	local row, reacts, bar = self.SessionActions, self.SessionReacts, self.SessionBar
	if not IsValid(row) then return end

	local s = self.m_session

	 
	 
	 
	local key = s and table.concat({ s.role, tostring(s.self), tostring(s.clientIn), tostring(s.invited), tostring(self.m_before) }, "|") or ""
	if key == self.m_actionsKey and #row:GetChildren() > 0 then return end
	self.m_actionsKey = key

	row:Clear()
	reacts:Clear()

	if not s then return end

	local function button(parent, label, icon, tip, fn, dock, variant)
		local b = vgui.Create("MRPButton", parent)
		b:Dock(dock or LEFT)
		b:DockMargin(dock == RIGHT and S(MRP.Space.XXS) or 0, 0, dock == RIGHT and 0 or S(MRP.Space.XXS), 0)
		b:SetButtonSize("sm")
		compact(b)
		b:SetVariant(variant or "ghost")
		if icon then b:SetIcon(icon) end
		b:SetLabel(label)
		b:SizeToLabel()
		b:MRPTooltip(tip)
		b.DoClick = fn

		return b
	end

	local function iconButton(icon, tip, fn)
		local b = vgui.Create("MRPIconButton", row)
		b:Dock(RIGHT)
		b:DockMargin(S(MRP.Space.XXS), 0, 0, 0)
		b:SetIcon(icon)
		b:SetButtonSize(COMPACT.height)
		b:MRPTooltip(tip)
		b.DoClick = fn

		return b
	end

	 
	if s.role == "mech" and not s.self then
		button(row, "Fermer", "logout", "Fermer la cabine : le client et les spectateurs en sortent aussi.", function()
			if IsValid(s.confirm) then return end

			 
			 
			s.confirm = MRP.Confirm("Fermer la cabine ?", "Le client et les spectateurs en sortiront aussi. Le panier est perdu s'il n'est pas parti en devis.",
				function() T.SessionLeaveRequest() end, { confirmLabel = "Fermer la cabine", variant = "danger" })
		end, RIGHT)
	else
		button(row, "Quitter", "logout", "Quitter la cabine." .. (s.role == "client" and " Le mécanicien est prévenu." or ""),
			function() T.SessionLeaveRequest() end, RIGHT)
	end

	iconButton("info", "Revoir l'aide : tourner autour de la voiture, zoomer, parler.", function()
		if T.SessionHelp then T.SessionHelp() end
	end)

	iconButton("refresh", "Recadrer : la vue de la couche ouverte.", function()
		if T.SessionRecenter then T.SessionRecenter() end
	end)

	 
	if isfunction(T.SetLocalPaintPreview) then
		button(row, self.m_before and "Voir après" or "Voir avant", "eye",
			"Comparer avec la voiture telle qu'elle est aujourd'hui (chez vous seulement).", function()
				self.m_before = not self.m_before
				self:BuildSessionActions()
				self:UpdatePreview()
			end, LEFT, self.m_before and "secondary" or "outline")
	end

	if s.role == "mech" and not s.self and not s.clientIn then
		button(row, s.invited and "Réinviter" or "Inviter le client", "users", "Envoyer (de nouveau) l'invitation au propriétaire.",
			function() T.SessionStartRequest() end, LEFT, "outline")
	end

	 
	local showReacts = s.role ~= "spectator"

	if showReacts then
		for _, r in ipairs(T.SessionReactions or {}) do
			if not r.client then
				button(reacts, r.label, r.icon, "Montrer aux autres : « " .. r.label .. " »"
					.. (r.id == 3 and " (ce que vous survolez, ou le choix de la couche ouverte)." or "."), function()
					T.SessionReact(r.id)
				end)
			end
		end
	end

	reacts:SetVisible(showReacts)

	if IsValid(bar) then
		bar:SetTall(S(24) + (S(COMPACT.height) + S(MRP.Space.XXS)) * (showReacts and 2 or 1))
	end
end

 










function STUDIO:OnSessionState()
	local s = self.m_session
	if not s then return end

	self.m_cart = table.Copy(s.cart or {})
	self.m_cartBy = table.Copy(s.cartBy or {})
	self.m_stickerMemo = nil

	self:SetSubtitle(self:SessionSubtitle())
	self:BuildSessionActions()

	 
	if not self:CanCompose() and s.mechFocus and (s.mechFocus == RECAP or s.mechFocus == STICKERS or T.PaintLayerByID[s.mechFocus]) then
		if T.SessionFocus then T.SessionFocus(s.mechFocus) end

		if s.mechFocus ~= self.m_layer then return self:GoLayer(s.mechFocus) end
	end

	if self:ContentKey() ~= self.m_contentKey then return self:Refresh() end

	self:BuildSteps()
	self:BuildCart()
	self:RefreshSelection()
	self:UpdatePreview()
end

 
function STUDIO:ContentKey()
	local s = self.m_session
	 
	local parts = { tostring(self.m_layer), tostring(self:CanCompose()), tostring(self.m_listView), self:UnlockKey() }

	if s then
		parts[#parts + 1] = tostring(s.vip) .. "/" .. tostring(s.level) .. "/" .. tostring(s.quote)

		for _, layer in ipairs(T.JobLayers or T.PaintLayers) do parts[#parts + 1] = (s.fitted or {})[layer.id] or "-" end

		local owned = {}
		for key, qty in pairs(s.owned or {}) do owned[#owned + 1] = key .. "=" .. qty end
		table.sort(owned)
		parts[#parts + 1] = table.concat(owned, ",")
	end

	 
	 
	 
	 
	if self.m_layer == STICKERS then
		local here = self:StickerAt(self.m_stickerPlace)
		local def = here and T.StickerByID[here.id]

		parts[#parts + 1] = tostring(self.m_stickerPlace) .. "/" .. tostring(self:CanEditStickers()) .. "/"
			.. tostring(def and not def.tint) .. "/" .. tostring(self.m_stickerFree)

		if s then
			parts[#parts + 1] = tostring(T.SessionCanGiveHand and T.SessionCanGiveHand()) .. "/" .. tostring(s.clientEdit) .. "/" .. tostring(s.mechFocus)
		end

		return table.concat(parts, "|")
	end

	 
	 
	 
	if self.m_layer == RECAP or not self:CanCompose() then
		for _, layer in ipairs(T.JobLayers or T.PaintLayers) do parts[#parts + 1] = self.m_cart[layer.id] or "-" end
	elseif self.m_layer == "pattern" then
		 
		 
		local result = self:Result()

		parts[#parts + 1] = (result.primary or "-") .. "/" .. (result.pattern or "-") .. "/" .. tostring(self.m_patFree)
	elseif T.PaintLayerByID[self.m_layer] and T.PaintLayerByID[self.m_layer].kind == "paint" then
		 
		 
		parts[#parts + 1] = self:CurrentFamily(T.PaintLayerByID[self.m_layer])
	end

	return table.concat(parts, "|")
end

 
 
function STUDIO:RefreshSelection()
	local result = self:Result()
	local spec = result.pattern and T.ParsePaint("pattern", result.pattern)
	local patternID = spec and spec.pattern

	for _, sw in ipairs(self.m_swatches or {}) do
		local pnl = sw.pnl

		if IsValid(pnl) then
			if sw.sticker then
				 
				 
				local here = self:StickerAt(self.m_stickerPlace)
				pnl:SetSelected(here ~= nil and here.id == sw.sticker)
			elseif sw.stickerHex then
				 
				pnl:SetSelected(self.m_stickerHex == sw.stickerHex)
			elseif sw.pattern then
				pnl:SetSelected(patternID ~= nil and patternID == sw.pattern)
			elseif sw.skinKept then
				 
				pnl:SetSelected(result.skin == nil and not (result.primary or result.secondary or result.pearl))
			else
				pnl:SetSelected(result[sw.layer] == sw.code)
			end
		end
	end

	if self.m_stateUpdate then self.m_stateUpdate() end
end

function STUDIO:SessionSubtitle()
	local s = self.m_session
	if not s then return "" end

	local how = s.role == "spectator" and "vous regardez l'essai"
		or (self:CanCompose() and (s.self and "survolez pour essayer, cliquez pour ajouter"
			or "le client voit ce que vous survolez, cliquez pour ajouter")
		or "le mécanicien compose, vous suivez en direct")

	return s.name .. " - " .. how
end

function STUDIO:SetupSession(sess)
	self.m_session = sess
	self.m_mode = "session"
	self.m_light = SESSION_LIGHT
	self.m_cart = table.Copy(sess.cart or {})
	self.m_cartBy = table.Copy(sess.cartBy or {})

	self:SetTitle("Cabine de peinture partagée")
	self:SetSubtitle(self:SessionSubtitle())

	local body = self.Body

	self:BuildSessionBar(body)

	local column = vgui.Create("Panel", body)
	column:Dock(FILL)

	self:BuildColumn(column)

	 
	if not self:CanCompose() and sess.mechFocus and (sess.mechFocus == RECAP or sess.mechFocus == STICKERS or T.PaintLayerByID[sess.mechFocus]) then
		self.m_layer = sess.mechFocus
	end

	timer.Simple(0, function()
		if not IsValid(self) then return end

		self:GoLayer(self.m_layer, true)
	end)
end

 
 
function STUDIO:SetLighting(mode, auto)
	self.m_light = mode
	if not auto then self.m_autoNight = nil end

	if IsValid(self.Viewer) then self.Viewer:SetLighting(mode) end

	for id, b in pairs(self.LightButtons or {}) do
		b:SetVariant(id == mode and "secondary" or "ghost")
	end
end

 
 
 
function STUDIO:UpdatePreview(hoverLayer, hoverCode)
	












	self.m_pending = nil
	self.m_lastPreview = RealTime()

	local codes = self.m_before and self:Fitted() or self:Result(hoverLayer, hoverCode)

	self.m_previewCodes = codes

	if IsValid(self.Viewer) then
		self.Viewer:SetLivePaint(codes)

		local primary = codes.primary and T.ParsePaint("primary", codes.primary)
		local c = primary and T.HexRGB(primary.a)

		self.Viewer:SetColor(c and Color(c[1], c[2], c[3]) or self:BaseTint())
	elseif self.m_session and T.SessionLocalPreview then
		T.SessionLocalPreview(codes)
	end

	self:UpdateBanner()

	 
	hook.Run("MRP_Tuning.StudioPreview", self, codes)
end

 
 
function STUDIO:RequestPreview(hoverLayer, hoverCode, delay)
	local at = math.max(RealTime() + (delay or 0), (self.m_lastPreview or 0) + PREVIEW_EVERY)

	self.m_pending = { layer = hoverLayer, code = hoverCode, at = at }
end

 
 
function STUDIO:CheckRims()
	if not (IsValid(self.Viewer) and self.Viewer.RimsPaintable) then return end

	local ok = self.Viewer:RimsPaintable()

	if ok ~= nil and ok ~= self.m_rimsOK then
		self.m_rimsOK = ok
		self:BuildSteps()
		self:BuildCart()
	end
end

function STUDIO:Think()
	if RealTime() >= (self.m_rimsNext or 0) then
		self.m_rimsNext = RealTime() + 0.5
		self:CheckRims()
	end

	local base = vgui.GetControlTable("MRPFrame")
	if base and base.Think then base.Think(self) end

	local p = self.m_pending
	if p and RealTime() >= p.at then self:UpdatePreview(p.layer, p.code) end

	 
	 
	local keep = self.m_keepScroll

	if keep then
		local bar = IsValid(self.Content) and self.Content.GetVBar and self.Content:GetVBar()

		






		if IsValid(bar) then
			if keep.wheel ~= bar.m_mrpWheel then
				keep = nil
			elseif math.abs(bar:GetScroll() - keep.at) > 1 then
				bar:SetScroll(keep.at)
			end
		end

		if not keep or RealTime() > keep.till then self.m_keepScroll = nil end
	end

	 
	 
	local now = RealTime()

	if now >= (self.m_unlockPoll or 0) then
		self.m_unlockPoll = now + 1
		self:CheckUnlocks()
	end
end

 
 
function STUDIO:BaseTint()
	return self.m_baseTint or color_white
end

 
function STUDIO:ViewName(id)
	 
	if id == STICKERS then
		return self.m_stickerPlace and ("sticker:" .. self.m_stickerPlace) or "overview"
	end

	local info = LAYER_INFO[id] or {}

	return (self.m_session and info.sessionView) or info.view or "overview"
end

 
function STUDIO:RecenterView()
	if IsValid(self.Viewer) then self.Viewer:SetView(self:ViewName(self.m_layer)) end
end







function STUDIO:AttachViewer(viewer, tint)
	self.Viewer = viewer
	self.m_baseTint = tint

	viewer.OnRecenter = function()
		if IsValid(self) then self:RecenterView() end
	end

	self.m_light = self.m_light or SESSION_LIGHT
	self.m_autoNight = nil
	viewer:SetLighting(self.m_light)

	self:ApplyStage(self.m_layer, true)
	self:UpdatePreview()
end

 
 
function STUDIO:CartCountText()
	local paint, stickers = 0, 0

	for layerID in pairs(self.m_cart) do
		if T.IsStickerLayer and T.IsStickerLayer(layerID) then stickers = stickers + 1 else paint = paint + 1 end
	end

	local parts = {}
	if paint > 0 then parts[#parts + 1] = ("%d couche%s"):format(paint, paint > 1 and "s" or "") end
	if stickers > 0 then parts[#parts + 1] = ("%d sticker%s"):format(stickers, stickers > 1 and "s" or "") end

	return #parts > 0 and table.concat(parts, " - ") or nil
end

 
 
 
function STUDIO:BannerText()
	if self.m_before then
		return "Avant : la voiture telle qu'elle est", "Cliquez sur « Voir après » pour revenir au projet."
	end

	local h = self.m_hover
	if h then return h.title, h.sub end

	if self.m_layer == RECAP then
		local text = self:CartCountText()

		return "Récapitulatif - " .. (text and (text .. " au projet") or "projet vide"),
			"La voiture telle qu'elle sera, toutes les couches posées."
	end

	if self.m_layer == STICKERS then
		local _, n = self:StickerMap()
		local place = T.StickerSlotByID[self.m_stickerPlace or ""]
		local here = self:StickerAt(self.m_stickerPlace)
		local title = ("Stickers - %d / %d"):format(n, self:StickerMax())

		if place then
			title = title .. " - " .. place.name .. " : " .. (here and T.PaintName(here.layer, here.code) or "vide")
		end

		local s = self.m_session
		local sub = LAYER_INFO.stickers.look

		if s and s.clientEdit and s.mechFocus == STICKERS then
			sub = s.role == "client" and "Vous avez la main : posez vos stickers, le mécanicien les voit en direct."
				or "Le client compose ses stickers : ses poses arrivent ici en direct."
		end

		return title, sub
	end

	local layer = T.PaintLayerByID[self.m_layer]
	if not layer then return nil, nil end

	local info = LAYER_INFO[layer.id] or {}
	local current = self:Result()[layer.id]

	return layer.name .. " - " .. (current and T.PaintName(layer.id, current) or "d'origine"), info.look
end

function STUDIO:UpdateBanner()
	 
	 
	if self.m_session then return end

	local viewer = self.Viewer
	if not (IsValid(viewer) and viewer.SetBanner) then return end

	viewer:SetBanner(self:BannerText())
end

 
function STUDIO:ShowItem(layerID, code, look)
	 
	if self.m_session and T.SessionPoint then T.SessionPoint(layerID, code) end

	if not layerID then
		self.m_hover = nil
		self:RequestPreview(nil, nil, PREVIEW_RESTORE)

		return
	end

	local meta = look.locked or (look.unlock and "à débloquer") or (look.voucher and "bon de pose, pose gratuite")
		or (look.owned and "débloqué, pose gratuite") or look.price
	local action = look.action or "Cliquez pour l'ajouter."

	 
	local canEdit

	if T.IsStickerLayer and T.IsStickerLayer(layerID) then
		canEdit = self:CanEditStickers()
	else
		canEdit = self:CanEdit()
	end

	if not canEdit and self:CanSuggest() and not (T.IsStickerLayer and T.IsStickerLayer(layerID)) then
		action = "Cliquez pour le proposer au mécanicien."
	elseif not canEdit then
		action = "Le mécanicien compose : réagissez avec les boutons."
	elseif self.m_session and not self.m_session.self and self:CanCompose() then
		action = "Le client le voit sur sa voiture. " .. action
	end

	local sub

	if look.locked then
		sub = "Indisponible : " .. look.locked
	elseif look.unlock then
		 
		sub = look.unlock .. ". Essayé sur la voiture" .. (self:UnlockMine() and "" or " (le client la débloque sur son compte)") .. "."
	else
		sub = look.tip and (look.tip .. " " .. action) or (action .. " Clic droit : favori.")
	end

	self.m_hover = {
		title = look.label .. (meta and (" - " .. meta) or ""),
		sub = sub,
	}

	self:RequestPreview(layerID, code)
end

 
 
 




































 
 
function STUDIO:Steps()
	local out = {}
	local offered = {}

	for _, layer in ipairs(self:Layers()) do offered[layer.id] = true end

	local result = self:Result()

	for _, layer in ipairs(T.PaintLayers) do
		local info = LAYER_INFO[layer.id] or {}
		local why

		 
		 
		local skip = (layer.kind == "skin" or layer.onlyIfModel) and not offered[layer.id]

		if skip then
			why = nil
		elseif not offered[layer.id] then
			why = "ce modèle n'a pas de seconde zone de peinture : toute la caisse suit la couleur principale."
		elseif result.skin and (layer.id == "primary" or layer.id == "secondary" or layer.id == "pearl")
			and not result[layer.id] then
			 
			 
			why = "une livrée est choisie : elle remplace la peinture de la caisse. Revenez à la livrée d'origine pour peindre."
		elseif layer.id == "rims" and self.m_rimsOK == false and not result.rims then
			 
			 
			why = "les roues de ce modèle sont d'un seul bloc : la jante ne se peint pas sans le pneu."
		elseif layer.id == "pearl" and T.PearlFits and not result.pearl then
			 
			 
			 
			local fits, pearlWhy = T.PearlFits(result.primary)
			if not fits then why = pearlWhy end
		end

		if not skip then
			out[#out + 1] = { id = layer.id, name = layer.name, short = info.short or layer.name, layer = layer,
				off = why ~= nil or nil, why = why }
		end

		 
		 
		if layer.id == "pattern" and T.StickerLayers and #T.StickerLayers > 0 then
			out[#out + 1] = { id = STICKERS, name = "Stickers", short = "Stickers" }
		end
	end

	out[#out + 1] = { id = RECAP, name = "Récapitulatif", short = "Récapitulatif" }

	return out
end

 
 
function STUDIO:MissingLayers()
	local out = {}

	for _, st in ipairs(self:Steps()) do
		if st.off then out[#out + 1] = { layer = st.layer, why = st.why } end
	end

	return out
end

 
function STUDIO:StepIndex(id)
	local list = self:Steps()

	for i, st in ipairs(list) do
		if st.id == id then return i, list end
	end

	return 1, list
end

 
function STUDIO:CanNavigate()
	return self:CanCompose()
end

 
 
function STUDIO:StepInCart(id)
	if id == STICKERS then
		for _, layer in ipairs(T.StickerLayers or {}) do
			if self.m_cart[layer.id] ~= nil then return true end
		end

		return false
	end

	return id ~= RECAP and self.m_cart[id] ~= nil
end







function STUDIO:StepReachable(st)
	return self:CanNavigate() and not st.off
end

 
function STUDIO:StepColor(st)
	if st.id == RECAP or st.id == STICKERS or not self.m_cart[st.id] or self.m_cart[st.id] == "1" then return nil end

	return codeColor(st.id, self.m_cart[st.id])
end










function STUDIO:BuildSteps()
	local steps = self.StepBar
	if not IsValid(steps) then return end

	steps:Clear()

	self.m_visited = self.m_visited or {}
	self.m_visited[self.m_layer] = true

	local _, list = self:StepIndex(self.m_layer)

	 
	local shown, total = {}, 0

	for i, st in ipairs(list) do
		if not st.off then
			total = total + 1
			shown[i] = total
		end
	end

	local gap = S(MRP.Space.XS)
	local rowH = S(STEP_H)

	steps.PerformLayout = function(pnl, w)
		local kids = pnl:GetChildren()
		local n = #kids
		if n == 0 or w <= 0 then return end

		local perRow = math.max(1, math.min(n, math.floor((w + gap) / (S(STEP_MIN_W) + gap))))
		local rows = math.ceil(n / perRow)
		perRow = math.ceil(n / rows)    

		local cw = (w - gap * (perRow - 1)) / perRow

		for i, k in ipairs(kids) do
			local col, row = (i - 1) % perRow, math.floor((i - 1) / perRow)
			local x = math.floor(col * (cw + gap))

			k:SetPos(x, row * (rowH + gap))
			k:SetSize(math.floor((col + 1) * (cw + gap) - gap) - x, rowH)
		end

		local tall = rows * rowH + (rows - 1) * gap

		if math.abs(pnl:GetTall() - tall) > 0.5 then
			pnl:SetTall(tall)

			local parent = pnl:GetParent()
			if IsValid(parent) then parent:InvalidateLayout() end
		end
	end

	for i, st in ipairs(list) do
		local isCur = st.id == self.m_layer
		local inCart = self:StepInCart(st.id)
		local reachable = not isCur and self:StepReachable(st)
		local dot = self:StepColor(st)
		local label = st.id == RECAP and "Récap" or st.short

		local b = vgui.Create("DButton", steps)
		b:SetText("")
		b:SetCursor(reachable and "hand" or "arrow")

		local tip = st.name
		if inCart and st.id == STICKERS then
			tip = tip .. " : des changements au projet"
		elseif inCart then
			tip = tip .. " : " .. (self.m_cart[st.id] == "1" and "retour d'origine" or T.PaintName(st.id, self.m_cart[st.id]))
		end
		if st.id == RECAP then tip = "Récapitulatif : chaque couche, le total, et la validation" end
		if st.off then tip = st.name .. " : " .. (st.why or "sans effet sur ce modèle.") end
		b:MRPTooltip(tip)

		b.Paint = function(pnl, w, h)
			local r = S(MRP.Radius.MD)
			local bg, fg, numBg, numFg

			if st.off then
				bg, fg = MRP.Color.Base, MRP.Color.TextMuted
			elseif isCur then
				bg, fg = MRP.Color.Primary, MRP.Color.TextOnBrand
			elseif inCart then
				bg, fg = MRP.Color.PrimarySoft, MRP.Color.Text
			else
				bg, fg = MRP.Color.Surface, MRP.Color.TextSoft
			end

			if reachable and pnl:IsHovered() then bg = inCart and MRP.Color.PrimarySoft or MRP.Color.SurfaceHover end

			MRP.Draw.RoundedBox(0, 0, w, h, r, bg)
			if not isCur then
				MRP.Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Hair), inCart and MRP.Color.PrimaryEdge or MRP.Color.Border)
			end

			 
			local pad = S(MRP.Space.SM)
			local d = math.min(S(30), h - S(14))
			local cx, cy = pad + d / 2, h / 2

			numBg = isCur and MRP.Color.TextOnBrand or (inCart and MRP.Color.Primary or MRP.Color.Elevated)
			numFg = isCur and MRP.Color.Primary or (inCart and MRP.Color.TextOnBrand or fg)

			MRP.Draw.Circle(cx, cy, d / 2, numBg)

			if st.id == RECAP then
				local ic = d * 0.55
				MRP.Icon("check", cx - ic / 2, cy - ic / 2, ic, numFg)
			elseif st.off then
				MRP.Draw.Box(cx - d * 0.22, cy - S(1), d * 0.44, S(2), numFg)
			else
				MRP.Draw.Text(tostring(shown[i] or i), MRP.Font[F.SmallStrong], cx, cy, numFg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end

			 
			local x = pad + d + S(MRP.Space.XS)
			local dotW = dot and (S(12) + S(MRP.Space.XS)) or 0
			local font = MRP.Font[F.BodyStrong]

			MRP.Draw.Text(MRP.Truncate(label, font, w - x - pad - dotW), font, x, cy, fg, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			if st.off then
				local tw = math.min(MRP.TextWidth(label, font), w - x - pad)
				MRP.Draw.Box(x, cy, tw, S(1.5), fg)
			end

			if dot then
				local ds = S(12)
				MRP.Draw.RoundedBox(w - pad - ds, cy - ds / 2, ds, ds, ds / 2, dot)
				MRP.Draw.Outline(w - pad - ds, cy - ds / 2, ds, ds, ds / 2, S(MRP.Stroke.Hair), MRP.Color.BorderStrong)
			end
		end

		b.DoClick = function()
			if reachable then self:GoLayer(st.id) end
		end
	end

	steps:InvalidateLayout()
end

 
 
function STUDIO:GoLayer(id, instant)
	if id ~= RECAP and id ~= STICKERS and not (T.PaintLayerByID[id] and not T.IsStickerLayer(id)) then id = "primary" end

	 
	 
	if id == STICKERS and not T.StickerSlotByID[self.m_stickerPlace or ""] then
		local first = self:StickerList()[1]
		self.m_stickerPlace = first and first.place or (T.StickerSlots[1] and T.StickerSlots[1].id)
		self:SyncStickerHex()
	end

	self.m_layer = id
	self.m_hover = nil
	self.m_visited = self.m_visited or {}
	self.m_visited[id] = true

	 
	 
	if self.m_session then
		if T.SessionFocus then T.SessionFocus(id) end
		if T.SessionPoint then T.SessionPoint(nil, nil) end
	end

	self:ApplyStage(id, instant)

	self:BuildSteps()
	self:BuildContent()
	self:BuildCart()
	self:UpdatePreview()

	if IsValid(self.Content) and self.Content.GetVBar then self.Content:GetVBar():SetScroll(0) end
end








function STUDIO:ApplyStage(id, instant)
	local info = LAYER_INFO[id] or {}

	if IsValid(self.Viewer) then
		if self.Viewer.SetFocusLayer then self.Viewer:SetFocusLayer(id) end
		self.Viewer:SetView(self:ViewName(id), instant)

		 
		 
		if self.Viewer.SetStickerPick then
			self.Viewer:SetStickerPick(id == STICKERS and function(place)
				if IsValid(self) then self:SelectStickerPlace(place) end
			end or nil)
		end
	end

	if info.night then
		if self.m_light ~= "night" and not self.m_autoNight then
			local prev = self.m_light or (self.m_session and SESSION_LIGHT or "studio")
			self:SetLighting("night", true)
			self.m_autoNight = prev
		end
	elseif self.m_autoNight then
		local prev = self.m_autoNight
		self.m_autoNight = nil
		self:SetLighting(prev, true)
	end
end

 
 
function STUDIO:StepAt(delta)
	local i, list = self:StepIndex(self.m_layer)
	local dir = delta < 0 and -1 or 1
	local left = math.abs(delta)

	while left > 0 do
		i = i + dir

		local st = list[i]
		if not st then return nil end

		if not st.off then left = left - 1 end
	end

	return list[i]
end

 
function STUDIO:NextLayerOf(id)
	local layers = self:Layers()

	for i, layer in ipairs(layers) do
		if layer.id == id then return layers[i + 1] end
	end
end






function STUDIO:OnSessionPointer(ply)
	local s = self.m_session
	if not s then return end

	 
	 
	if s.clientEdit == true and s.mechFocus == STICKERS and IsValid(s.owner) and ply == s.owner and ply ~= LocalPlayer() then
		return self:OnHandPointer(ply)
	end

	if self:CanCompose() or ply ~= s.mech then return end

	local p = s.pointers and s.pointers[ply:EntIndex()]
	if not p then return end

	if p.focus and p.focus ~= self.m_layer then self:GoLayer(p.focus) end

	 
	if self.m_hover and not self.m_hover.remote and self:CanEditStickers() then return end

	 
	 
	if self.m_layer == STICKERS and p.layer and T.IsStickerLayer(p.layer) and not self:CanEditStickers() then
		local place = T.PaintLayerByID[p.layer].place
		if place ~= self.m_stickerPlace then self:SelectStickerPlace(place) end
	end

	if p.layer and p.code then
		local name = p.code == "1" and (T.PaintLayerByID[p.layer].name .. " d'origine") or T.PaintName(p.layer, p.code)
		local allowed, why = T.PaintAllowed(self:Vip(), self:Level(), p.layer, p.code)
		local meta = p.code == "1" and "" or (" - " .. self:PoseState(p.layer, p.code))
		local lockWhy = p.code ~= "1" and self:UnlockLock(p.layer, p.code) or nil
		local sub

		if not allowed then
			sub = "Indisponible pour vous : " .. tostring(why or "")
		elseif lockWhy then
			sub = lockWhy .. ". Essayé sur votre voiture, chez vous."
		else
			sub = "Essayé sur votre voiture, chez vous. « Celle-ci ! » le lui dit."
		end

		self.m_hover = {
			title = "Le mécanicien vous montre : " .. name .. meta,
			sub = sub,
			remote = true,
		}

		self:RequestPreview(p.layer, p.code)
	elseif self.m_hover then
		self.m_hover = nil
		self:RequestPreview()
	end
end

 
function STUDIO:OnHandPointer(ply)
	local s = self.m_session
	local p = s.pointers and s.pointers[ply:EntIndex()]
	if not p or self.m_layer ~= STICKERS then return end

	 
	if self.m_hover and not self.m_hover.remote then return end

	if p.layer and p.code and T.IsStickerLayer(p.layer) then
		local layer = T.PaintLayerByID[p.layer]
		local place = T.StickerSlotByID[layer.place]
		local name = p.code == "1" and "décoller" or T.PaintName(p.layer, p.code)

		self.m_hover = {
			title = "Le client essaie : " .. name .. (place and (" - " .. place.name) or ""),
			sub = "Essayé sur la voiture de la cabine, ici. Ce qu'il pose s'ajoute au projet.",
			remote = true,
		}

		self:RequestPreview(p.layer, p.code)
	elseif self.m_hover then
		self.m_hover = nil
		self:RequestPreview()
	end
end

 
 
 

 
 
 
 
 
 
function STUDIO:CartTotals()
	local totals = { money = 0 }
	local lines = {}
	local labour = self.m_mode == "npc" and (tonumber(T.Client.extra and T.Client.extra.labour) or 0) or 0

	 
	for _, layer in ipairs(T.JobLayers or T.PaintLayers) do
		local code = self.m_cart[layer.id]

		if code then
			local sticker = layer.kind == "sticker"
			local line = { layer = layer, code = code, sticker = sticker or nil }

			if code == "1" then
				line.text, line.price = sticker and "décollé" or "retour d'origine", "-"
			else
				local unlock = self:UnlockLock(layer.id, code)
				local owned = not unlock and self:Owned(layer.slot, code) > 0
				local premium = T.UnlockOfCode and T.UnlockOfCode(layer.id, code)
				local amount = T.PaintPriceFor(self:Vip(), layer.id, code, self:Class())

				if not owned then totals.money = totals.money + amount end

				 
				 
				line.text = T.PaintName(layer.id, code)
				line.price = unlock and "À débloquer" or owned and ((premium or sticker) and "Bon de pose" or "Débloqué")
					or (sticker and amount == 0 and "Offert") or T.FormatPrice(amount, "money")
				line.owned = owned
				line.unlock = unlock
			end

			lines[#lines + 1] = line
		end
	end

	return totals, lines, labour
end










function STUDIO:PotsInfo()
	local s = self.m_session
	if not (s and s.role == "mech") or not T.GarageSupply or not T.GaragePrice then return nil end

	 
	local need = T.PaintPotsFor and T.PaintPotsFor(self.m_cart) or table.Count(self.m_cart)
	if need == 0 then return nil end

	 
	if T.Garage and not T.Garage.ready and not self.m_garageAsked and T.GarageRequest then
		self.m_garageAsked = true
		T.GarageRequest()
	end

	local have = T.GarageSupply("paint")
	local missing = math.max(0, need - have)
	local max = T.GarageMax and T.GarageMax("paint") or need

	return { need = need, have = have, missing = missing, cost = T.GaragePrice("paint") * missing, max = max, over = need > max }
end

 
local function totalText(totals, labour, any)
	local money = totals.money + (any and labour or 0)

	return money > 0 and T.FormatPrice(money, "money") or nil
end

 
local function lockedLine(lines)
	for _, l in ipairs(lines) do
		if l.unlock then return l end
	end
end

 
function codeColor(layerID, code)
	if not code or code == "1" then return nil end

	 
	 
	local key = layerID .. ":" .. code
	local hit = colorMemo[key]
	if hit ~= nil then return hit or nil end

	local spec = T.ParsePaint(layerID, code)
	 
	local h = spec and (spec.a or (spec.pattern and spec.hex))
	local c = isstring(h) and T.HexRGB(h)

	if not c then
		colorMemo[key] = false
		return nil
	end

	return memoColor(key, c[1], c[2], c[3])
end

function STUDIO:BuildRecap(list)
	local session = self.m_session
	local edit = self:CanCompose()
	local totals, lines, labour = self:CartTotals()

	local title = list:Add("MRPLabel")
	title:SetRole(F.Title)
	title:SetText("Récapitulatif")

	local intro = list:Add("MRPLabel")
	intro:SetRole(F.Small)
	intro:SetColor(MRP.Color.TextMuted)
	intro:SetWrap(true)
	intro:SetAutoHeight(true)
	intro:SetText(edit and "Chaque couche, telle qu'elle sera posée. « Modifier » rouvre l'étape ; rien n'est payé avant de valider."
		or "Le projet du mécanicien, tel qu'il partira en devis. Vous l'accepterez ou le refuserez dans la fenêtre du devis.")

	local fitted = self:Fitted()

	 
	local off, shownLayers = {}, {}
	for _, missing in ipairs(self:MissingLayers()) do off[missing.layer.id] = true end

	for _, layer in ipairs(self:Layers()) do
		local inLines = false
		for _, l in ipairs(lines) do if l.layer.id == layer.id then inLines = true end end

		if not off[layer.id] or inLines then shownLayers[#shownLayers + 1] = layer end
	end

	for _, layer in ipairs(shownLayers) do
		local code = self.m_cart[layer.id]
		local line
		for _, l in ipairs(lines) do if l.layer.id == layer.id then line = l end end

		local row = list:Add("Panel")
		row:SetTall(S(56))

		local dot = codeColor(layer.id, code or fitted[layer.id])
		local rainbow = T.SmokeRainbowCode ~= nil and (code or fitted[layer.id]) == T.SmokeRainbowCode
		local value

		if line then
			value = line.text
		else
			value = fitted[layer.id] and (T.PaintName(layer.id, fitted[layer.id]) .. " (inchangée)") or "d'origine (inchangée)"
		end

		if edit then
			if line then
				local x = vgui.Create("MRPIconButton", row)
				x:Dock(RIGHT)
				x:DockMargin(S(MRP.Space.XXS), S(6), 0, S(6))
				x:SetWide(S(44))
				x:SetIcon("close")
				x:MRPTooltip("Retirer cette couche du projet")
				x.DoClick = function() self:RemoveLine(layer.id) end
			end

			local mod = vgui.Create("MRPButton", row)
			mod:Dock(RIGHT)
			mod:DockMargin(S(MRP.Space.XS), S(4), 0, S(4))
			mod:SetButtonSize("sm")
			compact(mod)
			mod:SetVariant("ghost")
			mod:SetIcon("edit")
			mod:SetLabel("Modifier")
			mod:SizeToLabel()
			mod:MRPTooltip("Rouvrir l'étape " .. layer.name)
			mod.DoClick = function() self:GoLayer(layer.id) end
		end

		local body = vgui.Create("Panel", row)
		body:Dock(FILL)
		body.Paint = function(_, w, h)
			MRP.Draw.RoundedBox(0, S(2), w, h - S(4), S(MRP.Radius.MD), line and MRP.Color.Elevated or MRP.Color.Surface)

			local x = S(MRP.Space.SM)
			local sw = S(18)

			if rainbow then
				MRP.Draw.Clip(x, (h - sw) / 2, sw, sw, S(MRP.Radius.XS), drawRainbow, x, (h - sw) / 2, sw, sw)
				MRP.Draw.Outline(x, (h - sw) / 2, sw, sw, S(MRP.Radius.XS), S(MRP.Stroke.Hair), MRP.Color.BorderStrong)
			elseif dot then
				MRP.Draw.RoundedBox(x, (h - sw) / 2, sw, sw, S(MRP.Radius.XS), dot)
				MRP.Draw.Outline(x, (h - sw) / 2, sw, sw, S(MRP.Radius.XS), S(MRP.Stroke.Hair), MRP.Color.BorderStrong)
			end

			x = x + sw + S(MRP.Space.SM)

			 
			local lockW = (line and line.unlock) and (S(18) + S(MRP.Space.XXS)) or 0
			local priceW = line and (MRP.TextWidth(line.price, MRP.Font[F.BodyStrong]) + S(MRP.Space.SM) + lockW) or 0
			local tw = math.max(S(40), w - x - priceW - S(MRP.Space.SM))

			MRP.Draw.Text(MRP.Truncate(layer.name, MRP.Font[F.Small], tw), MRP.Font[F.Small], x, h / 2 - S(1), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			MRP.Draw.Text(MRP.Truncate(value, line and MRP.Font[F.BodyStrong] or MRP.Font[F.Body], tw), line and MRP.Font[F.BodyStrong] or MRP.Font[F.Body],
				x, h / 2 + S(1), line and MRP.Color.Text or MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

			if line then
				local col = line.unlock and MRP.Color.Accent or line.owned and MRP.Color.Success or MRP.Color.TextSoft

				MRP.Draw.Text(line.price, MRP.Font[F.BodyStrong], w - S(MRP.Space.SM), h / 2, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

				if line.unlock then
					local ic = S(18)
					MRP.Icon("lock", w - priceW, (h - ic) / 2, ic, col)
				end
			end
		end

		if line and line.unlock then body:MRPTooltip(line.unlock) end
	end

	 
	self:BuildRecapStickers(list, lines, edit, fitted)

	 
	for _, missing in ipairs(self:MissingLayers()) do
		local layer = missing.layer
		local row = list:Add("Panel")
		row:SetTall(S(32))
		row:MRPTooltip(missing.why or "")
		row.Paint = function(_, w, h)
			MRP.Draw.Text(MRP.Truncate(layer.name .. " : " .. (missing.why or "sans effet sur ce modèle"), MRP.Font[F.Small],
				w - S(MRP.Space.XS) * 2), MRP.Font[F.Small], S(MRP.Space.XS), h / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	 
	local notes = {}

	if #lines == 0 then
		local slot = list:Add("MRPPlaceholder")
		slot:SetIcon("palette")
		slot:SetTitle("Projet vide")
		slot:SetText(edit and "Reprenez les étapes et cliquez une teinte pour l'ajouter" or "Rien n'est encore posé sur la voiture")

		return
	else
		local paint = totalText(totals, 0, false)
		local anySticker = false
		for _, l in ipairs(lines) do if l.sticker then anySticker = true end end

		notes[#notes + 1] = { text = (anySticker and "Peinture et stickers : " or "Peinture : ") .. (paint or "tout est déjà réglé")
			.. (self:Vip() and (" (remise " .. T.UltraName() .. " comprise)") or ""), role = F.BodyStrong }

		 
		 
		local anyLocked = false

		for _, l in ipairs(lines) do
			if l.unlock then
				anyLocked = true
				notes[#notes + 1] = { text = l.layer.name .. " : " .. l.unlock .. ".", role = F.SmallStrong, color = MRP.Color.Accent, icon = "lock" }
			end
		end

		if anyLocked then
			notes[#notes + 1] = {
				text = (self:UnlockMine() and edit) and "Débloquez la catégorie (une fois pour toutes, sur votre compte) ou retirez la couche pour valider."
					or self:UnlockMine() and "Débloquez la catégorie sur votre compte : le mécanicien pourra alors envoyer ce projet en devis."
					or "Le client débloque la catégorie sur son compte, ou retirez la couche pour envoyer le devis.",
				role = F.Small, color = MRP.Color.TextSoft,
			}
		end

		if labour > 0 then
			notes[#notes + 1] = { text = "Main-d'œuvre de l'atelier : " .. T.Money(labour), role = F.Body }
			notes[#notes + 1] = { text = "Total : " .. (totalText(totals, labour, true) or T.Money(0)), role = F.BodyStrong }
		end

		if session then
			notes[#notes + 1] = {
				text = session.role == "mech" and "Votre main-d'œuvre se fixe à l'envoi du devis." or "Le mécanicien ajoute sa main-d'œuvre dans le devis.",
				role = F.Small, color = MRP.Color.TextSoft, icon = "message",
			}

			if session.quote then
				notes[#notes + 1] = {
					text = session.role == "mech" and "Devis envoyé : le client l'accepte ou le refuse. Toute modification demandera un nouveau devis."
						or "Devis reçu : répondez dans la fenêtre du devis.",
					role = F.Small, color = MRP.Color.Accent, icon = "check",
				}
			end

			 
			local pots = self:PotsInfo()

			if pots and pots.over then
				notes[#notes + 1] = {
					text = ("Ce devis demande %d pots de peinture, votre stock en tient %d au plus : retirez des couches."):format(pots.need, pots.max),
					role = F.SmallStrong, color = MRP.Color.Danger, icon = "palette",
				}
			elseif pots and pots.missing > 0 then
				notes[#notes + 1] = {
					text = ("Il vous manque %d pot%s de peinture (%s) : un pot par couche, vous en avez %d. « Acheter et envoyer » les achète avec le devis.")
						:format(pots.missing, pots.missing > 1 and "s" or "", T.Money(pots.cost), pots.have),
					role = F.SmallStrong, color = MRP.Color.Warning, icon = "palette",
				}
			elseif pots then
				notes[#notes + 1] = {
					text = ("Pots de peinture : %d pour ce devis, %d en stock."):format(pots.need, pots.have),
					role = F.Small, color = MRP.Color.TextSoft, icon = "palette",
				}
			end
		end
	end

	local card = list:Add("MRPTuningInfoCard")
	card:SetLines(notes)

	if edit and #lines > 0 then
		local clear = list:Add("MRPButton")
		clear:SetButtonSize("sm")
		compact(clear)
		clear:SetVariant("ghost")
		clear:SetIcon("trash")
		clear:SetLabel("Vider le projet")
		clear:SizeToLabel()
		clear.DoClick = function() self:ClearCart() end
	end
end







function STUDIO:BuildRecapStickers(list, lines, edit, fitted)
	local rows = {}

	for _, layer in ipairs(T.StickerLayers or {}) do
		local line
		for _, l in ipairs(lines) do if l.layer.id == layer.id then line = l end end

		local code = self.m_cart[layer.id] or fitted[layer.id]
		local spec = code and code ~= "1" and T.ParsePaint(layer.id, code) or nil

		if line or spec then rows[#rows + 1] = { layer = layer, line = line, spec = spec, code = code } end
	end

	if #rows == 0 then return end

	local _, count = self:StickerMap()

	local head = list:Add("MRPLabel")
	head:SetRole(F.SmallStrong)
	head:SetColor(MRP.Color.TextSoft)
	head:SetText(("Stickers - %d / %d sur la voiture"):format(count, self:StickerMax()))

	for _, r in ipairs(rows) do
		local layer, line, spec = r.layer, r.line, r.spec
		local def = spec and T.StickerByID[spec.sticker]
		local place = T.StickerSlotByID[layer.place]
		local value = line and line.text or (T.PaintName(layer.id, r.code) .. " (inchangé)")

		local row = list:Add("Panel")
		row:SetTall(S(56))

		if edit then
			if line then
				local x = vgui.Create("MRPIconButton", row)
				x:Dock(RIGHT)
				x:DockMargin(S(MRP.Space.XXS), S(6), 0, S(6))
				x:SetWide(S(44))
				x:SetIcon("close")
				x:MRPTooltip("Retirer cette ligne du projet")
				x.DoClick = function() self:RemoveLine(layer.id) end
			end

			local mod = vgui.Create("MRPButton", row)
			mod:Dock(RIGHT)
			mod:DockMargin(S(MRP.Space.XS), S(4), 0, S(4))
			mod:SetButtonSize("sm")
			compact(mod)
			mod:SetVariant("ghost")
			mod:SetIcon("edit")
			mod:SetLabel("Modifier")
			mod:SizeToLabel()
			mod:MRPTooltip("Rouvrir l'étape Stickers sur cet emplacement")
			mod.DoClick = function()
				self.m_stickerPlace = layer.place
				self:SyncStickerHex()
				self:GoLayer(STICKERS)
			end
		end

		local body = vgui.Create("Panel", row)
		body:Dock(FILL)
		body.Paint = function(_, w, h)
			MRP.Draw.RoundedBox(0, S(2), w, h - S(4), S(MRP.Radius.MD), line and MRP.Color.Elevated or MRP.Color.Surface)

			local x = S(MRP.Space.XS)
			local vh = h - S(10)
			local vw = math.floor(vh * 1.6)

			if def then
				MRP.Draw.Clip(x, (h - vh) / 2, vw, vh, S(MRP.Radius.XS), drawStickerArt, def, spec.hex, x, (h - vh) / 2, vw, vh)
			else
				MRP.Draw.RoundedBox(x, (h - vh) / 2, vw, vh, S(MRP.Radius.XS), MRP.Color.Base)
			end

			x = x + vw + S(MRP.Space.SM)

			local priceW = line and (MRP.TextWidth(line.price, MRP.Font[F.BodyStrong]) + S(MRP.Space.SM)) or 0
			local tw = math.max(S(40), w - x - priceW - S(MRP.Space.SM))
			local font = line and MRP.Font[F.BodyStrong] or MRP.Font[F.Body]

			MRP.Draw.Text(MRP.Truncate("Sticker - " .. (place and place.name or layer.place), MRP.Font[F.Small], tw), MRP.Font[F.Small],
				x, h / 2 - S(1), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			MRP.Draw.Text(MRP.Truncate(value, font, tw), font, x, h / 2 + S(1), line and MRP.Color.Text or MRP.Color.TextMuted,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

			if line then
				MRP.Draw.Text(line.price, MRP.Font[F.BodyStrong], w - S(MRP.Space.SM), h / 2, line.owned and MRP.Color.Success or MRP.Color.TextSoft,
					TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
		end
	end
end







function STUDIO:BuildWatchContent(list, layer)
	local s = self.m_session
	local info = LAYER_INFO[layer.id] or {}

	local title = list:Add("MRPLabel")
	title:SetRole(F.Title)
	title:SetText(layer.name)

	local card = list:Add("MRPTuningInfoCard")
	card:SetLines({
		{ text = info.help or "", role = F.Body },
		{ text = info.look or "", role = F.Small, color = MRP.Color.TextSoft, icon = "eye" },
	})

	 
	local current = self:Result()[layer.id]
	local status

	if self.m_cart[layer.id] == nil then
		status = " (inchangé)"
	elseif not current then
		status = " - retour d'origine"
	else
		status = " - " .. self:PoseState(layer.id, current)
	end

	local chosen = list:Add("MRPLabel")
	chosen:SetRole(F.SmallStrong)
	chosen:SetWrap(true)
	chosen:SetAutoHeight(true)
	chosen:SetText("Choisi : " .. (current and T.PaintName(layer.id, current) or "d'origine") .. status)

	 
	local live = list:Add("Panel")
	live:SetTall(S(60))
	live.Paint = function(_, w, h)
		MRP.PaintSurface(nil, 0, 0, w, h, "elevated", S(MRP.Radius.LG))

		local p = T.SessionMechPointer and T.SessionMechPointer()
		local pad = S(MRP.Space.SM)
		local name = s and IsValid(s.mech) and s.mech:Nick() or "Le mécanicien"
		local text, sub, col

		if p and p.layer == layer.id and p.code then
			col = codeColor(p.layer, p.code)
			text = p.code == "1" and (layer.name .. " d'origine") or T.PaintName(p.layer, p.code)
			sub = name .. " vous le montre : il est essayé sur votre voiture."
		else
			text = name .. " parcourt les teintes"
			sub = "Ce qu'il survole s'essaie sur la voiture, ici, en direct."
		end

		local x = pad

		if col then
			local sw = h - pad * 2
			MRP.Draw.RoundedBox(x, pad, sw, sw, S(MRP.Radius.MD), col)
			MRP.Draw.Outline(x, pad, sw, sw, S(MRP.Radius.MD), S(MRP.Stroke.Hair), MRP.Color.BorderStrong)
			x = x + sw + pad
		else
			local ic = S(20)
			MRP.Icon("eye", x, (h - ic) / 2, ic, MRP.Color.Accent)
			x = x + ic + pad
		end

		local tw = w - x - pad
		MRP.Draw.Text(MRP.Truncate(text, MRP.Font[F.BodyStrong], tw), MRP.Font[F.BodyStrong], x, h / 2 - S(2), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		MRP.Draw.Text(MRP.Truncate(sub, MRP.Font[F.Small], tw), MRP.Font[F.Small], x, h / 2 + S(2), MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local hint = list:Add("MRPLabel")
	hint:SetRole(F.Small)
	hint:SetColor(MRP.Color.TextMuted)
	hint:SetWrap(true)
	hint:SetAutoHeight(true)
	hint:SetText(s and s.role == "client"
		and "Le mécanicien compose et vous guide étape par étape. Dites-lui ce que vous en pensez (au micro ou avec les réactions) ; vous accepterez ou refuserez son devis à la fin."
		or "Vous regardez l'essai : le mécanicien compose pour son client.")
end

 
function STUDIO:RemoveLine(layerID)
	if self.m_session then
		if self:CanEdit() then T.SessionSendCart(T.SESSION_REMOVE, layerID, "") end

		return
	end

	self.m_cart[layerID] = nil
	self:Refresh()
end

 
function STUDIO:ClearCart()
	if self.m_session then
		if self:CanEdit() then T.SessionSendCart(T.SESSION_CLEAR, "", "") end

		return
	end

	self.m_cart = {}
	self:Refresh()
end

 
function STUDIO:Refresh()
	self.m_stickerMemo = nil
	self:BuildSteps()
	self:BuildContent()
	self:BuildCart()
	self:UpdatePreview()
end

 
 
 

 
function STUDIO:Price(layerID, code)
	local price, currency = T.PaintPriceFor(self:Vip(), layerID, code, self:Class())

	return T.FormatPrice(price, currency)
end

 
 
 
 
 
 
function STUDIO:LookFor(layerID, code, label, colors, extra)
	local slot = T.PaintLayerByID[layerID].slot
	local unlock = self:UnlockLock(layerID, code)
	local premium = T.UnlockOfCode and T.UnlockOfCode(layerID, code) or nil
	local owned = not unlock and self:Owned(slot, code) > 0
	local allowed, why = T.PaintAllowed(self:Vip(), self:Level(), layerID, code)

	local look = {
		label = label,
		colors = colors,
		price = self:Price(layerID, code),
		owned = owned,
		voucher = (owned and premium ~= nil) or nil,
		unlock = unlock,
		premium = premium,
		locked = not allowed and why or nil,
		list = self.m_listView,
	}

	if extra then for k, v in pairs(extra) do look[k] = v end end

	return look
end

 
function STUDIO:AddSwatch(parent, layerID, code, look, size, memoKind, memoValue)
	local sw = parent:Add("MRPTuningSwatch")
	sw:Setup(look)

	if look.list then
		sw:SetTall(S(44))
	elseif look.card then
		sw:SetTall(S(150))
	else
		sw:SetSize(size, size)
	end

	sw:SetSelected(self:Result()[layerID] == code)

	 
	 
	local rec = { pnl = sw, layer = layerID, code = code }
	self.m_swatches = self.m_swatches or {}
	self.m_swatches[#self.m_swatches + 1] = rec
	sw.m_selRec = rec

	sw.OnCursorEntered = function() self:ShowItem(layerID, code, look) end
	sw.OnCursorExited = function() self:ShowItem(nil) end

	 
	 
	if self.m_session then
		sw.PaintOver = function(pnl, w, h)
			local names = T.SessionPointersOn and T.SessionPointersOn(layerID, code)
			if not names then return end

			local r = S(MRP.Radius.MD)
			MRP.Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Medium), MRP.Color.Info)

			local text = table.concat(names, ", ")
			local font = MRP.Font[F.Caption]
			local tw = math.min(MRP.TextWidth(text, font), w - S(8))
			local th = draw.GetFontHeight(font)

			MRP.Draw.RoundedBox(S(3), S(3), tw + S(8), th + S(2), S(MRP.Radius.XS), MRP.Color.Info)
			MRP.Draw.Text(MRP.Truncate(text, font, tw), font, S(7), S(4), MRP.Color.TextInverse)
		end
	end

	sw.DoClick = function()
		if not self:CanEdit() then
			return MRP.Notify and MRP.Notify("Le mécanicien compose : réagissez avec les boutons.", "info")
		end

		if look.locked then
			return MRP.Notify and MRP.Notify(look.locked, "warning")
		end

		 
		 
		if look.unlock then
			return MRP.Notify and MRP.Notify(look.unlock, "warning")
		end

		self:SetCart(layerID, code)

		if memoKind then pushRecent(memoKind, memoValue) end
	end

	sw.DoRightClick = function()
		if not memoKind then return end

		toggleFav(memoKind, memoValue)
		self:BuildContent()
	end

	return sw
end

function STUDIO:SetCart(layerID, code)
	 
	 
	local why = self:UnlockLock(layerID, code)

	if why then
		if MRP.Notify then MRP.Notify(why, "warning") end

		return
	end

	 
	 
	if self.m_session then
		if not self:CanEdit() then
			 
			if self:CanSuggest() and code ~= "1" then
				if T.SessionSuggest(layerID, code) then
					if MRP.Notify then MRP.Notify("Proposé au mécanicien : " .. T.PaintName(layerID, code) .. ".", "success") end
				elseif MRP.Notify then
					MRP.Notify("Une proposition à la fois : attendez une seconde.", "info")
				end
			end

			return
		end

		self.m_hover = nil
		T.SessionSendCart(T.SESSION_SET, layerID, code)

		if layerID == "primary" then self:DropHiddenPearl(code) end
		self:DropExclusive(layerID, code)

		 
		 
		self:UpdatePreview(layerID, code)

		return
	end

	 
	local fitted = self:Fitted()[layerID]

	if code == fitted or (code == "1" and not fitted) then
		self.m_cart[layerID] = nil
	else
		self.m_cart[layerID] = code
	end

	if layerID == "primary" then self:DropHiddenPearl(code) end
	self:DropExclusive(layerID, code)

	self.m_hover = nil

	self:Refresh()
end








function STUDIO:DropExclusive(layerID, code, all)
	local layer = T.PaintLayerByID[layerID]
	if not (layer and layer.evicts) or (code == "1" and not all) then return end

	local result, fitted = self:Result(), self:Fitted()
	local names = {}

	for _, slotID in ipairs(layer.evicts) do
		local other = T.PaintLayerBySlot[slotID]
		local id = other and other.id

		if id and result[id] then
			if self.m_session then
				if fitted[id] then
					T.SessionSendCart(T.SESSION_SET, id, "1")
				else
					T.SessionSendCart(T.SESSION_REMOVE, id, "")
				end
			else
				self.m_cart[id] = fitted[id] and "1" or nil
			end

			names[#names + 1] = string.lower(other.name)
		end
	end

	if #names == 0 or not MRP.Notify then return end

	if layer.kind == "skin" then
		MRP.Notify("Une livrée remplace la peinture de la caisse : " .. table.concat(names, ", ") .. " retiré(e)s du projet.", "info")
	else
		MRP.Notify("La peinture recouvre la livrée : retour à la livrée n°1, la seule qui se peint.", "info")
	end
end









function STUDIO:DropHiddenPearl(primary)
	if not T.PearlFits then return end

	local result = self:Result()
	if not result.pearl then return end

	if primary == "1" then primary = self:Fitted().primary and nil end
	if primary == nil then primary = result.primary end

	local fits, why = T.PearlFits(primary)
	if fits then return end

	local fitted = self:Fitted().pearl ~= nil

	if self.m_session then
		if fitted then
			T.SessionSendCart(T.SESSION_SET, "pearl", "1")
		else
			T.SessionSendCart(T.SESSION_REMOVE, "pearl", "")
		end
	else
		self.m_cart.pearl = fitted and "1" or nil
	end

	if MRP.Notify then MRP.Notify(why .. (fitted and " Le nacrage sera déposé." or " Nacrage retiré du projet."), "info") end
end

 
 








local SECTION = {}

function SECTION:Init()
	local pad = S(MRP.Space.SM)

	self:SetGap(MRP.Space.XS)
	self:DockPadding(pad, pad, pad, pad)
end

function SECTION:PerformLayout()
	local _, top, _, bottom = self:GetDockPadding()
	local wanted = self:ContentHeight() + top + bottom

	if math.abs(wanted - self:GetTall()) > 0.5 then
		self:SetTall(wanted)

		local parent = self:GetParent()
		if IsValid(parent) then parent:InvalidateLayout() end
	end
end

function SECTION:Paint(w, h)
	local r = S(MRP.Radius.LG)

	MRP.PaintSurface(nil, 0, 0, w, h, "elevated", r)
	MRP.Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Hair), MRP.Color.Border)
end

vgui.Register("MRPTuningSection", SECTION, "MRPColumn")

 
 
local function sectionList(real)
	local proxy = { m_sections = true }

	function proxy:Open()
		self.m_card = real:Add("MRPTuningSection")

		return self.m_card
	end

	function proxy:Add(class)
		if IsValid(self.m_card) then return self.m_card:Add(class) end

		return real:Add(class)
	end

	return proxy
end

local function subheading(list, text)
	local l = list:Add("MRPLabel")
	l:SetRole(F.SmallStrong)
	l:SetColor(MRP.Color.TextSoft)
	l:SetText(text)
end

 
local function heading(list, text, sub)
	if list.m_sections then list:Open() end

	local l = list:Add("MRPLabel")
	l:SetRole(F.Section)
	l:SetText(text)

	if sub then
		local s = list:Add("MRPLabel")
		s:SetRole(F.Small)
		s:SetColor(MRP.Color.TextSoft)
		s:SetWrap(true)
		s:SetAutoHeight(true)
		s:SetText(sub)
	end
end

 
function STUDIO:SwatchFlow(list)
	if self.m_listView then
		local col = list:Add("MRPColumn")
		col:SetGap(MRP.Space.XXS)

		return col, 0
	end

	local flow = list:Add("DIconLayout")
	flow:SetSpaceX(S(MRP.Space.XS))
	flow:SetSpaceY(S(MRP.Space.XS))

	return flow, S(SWATCH_SIZE)
end

function STUDIO:BuildContent()
	local list = self.Content
	if not IsValid(list) then return end

	






	local bar = list.GetVBar and list:GetVBar()

	if self.m_builtLayer ~= self.m_layer then
		self.m_keepScroll = nil
	elseif IsValid(bar) and bar:GetScroll() > 0 then
		local held = self.m_keepScroll

		 
		 
		local at = held and RealTime() < held.till and math.max(held.at, bar:GetScroll()) or bar:GetScroll()

		if not bar.m_mrpWheelHooked then
			bar.m_mrpWheelHooked = true
			bar.m_mrpWheel = 0

			local wheel = bar.OnMouseWheeled
			bar.OnMouseWheeled = function(b, delta)
				b.m_mrpWheel = (b.m_mrpWheel or 0) + 1

				return wheel(b, delta)
			end
		end

		self.m_keepScroll = { at = at, till = RealTime() + 1, wheel = bar.m_mrpWheel }
	end

	self.m_builtLayer = self.m_layer

	list:GetCanvas():Clear()

	self.m_swatches = {}
	self.m_stateUpdate = nil
	self.m_contentKey = self:ContentKey()
	self.m_unlockKey = self:UnlockKey()

	 
	 
	if self.m_hover then
		self.m_hover = nil
		self:UpdatePreview()
	end

	list = sectionList(list)

	 
	if self.m_layer == RECAP then return self:BuildRecap(list) end

	 
	if self.m_layer == STICKERS then return self:BuildStickers(list) end

	local layer = T.PaintLayerByID[self.m_layer]
	if not layer then return end

	 
	 
	if not self:CanCompose() and not self:CanSuggest() then return self:BuildWatchContent(list, layer) end

	if self:CanSuggest() then
		 
		local card = list:Add("MRPTuningInfoCard")
		card:SetLines({
			{ text = "À vous de choisir : survolez pour essayer, cliquez pour ajouter au projet.", role = F.BodyStrong, icon = "star" },
			{ text = "Le mécanicien voit vos choix en direct et vous conseille. Il vous enverra le devis à la fin.",
				role = F.Small, color = MRP.Color.TextSoft },
		})
	else
		 
		self:BuildSuggestCard(list)
	end

	local info = LAYER_INFO[layer.id] or {}

	 
	 
	local head = list:Add("Panel")
	head:SetTall(math.max(S(COMPACT.height), draw.GetFontHeight(MRP.Font[F.Title])))

	if layer.kind ~= "glass" and layer.kind ~= "skin" then
		local viewB = vgui.Create("MRPButton", head)
		viewB:Dock(RIGHT)
		viewB:SetButtonSize("sm")
		compact(viewB)
		viewB:SetVariant("ghost")
		viewB:SetIcon(self.m_listView and "layers" or "menu")
		viewB:SetLabel(self.m_listView and "Grille" or "Liste")
		viewB:SizeToLabel()
		viewB:MRPTooltip(self.m_listView and "Voir les teintes en vignettes." or "Voir les teintes en liste, avec leur nom et leur prix.")
		viewB.DoClick = function()
			self.m_listView = not self.m_listView
			self:BuildContent()
		end
	end

	local title = vgui.Create("MRPLabel", head)
	title:Dock(FILL)
	title:SetRole(F.Title)
	title:SetText(layer.name)

	





	local tip = info.look or ""

	if layer.id == "primary" then
		for _, missing in ipairs(self:MissingLayers()) do
			if missing.layer.id == "secondary" then
				tip = tip .. " Ce modèle n'a pas de seconde teinte : toute la carrosserie prend cette couleur."
			end
		end
	end

	if tip ~= "" then title:MRPTooltip(tip) end

	if info.help and info.help ~= "" then
		local sub = list:Add("MRPLabel")
		sub:SetRole(F.Body)
		sub:SetColor(MRP.Color.TextSoft)
		sub:SetWrap(true)
		sub:SetAutoHeight(true)
		sub:SetText(info.help)
	end

	 
	local current = self:Result()[layer.id]
	local fitted = self:Fitted()[layer.id]

	local state = list:Add("Panel")
	state:SetTall(S(COMPACT.height))

	local removeB = vgui.Create("MRPButton", state)
	removeB:Dock(RIGHT)
	removeB:SetButtonSize("sm")
	compact(removeB)
	removeB:SetVariant("outline")
	removeB:SetIcon("refresh")
	removeB:SetLabel("Retour d'origine")
	removeB:SizeToLabel()
	removeB:SetEnabled(current ~= nil and self:CanEdit())
	removeB:MRPTooltip("Retirer cette couche : la voiture la reprend telle qu'à l'usine.")
	removeB.DoClick = function() self:SetCart(layer.id, "1") end

	local cur = vgui.Create("MRPLabel", state)
	cur:Dock(FILL)
	cur:SetRole(F.BodyStrong)

	 
	 
	self.m_stateUpdate = function()
		if not (IsValid(cur) and IsValid(removeB)) then return end

		local now = self:Result()[layer.id]
		local status

		if not now and layer.kind == "skin" then
			status = ("Choisi : livrée d'origine (%s)"):format(T.PaintName("skin", "k" .. self:SkinKept()))
		elseif not now then
			status = "Choisi : d'origine"
		else
			local where = self.m_cart[layer.id] and self:PoseState(layer.id, now)
				or (now == fitted and "déjà sur la voiture" or "")
			status = "Choisi : " .. T.PaintName(layer.id, now) .. (where ~= "" and (" - " .. where) or "")
		end

		removeB:SetEnabled(now ~= nil and self:CanEdit())

		 
		 
		local avail = IsValid(self.Content) and self.Content:GetWide() or 0
		avail = avail > S(200) and (avail - removeB:GetWide() - S(MRP.Space.LG)) or S(300)

		cur:SetText(MRP.Truncate(status, MRP.Font[F.BodyStrong], avail))
	end

	self.m_stateUpdate()

	if layer.kind == "paint" then self:BuildPaint(list, layer)
	elseif layer.kind == "pattern" then self:BuildPattern(list, layer)
	elseif layer.kind == "glass" then self:BuildGlass(list, layer)
	elseif layer.kind == "skin" then self:BuildSkins(list, layer)
	else self:BuildColorLayer(list, layer) end

	 
end

 
 
 

function STUDIO:CurrentFamily(layer)
	if self.m_family[layer.id] then return self.m_family[layer.id] end

	local spec = self:Result()[layer.id] and T.ParsePaint(layer.id, self:Result()[layer.id])

	return spec and spec.family or "c"
end








function finishCode(studio, layer, fam)
	local cur = studio:Result()[layer.id]
	local spec = cur and T.ParsePaint(layer.id, cur)
	local a = spec and spec.a

	if not a then
		local c = studio:BaseTint()
		a = T.RGBHex(c.r, c.g, c.b)
	end

	if fam.two then return fam.id .. a .. ((spec and spec.b) or "1fb4be") end

	if fam.palette then
		local list = T[fam.palette] or {}

		for _, c in ipairs(list) do
			if c[2] == a then return fam.id .. a end
		end

		return list[1] and (fam.id .. list[1][2]) or nil
	end

	return fam.id .. a
end

 
local function familyPrices(studio, layer, fam)
	if fam.two then return "Prix : " .. studio:Price(layer.id, fam.id .. "7a2bd1" .. "1fb4be") end

	local list = fam.palette and T[fam.palette]
	if not list then
		local shades = T.PaintShadesLive()
		for _, sh in ipairs(shades) do
			if #sh.colors > 0 then list = sh.colors break end
		end
	end

	local parts = {}
	local named = list and list[1] and list[1][2]

	if named then parts[#parts + 1] = "Teinte du nuancier : " .. studio:Price(layer.id, fam.id .. named) end
	parts[#parts + 1] = "Teinte libre : " .. studio:Price(layer.id, fam.id .. "010203")

	return table.concat(parts, " - ") .. (studio:Vip() and (" (remise " .. T.UltraName() .. " comprise)") or "")
end

function STUDIO:BuildPaint(list, layer)
	local famID = self:CurrentFamily(layer)
	local fam = T.PaintFamilyByID[famID] or T.PaintFamilies[1]
	famID = fam.id

	heading(list, "1. La finition", "Elle s'applique tout de suite à la teinte actuelle.")

	







	local standard, premium = {}, {}

	for _, f in ipairs(T.PaintFamilies) do
		local cat = T.UnlockOf and T.UnlockOf(f.id)

		 
		if T.LayerAllowsFamily(layer, f.id) then
			if cat then premium[#premium + 1] = f else standard[#standard + 1] = f end
		end
	end

	local function familyGrid()
		local g = list:Add("MRPGrid")
		g:SetMinColumn(160)
		g:SetGap(MRP.Space.XS)

		return g
	end

	local fams = familyGrid()
	local ordered = {}

	for _, f in ipairs(standard) do ordered[#ordered + 1] = f end
	for _, f in ipairs(premium) do ordered[#ordered + 1] = f end

	for i, f in ipairs(ordered) do
		 
		if i == #standard + 1 then
			subheading(list, "Premium : débloquées une fois sur le compte, puis payées à la pose")
			fams = familyGrid()
		end

		 
		 
		local cat = T.UnlockOf and T.UnlockOf(f.id)
		local locked = self:CategoryLocked(cat)

		local b = fams:Add("MRPButton")
		b:SetButtonSize("sm")
		compact(b, 44)
		if locked then b:SetIcon("lock") end
		b:SetLabel(f.name)
		b:SetVariant(f.id == famID and "secondary" or "ghost")
		b:MRPTooltip(f.help .. (locked and (" " .. T.UnlockWhy(cat) .. ".") or ""))
		






		local code = finishCode(self, layer, f)

		local enter, leave = b.OnCursorEntered, b.OnCursorExited

		b.OnCursorEntered = function(pnl)
			if enter then enter(pnl) end

			if code then
				self:ShowItem(layer.id, code, { label = T.PaintName(layer.id, code), price = self:Price(layer.id, code),
					locked = locked and T.UnlockWhy(cat) or nil, tip = f.help, action = "Cliquez pour appliquer cette finition." })
			end
		end

		b.OnCursorExited = function(pnl)
			if leave then leave(pnl) end
			if code then self:ShowItem(nil) end
		end

		b.DoClick = function()
			self.m_family[layer.id] = f.id

			 
			 
			if code and code ~= self:Result()[layer.id] then self:SetCart(layer.id, code) end

			if IsValid(self) then self:BuildContent() end
		end
	end

	 
	 
	local famCat = T.UnlockOf and T.UnlockOf(famID)
	local famLocked = self:CategoryLocked(famCat)
	 
	 
	local famLine = list:Add("MRPLabel")
	famLine:SetRole(F.Small)
	famLine:SetColor(MRP.Color.TextSoft)
	famLine:SetWrap(true)
	famLine:SetAutoHeight(true)
	famLine:SetText(fam.name .. " : " .. fam.help .. " " .. familyPrices(self, layer, fam) .. (famCat and " (par pose)" or "")
		.. ((famCat and not famLocked and self:UnlockKnown()) and " - débloquée" or ""))
	if FAMILY_LOOK[fam.key] then famLine:MRPTooltip(FAMILY_LOOK[fam.key]) end

	 
	if famLocked then self:UnlockBanner(list, famCat) end

	local function codeFor(hexA, hexB)
		return famID .. hexA .. (fam.two and (hexB or hexA) or "")
	end

	heading(list, "2. La teinte", fam.two and "Choisissez la couleur de face, puis celle des angles rasants." or nil)

	 
	local two

	if fam.two then
		two = self.m_two[layer.id]

		if not two then
			local spec = self:Result()[layer.id] and T.ParsePaint(layer.id, self:Result()[layer.id])
			two = { a = spec and spec.b and spec.a or "7a2bd1", b = spec and spec.b or "1fb4be", active = "a" }
			self.m_two[layer.id] = two
		end

		self:TwoColorPicker(list, two, "De face", "Aux angles rasants", function()
			self:RequestPreview(layer.id, codeFor(two.a, two.b))
		end)

		local apply = list:Add("MRPButton")
		apply:SetFullWidth(true)
		compact(apply)
		apply:SetVariant("outline")
		apply:SetIcon(famLocked and "lock" or "plus")
		apply:SetLabel("Ajouter ce caméléon au panier : " .. self:Price(layer.id, codeFor(two.a, two.b)))
		if famLocked then apply:MRPTooltip(T.UnlockWhy(famCat) .. ".") end
		apply.DoClick = function() self:SetCart(layer.id, codeFor(two.a, two.b)) end
	end

	local function pick(hexA)
		two[two.active] = hexA
		self:BuildContent()
		self:UpdatePreview(layer.id, codeFor(two.a, two.b))
	end

	local function swatchFor(parent, size, name, h)
		local code = codeFor(h)
		local c = T.HexRGB(h)
		if not c then return end

		local look = self:LookFor(layer.id, code, name, { Color(c[1], c[2], c[3]) })
		local sw = self:AddSwatch(parent, layer.id, code, look, size, "paint", h)

		if two then
			sw:MRPTooltip(name .. " : cliquez pour la poser sur la case choisie")
			sw.DoClick = function() pick(h) end
			sw.OnCursorEntered = function() end
			sw.OnCursorExited = function() end
		end

		return sw
	end

	 
	local memoList = {}
	for _, h in ipairs(loadMemo().fav.paint or {}) do memoList[#memoList + 1] = { h, true } end
	for _, h in ipairs(loadMemo().recent.paint or {}) do
		if not isFav("paint", h) then memoList[#memoList + 1] = { h, false } end
	end

	if #memoList > 0 and not fam.palette then
		subheading(list, "Favoris et récents")

		local flow, size = self:SwatchFlow(list)

		for _, m in ipairs(memoList) do
			local name = T.PaletteName("shades", m[1]) or ("#" .. string.upper(m[1]))
			swatchFor(flow, size, (m[2] and "★ " or "") .. name, m[1])
		end
	end

	 
	if fam.palette then
		subheading(list, "Teintes " .. string.lower(fam.name))

		local flow, size = self:SwatchFlow(list)

		for _, c in ipairs(T[fam.palette] or {}) do swatchFor(flow, size, c[1], c[2]) end
	else
		for _, shade in ipairs(T.PaintShadesLive()) do
			if #shade.colors > 0 then
				subheading(list, shade.name)

				local flow, size = self:SwatchFlow(list)

				for _, c in ipairs(shade.colors) do swatchFor(flow, size, c[1], c[2]) end
			end
		end
	end

	 
	if not fam.two then
		heading(list, "Teinte libre", "N'importe quelle couleur, au cube ou en code. Plus chère qu'une teinte du nuancier.")
		self:FreePicker(list, function(h)
			self:RequestPreview(layer.id, codeFor(h))
		end, function(h)
			 
			local refused = self:UnlockLock(layer.id, codeFor(h))

			self:SetCart(layer.id, codeFor(h))
			if not refused then pushRecent("paint", h) end
		end, function(h) return self:Price(layer.id, codeFor(h)) end, nil, famLocked and T.UnlockWhy(famCat) or nil)
	end
end






function STUDIO:TwoColorPicker(list, two, labelA, labelB, onChange)
	local row = list:Add("Panel")
	row:SetTall(S(60))

	local function cell(key, label)
		local p = vgui.Create("DButton", row)
		p:SetText("")
		p.Paint = function(_, w, h)
			 
			 
			local hex = tostring(two[key])
			local col = colorMemo[hex]

			if not col then
				local c = T.HexRGB(hex) or { 255, 255, 255 }
				col = memoColor(hex, c[1], c[2], c[3])
			end

			local active = two.active == key
			local size = h - S(6)

			MRP.Draw.RoundedBox(S(3), S(3), size, size, S(MRP.Radius.SM), col)
			MRP.Draw.Outline(S(3), S(3), size, size, S(MRP.Radius.SM), S(active and MRP.Stroke.Medium or MRP.Stroke.Hair),
				active and MRP.Color.Text or MRP.Color.Border)
			MRP.Draw.Text(label, MRP.Font[F.BodyStrong], size + S(12), h / 2 - S(10), MRP.Color.Text, TEXT_ALIGN_LEFT,
				TEXT_ALIGN_CENTER)
			MRP.Draw.Text("#" .. string.upper(two[key]) .. (active and " - à remplir" or ""), MRP.Font[F.Small],
				size + S(12), h / 2 + S(11), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		p.DoClick = function()
			two.active = key
			self:BuildContent()
		end

		return p
	end

	local a, b = cell("a", labelA), cell("b", labelB)

	row.PerformLayout = function(_, w, h)
		a:SetPos(0, 0) a:SetSize(w / 2, h)
		b:SetPos(w / 2, 0) b:SetSize(w / 2, h)
	end

	self:FreePicker(list, function(h)
		two[two.active] = h
		if onChange then onChange() end
	end, nil, nil, two[two.active])
end









function STUDIO:FreePicker(list, onPreview, onAdd, priceFor, start, locked, addLabel)
	local box = list:Add("Panel")
	box:SetTall(S(onAdd and 214 or 160))

	local current = start or "c0392b"

	local bottom = vgui.Create("Panel", box)
	bottom:Dock(BOTTOM)
	bottom:SetTall(S(COMPACT.height))
	bottom:DockMargin(0, S(MRP.Space.XS), 0, 0)

	local hex = vgui.Create("MRPTextEntry", bottom)
	hex:Dock(LEFT)
	hex:SetWide(S(170))
	hex:SetRole(F.Body)
	hex:SetPlaceholder("Code, ex. F5A27D")
	hex:SetMaximumCharCount(7)

	local add

	if onAdd then
		add = vgui.Create("MRPButton", bottom)
		add:Dock(FILL)
		add:DockMargin(S(MRP.Space.XS), 0, 0, 0)
		add:SetButtonSize("sm")
		compact(add)
		add:SetVariant("outline")
		add:SetIcon(locked and "lock" or "plus")
		add:SetLabel(addLabel or "Ajouter au panier")
		if locked then add:MRPTooltip(locked .. ".") end
		add.DoClick = function() onAdd(current) end
	end

	local area = vgui.Create("Panel", box)
	area:Dock(FILL)

	local hue = vgui.Create("DRGBPicker", area)
	hue:Dock(RIGHT)
	hue:SetWide(S(28))
	hue:DockMargin(S(MRP.Space.XS), 0, 0, 0)

	local cube = vgui.Create("DColorCube", area)
	cube:Dock(FILL)

	






	local lastLabel

	local function refresh(h, fromText)
		current = h
		if not fromText then hex:SetValue(string.upper(h)) end

		if add and priceFor then
			local label = "Ajouter au panier : " .. priceFor(h)

			if label ~= lastLabel then
				lastLabel = label
				add:SetLabel(label)
			end
		end

		onPreview(h)
	end

	local function setBase(c)
		local hh = ColorToHSV(c)
		local base = HSVToColor(hh, 1, 1)

		hue:SetRGB(base)
		cube:SetBaseRGB(base)
		cube:SetColor(c)
	end

	hue.OnChange = function(_, c)
		cube:SetBaseRGB(c)
		local rgb = cube:GetRGB()
		refresh(T.RGBHex(rgb.r, rgb.g, rgb.b))
	end

	cube.OnUserChanged = function(_, c) refresh(T.RGBHex(c.r, c.g, c.b)) end

	 
	 
	hex.OnChange = function()
		if not hex:HasFocus() then return end

		local h = string.match(string.lower(hex:GetValue() or ""), "^#?(%x%x%x%x%x%x)$")

		if h then
			local c = T.HexRGB(h)
			setBase(Color(c[1], c[2], c[3]))
			refresh(h, true)
		end
	end

	local c = T.HexRGB(current) or { 192, 57, 43 }
	setBase(Color(c[1], c[2], c[3]))
	hex:SetValue(string.upper(current))
	if add and priceFor then add:SetLabel("Ajouter au panier : " .. priceFor(current)) end
end

 
 
 

function STUDIO:BuildColorLayer(list, layer)
	local prefix = T.PaintPrefix(layer.id)
	local palette = layer.kind == "pearl" and T.PearlColors or layer.kind == "smoke" and T.SmokeColors or T.LightColors
	if not (prefix and palette and palette[1]) then return end

	local memoKind = layer.id

	local function swatch(parent, size, name, h)
		local rgb = T.HexRGB(h)
		if not rgb then return end

		local code = prefix .. h
		return self:AddSwatch(parent, layer.id, code, self:LookFor(layer.id, code, name, { Color(rgb[1], rgb[2], rgb[3]) }),
			size, memoKind, h)
	end

	 
	local memoList = {}
	for _, h in ipairs(loadMemo().fav[memoKind] or {}) do memoList[#memoList + 1] = { h, true } end
	for _, h in ipairs(loadMemo().recent[memoKind] or {}) do
		if not isFav(memoKind, h) then memoList[#memoList + 1] = { h, false } end
	end

	local listName = layer.kind == "pearl" and "PearlColors" or layer.kind == "smoke" and "SmokeColors" or "LightColors"

	if #memoList > 0 then
		subheading(list, "Favoris et récents")

		local flow, size = self:SwatchFlow(list)

		for _, m in ipairs(memoList) do
			swatch(flow, size, (m[2] and "★ " or "") .. (T.PaletteName(listName, m[1]) or ("#" .. string.upper(m[1]))), m[1])
		end
	end

	local sub = layer.kind == "pearl" and "Discret sur le mat, éclatant sur le brillant et le métallisé."
		or layer.id == "neon" and "Survolez une teinte : le halo s'allume sous la voiture."
		or layer.id == "headlight" and "Survolez une teinte : les phares et le faisceau au sol la prennent."
		or "Survolez une teinte : la fumée la prend aussitôt."

	heading(list, "Teintes", sub)

	local flow, size = self:SwatchFlow(list)

	for _, c in ipairs(palette) do swatch(flow, size, c[1], c[2]) end

	 
	 
	if layer.kind == "smoke" and T.SmokeRainbowCode then
		local code = T.SmokeRainbowCode
		local cat = T.UnlockOfCode and T.UnlockOfCode(layer.id, code)

		heading(list, "Option spéciale", "Une fumée qui passe par toutes les couleurs, semée de paillettes. Survolez-la : la fumée la prend aussitôt.")

		if self:CategoryLocked(cat) then self:UnlockBanner(list, cat) end

		local rflow, rsize = self:SwatchFlow(list)

		self:AddSwatch(rflow, layer.id, code, self:LookFor(layer.id, code, T.SmokeRainbowName or "Multicolore", {}, {
			rainbow = true,
			tip = (T.SmokeRainbowName or "Multicolore") .. ", " .. self:Price(layer.id, code) .. " la pose : toutes les couleurs, avec des paillettes.",
		}), rsize)
	end

	heading(list, "Teinte libre", "N'importe quelle couleur, au cube ou en code. Plus chère qu'une teinte proposée.")
	self:FreePicker(list, function(h)
		self:RequestPreview(layer.id, prefix .. h)
	end, function(h)
		self:SetCart(layer.id, prefix .. h)
		pushRecent(memoKind, h)
	end, function(h) return self:Price(layer.id, prefix .. h) end, palette[1][2])
end

 
 
 





















function STUDIO:PatternFlow(list)
	if self.m_listView then
		local col = list:Add("MRPColumn")
		col:SetGap(MRP.Space.XXS)

		return col
	end

	local grid = list:Add("MRPGrid")
	grid:SetMinColumn(104)
	grid:SetGap(MRP.Space.XXS)
	grid:SetRowHeight(104)

	return grid
end

 
 
 
 
 
function STUDIO:PatternState()
	local st = self.m_pat

	if not st then
		local D = T.PatternDefaults
		st = { hex = D.hex, finish = D.finish, zone = D.zone, size = D.size, opacity = D.opacity }
		self.m_pat = st
	end

	local code = self:Result().pattern

	if code ~= st.seen then
		st.seen = code

		local spec = code and T.ParsePaint("pattern", code)

		if spec then
			st.id, st.hex, st.finish, st.zone, st.size, st.opacity =
				spec.pattern, spec.hex, spec.finish, spec.zone, spec.size, spec.opacity
		else
			st.id = nil
		end
	end

	return st
end

 
 
function STUDIO:PatternCodeFor(id, over)
	local st = self:PatternState()

	return (T.PatternCode(id, over and over.hex or st.hex, over and over.finish or st.finish,
		over and over.zone or st.zone, over and over.size or st.size, over and over.opacity or st.opacity))
end

 
 
 
function STUDIO:PatternApply(key, value)
	if not self:CanEdit() then
		return MRP.Notify and MRP.Notify("Le mécanicien compose : réagissez avec les boutons.", "info")
	end

	local st = self:PatternState()
	local before = st[key]

	st[key] = value

	if st.id then
		local code = self:PatternCodeFor(st.id)
		local why = code and self:UnlockLock("pattern", code)
		local allowed, locked = true, nil

		if code then allowed, locked = T.PaintAllowed(self:Vip(), self:Level(), "pattern", code) end

		if not code or why or not allowed then
			st[key] = before

			if MRP.Notify then MRP.Notify(why or locked or "Réglage refusé", "warning") end

			return
		end

		self:SetCart("pattern", code)

		 
		 
		 
		if not self.m_session then return end
	end

	self:BuildContent()
end

 
function STUDIO:PatternTry(over, label)
	local st = self:PatternState()
	if not st.id then return end

	local code = self:PatternCodeFor(st.id, over)
	local def = T.PatternByID[st.id]
	if not (code and def) then return end

	self:ShowItem("pattern", code, { label = def.name .. " - " .. label, price = self:Price("pattern", code),
		tip = "Essayé sur la voiture.", action = "Cliquez pour le garder." })
end

 
 
function STUDIO:PatternOptions(list, key, options, tipOf)
	local st = self:PatternState()

	local flow = list:Add("DIconLayout")
	flow:SetSpaceX(S(MRP.Space.XXS))
	flow:SetSpaceY(S(MRP.Space.XXS))

	for _, opt in ipairs(options) do
		local b = flow:Add("MRPButton")
		b:SetButtonSize("sm")
		compact(b)
		b:SetVariant(opt.id == st[key] and "secondary" or "ghost")
		b:SetLabel(opt.name)
		b:SizeToLabel()
		b:MRPTooltip(tipOf(opt))

		local enter, leave = b.OnCursorEntered, b.OnCursorExited

		b.OnCursorEntered = function(pnl)
			if enter then enter(pnl) end
			self:PatternTry({ [key] = opt.id }, opt.name)
		end

		b.OnCursorExited = function(pnl)
			if leave then leave(pnl) end
			if self:PatternState().id then self:ShowItem(nil) end
		end

		b.DoClick = function() self:PatternApply(key, opt.id) end
	end

	return flow
end

function STUDIO:AddPattern(parent, p, base, currentID)
	local code = self:PatternCodeFor(p.id)
	if not code then return end

	local st = self:PatternState()
	local look = self:LookFor("pattern", code, p.name, {}, {
		pattern = p.id,
		livery = p.livery == true,
		base = base,
		 
		 
		tintOf = function()
			 
			if st.tintHex ~= st.hex then
				local rgb = T.HexRGB(st.hex) or { 255, 255, 255 }

				st.tint, st.tintHex = Color(rgb[1], rgb[2], rgb[3]), st.hex
			end

			local op = T.PatternOpacities[st.opacity]

			return st.tint, op and op.alpha or 1
		end,
		card = not self.m_listView,
		tip = PATTERN_HELP[p.id] or GROUP_HELP[p.group],
	})

	local sw = self:AddSwatch(parent, "pattern", code, look, nil, "pattern", p.id)
	if look.card then sw:SetTall(S(104)) end
	sw:SetSelected(currentID == p.id)
	if sw.m_selRec then sw.m_selRec.pattern = p.id end

	 
	 
	sw.OnCursorEntered = function()
		local now = self:PatternCodeFor(p.id)
		if now then self:ShowItem("pattern", now, look) end
	end

	sw.DoClick = function()
		if not self:CanEdit() then
			return MRP.Notify and MRP.Notify("Le mécanicien compose : réagissez avec les boutons.", "info")
		end

		if look.locked then return MRP.Notify and MRP.Notify(look.locked, "warning") end
		if look.unlock then return MRP.Notify and MRP.Notify(look.unlock, "warning") end

		local now = self:PatternCodeFor(p.id)
		if not now then return end

		self:SetCart("pattern", now)
		pushRecent("pattern", p.id)
	end

	return sw
end

 
 
function STUDIO:BuildPatternTint(list)
	local st = self:PatternState()
	local def = st.id and T.PatternByID[st.id]

	local help = "La teinte du prochain motif posé. Une teinte libre coûte plus cher qu'une teinte du nuancier."

	if def then
		 
		local vip = self:Vip()
		local car = T.CarFactor and T.CarFactor(self:Class()) or 1
		local named = math.floor(math.floor(T.PatternPrice(def.id, nil) * car + 0.5) * (vip and (1 - T.PaintVIPDiscount()) or 1))
		local free = math.floor(math.floor(T.PatternPrice(def.id, "") * car + 0.5) * (vip and (1 - T.PaintVIPDiscount()) or 1))

		help = ("La teinte du motif posé : une pastille le reteint. Nuancier : %s, teinte libre : %s."):format(
			T.FormatPrice(named, "money"), T.FormatPrice(free, "money"))
	end

	heading(list, "2. La teinte", help)

	local flow = list:Add("DIconLayout")
	flow:SetSpaceX(S(MRP.Space.XXS))
	flow:SetSpaceY(S(MRP.Space.XXS))

	local size = S(28)

	for _, shade in ipairs(T.PaintShadesLive()) do
		for _, c in ipairs(shade.colors) do
			local name, h = c[1], c[2]
			local rgb = T.HexRGB(h)

			if rgb then
				local sw = flow:Add("MRPTuningSwatch")
				sw:Setup({ label = name, colors = { Color(rgb[1], rgb[2], rgb[3]) },
					tip = name .. (def and " : cliquez pour reteindre le motif." or ".") })
				sw:SetSize(size, size)
				sw:SetSelected(st.hex == h)

				sw.OnCursorEntered = function() self:PatternTry({ hex = h }, name) end
				sw.OnCursorExited = function() if self:PatternState().id then self:ShowItem(nil) end end
				sw.DoClick = function() self:PatternApply("hex", h) end
			end
		end
	end

	local toggle = list:Add("MRPButton")
	toggle:SetButtonSize("sm")
	compact(toggle)
	toggle:SetVariant("ghost")
	toggle:SetIcon(self.m_patFree and "chevronup" or "palette")
	toggle:SetLabel(self.m_patFree and "Masquer la teinte libre" or "Teinte libre")
	toggle:SizeToLabel()
	toggle:MRPTooltip("N'importe quelle couleur, au cube ou en code. Plus chère qu'une teinte du nuancier.")
	toggle.DoClick = function()
		self.m_patFree = not self.m_patFree
		self:BuildContent()
	end

	if not self.m_patFree then return end

	 
	 
	local start = st.hex

	self:FreePicker(list, function(h)
		st.hex = h

		if st.id then
			local code = self:PatternCodeFor(st.id)
			if code then self:RequestPreview("pattern", code) end
		end
	end, function(h)
		st.hex = start
		self:PatternApply("hex", h)
	end, def and function(h) return self:Price("pattern", self:PatternCodeFor(st.id, { hex = h }) or "") end or nil,
		st.hex, nil, def and "Reteindre le motif" or "Choisir cette teinte")
end

 
function STUDIO:BuildPatternZones(list)
	local st = self:PatternState()
	local all = T.PatternZoneAll

	heading(list, "4. La zone", "Où le motif se pose. Les zones s'additionnent : capot et toit, flancs seuls...")

	local flow = list:Add("DIconLayout")
	flow:SetSpaceX(S(MRP.Space.XXS))
	flow:SetSpaceY(S(MRP.Space.XXS))

	local function button(label, tip, selected, zoneAfter)
		local b = flow:Add("MRPButton")
		b:SetButtonSize("sm")
		compact(b)
		b:SetVariant(selected and "secondary" or "ghost")
		b:SetLabel(label)
		b:SizeToLabel()
		b:MRPTooltip(tip)

		local enter, leave = b.OnCursorEntered, b.OnCursorExited

		b.OnCursorEntered = function(pnl)
			if enter then enter(pnl) end
			if zoneAfter > 0 then self:PatternTry({ zone = zoneAfter }, T.PatternZoneName(zoneAfter)) end
		end

		b.OnCursorExited = function(pnl)
			if leave then leave(pnl) end
			if self:PatternState().id then self:ShowItem(nil) end
		end

		b.DoClick = function()
			if zoneAfter <= 0 then
				return MRP.Notify and MRP.Notify("Le motif garde au moins une zone.", "info")
			end

			self:PatternApply("zone", zoneAfter)
		end
	end

	button("Toute la caisse", "Capot, toit, flancs et arrière.", st.zone == all, all)

	for _, z in ipairs(T.PatternZones) do
		 
		 
		local on = st.zone ~= all and bit.band(st.zone, z.bit) ~= 0
		local after = st.zone == all and z.bit or bit.bxor(st.zone, z.bit)

		button(z.name, z.help, on, after)
	end
end

function STUDIO:BuildPattern(list, layer)
	local st = self:PatternState()
	local currentID = st.id

	 
	local result = self:Result()
	local primary = result.primary and T.ParsePaint("primary", result.primary)
	local rgb = primary and T.HexRGB(primary.a)
	local base = rgb and Color(rgb[1], rgb[2], rgb[3]) or self:BaseTint()

	heading(list, "1. Le dessin", "Survolez pour l'essayer sur la voiture, cliquez pour le poser. Clic droit : favori.")

	local favs = {}
	for _, id in ipairs(loadMemo().fav.pattern or {}) do
		if T.PatternByID[id] then favs[#favs + 1] = T.PatternByID[id] end
	end

	local function sub(text)
		local l = list:Add("MRPLabel")
		l:SetRole(F.SmallStrong)
		l:SetColor(MRP.Color.TextSoft)
		l:SetText(text)

		return l
	end

	if #favs > 0 then
		sub("Favoris")

		local flow = self:PatternFlow(list)
		for _, p in ipairs(favs) do self:AddPattern(flow, p, base, currentID) end
	end

	for _, group in ipairs(T.PatternGroups or {}) do
		local any = false
		for _, p in ipairs(T.Patterns) do if p.group == group.id then any = true break end end

		if any then
			sub(group.name)

			 
			 
			local cat = "motifs_" .. group.id
			if self:CategoryLocked(cat) then self:UnlockBanner(list, cat) end

			local flow = self:PatternFlow(list)

			for _, p in ipairs(T.Patterns) do
				if p.group == group.id then self:AddPattern(flow, p, base, currentID) end
			end
		end
	end

	self:BuildPatternTint(list)

	heading(list, "3. La finition", "Les reflets du motif lui-même, quelle que soit la peinture dessous.")
	self:PatternOptions(list, "finish", T.PatternFinishes, function(f) return f.name .. " : " .. f.help end)

	self:BuildPatternZones(list)

	heading(list, "5. La taille", "Un dessin répété se resserre ou s'élargit ; une livrée s'épaissit.")
	self:PatternOptions(list, "size", T.PatternSizes, function(sz)
		return ("%s : le dessin à %d %% de sa taille normale. Le prix ne change pas."):format(sz.name, math.floor(sz.scale * 100 + 0.5))
	end)

	heading(list, "6. L'opacité", "À 100 % le motif couvre la peinture ; en dessous, elle se devine à travers.")
	self:PatternOptions(list, "opacity", T.PatternOpacities, function(op)
		return "Opacité " .. op.name .. ". Le prix ne change pas."
	end)

	local note = list:Add("MRPLabel")
	note:SetRole(F.Caption)
	note:SetColor(MRP.Color.TextMuted)
	note:SetWrap(true)
	note:SetAutoHeight(true)
	note:SetText("Chaque combinaison posée (dessin, teinte et réglages) se paie une fois, puis se repose sur n'importe quelle voiture pour la seule main-d'œuvre. La première fois qu'une voiture porte un motif, votre jeu prépare sa carrosserie : un court arrêt est normal.")
end

 
 
 






























 
 
function STUDIO:CanEditStickers()
	if self.m_session then return T.SessionCanEditStickers ~= nil and T.SessionCanEditStickers() end

	return true
end

 
 
function STUDIO:StickerList()
	local key = FrameNumber() .. tostring(self.m_cart)
	local m = self.m_stickerMemo

	if m and m.key == key then return m.list end

	local list = T.StickerList and T.StickerList(self:Result()) or {}

	for _, e in ipairs(list) do e.inCart = self.m_cart[e.layer] ~= nil end

	self.m_stickerMemo = { key = key, list = list }

	return list
end

 
function STUDIO:StickerMap()
	local list = self:StickerList()
	local m = self.m_stickerMemo

	if not m.map then
		m.map = {}
		for _, e in ipairs(list) do m.map[e.place] = e end
	end

	return m.map, #list
end

 
function STUDIO:StickerAt(place)
	if not place then return nil end

	return (self:StickerMap())[place]
end

function STUDIO:StickerMax()
	if self.m_session and T.SessionStickerMax then return T.SessionStickerMax() end

	return T.StickerMax or 6
end

 
 
function STUDIO:StickerEnt()
	local ent = IsValid(self.Viewer) and self.Viewer:GetEntity() or nil
	if IsValid(ent) then return ent end

	return self:CarEntity()
end

 
 
function STUDIO:PlaceState(place)
	local ent = self:StickerEnt()
	if not (IsValid(ent) and T.StickersReady and T.StickerAnchor) or not T.StickersReady(ent) then return nil end

	return T.StickerAnchor(ent, place) ~= nil
end

 
function STUDIO:SyncStickerHex()
	local here = self:StickerAt(self.m_stickerPlace)

	if here and here.hex then self.m_stickerHex = here.hex end
	if here and here.size then self.m_stickerSize = here.size end
end

 
 
function STUDIO:StickerSize()
	return T.StickerSize and T.StickerSize(self.m_stickerSize) or 3
end

 
function STUDIO:StickerCode(id, place, h, size)
	return T.StickerCode(id, place, h, size or self:StickerSize())
end

function STUDIO:StickerHex()
	return self.m_stickerHex or "f4f4f2"
end

 
function STUDIO:SelectStickerPlace(place)
	if not T.StickerSlotByID[place or ""] then return end

	self.m_stickerPlace = place
	self.m_stickerMemo = nil
	self:SyncStickerHex()

	if self.m_layer ~= STICKERS then return end

	if self.m_hover then
		self.m_hover = nil
		if self.m_session and T.SessionPoint and self:CanEditStickers() then T.SessionPoint(nil, nil) end
	end

	self:RecenterView()

	if self:ContentKey() ~= self.m_contentKey then
		self:BuildContent()
	else
		self:RefreshSelection()
	end

	self:UpdatePreview()
end

 
 
function STUDIO:StickerSoftRefresh()
	self.m_stickerMemo = nil

	if self:ContentKey() ~= self.m_contentKey then return self:Refresh() end

	self:BuildSteps()
	self:BuildCart()
	self:RefreshSelection()
	self:UpdatePreview()
end

local function stickerNotify(text, kind)
	if MRP.Notify then MRP.Notify(text, kind or "warning") end
end

 
 
 
function STUDIO:StickerPut(id, place, hex)
	local def = T.StickerByID[id]
	local layer = T.StickerLayerOf(place or "")
	if not (def and layer) then return end

	if not self:CanEditStickers() then
		return stickerNotify(self:Role() == "client" and "Le mécanicien ne vous a pas donné la main sur les stickers."
			or "Le mécanicien pose les stickers.", "info")
	end

	if self:PlaceState(place) == false then
		return stickerNotify("Cet emplacement n'existe pas sur ce modèle.")
	end

	if not T.StickerEnabled(id) then return stickerNotify("Ce sticker n'est plus proposé.") end

	local code, why = self:StickerCode(id, place, def.tint and hex or nil)
	if not code then return stickerNotify(why or "Sticker refusé") end

	local allowed, why2 = T.PaintAllowed(self:Vip(), self:Level(), layer.id, code)
	if not allowed then return stickerNotify(why2) end

	local map, n = self:StickerMap()
	local max = self:StickerMax()

	if not map[place] and n >= max then
		return stickerNotify(("%d stickers au plus par voiture : retirez-en un d'abord."):format(max))
	end

	self.m_hover = nil

	if self.m_session then
		if T.SessionStickerAdd then T.SessionStickerAdd(id, place, def.tint and hex or nil, self:StickerSize()) end

		 
		 
		self:UpdatePreview(layer.id, code)

		return
	end

	 
	if code == self:Fitted()[layer.id] then
		self.m_cart[layer.id] = nil
	else
		self.m_cart[layer.id] = code
	end

	self:StickerSoftRefresh()
end

 
function STUDIO:StickerRemove(place)
	local layer = T.StickerLayerOf(place or "")
	if not layer then return end

	if not self:CanEditStickers() then
		return stickerNotify("Le mécanicien pose les stickers.", "info")
	end

	if self.m_session then
		if T.SessionStickerRemove then T.SessionStickerRemove(place) end

		return
	end

	self.m_cart[layer.id] = self:Fitted()[layer.id] and "1" or nil
	self:StickerSoftRefresh()
end

 
 
function STUDIO:SetStickerHex(h, apply)
	h = isstring(h) and string.match(string.lower(h), "^#?(%x%x%x%x%x%x)$")
	if not h then return end

	self.m_stickerHex = h
	self:RefreshSelection()

	if not apply then return end

	local here = self:StickerAt(self.m_stickerPlace)
	local def = here and T.StickerByID[here.id]

	if def and def.tint and here.hex ~= h then self:StickerPut(here.id, self.m_stickerPlace, h) end
end

 
function STUDIO:StickerPriceText(layerID, code)
	local price = code and T.PaintPriceFor(self:Vip(), layerID, code, self:Class()) or 0

	return price == 0 and "Offert" or T.FormatPrice(price, "money")
end

function STUDIO:BuildStickers(list)
	if not (T.StickerSlots and T.Stickers and T.StickerLayerOf) then return end

	if not T.StickerSlotByID[self.m_stickerPlace or ""] then
		self.m_stickerPlace = T.StickerSlots[1] and T.StickerSlots[1].id
	end

	local edit = self:CanEditStickers()
	local info = LAYER_INFO.stickers

	 
	local head = list:Add("Panel")
	head:SetTall(S(COMPACT.height))

	local title = vgui.Create("MRPLabel", head)
	title:Dock(FILL)
	title:SetRole(F.Title)
	title:SetText("Stickers")

	local counter = vgui.Create("Panel", head)
	counter:Dock(RIGHT)
	counter:SetWide(S(150))
	counter:SetMouseInputEnabled(false)
	counter.Paint = function(_, w, h)
		local _, n = self:StickerMap()
		local max = self:StickerMax()

		MRP.Draw.Text(("%d / %d stickers"):format(n, max), MRP.Font[F.BodyStrong], w, h / 2,
			n >= max and MRP.Color.Warning or MRP.Color.TextSoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	local card = list:Add("MRPTuningInfoCard")
	card:SetLines({
		{ text = info.help, role = F.Body },
		{ text = "Cliquez sur la voiture, là où vous voulez le sticker : l'emplacement s'éclaire au survol. Les cases ci-dessous font la même chose.",
			role = F.Small, color = MRP.Color.TextSoft, icon = "target" },
	})

	self:BuildStickerHand(list)

	heading(list, "1. L'emplacement", edit and "Un sticker par emplacement. La croix le retire." or nil)
	self:BuildStickerPlaces(list, edit)

	if not edit then return self:BuildStickerWatch(list) end

	local place = self.m_stickerPlace
	local here = self:StickerAt(place)
	local hereDef = here and T.StickerByID[here.id]

	 
	if hereDef and not hereDef.tint then
		heading(list, "2. La couleur")

		local note = list:Add("MRPLabel")
		note:SetRole(F.Small)
		note:SetColor(MRP.Color.TextMuted)
		note:SetWrap(true)
		note:SetAutoHeight(true)
		note:SetText(hereDef.name .. " garde ses couleurs d'origine : la couleur ne s'applique qu'aux stickers teintables.")
	else
		self:BuildStickerColors(list, here, hereDef)
	end

	self:BuildStickerSizes(list, place)
	self:BuildStickerCatalog(list, place)
end







function STUDIO:BuildStickerSizes(list, place)
	if not T.StickerSizes then return end

	local layer = T.StickerLayerOf(place)
	local here = self:StickerAt(place)

	heading(list, "3. La taille", here and "La place que prend le sticker posé ici : survolez pour comparer, cliquez pour la garder."
		or "La place que prendra le sticker sur cet emplacement.")

	local flow = list:Add("DIconLayout")
	flow:SetSpaceX(S(MRP.Space.XXS))
	flow:SetSpaceY(S(MRP.Space.XXS))

	local current = here and here.size or self:StickerSize()

	for _, sz in ipairs(T.StickerSizes) do
		local b = flow:Add("MRPButton")
		b:SetButtonSize("sm")
		compact(b)
		b:SetVariant(sz.id == current and "secondary" or "ghost")
		b:SetLabel(sz.name)
		b:SizeToLabel()
		b:MRPTooltip(("%s : %d %% du cadre de l'emplacement. Le prix ne change pas."):format(sz.name, math.floor(sz.scale * 100 + 0.5)))

		local enter, leave = b.OnCursorEntered, b.OnCursorExited

		b.OnCursorEntered = function(pnl)
			if enter then enter(pnl) end

			local cur = self:StickerAt(place)
			local def = cur and T.StickerByID[cur.id]
			local code = def and layer and T.StickerCode(cur.id, place, cur.hex, sz.id)

			if code then
				self:ShowItem(layer.id, code, { label = def.name .. " - " .. sz.name, price = self:StickerPriceText(layer.id, code),
					tip = "Essayé sur la voiture.", action = "Cliquez pour garder cette taille." })
			end
		end

		b.OnCursorExited = function(pnl)
			if leave then leave(pnl) end
			if self:StickerAt(place) then self:ShowItem(nil) end
		end

		b.DoClick = function()
			self.m_stickerSize = sz.id

			local cur = self:StickerAt(place)

			if cur and T.StickerByID[cur.id] and cur.size ~= sz.id then
				self:StickerPut(cur.id, place, cur.hex or self:StickerHex())
			end

			self:BuildContent()
		end
	end
end






function STUDIO:BuildStickerHand(list)
	local s = self.m_session
	if not s or s.self then return end

	local row = list:Add("Panel")
	row:SetTall(S(COMPACT.height))

	if T.SessionCanGiveHand and T.SessionCanGiveHand() then
		local b = vgui.Create("MRPButton", row)
		b:Dock(RIGHT)
		b:DockMargin(S(MRP.Space.XS), 0, 0, 0)
		b:SetButtonSize("sm")
		compact(b)

		if s.clientEdit then
			b:SetVariant("outline")
			b:SetIcon("lock")
			b:SetLabel("Reprendre la main")
			b:MRPTooltip("Le client ne pose plus de stickers ; vous reprenez la composition.")
			b.DoClick = function() if T.SessionGiveHand then T.SessionGiveHand(false) end end
		else
			b:SetVariant("secondary")
			b:SetIcon("users")
			b:SetLabel("Donner la main au client")
			b:MRPTooltip("Le client pose, retire et teint ses stickers lui-même (cette étape seulement). Changer d'étape vous rend la main.")
			b.DoClick = function() if T.SessionGiveHand then T.SessionGiveHand(true) end end
		end

		b:SizeToLabel()
	end

	local state = vgui.Create("Panel", row)
	state:Dock(FILL)
	state:SetMouseInputEnabled(false)
	state.Paint = function(_, w, h)
		local hand = s.clientEdit == true and s.mechFocus == STICKERS
		local text

		if hand then
			text = s.role == "client" and "Vous avez la main : composez vos stickers" or "Le client compose ses stickers"
		elseif s.role == "mech" then
			text = s.clientIn and "Vous composez les stickers" or "Client absent : vous composez"
		else
			text = "Le mécanicien compose les stickers"
		end

		local font = MRP.Font[F.SmallStrong]
		local dot = S(8)
		local tw = math.min(MRP.TextWidth(text, font), w - dot - S(MRP.Space.SM) * 3)
		local pw = tw + dot + S(MRP.Space.SM) * 3

		MRP.Draw.RoundedBox(0, S(2), pw, h - S(4), S(MRP.Radius.Pill), hand and MRP.Color.Elevated or MRP.Color.Surface)
		MRP.Draw.RoundedBox(S(MRP.Space.SM), (h - dot) / 2, dot, dot, dot / 2, hand and MRP.Color.Info or MRP.Color.Primary)
		MRP.Draw.Text(MRP.Truncate(text, font, tw), font, S(MRP.Space.SM) * 2 + dot, h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

 
function STUDIO:BuildStickerPlaces(list, edit)
	local grid = list:Add("MRPGrid")
	grid:SetMinColumn(118)
	grid:SetGap(MRP.Space.XXS)
	grid:SetRowHeight(52)

	for _, place in ipairs(T.StickerSlots) do
		local layer = T.StickerLayerOf(place.id)

		local b = grid:Add("DButton")
		b:SetText("")
		b:SetTall(S(52))
		b:MRPTooltip(place.name .. " : cliquez pour cadrer cet emplacement" .. (edit and " et y poser un sticker." or "."))

		b.Paint = function(pnl, w, h)
			local here = self:StickerAt(place.id)
			local def = here and T.StickerByID[here.id]
			local sel = self.m_stickerPlace == place.id
			local avail = self:PlaceState(place.id)
			local r = S(MRP.Radius.MD)
			local pad = S(MRP.Space.XS)

			MRP.PaintSurface(pnl, 0, 0, w, h, (sel or pnl:IsHovered()) and "elevated" or "surface", r)

			local vs = h - pad * 2

			if def then
				MRP.Draw.Clip(pad, pad, vs, vs, S(MRP.Radius.SM), drawStickerArt, def, here.hex, pad, pad, vs, vs)
			else
				MRP.Draw.RoundedBox(pad, pad, vs, vs, S(MRP.Radius.SM), MRP.Color.Base)
				MRP.Draw.Outline(pad, pad, vs, vs, S(MRP.Radius.SM), S(MRP.Stroke.Hair), MRP.Color.Border)

				local ic = math.floor(vs * 0.4)
				MRP.Icon(avail == false and "minus" or "plus", pad + (vs - ic) / 2, pad + (vs - ic) / 2, ic, MRP.Color.TextMuted)
			end

			local x = pad * 2 + vs
			local tw = w - x - pad - ((def and edit) and S(18) or 0)
			local nameFont, capFont = MRP.Font[F.SmallStrong], MRP.Font[F.Caption]
			local state = def and def.name or (avail == false and "absent sur ce modèle" or "vide")

			MRP.Draw.Text(MRP.Truncate(place.name, nameFont, tw), nameFont, x, h / 2 - S(1), avail == false and MRP.Color.TextMuted or MRP.Color.Text,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			MRP.Draw.Text(MRP.Truncate(state, capFont, tw), capFont, x, h / 2 + S(1), def and MRP.Color.TextSoft or MRP.Color.TextMuted,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

			 
			if layer and self.m_cart[layer.id] ~= nil then
				local d = S(6)
				MRP.Draw.RoundedBox(pad + vs - d / 2 - S(1), pad - d / 2 + S(1), d, d, d / 2, MRP.Color.Primary)
			end

			if sel then
				MRP.Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Medium), MRP.Color.Text)
			end
		end

		b.DoClick = function()
			if self:PlaceState(place.id) == false then
				stickerNotify(place.name .. " : cet emplacement n'existe pas sur ce modèle.", "info")
			end

			self:SelectStickerPlace(place.id)
		end

		 
		if edit then
			local x = vgui.Create("DButton", b)
			x:SetText("")
			x:SetSize(S(18), S(18))
			x:MRPTooltip("Retirer ce sticker")

			x.Paint = function(pnl, w, h)
				MRP.Draw.RoundedBox(0, 0, w, h, w / 2, pnl:IsHovered() and MRP.Color.SurfaceHover or MRP.Color.Base)
				MRP.Draw.Outline(0, 0, w, h, w / 2, S(MRP.Stroke.Hair), MRP.Color.BorderStrong)
				MRP.Icon("close", w * 0.2, h * 0.2, w * 0.6, MRP.Color.Text)
			end

			x.DoClick = function() self:StickerRemove(place.id) end

			b.PerformLayout = function(_, w)
				x:SetPos(w - x:GetWide() - S(4), S(4))
			end

			b.Think = function()
				local show = self:StickerAt(place.id) ~= nil
				if x:IsVisible() ~= show then x:SetVisible(show) end
			end
		end
	end
end

 
 
function STUDIO:BuildStickerColors(list, here, hereDef)
	local place = self.m_stickerPlace
	local layer = T.StickerLayerOf(place)

	heading(list, "2. La couleur", hereDef and "La couleur du sticker posé ici : une pastille le reteint." or "Pour les stickers teintables : la couleur se choisit avant de poser.")

	local flow = list:Add("DIconLayout")
	flow:SetSpaceX(S(MRP.Space.XXS))
	flow:SetSpaceY(S(MRP.Space.XXS))

	local size = S(32)

	for _, c in ipairs(T.StickerColors or {}) do
		local name, h = c[1], c[2]
		local rgb = T.HexRGB(h)

		if rgb then
			local sw = flow:Add("MRPTuningSwatch")
			local look = { label = name, colors = { Color(rgb[1], rgb[2], rgb[3]) }, tip = name .. (hereDef and " : cliquez pour reteindre le sticker." or ".") }
			sw:Setup(look)
			sw:SetSize(size, size)
			sw:SetSelected(self:StickerHex() == h)

			local rec = { pnl = sw, stickerHex = h }
			self.m_swatches[#self.m_swatches + 1] = rec

			sw.OnCursorEntered = function()
				if hereDef and hereDef.tint then
					local code = self:StickerCode(here.id, place, h)

					if code then
						self:ShowItem(layer.id, code, { label = hereDef.name .. " " .. name, price = self:StickerPriceText(layer.id, code),
							tip = "Essayé sur la voiture.", action = "Cliquez pour le reteindre." })
					end
				end
			end

			sw.OnCursorExited = function()
				if hereDef and hereDef.tint then self:ShowItem(nil) end
			end

			sw.DoClick = function() self:SetStickerHex(h, true) end
		end
	end

	local toggle = list:Add("MRPButton")
	toggle:SetButtonSize("sm")
	compact(toggle)
	toggle:SetVariant("ghost")
	toggle:SetIcon(self.m_stickerFree and "chevronup" or "palette")
	toggle:SetLabel(self.m_stickerFree and "Masquer la teinte libre" or "Teinte libre")
	toggle:SizeToLabel()
	toggle:MRPTooltip("N'importe quelle couleur, au cube ou en code.")
	toggle.DoClick = function()
		self.m_stickerFree = not self.m_stickerFree
		self:BuildContent()
	end

	if not self.m_stickerFree then return end

	self:FreePicker(list, function(h)
		self.m_stickerHex = h
		self:RefreshSelection()

		if hereDef and hereDef.tint then
			local code = self:StickerCode(here.id, place, h)
			if code then self:RequestPreview(layer.id, code) end
		end
	end, function(h)
		self:SetStickerHex(h, true)
	end, nil, self:StickerHex(), nil, (hereDef and hereDef.tint) and "Reteindre le sticker" or "Choisir cette couleur")
end

 
 
function STUDIO:AddStickerCard(parent, def, place)
	local layer = T.StickerLayerOf(place)
	local placeName = T.StickerSlotByID[place] and T.StickerSlotByID[place].name or place

	local function codeNow()
		return (self:StickerCode(def.id, place, def.tint and self:StickerHex() or nil))
	end

	local code0 = codeNow()
	local priceText = self:StickerPriceText(layer.id, code0)
	local allowed, why = true, nil
	if code0 then allowed, why = T.PaintAllowed(self:Vip(), self:Level(), layer.id, code0) end

	local look = {
		label = def.name,
		sticker = def,
		hexOf = function() return self:StickerHex() end,
		price = priceText .. (def.tint and " - teintable" or ""),
		locked = not allowed and why or nil,
		card = true,
		tip = def.name .. (def.tint and " (teinte au choix)" or " (couleurs fixes)") .. ", " .. priceText .. " la pose.",
		action = "Cliquez pour le poser : " .. placeName .. ".",
	}

	local sw = parent:Add("MRPTuningSwatch")
	sw:Setup(look)
	sw:SetTall(S(96))

	local rec = { pnl = sw, sticker = def.id }
	self.m_swatches[#self.m_swatches + 1] = rec

	local here = self:StickerAt(place)
	sw:SetSelected(here ~= nil and here.id == def.id)

	sw.OnCursorEntered = function()
		local code = codeNow()
		if code then self:ShowItem(layer.id, code, look) end
	end

	sw.OnCursorExited = function() self:ShowItem(nil) end

	sw.DoClick = function()
		if look.locked then return stickerNotify(look.locked) end

		self:StickerPut(def.id, place, self:StickerHex())
	end

	return sw
end

 
function STUDIO:BuildStickerCatalog(list, place)
	heading(list, "4. Le sticker", "Survolez pour l'essayer sur la voiture, cliquez pour le poser. Un sticker déjà posé ici est remplacé.")

	local any = false

	for _, group in ipairs(T.StickerGroups or {}) do
		local defs = {}

		for _, def in ipairs(T.Stickers) do
			if def.group == group.id and def.slotSet and def.slotSet[place] and T.StickerEnabled(def.id) then defs[#defs + 1] = def end
		end

		if #defs > 0 then
			any = true

			local l = list:Add("MRPLabel")
			l:SetRole(F.SmallStrong)
			l:SetColor(MRP.Color.TextSoft)
			l:SetText(group.name)

			local grid = list:Add("MRPGrid")
			grid:SetMinColumn(104)
			grid:SetGap(MRP.Space.XXS)
			grid:SetRowHeight(96)

			for _, def in ipairs(defs) do self:AddStickerCard(grid, def, place) end
		end
	end

	if not any then
		local slot = list:Add("MRPPlaceholder")
		slot:SetIcon("image")
		slot:SetTitle("Aucun sticker")
		slot:SetText("Rien ne se pose à cet emplacement pour l'instant")
	end
end





function STUDIO:BuildStickerWatch(list)
	local s = self.m_session

	local live = list:Add("Panel")
	live:SetTall(S(60))
	live.Paint = function(_, w, h)
		MRP.PaintSurface(nil, 0, 0, w, h, "elevated", S(MRP.Radius.LG))

		local p = T.SessionMechPointer and T.SessionMechPointer()
		local pad = S(MRP.Space.SM)
		local name = s and IsValid(s.mech) and s.mech:Nick() or "Le mécanicien"
		local spec = p and p.layer and p.code and p.code ~= "1" and T.IsStickerLayer(p.layer) and T.ParsePaint(p.layer, p.code) or nil
		local def = spec and T.StickerByID[spec.sticker]
		local text, sub
		local x = pad

		if def then
			local place = T.StickerSlotByID[spec.place]
			text = T.PaintName(p.layer, p.code)
			sub = name .. " vous le montre" .. (place and (" (" .. place.name .. ")") or "") .. " : il est essayé sur votre voiture."

			local vh = h - pad * 2
			local vw = math.floor(vh * 1.6)
			MRP.Draw.Clip(x, pad, vw, vh, S(MRP.Radius.MD), drawStickerArt, def, spec.hex, x, pad, vw, vh)
			x = x + vw + pad
		else
			text = name .. " parcourt les stickers"
			sub = "Ce qu'il survole s'essaie sur la voiture, ici, en direct."

			local ic = S(20)
			MRP.Icon("eye", x, (h - ic) / 2, ic, MRP.Color.Accent)
			x = x + ic + pad
		end

		local tw = w - x - pad
		MRP.Draw.Text(MRP.Truncate(text, MRP.Font[F.BodyStrong], tw), MRP.Font[F.BodyStrong], x, h / 2 - S(2), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		MRP.Draw.Text(MRP.Truncate(sub, MRP.Font[F.Small], tw), MRP.Font[F.Small], x, h / 2 + S(2), MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local hint = list:Add("MRPLabel")
	hint:SetRole(F.Small)
	hint:SetColor(MRP.Color.TextMuted)
	hint:SetWrap(true)
	hint:SetAutoHeight(true)
	hint:SetText(s and s.role == "client"
		and "Le mécanicien pose les stickers. Il peut vous donner la main pour les choisir et les poser vous-même ; dites-lui ce qui vous plaît."
		or "Vous regardez l'essai : le mécanicien compose pour son client.")
end

 
 
 












 
function STUDIO:SkinKept()
	local viewer = self.Viewer
	local kept = IsValid(viewer) and viewer.m_keptSkin or nil

	if kept == nil and self.m_session and IsValid(self.m_session.ent) then
		local car = self.m_session.ent
		kept = T.NW_SKIN and car:GetNW2Int(T.NW_SKIN, -1) or -1
		if kept < 0 then kept = car:GetSkin() end
	end

	return tonumber(kept) or 0
end









local THUMB_DIRS = {
	overview  = Vector(1.05, 0.85, 0.42),
	kit_front = Vector(1.15, 0.6, 0.38),
	rear      = Vector(-1.15, 0.65, 0.45),
	kit_side  = Vector(0.15, 1.3, 0.3),
	kit_top   = Vector(0.6, 0.55, 1.25),
}

function T.CarThumb(sw, model, opts)
	opts = opts or {}

	local mdl = vgui.Create("DModelPanel", sw)
	mdl:SetMouseInputEnabled(false)
	mdl:SetModel(model)
	mdl:SetFOV(28)

	local ent = mdl:GetEntity()
	if not IsValid(ent) then mdl:Remove() return end

	if opts.skin then ent:SetSkin(opts.skin) end

	for idx, v in pairs(opts.groups or {}) do
		if v < ent:GetBodygroupCount(idx) then ent:SetBodygroup(idx, v) end
	end

	local mins, maxs = ent:GetRenderBounds()
	local center = (mins + maxs) * 0.5
	local size = (maxs - mins):Length()

	mdl:SetLookAt(center)
	mdl:SetCamPos(center + (THUMB_DIRS[opts.view or ""] or THUMB_DIRS.overview) * size)
	mdl.LayoutEntity = function() end

	if MRP.Photo and MRP.Photo.Wrap then
		MRP.Photo.Wrap(mdl, { live = function() return false end })
	end

	 
	sw.PerformLayout = function(pnl, w, h)
		local pad = S(MRP.Space.XS)
		local nameH = draw.GetFontHeight(MRP.Font[F.SmallStrong])
		local metaH = draw.GetFontHeight(MRP.Font[F.Caption])

		mdl:SetPos(pad, pad)
		mdl:SetSize(w - pad * 2, math.max(h - pad * 3 - nameH - metaH, 1))
	end

	return mdl
end

function STUDIO:BuildSkins(list, layer)
	local ent = IsValid(self.Viewer) and self.Viewer:GetEntity() or nil
	local car = self:CarEntity()
	local count = IsValid(car) and (car:SkinCount() or 1) or (IsValid(ent) and ent:SkinCount() or 1)
	local model = IsValid(ent) and ent:GetModel() or (IsValid(car) and car:GetModel()) or nil
	local kept = self:SkinKept()

	 
	local thumbGroups = {}
	if IsValid(self.Viewer) then
		for k, v in pairs(self.Viewer.m_keptGroups or {}) do thumbGroups[k] = v end
		for k, v in pairs(self.Viewer.m_kitGroups or {}) do thumbGroups[k] = v end
	end

	heading(list, "Livrées du modèle", "Survolez une livrée pour l'essayer, cliquez pour l'ajouter au projet. Une livrée remplace la peinture de la caisse : couleur principale, secondaire et nacrage.")

	local grid = list:Add("MRPGrid")
	grid:SetMinColumn(200)
	grid:SetGap(MRP.Space.XS)
	grid:SetRowHeight(160)

	for n = 0, count - 1 do
		local code = "k" .. n
		local isKept = n == kept
		local name = T.PaintName("skin", code)
		local look = self:LookFor("skin", code, isKept and (name .. " (d'origine)") or name, nil,
			isKept and { price = "Gratuite", owned = false,
				tip = name .. " : la livrée d'origine de cette voiture. Gratuite ; elle se voit sans peinture de caisse." } or nil)
		look.card = true

		local sw = grid:Add("MRPTuningSwatch")
		sw:Setup(look)
		sw:SetTall(S(160))

		local rec = { pnl = sw, layer = "skin", code = code, skinKept = isKept or nil }
		self.m_swatches[#self.m_swatches + 1] = rec

		if isKept then
			local r = self:Result()
			sw:SetSelected(r.skin == nil and not (r.primary or r.secondary or r.pearl))
		else
			sw:SetSelected(self:Result().skin == code)
		end

		if isstring(model) and model ~= "" then T.CarThumb(sw, model, { skin = n, groups = thumbGroups }) end

		sw.OnCursorEntered = function() self:ShowItem("skin", code, look) end
		sw.OnCursorExited = function() self:ShowItem(nil) end

		sw.DoClick = function()
			if not self:CanEdit() then
				if self:CanSuggest() and not isKept then return self:SetCart("skin", code) end

				return MRP.Notify and MRP.Notify("Le mécanicien compose : réagissez avec les boutons.", "info")
			end

			if look.locked then return MRP.Notify and MRP.Notify(look.locked, "warning") end

			if isKept then
				 
				self:DropExclusive("skin", "1", true)
				self:SetCart("skin", "1")
			else
				self:SetCart("skin", code)
			end
		end
	end
end

function STUDIO:BuildGlass(list, layer)
	heading(list, "Teinte", "Plus le niveau est haut, moins on voit l'habitacle. Les optiques restent claires.")

	local col = list:Add("MRPColumn")
	col:SetGap(MRP.Space.XXS)

	for _, t in ipairs(T.WindowTints or {}) do
		local code = "g" .. t.level

		 
		local alpha = tonumber(t.alpha) or (tonumber(t.percent) and t.percent / 100) or math.Clamp(t.level * 0.25, 0, 1)
		local v = math.floor(235 * (1 - alpha))
		local look = self:LookFor("glass", code, t.name, { Color(v, v, v + 6) })
		look.list = true

		self:AddSwatch(col, "glass", code, look)
	end
end

 
 
 


















function STUDIO:BuildCart()
	local cart = self.Cart
	if not IsValid(cart) then return end

	cart:Clear()

	local session = self.m_session
	local totals, lines, labour = self:CartTotals()
	local total = totalText(totals, labour, #lines > 0)
	local onRecap = self.m_layer == RECAP

	local pad = S(MRP.Space.SM)
	local sumH = draw.GetFontHeight(MRP.Font[F.BodyStrong]) + S(MRP.Space.XXS) * 2
	local rowH = S(COMPACT.height)

	cart:SetTall(pad * 2 + sumH + S(MRP.Space.XS) + rowH)

	cart.Paint = function(_, w, h)
		MRP.PaintSurface(nil, 0, 0, w, h, "elevated", S(MRP.Radius.LG))
	end

	local inner = vgui.Create("Panel", cart)
	inner:Dock(FILL)
	inner:DockPadding(pad, pad, pad, pad)

	 
	local summary = vgui.Create("DButton", inner)
	summary:Dock(TOP)
	summary:SetTall(sumH)
	summary:SetText("")

	local sumText

	if #lines == 0 then
		sumText = (session and not self:CanCompose()) and "Projet vide : le mécanicien n'a encore rien posé"
			or "Projet vide : survolez une teinte pour l'essayer, cliquez pour l'ajouter"
	else
		sumText = "Projet : " .. (self:CartCountText() or ("%d ligne%s"):format(#lines, #lines > 1 and "s" or ""))
			.. (total and (" - " .. total) or " - déjà réglé")
			.. ((labour > 0) and " (main-d'œuvre comprise)" or "")
	end

	local canOpenRecap = not onRecap and self:CanNavigate()

	summary:SetCursor(canOpenRecap and "hand" or "arrow")
	if canOpenRecap then summary:MRPTooltip("Voir le récapitulatif") end

	summary.Paint = function(pnl, w, h)
		local hover = canOpenRecap and pnl:IsHovered()
		local col = #lines > 0 and (hover and MRP.Color.Accent or MRP.Color.Text) or MRP.Color.TextMuted
		local x = 0

		if #lines > 0 then
			local ic = S(20)
			MRP.Icon("palette", 0, (h - ic) / 2, ic, MRP.Color.Accent)
			x = ic + S(MRP.Space.XS)
		end

		local linkW = canOpenRecap and (MRP.TextWidth("Récapitulatif", MRP.Font[F.Body]) + S(MRP.Space.SM)) or 0

		MRP.Draw.Text(MRP.Truncate(sumText, MRP.Font[F.BodyStrong], w - x - linkW), MRP.Font[F.BodyStrong], x, h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if canOpenRecap then
			MRP.Draw.Text("Récapitulatif", MRP.Font[F.Body], w, h / 2, hover and MRP.Color.Accent or MRP.Color.TextSoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end

	summary.DoClick = function()
		if canOpenRecap then self:GoLayer(RECAP) end
	end

	local row = vgui.Create("Panel", inner)
	row:Dock(BOTTOM)
	row:SetTall(rowH)

	local function button(label, icon, variant, dock, tip, fn)
		local b = vgui.Create("MRPButton", row)
		b:Dock(dock)
		compact(b)
		b:SetVariant(variant)
		if icon then b:SetIcon(icon) end
		b:SetLabel(label)

		if dock ~= FILL then
			b:SizeToLabel()
			b:DockMargin(dock == RIGHT and S(MRP.Space.XS) or 0, 0, dock == LEFT and S(MRP.Space.XS) or 0, 0)
		end

		if tip then b:MRPTooltip(tip) end
		b.DoClick = fn

		return b
	end

	 
	if not self:CanNavigate() then
		if session and session.role == "client" then
			local other

			for _, r in ipairs(T.SessionReactions or {}) do
				if r.id == 5 then other = r end
			end

			if other then
				button(other.label, other.icon, "ghost", LEFT, "Demander au mécanicien de vous montrer autre chose.", function()
					T.SessionReact(other.id)
				end)
			end

			local ready = button(session.quote and "Devis reçu : répondez dans sa fenêtre" or "Prêt pour le devis", session.quote and "message" or "check",
				"primary", FILL, "Prévenir le mécanicien que le projet vous convient : c'est lui qui envoie le devis.", function()
					T.SessionReact(4)
				end)

			ready:SetEnabled(#lines > 0 and not session.quote)
		else
			local watch = button("Vous regardez l'essai", "eye", "ghost", FILL, nil, function() end)
			watch:SetEnabled(false)
		end

		return
	end

	 
	local prev = self:StepAt(-1)
	local back = button("Précédent", "chevronleft", "ghost", LEFT, prev and ("Revenir à : " .. prev.name) or nil, function()
		if prev then self:GoLayer(prev.id) end
	end)
	back:SetEnabled(prev ~= nil)

	if onRecap then
		 
		local go = button("", "check", "primary", FILL, nil, function() self:Submit(totals, labour,
			(#lines > 0 and labour > 0) and (" (main-d'œuvre %s comprise)"):format(T.Money(labour)) or "") end)

		local suffix = total and (" : " .. total) or ""

		local pots = session and self:PotsInfo()

		if pots and pots.missing > 0 and not pots.over then
			 
			 
			go:SetIcon("bag")
			go:SetLabel(("Acheter %d pot%s (%s) et envoyer"):format(pots.missing, pots.missing > 1 and "s" or "", T.Money(pots.cost)))
			go:MRPTooltip(("Il vous manque %d pot%s de peinture : ils sont achetés au Magasin (%s), puis le devis part au client."
				.. " Vous fixez votre main-d'œuvre juste avant."):format(pots.missing, pots.missing > 1 and "s" or "", T.Money(pots.cost)))
		elseif session then
			go:SetIcon("message")
			go:SetLabel((session.quote and "Renvoyer le devis" or "Envoyer le devis") .. suffix)
			go:MRPTooltip("Le projet part en devis au client ; vous fixez votre main-d'œuvre juste avant.")
		elseif self.m_mode == "mechanic" then
			go:SetIcon("message")
			go:SetLabel("Proposer au client" .. suffix)
		elseif self.m_mode == "request" then
			go:SetIcon("message")
			go:SetLabel("Ajouter à ma demande" .. suffix)
			go:MRPTooltip("Rien n'est payé : la carrosserie rejoint votre demande, que vous envoyez depuis l'atelier.")
		else
			go:SetLabel("Valider" .. suffix)
			if labour > 0 and #lines > 0 then go:MRPTooltip("Main-d'œuvre de l'atelier comprise : " .. T.Money(labour)) end
		end

		 
		 
		local blocked = lockedLine(lines)

		if blocked then
			go:SetIcon("lock")
			go:SetLabel("À débloquer : " .. blocked.layer.name)
			go:MRPTooltip(blocked.unlock .. ". Retirez la couche, ou débloquez la catégorie" .. (self:UnlockMine() and "." or " (le client, sur son compte)."))
		end

		go:SetEnabled(#lines > 0 and not (pots and pots.over) and not blocked)

		return
	end

	







	local nxt = self:StepAt(1)

	if nxt then
		button("Passer cette étape", "chevronright", "outline", RIGHT,
			self:StepInCart(self.m_layer) and "Aller à l'étape suivante : ce que vous avez choisi ici reste au projet."
				or "Ne rien changer ici et aller à l'étape suivante.", function()
			self:GoLayer(nxt.id)
		end):SetIconRight(true)
	end

	local fwd = button(nxt and (nxt.id == RECAP and "Récapitulatif" or ("Suivant : " .. nxt.short)) or "Suivant", "chevronright", "primary", FILL,
		nxt and ("Étape suivante : " .. nxt.name) or nil, function()
			if nxt then self:GoLayer(nxt.id) end
		end)
	fwd:SetIconRight(true)
	fwd:SetEnabled(nxt ~= nil)
end

 
function STUDIO:CartItems()
	local items = {}

	 
	for _, layer in ipairs(T.JobLayers or T.PaintLayers) do
		local code = self.m_cart[layer.id]
		if code then items[#items + 1] = { layer.slot, code } end
	end

	return items
end

 
 
 
local function writeItems(items)
	net.WriteUInt(math.min(#items, 31), 5)

	for _, it in ipairs(items) do
		MRP.Net.WriteString(it[1], 32)
		MRP.Net.WriteString(it[2], 16)
	end
end

function STUDIO:Submit(totals, labour, labourText)
	local items = self:CartItems()
	if #items == 0 then return end

	 
	local _, lines = self:CartTotals()
	local blocked = lockedLine(lines)

	if blocked then
		return MRP.Notify and MRP.Notify(blocked.unlock, "warning")
	end

	 
	 
	local session = self.m_session

	if session then
		if session.role == "mech" then
			local pots = self:PotsInfo()
			local buy = pots ~= nil and pots.missing > 0 and not pots.over

			T.AskLabour({
				title = "Carrosserie : " .. #items .. " couche" .. (#items > 1 and "s" or "")
					.. (buy and (" - %d pot%s acheté%s (%s)"):format(pots.missing, pots.missing > 1 and "s" or "", pots.missing > 1 and "s" or "",
						T.Money(pots.cost)) or ""),
				costLabel = "Peinture",
				cost = totals.money,
				costText = totals.money == 0 and "Déjà au stock du client" or nil,
				currency = "money",
				self = session.self,
				max = session.labourMax,
				 
				tariff = T.TariffLabour and (T.TariffLabour(LocalPlayer(), { paint = #items }, self:Class())) or nil,
				tariffNote = T.LabourCoefNote and T.LabourCoefNote(self:Class()) or nil,
				tariffText = ("Pose : %d couche%s"):format(#items, #items > 1 and "s" or ""),
			}, function(lab, margin)
				T.SessionQuoteSend(lab, margin, buy)
			end)
		end

		return
	end

	 
	 
	if self.m_mode == "request" then
		local atelier = self.m_atelier
		local req = {}

		for _, it in ipairs(items) do
			local layer = T.PaintLayerBySlot[it[1]]
			if layer then req[#req + 1] = { layer.id, it[2] } end
		end

		if IsValid(atelier) then
			atelier.m_paintReq = #req > 0 and req or nil
			atelier:BuildCartBar()
		end

		if MRP.Notify then MRP.Notify(("Carrosserie ajoutée à votre demande : %d couche%s."):format(#req, #req > 1 and "s" or ""), "success") end

		self:Close()

		return
	end

	if self.m_mode == "mechanic" then
		T.AskLabour({
			title = "Carrosserie : " .. #items .. " couche" .. (#items > 1 and "s" or ""),
			costLabel = "Peinture",
			cost = totals.money,
			costText = totals.money == 0 and "Déjà au stock du client" or nil,
			currency = "money",
			self = T.Client.extra.self,
			max = T.Client.extra.labourMax,
			tariff = T.TariffLabour and (T.TariffLabour(LocalPlayer(), { paint = #items }, self:Class())) or nil,
			tariffNote = T.LabourCoefNote and T.LabourCoefNote(self:Class()) or nil,
			tariffText = ("Pose : %d couche%s"):format(#items, #items > 1 and "s" or ""),
		}, function(lab, margin)
			net.Start("mrp_tuning.PaintQuote")
				writeItems(items)
				net.WriteUInt(math.max(0, math.floor(tonumber(lab) or 0)), 32)
				net.WriteUInt(math.Clamp(math.floor(tonumber(margin) or 0), 0, 255), 8)
			net.SendToServer()

			if not IsValid(self) then return end

			self.m_cart = {}
			self:Close()
		end)

		return
	end

	 
	local msg = (totals.money > 0 and ("Peinture : %s"):format(T.FormatPrice(totals.money, "money")) or "Tout est déjà débloqué")
		.. labourText .. "."

	MRP.Confirm("Cabine de peinture", msg, function()
		net.Start("mrp_tuning.PaintCart")
			net.WriteUInt(self.m_vehicle, 32)
			writeItems(items)
		net.SendToServer()

		if not IsValid(self) then return end

		self.m_cart = {}
		self:BuildSteps()
		self:BuildContent()
		self:BuildCart()
		self:UpdatePreview()
	end, { confirmLabel = "Valider" })
end

vgui.Register("MRPTuningPaintStudio", STUDIO, "MRPFrame")

 
 
 











local PHOTO_CHUNK, PHOTO_EVERY, PHOTO_MAX = 16000, 0.08, 900000

function STUDIO:CanPhoto()
	return not self.m_session and self.m_mode == "npc" and T.PhotoEnabled ~= nil and T.PhotoEnabled()
end

function STUDIO:TakePhoto()
	if T.PhotoBusy and RealTime() < T.PhotoBusy then
		return MRP.Notify and MRP.Notify("Une photo est déjà en cours d'envoi.", "info")
	end

	local wait = (T.PhotoNext or 0) - RealTime()

	if wait > 0 then
		return MRP.Notify and MRP.Notify(("Prochaine photo dans %d s."):format(math.ceil(wait)), "info")
	end

	if not (IsValid(self.Viewer) and self.Viewer.CapturePhoto) then return end

	local vehicleId = self.m_vehicle
	T.PhotoBusy = RealTime() + 2

	self.Viewer:CapturePhoto(function(data)
		if not data or #data < 1000 or #data > PHOTO_MAX then
			T.PhotoBusy = nil
			return MRP.Notify and MRP.Notify("La photo n'a pas pu être prise.", "warning")
		end

		T.SendPhoto(vehicleId, data)
	end)
end

function T.SendPhoto(vehicleId, data)
	local n = math.ceil(#data / PHOTO_CHUNK)

	net.Start("mrp_tuning.Photo")
		net.WriteUInt(1, 2)
		net.WriteUInt(vehicleId or 0, 32)
		net.WriteUInt(#data, 24)
		net.WriteUInt(tonumber(util.CRC(data)) or 0, 32)
	net.SendToServer()

	T.PhotoBusy = RealTime() + n * PHOTO_EVERY + 2
	T.PhotoNext = RealTime() + (T.PhotoCooldown and T.PhotoCooldown() or 120)

	if MRP.Play then MRP.Play("Click") end
	if MRP.Notify then MRP.Notify("Clic ! La photo part sur le Discord du serveur…", "info") end

	local i = 0

	 
	timer.Create("MRP_Tuning.Photo", PHOTO_EVERY, n, function()
		i = i + 1

		local part = string.sub(data, (i - 1) * PHOTO_CHUNK + 1, i * PHOTO_CHUNK)

		net.Start("mrp_tuning.Photo")
			net.WriteUInt(2, 2)
			net.WriteUInt(i, 8)
			net.WriteUInt(#part, 16)
			net.WriteData(part, #part)
		net.SendToServer()
	end)
end

 
 
 


















function STUDIO:OrgLivery()
	if self.m_session or self.m_mode == "mechanic" then return nil end

	local fn = MRP_Gang and MRP_Gang.LiveryForMe

	return isfunction(fn) and fn() or nil
end

function STUDIO:ApplyOrgLivery()
	local liv = self:OrgLivery()

	if not liv then
		return MRP.Notify and MRP.Notify("Votre organisation n'a pas de couleurs de véhicule.", "info")
	end

	local offered = {}
	for _, l in ipairs(self:Layers()) do offered[l.id] = true end

	local fitted = self:Fitted()
	local vip, level = self:Vip(), self:Level()
	local added, same, skipped = 0, 0, {}

	local function skip(name, why)
		skipped[#skipped + 1] = ("%s (%s)"):format(string.lower(name or "couche"), why or "refusée")
	end

	local function put(id, code)
		if fitted[id] == code then
			self.m_cart[id] = nil
			same = same + 1
		else
			self.m_cart[id] = code
			added = added + 1
		end
	end

	 
	 
	for _, layer in ipairs(T.PaintLayers) do
		local code = liv[layer.id]

		if code and layer.kind ~= "skin" then
			local allowed, why = T.PaintAllowed(vip, level, layer.id, code)

			if not offered[layer.id] then
				skip(layer.name, "absente sur ce modèle")
			elseif layer.id == "rims" and self.m_rimsOK == false then
				skip(layer.name, "roues d'un seul bloc")
			elseif not allowed then
				skip(layer.name, why)
			elseif self:UnlockLock(layer.id, code) then
				skip(layer.name, "à débloquer dans la boutique")
			elseif layer.id == "pearl" and T.PearlFits and not T.PearlFits(self:Result().primary) then
				skip(layer.name, "invisible sur cette finition")
			else
				put(layer.id, code)
				self:DropExclusive(layer.id, code)
			end
		end
	end

	 
	 
	local max = self:StickerMax()

	for _, layer in ipairs(T.StickerLayers or {}) do
		local code = liv[layer.id]

		if code then
			local spec = T.ParsePaint(layer.id, code)
			local result = self:Result()
			local name = layer.name or "Sticker"
			local allowed, why = T.PaintAllowed(vip, level, layer.id, code)

			if not (spec and T.StickerEnabled(spec.sticker)) then
				skip(name, "plus proposé")
			elseif self:PlaceState(layer.place) == false then
				skip(name, "emplacement absent sur ce modèle")
			elseif not allowed then
				skip(name, why)
			elseif result[layer.id] == nil and #T.StickerList(result) >= max then
				skip(name, ("%d stickers au plus"):format(max))
			else
				put(layer.id, code)
			end
		end
	end

	 
	 
	self.m_stickerMemo = nil
	self.m_hover = nil

	local text

	if added == 0 and #skipped == 0 then
		text = same > 0 and "Cette voiture porte déjà les couleurs de l'organisation."
			or "Rien de nouveau à poser."
	else
		text = added > 0 and ("Couleurs de l'organisation au projet : %d couche%s."):format(added, added > 1 and "s" or "")
			or "Rien de nouveau à poser."

		if #skipped > 0 then
			text = text .. " Laissé de côté : " .. table.concat(skipped, ", ", 1, math.min(#skipped, 3))
				.. (#skipped > 3 and (" et %d autre%s"):format(#skipped - 3, #skipped > 4 and "s" or "") or "") .. "."
		end
	end

	if MRP.Notify then MRP.Notify(text, #skipped > 0 and "warning" or (added > 0 and "success" or "info"), #skipped > 0 and 8 or nil) end

	if added > 0 then
		self:Refresh()
		self:GoLayer(RECAP)
	end
end

 
 
 

function T.OpenPaintStudio(atelier)
	if IsValid(T.StudioUI) then T.StudioUI:Remove() end
	if not IsValid(atelier) or not atelier:Vehicle() then return end

	 
	 
	 
	if atelier:Mode() == "mechanic" and T.SessionStartRequest then
		T.SessionStartRequest()

		return
	end

	local frame = vgui.Create("MRPTuningPaintStudio")
	frame:SetShowLogo(true)

	if atelier.m_noWorld then
		 
		frame:SetSize(ScrW(), ScrH())
		frame:SetRadius(0)
		frame:SetDraggable(false)
	else
		frame:SetResponsiveSize(0.94, 0.92, 1100, 680, 1840, 1060)
	end

	frame:Setup(atelier)

	 
	 
	if atelier:Mode() == "request" and atelier.m_paintReq then
		for _, it in ipairs(atelier.m_paintReq) do frame.m_cart[it[1]] = it[2] end
	end

	frame:Open()

	








	atelier.m_underStudio = true
	atelier:SetVisible(false)
	if IsValid(atelier.m_backdrop) then atelier.m_backdrop:SetVisible(false) end

	frame.OnClose = function()
		T.StudioUI = nil

		if IsValid(atelier) and atelier.m_underStudio then atelier:Reveal() end
	end

	T.StudioUI = frame
end

 
 
 
 
 
function T.OpenSessionStudio(sess)
	if not sess then return nil end

	 
	 
	local margin = S(MRP.Space.MD)
	 
	 
	local w = math.Clamp(S(840), math.min(S(460), ScrW() * 0.5), ScrW() * 0.5)
	local h = ScrH() - margin * 2

	local frame = vgui.Create("MRPTuningPaintStudio")
	frame:SetModal(false)
	frame:SetDraggable(false)
	frame:SetShowLogo(false)
	frame:SetIcon("palette")
	frame:SetBodyPadding(MRP.Space.MD)
	frame:SetSize(w, h)

	




	frame.HeaderHeight = function() return S(52) end
	frame.Header:SetTall(S(52))

	frame.PaintHeader = function(pnl, x, y, hw, hh)
		local pad = S(MRP.Space.MD)
		local cx, cy = x + pad, y + hh / 2
		local size = S(20)

		MRP.Icon("palette", cx, cy - size / 2, size, MRP.Color.Primary)
		cx = cx + size + S(MRP.Space.SM)

		local sub = pnl:GetSubtitle()
		local maxW = hw - (cx - x) - pad - S(34)

		MRP.Draw.Text(pnl:GetTitle() or "", MRP.Font[F.Title], cx, sub and cy - S(9) or cy, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if sub then
			MRP.Draw.Text(MRP.Truncate(sub, MRP.Font[F.Caption], maxW), MRP.Font[F.Caption], cx, cy + S(10), MRP.Color.TextMuted,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		MRP.Draw.Box(x, y + hh - S(1), hw, S(1), MRP.Color.Border)
	end

	frame.PerformLayout = function(pnl, pw, ph)
		local base = vgui.GetControlTable("MRPFrame")
		if base and base.PerformLayout then base.PerformLayout(pnl, pw, ph) end

		if IsValid(pnl.CloseButton) then
			local size = S(COMPACT.height)

			pnl.CloseButton:SetSize(size, size)
			pnl.CloseButton:SetPos(pw - size - S(MRP.Space.SM), (S(52) - size) / 2)
		end
	end

	frame:SetupSession(sess)
	frame:Open()

	 
	 
	frame:SetPos(ScrW() - w - margin, margin)
	frame:SetKeyboardInputEnabled(false)

	 
	frame.OnClose = function()
		if not sess.closing then T.SessionLeaveRequest() end
	end

	if IsValid(frame.CloseButton) then
		frame.CloseButton.DoClick = function()
			if sess.role == "mech" and not sess.self then
				if IsValid(sess.confirm) then return end

				sess.confirm = MRP.Confirm("Fermer la cabine ?", "Le client et les spectateurs en sortiront aussi. Le panier est perdu s'il n'est pas parti en devis.",
					function() if IsValid(frame) then frame:Close() end end, { confirmLabel = "Fermer la cabine", variant = "danger" })
			else
				frame:Close()
			end
		end
	end

	 
	 
	frame.OnKeyCodePressed = function() end

	return frame
end

 
 
hook.Add("MRP_Tuning.Garage", "mrp_tuning.StudioPots", function()
	local sess = T.Session
	local s = sess and sess.studio

	if IsValid(s) and s.m_layer == RECAP then
		s:BuildContent()
		s:BuildCart()
	end
end)

 
hook.Add("MRP_Tuning.State", "mrp_tuning.Studio", function()
	local s = T.StudioUI
	if not IsValid(s) then return end

	s:BuildSteps()
	s:BuildContent()
	s:BuildCart()
	s:UpdatePreview()
end)

 
 
 
hook.Add("MRP_Tuning.UnlockChanged", "mrp_tuning.Studio", function()
	local sess = T.Session
	local a, b = T.StudioUI, sess and sess.studio

	if IsValid(a) and a.CheckUnlocks then a:CheckUnlocks() end
	if IsValid(b) and b ~= a and b.CheckUnlocks then b:CheckUnlocks() end
end)

