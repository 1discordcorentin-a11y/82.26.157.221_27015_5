-- oink.industries
-- lua source: addons/mrp_permis/lua/mrp_permis/cl_code.lua


























MRP_Permis = MRP_Permis or {}

MRP_Permis.State = MRP_Permis.State or { cats = {}, drive = true }

local S = MRP.Screen
local Col = S.Col

local W, H = 640, 360
local PAD = 16
local HEAD = 46
local CT = HEAD + 12           

local PER_PAGE = 3             
local CARD_H, CARD_GAP = 80, 8
local LETTERS = { "A", "B", "C", "D" }

 
 
local V = MRP_Permis.Vue or { ent = nil, page = 1 }
MRP_Permis.Vue = V

local cur           

 
 
 

 
local function hit(id, x, y, w, h)
	if not S.Hover(x, y, w, h) then return false, false end

	S.HotEnt = cur
	S.HotID = id
	S.HotFrame = FrameNumber()

	if S.Click then
		S.Click = false
		MRP.Play("Click")
		return true, true
	end

	return false, true
end

local function fit(text, font, w) return S.Fit(tostring(text or ""), font, w) end

local function sys(text, x, y, col, ax)
	S.Text(text, MRP.Font.MonoSmall, x, y, col or Col("Muted"), ax or TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function armed(id) return V.confirm and V.confirm.id == id and V.confirm.t > RealTime() end
local function arm(id) V.confirm = { id = id, t = RealTime() + 3 } end

local function findCat(id)
	for _, cat in ipairs(MRP_Permis.State.cats or {}) do
		if cat.id == id then return cat end
	end
end

local function startCode(cat)
	V.cat = cat.id

	net.Start("mrp_permis.CodeStart")
		MRP.Net.WriteString(cat.id, 8)
	net.SendToServer()
end

 
local function startDrive(cat)
	net.Start("mrp_permis.DriveStart")
		MRP.Net.WriteString(cat.id, 8)
		net.WriteUInt(0, 16)    
	net.SendToServer()

	S.Unfocus()
end

 
 
 

 
 
 
local function header(title, right, rightCol, onClose)
	S.Rect(0, 0, W, HEAD, 0, Col("Raise"))
	S.Rect(0, HEAD - 1, W, 1, 0, Col("Border"))

	S.Icon("license", PAD, (HEAD - 22) / 2, 22, MRP.Color.Primary)
	S.Text(title, MRP.Font.H3, PAD + 32, HEAD / 2, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if right and right ~= "" then
		S.Text(right, MRP.Font.SmallStrong, W - PAD - 30 - 12, HEAD / 2, rightCol or Col("Soft"),
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	if S.IconButton("close", W - PAD - 30, 8, 30, 30, "close", { size = 0.5 }) then
		if onClose then onClose() else S.Unfocus() end
	end
end

 
 
 

local function veille(ent)
	local acc = MRP.Color.Primary

	S.Rect(0, 0, W, H, 0, Col("Bg"))
	S.Rect(0, 0, W, 4, 0, acc)

	S.Icon("license", PAD + 20, 70, 48, acc)
	S.Text("Auto-école", MRP.Font.H1, PAD + 84, 94, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	sys("CODE DE LA ROUTE - ÉPREUVE DE CONDUITE", PAD + 86, 130, Col("Soft"))

	S.Text("Le code se passe ici, sur cet ordinateur.", MRP.Font.Body, PAD + 26, 196, Col("Text"),
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	S.Text("La conduite ensuite, sur un parcours en ville.", MRP.Font.Body, PAD + 26, 224, Col("Soft"),
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	 
	local mine = V.q and V.qEnt == ent

	if math.floor(RealTime() * 2) % 2 == 0 then S.Rect(PAD + 26, 268, 12, 20, 2, mine and MRP.Color.Warning or acc) end
	sys("[" .. MRP.Upper(MRP.Keys.Bind("+use")) .. (mine and "] REPRENDRE L'EXAMEN" or "] COMMENCER"), PAD + 48, 278, mine and MRP.Color.Warning or Col("Muted"))

	sys((MRP.Time and MRP.Time.Now and MRP.Time.Now()) or os.date("%H:%M"), W - PAD, H - 18, Col("Muted"), TEXT_ALIGN_RIGHT)
end

 
 
 

 
local function nextStep(cats)
	for _, cat in ipairs(cats) do
		if not cat.got then
			if not cat.code then return "code." .. cat.id end
			if (cat.courses or 0) > 0 then return "drive." .. cat.id end
		end
	end
end

local function category(cat, y, lead)
	local x, w = PAD, W - PAD * 2
	local done = cat.got
	local strip = done and MRP.Color.Success or cat.code and MRP.Color.Info or Col("Track")

	S.Rect(x, y, w, CARD_H, MRP.Radius.MD, Col("Raise"))
	S.Rect(x, y, 3, CARD_H, 2, strip)

	local bw = done and 0 or 196 + 8 + 176
	local tw = w - 28 - bw - 12

	S.Text(fit(("Permis %s - %s"):format(cat.id, cat.name), MRP.Font.BodyStrong, tw), MRP.Font.BodyStrong,
		x + 16, y + 26, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local sub

	if done then
		sub = ("Obtenu le %s"):format(os.date("%d/%m/%Y", cat.at or 0))
	elseif not cat.code then
		sub = cat.desc ~= "" and cat.desc or "Le code, puis la conduite."
	elseif (cat.courses or 0) <= 0 then
		sub = "Code obtenu. Aucun parcours de conduite pour l'instant."
	else
		sub = "Code obtenu. Reste la conduite."
	end

	S.Wrap(sub, MRP.Font.Small, x + 16, y + 42, tw, Col("Soft"), 2)

	if done then
		local label = "Obtenu"
		local cw = S.TextW(label, MRP.Font.SmallStrong) + 40

		S.Rect(x + w - 14 - cw, y + (CARD_H - 30) / 2, cw, 30, MRP.Radius.SM, MRP.Alpha(MRP.Color.Success, 40))
		S.Icon("check", x + w - 14 - cw + 10, y + (CARD_H - 16) / 2, 16, MRP.Color.Success)
		S.Text(label, MRP.Font.SmallStrong, x + w - 14 - cw + 32, y + CARD_H / 2, MRP.Color.Success,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		return
	end

	local by = y + (CARD_H - 36) / 2
	local dx = x + w - 14 - 176
	local cx = dx - 8 - 196

	local codeLabel = cat.code and "Code obtenu"
		or (cat.price or 0) > 0 and ("Passer le code (%s)"):format(MRP.Money(cat.price))
		or "Passer le code"

	if S.Button("code." .. cat.id, cx, by, 196, 36, codeLabel, {
		variant = lead == "code." .. cat.id and "primary" or "ghost",
		icon = cat.code and "check" or "license", font = MRP.Font.SmallStrong, disabled = cat.code == true,
	}) then
		startCode(cat)
	end

	if S.Button("drive." .. cat.id, dx, by, 176, 36, "Passer la conduite", {
		variant = lead == "drive." .. cat.id and "primary" or "ghost",
		icon = "chevronright", font = MRP.Font.SmallStrong,
		disabled = not cat.code or (cat.courses or 0) <= 0,
	}) then
		startDrive(cat)
	end
end

local function accueil()
	local st = MRP_Permis.State
	local right, rightCol

	if (st.susp or 0) > 0 then
		right, rightCol = "Permis suspendu", MRP.Color.Danger
	elseif st.points then
		right = ("%d / %d points"):format(st.points, st.max or st.points)
		rightCol = st.points <= 3 and MRP.Color.Warning or nil
	end

	S.Rect(0, 0, W, H, 0, Col("Bg"))
	header("Auto-école", right, rightCol)

	local cats = st.cats or {}

	if #cats == 0 then
		S.Icon("license", W / 2 - 20, 130, 40, Col("Muted"))
		S.Text("Aucune catégorie", MRP.Font.BodyStrong, W / 2, 196, Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		S.Text("L'auto-école n'a rien à proposer pour le moment.", MRP.Font.Small, W / 2, 222, Col("Muted"),
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end

	local pages = math.ceil(#cats / PER_PAGE)
	local page = math.Clamp(V.page or 1, 1, pages)
	V.page = page

	local lead = nextStep(cats)
	local y = CT

	for i = (page - 1) * PER_PAGE + 1, math.min(#cats, page * PER_PAGE) do
		category(cats[i], y, lead)
		y = y + CARD_H + CARD_GAP
	end

	local fy = H - 24

	sys("CLIC DROIT OU ESPACE : QUITTER", PAD, fy)

	if pages > 1 then
		local px = W - PAD - 104

		if S.Arrow("page.prev", px, fy - 14, 28, 28, "left", page <= 1) then V.page = page - 1 end
		S.Dots(px + 52, fy, page, pages)
		if S.Arrow("page.next", px + 76, fy - 14, 28, 28, "right", page >= pages) then V.page = page + 1 end
	end
end

 
 
 

 
local function answer(q, slot, text, x, y, w, h)
	local chosen = q.answered == slot
	local locked = q.answered ~= nil
	local pressed, hover = false, false

	if not locked then pressed, hover = hit("ans." .. slot, x, y, w, h) end

	local t = S.Motion((IsValid(cur) and cur:EntIndex() or 0) .. ":ans." .. slot, hover and 1 or 0)

	S.Rect(x, y, w, h, MRP.Radius.MD, MRP.Mix(Col("Raise"), Col("Track"), t))

	if chosen or t > 0.05 then
		S.Outline(x, y, w, h, MRP.Radius.MD, 2, MRP.Color.Primary)
	else
		S.Outline(x, y, w, h, MRP.Radius.MD, 1, Col("Border"))
	end

	local bs = 30
	local bx, byy = x + 12, y + (h - bs) / 2

	S.Rect(bx, byy, bs, bs, MRP.Radius.SM, chosen and MRP.Color.Primary or Col("Track"))
	S.Text(LETTERS[slot] or tostring(slot), MRP.Font.BodyStrong, bx + bs / 2, byy + bs / 2,
		chosen and MRP.Color.TextOnBrand or Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local font = MRP.Font.Body
	local tx, tw = bx + bs + 12, w - bs - 36
	local lineH = 24
	local two = S.TextW(text, font) > tw

	S.Wrap(text, font, tx, y + h / 2 - (two and lineH or lineH / 2), tw,
		locked and not chosen and Col("Muted") or Col("Text"), 2, lineH)

	 
	 
	if pressed then
		q.answered = slot

		net.Start("mrp_permis.CodeAnswer")
			net.WriteUInt(slot, 4)
		net.SendToServer()
	end
end

local function quitExam()
	if not armed("quit") then
		arm("quit")
		MRP.Play("ToggleOff")
		return
	end

	V.confirm = nil

	net.Start("mrp_permis.CodeQuit")
	net.SendToServer()
end

local function question(q)
	S.Rect(0, 0, W, H, 0, Col("Bg"))

	local right = ("Question %d sur %d - %d faute(s) sur %d"):format(q.index, q.total, q.faults, q.allowed)
	local rightCol = q.faults >= q.allowed and q.faults > 0 and MRP.Color.Warning or nil

	if armed("quit") then right, rightCol = "Encore une fois pour abandonner", MRP.Color.Danger end

	header("Code de la route", right, rightCol, quitExam)

	 
	local left = math.max(0, (q.deadline or 0) - CurTime())
	local frac = left / math.max(1, q.seconds or 1)
	local barCol = left <= 5 and MRP.Color.Danger or left <= 10 and MRP.Color.Warning or nil

	S.Bar(PAD, 60, W - PAD * 2 - 56, 6, frac, barCol)
	S.Text(("%d s"):format(math.ceil(left)), MRP.Font.SmallStrong, W - PAD, 63, barCol or Col("Soft"),
		TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	 
	local qy, qx, qw = 80, PAD, W - PAD * 2

	if isstring(q.img) and q.img ~= "" then
		local iw, ih = 208, 117

		S.Rect(PAD, qy, iw, ih, MRP.Radius.SM, Col("Raise"))

		local mat = MRP.Img and MRP.Img.IsValidURL and MRP.Img.IsValidURL(q.img) and MRP.Image(q.img)

		if mat and mat:Width() > 0 and mat:Height() > 0 then
			local k = math.min(iw / mat:Width(), ih / mat:Height())
			local dw, dh = mat:Width() * k, mat:Height() * k
			local K = S.K()

			MRP.Draw.Image(mat, (PAD + (iw - dw) / 2) * K, (qy + (ih - dh) / 2) * K, dw * K, dh * K)
		else
			S.Icon("license", PAD + iw / 2 - 16, qy + ih / 2 - 16, 32, Col("Muted"))
		end

		qx, qw = PAD + iw + 16, W - PAD * 2 - iw - 16
	end

	S.Wrap(tostring(q.txt or ""), MRP.Font.Title, qx, qy, qw, Col("Text"), 4)

	 
	local aw, ah, gap = (W - PAD * 2 - 10) / 2, 60, 8
	local ay = 214

	for slot, text in ipairs(q.answers or {}) do
		local col, row = (slot - 1) % 2, math.floor((slot - 1) / 2)

		answer(q, slot, tostring(text), PAD + col * (aw + 10), ay + row * (ah + gap), aw, ah)
	end
end

 
 
 

local function result(r)
	S.Rect(0, 0, W, H, 0, Col("Bg"))
	header(r.passed and "Code obtenu" or "Code ajourné")

	local tone = r.passed and MRP.Color.Success or MRP.Color.Danger

	S.Icon(r.passed and "success" or "error", W / 2 - 24, 74, 48, tone)
	S.Text(r.passed and "Vous avez le code" or "Ce sera pour la prochaine fois", MRP.Font.H2, W / 2, 154,
		Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	S.Text(("%d faute(s) sur %d questions"):format(r.faults, r.total), MRP.Font.Body, W / 2, 188,
		Col("Soft"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local cat = r.cat and findCat(r.cat)
	local canDrive = r.passed and cat and not cat.got and (cat.courses or 0) > 0

	S.Text(r.passed
		and (canDrive and "Reste l'épreuve de conduite." or "L'épreuve de conduite viendra ensuite.")
		or "Révisez, puis repassez l'examen.", MRP.Font.Small, W / 2, 214, Col("Muted"),
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local bw, bh, by = 200, 40, 262

	if canDrive then
		if S.Button("res.drive", W / 2 - bw - 6, by, bw, bh, "Passer la conduite",
			{ variant = "primary", icon = "chevronright" }) then
			V.result = nil
			startDrive(cat)
		end

		if S.Button("res.back", W / 2 + 6, by, bw, bh, "Retour à l'accueil", { icon = "chevronleft" }) then
			V.result = nil
		end
	elseif S.Button("res.back", W / 2 - bw / 2, by, bw, bh, "Retour à l'accueil", { icon = "chevronleft" }) then
		V.result = nil
	end
end

 
 
 

function MRP_Permis.DrawScreen(ent)
	local D = MRP.Device
	local eye = EyePos()

	if eye:DistToSqr(ent:GetPos()) > D.DrawDist * D.DrawDist then return end

	local surf = MRP_Permis.Config.Screen
	local o, ang, right, down, normal = S.Place(ent, surf)

	if (eye - o):Dot(normal) <= 0 then return end

	 
	 
	local mirrored = (MRP_Bodycam and MRP_Bodycam.LiveRendering) or (MRP_CCTV and MRP_CCTV.Rendering)

	local focused = not mirrored and S.Focused(ent) and V.ent == ent
	local cx, cy

	if focused then cx, cy = S.Aim(ent, o, right, down, normal, surf.width, W, H) end

	local tier = (not mirrored and S.Resolution) and S.Resolution(ent, o, right, surf.width, W) or 1

	cur = ent

	cam.Start3D2D(o, ang, S.Scale(surf.width, W, tier))
		S.Begin(ent, cx, cy, tier)

		if mirrored then
			S.Rect(0, 0, W, H, 0, Col("Bg"))
			S.Rect(0, 0, W, 4, 0, MRP.Color.Primary)
		elseif not focused then
			veille(ent)
		elseif V.q then
			question(V.q)
		elseif V.result then
			result(V.result)
		else
			accueil()
		end

		S.End()
	cam.End3D2D()

	cur = nil
end

 
 
 

net.Receive("mrp_permis.State", function()
	local data = MRP.Net.ReadTable(32000)

	if not istable(data) then return end

	MRP_Permis.State = {
		cats = data.cats or {}, drive = data.drive ~= false,
		points = tonumber(data.points), max = tonumber(data.max), susp = tonumber(data.susp) or 0,
	}
end)

 
net.Receive("mrp_permis.Open", function()
	local ent = net.ReadEntity()

	if not IsValid(ent) then return end

	V.ent = ent
	V.confirm = nil

	 
	if V.result and RealTime() - V.result.at > 120 then V.result = nil end

	MRP.Play("Click")

	if S.Focused() then S.Unfocus(true) end
	S.Focus(ent, MRP_Permis.Config.Screen)
end)

net.Receive("mrp_permis.CodeQuestion", function()
	local data = MRP.Net.ReadTable(16000)

	if not istable(data) then return end

	data.index = tonumber(data.index) or 1
	data.total = tonumber(data.total) or 1
	data.faults = tonumber(data.faults) or 0
	data.allowed = tonumber(data.allowed) or 0
	data.seconds = tonumber(data.seconds) or 45
	data.deadline = CurTime() + data.seconds

	V.q = data
	V.qEnt = V.ent
	V.result = nil
	V.confirm = nil
end)

net.Receive("mrp_permis.CodeEnd", function()
	local passed = net.ReadBool()
	local faults = net.ReadUInt(8)
	local total = net.ReadUInt(8)

	V.q, V.qEnt, V.confirm = nil, nil, nil
	V.result = { passed = passed, faults = faults, total = total, cat = V.cat, at = RealTime() }
end)

 
 
 
 
 
 
 
 

local KINDS = { info = true, success = true, warning = true, danger = true, brand = true }

local function momentSize()
	return MRP.SH(260), MRP.SH(58)
end

local function momentPaint(card, x, y, w, h, alpha)
	local d = card.data
	local pad = MRP.SH(10)
	local radius = MRP.SH(MRP.Radius.LG)

	MRP.Draw.Shadow(x, y, w, h, radius, MRP.Elevation.World)
	MRP.Draw.RoundedBox(x, y, w, h, radius, MRP.Alpha(MRP.Color.OverlayBg, 250 * alpha))
	MRP.Draw.Outline(x, y, w, h, radius, MRP.SH(MRP.Stroke.Hair), MRP.Fade(MRP.Color.OverlayBorder, alpha))

	 
	surface.SetAlphaMultiplier(alpha)

	MRP.Draw.Spark(x, y, MRP.Spark.Small)

	local box = MRP.SH(28)
	local ix, iy = x + pad, y + (h - box) * 0.5

	MRP.Draw.GradientRounded(ix, iy, box, box, MRP.SH(MRP.Radius.MD), MRP.Grad.Brand)
	MRP.Icon("license", ix + (box - MRP.SH(14)) * 0.5, iy + (box - MRP.SH(14)) * 0.5, MRP.SH(14), MRP.Color.OverlayInk)

	surface.SetAlphaMultiplier(1)

	local tx = ix + box + MRP.SH(9)
	local tw = x + w - pad - tx

	draw.SimpleText("AUTO-ÉCOLE", MRP.Font.HudMicro, tx, y + pad,
		MRP.Alpha(MRP.Brand.Peach, 255 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	draw.SimpleText(MRP.Truncate(d.title or "", MRP.Font.HudTitle, tw), MRP.Font.HudTitle, tx, y + pad + MRP.SH(12),
		MRP.Alpha(MRP.Color.OverlayText, 255 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	if d.sub and d.sub ~= "" then
		draw.SimpleText(MRP.Truncate(d.sub, MRP.Font.HudText, tw), MRP.Font.HudText, tx, y + pad + MRP.SH(28),
			MRP.Alpha(MRP.Color.Success, 255 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
end

net.Receive("mrp_permis.Notify", function()
	local d = MRP.Net.ReadTable(4000)

	if not istable(d) or not isstring(d.text) then return end

	MRP.Notify({
		title = isstring(d.title) and MRP.Cut(d.title, 48) or nil,
		text = MRP.Cut(d.text, 240),
		kind = KINDS[d.kind] and d.kind or "info",
		icon = isstring(d.icon) and d.icon or nil,
		life = tonumber(d.life) and math.Clamp(tonumber(d.life), 2, 15) or nil,
	})

	local m = d.moment

	if istable(m) and isstring(m.title) and MRP.Moment then
		MRP.Moment.Push({
			key = "mrp_permis",
			hold = 5,
			data = { title = MRP.Cut(m.title, 48), sub = isstring(m.sub) and MRP.Cut(m.sub, 64) or nil },
			size = momentSize,
			paint = momentPaint,
			show = function() MRP.Play("Brand", true) end,
		})
	end
end)

hook.Add("Think", "MRP_Permis.Screen", function()
	if V.ent and (not IsValid(V.ent) or not S.Focused(V.ent)) then
		V.ent = nil

		 
		net.Start("mrp_permis.Leave")
		net.SendToServer()
	end
end)

