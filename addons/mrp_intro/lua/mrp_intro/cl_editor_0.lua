-- oink.industries
-- lua source: addons/mrp_intro/lua/mrp_intro/cl_editor.lua



















MRP_Intro = MRP_Intro or {}

local CFG = MRP_Intro.Config
local Path = MRP_Intro.Path







local GIZMO = {
	Path   = MRP.Brand.Coral,    
	Aim    = MRP.Brand.Peach,    
	Marker = MRP.Color.Info,     
}

 
 
 

 
function MRP_Intro.Saved()
	return MRP.Sync.Get(MRP_Intro.SyncKey) or {}
end

local function freshDraft()
	local shots = {}

	for i, shot in ipairs(MRP_Intro.Saved()) do shots[i] = table.Copy(shot) end

	return { shots = shots, dirty = false }
end

local function draft()
	MRP_Intro.Draft = MRP_Intro.Draft or freshDraft()

	return MRP_Intro.Draft
end

local function newShot(part)
	return {
		part = part,
		layout = part == "show" and "title" or "card",
		ease = "smooth",
		duration = part == "show" and 8 or 10,
		fade = true,
		caption = "",
		title = "",
		text = "",
		icon = part == "tour" and "info" or nil,
		keys = {},
	}
end

 
local function touch(shot)
	shot._path = nil

	MRP_Intro.Draft.dirty = true
end

 
 
 
local function reorder(shots)
	table.sort(shots, function(a, b)
		local pa, pb = a.part == "tour" and 1 or 0, b.part == "tour" and 1 or 0

		if pa ~= pb then return pa < pb end

		return (a._order or 0) < (b._order or 0)
	end)
end

local function renumber(shots)
	for i, shot in ipairs(shots) do shot._order = i end
end

 
local function bare(shots)
	local out = {}

	for i, shot in ipairs(shots) do
		local copy = {}

		for k, v in pairs(shot) do
			if not string.StartWith(k, "_") then copy[k] = istable(v) and table.Copy(v) or v end
		end

		out[i] = copy
	end

	return out
end

local function totalOf(shots)
	local timeline = Path.Timeline(bare(shots))

	return timeline.total, timeline.skipAt
end

local function listLabel(entries, key)
	for _, entry in ipairs(entries) do
		if entry.key == key then return entry.label end
	end

	return key
end

 
 
 

local capture = nil

 
local TRACE_STEPS = 48

local function captureHint()
	if capture.mode == "marker" then
		return {
			{ "Clic gauche", "poser le repère sur ce que vous visez" },
			{ MRP.Keys.Bind("+reload"), "revenir à l'éditeur" },
		}
	end

	return {
		{ "Clic gauche", "ajouter ce point de vue" },
		{ "Clic droit", "retirer le dernier point" },
		{ "Molette", ("focale : %d°"):format(capture.fov) },
		{ MRP.Keys.Bind("+reload"), "revenir à l'éditeur" },
	}
end

local function drawViewfinder(w, h)
	local ratio = MRP.Cinema.RatioShow
	local bar = math.max(0, math.floor((h - w / ratio) / 2))

	 
	if bar > 0 then
		surface.SetAlphaMultiplier(0.72)
		MRP.Draw.Box(0, 0, w, bar, MRP.Color.Cinema)
		MRP.Draw.Box(0, h - bar, w, bar, MRP.Color.Cinema)
		surface.SetAlphaMultiplier(1)
	end

	 
	local line = MRP.Alpha(MRP.Color.OverlayText, 36)
	local innerH = h - bar * 2

	for i = 1, 2 do
		MRP.Draw.Box(math.floor(w * i / 3), bar, 1, innerH, line)
		MRP.Draw.Box(0, bar + math.floor(innerH * i / 3), w, 1, line)
	end

	 
	local cx, cy = w / 2, h / 2

	MRP.Draw.Box(cx - MRP.S(10), cy, MRP.S(20), 1, MRP.Color.OverlayText)
	MRP.Draw.Box(cx, cy - MRP.S(10), 1, MRP.S(20), MRP.Color.OverlayText)

	 
	local pad = MRP.S(MRP.Space.LG)
	local title = capture.mode == "marker" and "Poser le repère" or
		("Cadrer le plan - %d / %d point(s)"):format(#capture.shot.keys, CFG.MaxKeys)

	 
	MRP.Draw.Text(MRP.Upper("Cinématique d'arrivée"), MRP.Font.Label, pad, bar + pad, MRP.Brand.Peach)
	 
	 
	local St = MRP.Sticker
	local shadow = St and St.Text or MRP.Draw.TextShadow

	shadow(title, MRP.Font.H3, pad, bar + pad + MRP.LineHeight("Label") + MRP.S(4),
		MRP.Color.OverlayText)

	 
	local x = pad
	local y = h - bar - pad - MRP.S(34)

	for _, hint in ipairs(captureHint()) do
		if St and St.Key then
			local cy = y + MRP.S(15)

			x = x + St.Key(hint[1], x, cy, false) + MRP.S(8)

			St.Text(hint[2], MRP.Font.Small, x, cy, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			x = x + MRP.TextWidth(hint[2], MRP.Font.Small) + MRP.S(26)
		else
			local capW = MRP.TextWidth(hint[1], MRP.Font.Micro) + MRP.S(20)

			MRP.Draw.RoundedBox(x, y, capW, MRP.S(30), MRP.S(MRP.Radius.SM), MRP.Color.OverlayRaise)
			MRP.Draw.Outline(x, y, capW, MRP.S(30), MRP.S(MRP.Radius.SM), MRP.S(MRP.Stroke.Hair),
				MRP.Color.OverlayBorder)
			MRP.Draw.Text(hint[1], MRP.Font.Micro, x + capW / 2, y + MRP.S(15), MRP.Color.OverlayText,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

			x = x + capW + MRP.S(8)

			local tw = MRP.Draw.TextShadow(hint[2], MRP.Font.Small, x, y + MRP.S(15), MRP.Color.OverlaySoft,
				nil, TEXT_ALIGN_CENTER)

			x = x + (tw or MRP.TextWidth(hint[2], MRP.Font.Small)) + MRP.S(26)
		end
	end

	if LocalPlayer():GetMoveType() ~= MOVETYPE_NOCLIP then
		shadow("Passez en noclip pour voler librement.", MRP.Font.Small,
			w - pad, bar + pad, MRP.Color.Warning, TEXT_ALIGN_RIGHT)
	end
end

 
local function drawPath()
	local shot = capture.shot
	local keys = shot.keys

	render.SetColorMaterial()

	local brand = GIZMO.Path
	local soft = GIZMO.Aim

	for index, key in ipairs(keys) do
		local pos = Vector(key[1], key[2], key[3])
		local forward = Angle(key[4], key[5], key[6]):Forward()

		render.DrawWireframeSphere(pos, 6, 8, 8, brand, true)
		render.DrawLine(pos, pos + forward * 48, soft, true)

		 
		local screen = pos:ToScreen()

		if screen.visible then
			cam.Start2D()
				MRP.Draw.TextShadow(tostring(index), MRP.Font.HudStrong, screen.x + MRP.SH(7),
					screen.y - MRP.SH(16), MRP.Color.OverlayText)
			cam.End2D()
		end
	end

	if #keys >= 2 then
		local previous

		for step = 0, TRACE_STEPS do
			local x, y, z = Path.Evaluate(shot, step / TRACE_STEPS)
			local point = Vector(x, y, z)

			if previous then render.DrawLine(previous, point, brand, true) end

			previous = point
		end
	end

	if shot.marker then
		local m = shot.marker

		render.DrawWireframeSphere(Vector(m[1], m[2], m[3]), 10, 10, 10, GIZMO.Marker, true)
	end
end

local function endCapture()
	if not capture then return end

	local done = capture.onDone

	capture = nil

	hook.Remove("CalcView", "MRP_Intro.Capture")
	hook.Remove("PreDrawViewModel", "MRP_Intro.Capture")
	hook.Remove("HUDPaint", "MRP_Intro.Capture")
	hook.Remove("PostDrawTranslucentRenderables", "MRP_Intro.Capture")
	hook.Remove("PlayerBindPress", "MRP_Intro.Capture")

	if MRP.Overlay then MRP.Overlay.Leave("mrp_intro_capture") end

	if done then done() end
end

 
 
 
function MRP_Intro.Capture(shot, mode, onDone)
	endCapture()

	local last = shot.keys[#shot.keys]

	capture = {
		shot = shot,
		mode = mode,
		onDone = onDone,
		fov = last and last[7] or 70,
	}

	if MRP.Overlay then MRP.Overlay.Enter("mrp_intro_capture") end

	hook.Add("CalcView", "MRP_Intro.Capture", function(_, origin, angles)
		if not capture then return end

		capture.origin = origin
		capture.angles = angles

		return { origin = origin, angles = angles, fov = capture.fov, drawviewer = false }
	end)

	hook.Add("PreDrawViewModel", "MRP_Intro.Capture", function()
		if capture then return true end
	end)

	hook.Add("HUDPaint", "MRP_Intro.Capture", function()
		if not capture then return end

		 
		if MRP.Sticker and MRP.Draw.Screen then
			MRP.Draw.Screen(drawViewfinder, ScrW(), ScrH())
		else
			drawViewfinder(ScrW(), ScrH())
		end
	end)

	hook.Add("PostDrawTranslucentRenderables", "MRP_Intro.Capture", function(depth, skybox)
		if capture and not skybox then drawPath() end
	end)

	hook.Add("PlayerBindPress", "MRP_Intro.Capture", function(ply, bind, pressed)
		if not capture then return end

		bind = string.lower(bind or "")

		if string.find(bind, "+reload", 1, true) then
			if pressed then endCapture() end

			return true
		end

		if string.find(bind, "invprev", 1, true) then
			capture.fov = math.Clamp(capture.fov - 2, CFG.MinFov, CFG.MaxFov)

			return true
		end

		if string.find(bind, "invnext", 1, true) then
			capture.fov = math.Clamp(capture.fov + 2, CFG.MinFov, CFG.MaxFov)

			return true
		end

		if string.find(bind, "+attack2", 1, true) then
			if pressed and capture.mode == "keys" and #shot.keys > 0 then
				table.remove(shot.keys)
				touch(shot)
				MRP.Play("ToggleOff")
			end

			return true
		end

		if string.find(bind, "+attack", 1, true) then
			if not pressed then return true end

			local origin = capture.origin or ply:EyePos()
			local angles = capture.angles or ply:EyeAngles()

			if capture.mode == "marker" then
				local trace = util.TraceLine({
					start = origin,
					endpos = origin + angles:Forward() * 16384,
					filter = ply,
				})

				local label = shot.marker and shot.marker[4] or (shot.title ~= "" and shot.title or "Ici")
				local hit = trace.HitPos + trace.HitNormal * 8

				shot.marker = { hit.x, hit.y, hit.z, label }
				touch(shot)
				MRP.Play("Select")

				endCapture()

				return true
			end

			if #shot.keys >= CFG.MaxKeys then
				MRP.Notify(("Maximum %d points par plan."):format(CFG.MaxKeys), "warning")

				return true
			end

			shot.keys[#shot.keys + 1] = {
				math.Round(origin.x, 2), math.Round(origin.y, 2), math.Round(origin.z, 2),
				math.Round(angles.p, 3), math.Round(angles.y, 3), math.Round(angles.r, 3),
				capture.fov,
			}
			touch(shot)
			MRP.Play("Select")

			return true
		end
	end)
end

 
 
 

local KEYROW = {}

function KEYROW:Init()
	self:SetTall(MRP.S(52))
	self:SetVariant("elevated")
	self:SetRadius(MRP.Radius.MD)

	self.Buttons = {}

	for _, def in ipairs({
		{ key = "up", icon = "arrowup", tip = "Plus tôt" },
		{ key = "down", icon = "arrowdown", tip = "Plus tard" },
		{ key = "remove", icon = "trash", tip = "Retirer ce point" },
	}) do
		local button = vgui.Create("MRPIconButton", self)
		button:SetIcon(def.icon)
		button:MRPTooltip(def.tip)
		button.DoClick = function() self:OnAction(def.key) end

		self.Buttons[#self.Buttons + 1] = button
	end
end

function KEYROW:Setup(index, key)
	self.m_index = index
	self.m_key = key

	return self
end

function KEYROW:OnAction(key) end

function KEYROW:PerformLayout(w, h)
	local size = MRP.S(36)
	local x = w - MRP.S(MRP.Space.XS)

	for i = #self.Buttons, 1, -1 do
		x = x - size
		self.Buttons[i]:SetSize(size, size)
		self.Buttons[i]:SetPos(x, (h - size) / 2)
		x = x - MRP.S(MRP.Space.XXS)
	end
end

function KEYROW:Paint(w, h)
	MRP.PaintSurface(self, 0, 0, w, h, "elevated", MRP.S(MRP.Radius.MD))

	local key = self.m_key
	if not key then return end

	local pad = MRP.S(MRP.Space.SM)

	MRP.Draw.Text(("Point %d"):format(self.m_index), MRP.Font.BodyStrong, pad, h / 2,
		MRP.Color.Text, nil, TEXT_ALIGN_CENTER)

	MRP.Draw.Text(("%d, %d, %d - %d°"):format(key[1], key[2], key[3], key[7] or 70),
		MRP.Font.Small, pad + MRP.S(96), h / 2, MRP.Color.TextMuted, nil, TEXT_ALIGN_CENTER)
end

vgui.Register("MRPIntroKeyRow", KEYROW, "MRPPanel")

 
 
 

local function sectionTitle(parent, text)
	local title = parent:Add("MRPSectionTitle")
	title:SetText(text)
	title:SetTall(MRP.S(30))

	return title
end

local function fieldLabel(parent, text)
	local label = parent:Add("MRPLabel")
	label:SetRole("SmallStrong")
	label:SetColor(MRP.Color.TextMuted)
	label:SetText(text)

	return label
end

local function combo(parent, entries, current, onSelect)
	local box = parent:Add("MRPComboBox")

	for _, entry in ipairs(entries) do
		box:AddChoice(entry.label .. " - " .. entry.help, entry.key, entry.key == current)
	end

	box.OnSelect = function(_, _, data) onSelect(data) end

	return box
end

function MRP_Intro.OpenEditor()
	if IsValid(MRP_Intro.Editor) then MRP_Intro.Editor:Remove() end

	local work = draft()

	renumber(work.shots)

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Cinématique d'arrivée")
	frame:SetShowLogo(true)
	frame:SetResponsiveSize(0.78, 0.86, 980, 640, 1600, 1040)
	frame:Open()

	MRP_Intro.Editor = frame

	local selected = nil

	local refreshList, loadShot, refreshKeys

	 
	 
	local knownVoices = #MRP_Intro.SiteVoices

	MRP_Intro.FetchSiteVoices(function(paths)
		if MRP_Intro.Editor ~= frame or not IsValid(frame) then return end
		if #paths == knownVoices or not selected or not loadShot then return end

		loadShot()
	end)

	local function updateSubtitle()
		local total, skipAt = totalOf(work.shots)

		frame:SetSubtitle(("%d plan(s), %s au total, passable à %s%s"):format(
			#work.shots, MRP.Clock and MRP.Clock(math.Round(total)) or math.Round(total) .. " s",
			MRP.Clock and MRP.Clock(math.Round(skipAt)) or math.Round(skipAt) .. " s",
			work.dirty and " - non enregistré" or ""))
	end

	local function changed(shot)
		if shot then touch(shot) else work.dirty = true end

		updateSubtitle()
	end

	 
	local left = vgui.Create("MRPPanel", frame.Body)
	left:Dock(LEFT)
	left:SetWide(MRP.S(330))
	left:SetVariant("sunken")
	left:SetPadding(MRP.Space.XS)

	local adders = vgui.Create("MRPColumn", left)
	adders:Dock(BOTTOM)
	adders:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
	adders:SetGap(MRP.Space.XS)

	local list = vgui.Create("MRPScrollPanel", left)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XXS)

	 
	local right = vgui.Create("Panel", frame.Body)
	right:Dock(FILL)
	right:DockMargin(MRP.S(MRP.Space.MD), 0, 0, 0)
	right.Paint = function() end

	local footer = vgui.Create("MRPRow", right)
	footer:Dock(BOTTOM)
	footer:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	footer:SetAlign("right")
	footer:SetGap(MRP.Space.XS)

	local empty = vgui.Create("MRPEmptyState", right)
	empty:Dock(FILL)
	empty:SetTitle("Choisissez un plan")
	empty:SetDescription("Ou créez le premier, en bas à gauche. La présentation se regarde ; la découverte se passe.")
	empty:SetIcon("star")

	local form = vgui.Create("MRPScrollPanel", right)
	form:Dock(FILL)
	form:SetItemSpacing(MRP.Space.XS)
	form:SetVisible(false)

	 
	local function select(shot)
		selected = shot

		refreshList()
		loadShot()
	end

	local function move(shot, delta)
		local shots = work.shots
		local index = table.KeyFromValue(shots, shot)
		local target = index and index + delta

		if not target or target < 1 or target > #shots then return end

		 
		 
		if shots[target].part ~= shot.part then return end

		shots[index], shots[target] = shots[target], shots[index]

		renumber(shots)
		changed()
		refreshList()
	end

	function refreshList()
		list:GetCanvas():Clear()

		local current = nil

		for index, shot in ipairs(work.shots) do
			if shot.part ~= current then
				current = shot.part

				local head = list:Add("MRPSectionTitle")
				head:SetText(listLabel(MRP_Intro.Parts, current))
				head:SetTall(MRP.S(30))
			end

			local row = list:Add("MRPListItem")
			row:SetLabel(("%d.  %s"):format(index,
				shot.title ~= "" and shot.title or (shot.caption ~= "" and shot.caption or "Sans titre")))
			row:SetMeta(#shot.keys == 0 and "aucun point" or ("%s s"):format(shot.duration))
			row:SetMuted(#shot.keys == 0)
			row:SetSelected(shot == selected)
			row.DoClick = function() select(shot) end
		end

		if #work.shots == 0 then
			local none = list:Add("MRPEmptyState")
			none:SetTall(MRP.S(220))
			none:SetTitle("Aucun plan")
			none:SetDescription("Commencez par la présentation.")
			none:SetIcon("info")
		end

		updateSubtitle()
	end

	for _, part in ipairs(MRP_Intro.Parts) do
		local add = adders:Add("MRPButton")
		add:SetVariant("secondary")
		add:SetIcon("plus")
		add:SetLabel("Plan de " .. string.lower(part.label))
		add:SetFullWidth(true)
		add.DoClick = function()
			if #work.shots >= CFG.MaxShots then
				return MRP.Notify(("Maximum %d plans."):format(CFG.MaxShots), "warning")
			end

			local shot = newShot(part.key)

			work.shots[#work.shots + 1] = shot
			shot._order = #work.shots

			reorder(work.shots)
			renumber(work.shots)
			changed()
			select(shot)
		end
	end

	 
	local keysList

	function refreshKeys()
		if not IsValid(keysList) then return end

		keysList:Clear()

		local shot = selected

		if not shot then return end

		if #shot.keys == 0 then
			local none = keysList:Add("MRPPlaceholder")
			none:SetIcon("camera")
			none:SetTitle("Aucun point")
			none:SetText("Sans point, le plan ne sera pas enregistré")
			none:MRPTooltip("Un point seul donne un plan fixe ; deux ou plus, un travelling qui passe par chacun.")

			return
		end

		for index, key in ipairs(shot.keys) do
			local row = keysList:Add("MRPIntroKeyRow")
			row:Setup(index, key)

			row.OnAction = function(_, action)
				if action == "remove" then
					table.remove(shot.keys, index)
				else
					local target = action == "up" and index - 1 or index + 1

					if target < 1 or target > #shot.keys then return end

					shot.keys[index], shot.keys[target] = shot.keys[target], shot.keys[index]
				end

				changed(shot)
				refreshKeys()
				refreshList()
			end
		end
	end

	function loadShot()
		form:GetCanvas():Clear()

		local shot = selected

		empty:SetVisible(shot == nil)
		form:SetVisible(shot ~= nil)

		if not shot then return end

		 
		local head = form:Add("MRPRow")
		head:SetAlign("between")

		local where = head:Add("MRPLabel")
		where:SetRole("H3")
		where:SetText(("Plan %d - %s"):format(table.KeyFromValue(work.shots, shot) or 0,
			listLabel(MRP_Intro.Parts, shot.part)))
		where:SizeToContents()

		local tools = head:Add("MRPRow")
		tools:SetGap(MRP.Space.XXS)

		for _, def in ipairs({
			{ icon = "arrowup", tip = "Plus tôt dans le film", run = function() move(shot, -1) end },
			{ icon = "arrowdown", tip = "Plus tard dans le film", run = function() move(shot, 1) end },
			{ icon = "layers", tip = "Dupliquer", run = function()
				if #work.shots >= CFG.MaxShots then return end

				local copy = table.Copy(bare({ shot })[1])
				local index = table.KeyFromValue(work.shots, shot)

				table.insert(work.shots, index + 1, copy)
				renumber(work.shots)
				changed()
				select(copy)
			end },
			{ icon = "trash", tip = "Supprimer le plan", run = function()
				MRP.Confirm("Supprimer le plan",
					"Le plan et ses points de caméra seront retirés du brouillon.", function()
						table.RemoveByValue(work.shots, shot)
						renumber(work.shots)
						changed()
						select(nil)
					end)
			end },
		}) do
			local button = tools:Add("MRPIconButton")
			button:SetIcon(def.icon)
			button:MRPTooltip(def.tip)
			button.DoClick = def.run
		end

		tools:SizeToChildren(true, true)

		 
		sectionTitle(form, "Déroulé")

		fieldLabel(form, "Partie")
		combo(form, MRP_Intro.Parts, shot.part, function(value)
			shot.part = value
			shot._order = (table.KeyFromValue(work.shots, shot) or 0) + (value == "tour" and 1000 or -1000)

			reorder(work.shots)
			renumber(work.shots)
			changed(shot)
			refreshList()
			loadShot()
		end)

		fieldLabel(form, "Ce qui s'écrit sur l'image")
		combo(form, MRP_Intro.Layouts, shot.layout, function(value)
			shot.layout = value
			changed(shot)
		end)

		fieldLabel(form, "Mouvement de la caméra")
		combo(form, MRP_Intro.Eases, shot.ease, function(value)
			shot.ease = value
			changed(shot)
		end)

		local duration = form:Add("MRPSlider")
		duration:SetLabel("Durée du plan")
		duration:SetMin(CFG.MinDuration)
		duration:SetMax(CFG.MaxDuration)
		duration:SetDecimals(1)
		duration:SetSuffix(" s")
		duration:SetValue(shot.duration, true)
		duration.OnValueCommitted = function(_, value)
			shot.duration = math.Round(value, 1)
			changed(shot)
			refreshList()
		end

		local follow = form:Add("MRPToggle")
		follow:SetLabel("Regarder où va la caméra")
		follow:SetDescription("Pour les travellings rapides : la caméra s'oriente seule " ..
			"dans le sens du trajet. Seule la hauteur du regard des points compte.")
		follow:SetChecked(shot.follow == true, true)
		follow.OnChange = function(_, checked)
			shot.follow = checked or nil
			changed(shot)
		end

		local hold = form:Add("MRPToggle")
		hold:SetLabel("Attendre le joueur")
		hold:SetDescription("Entrée en matière : les plans cochés en tête du film tournent " ..
			"en boucle jusqu'à ce que le joueur appuie sur une touche.")
		hold:SetChecked(shot.hold == true, true)
		hold.OnChange = function(_, checked)
			shot.hold = checked or nil
			changed(shot)
		end

		local bank = form:Add("MRPSlider")
		bank:SetLabel("Inclinaison dans les virages")
		bank:SetMin(0)
		bank:SetMax(2)
		bank:SetDecimals(1)
		bank:SetValue(shot.bank or 0, true)
		bank.OnValueCommitted = function(_, value)
			value = math.Round(value, 1)
			shot.bank = value > 0 and value or nil
			changed(shot)
		end

		local fade = form:Add("MRPToggle")
		fade:SetLabel("Entrer par un fondu au noir")
		fade:SetDescription("Éteint : coupe franche depuis le plan précédent, ou enchaînement " ..
			"continu si les deux trajectoires se rejoignent.")
		fade:SetChecked(shot.fade ~= false, true)
		fade.OnChange = function(_, checked)
			shot.fade = checked
			changed(shot)
		end

		 
		sectionTitle(form, "Texte")

		local function textField(label, key, placeholder, maxChars, multiline)
			fieldLabel(form, label)

			local entry = form:Add("MRPTextEntry")
			entry:SetPlaceholder(placeholder)
			entry:SetValue(shot[key] or "")

			if multiline then
				entry:SetMultiline(true)
				entry:SetTall(MRP.S(130))
			end

			entry.OnChange = function(self)
				shot[key] = multiline and MRP.Clean(self:GetValue(), maxChars)
					or MRP.CleanLine(self:GetValue(), maxChars)
				changed(shot)
			end

			entry.OnLoseFocus = function() refreshList() end

			return entry
		end

		textField("Légende", "caption", "Bienvenue, Le centre-ville…", CFG.MaxCaption)
		textField("Titre", "title", "Ce que l'image doit dire", CFG.MaxTitle)
		textField("Texte", "text", "Une ou deux phrases, pas plus : le joueur regarde surtout l'image.",
			CFG.MaxText, true)
		textField("Sous-titre", "line", "Ce que dit la voix, écrit dans la bande noire du bas",
			CFG.MaxLine)

		fieldLabel(form, "Icône (mise en page Carte)")

		local icon = form:Add("MRPComboBox")
		icon:AddChoice("Aucune", "", not shot.icon)

		local names = {}
		for name in pairs(MRP.Icons or {}) do names[#names + 1] = name end
		table.sort(names)

		for _, name in ipairs(names) do icon:AddChoice(name, name, name == shot.icon) end

		icon.OnSelect = function(_, _, data)
			shot.icon = data ~= "" and data or nil
			changed(shot)
		end

		 
		sectionTitle(form, "Voix off")

		local voiceHelp = form:Add("MRPLabel")
		voiceHelp:SetRole("Small")
		voiceHelp:SetColor(MRP.Color.TextMuted)
		voiceHelp:SetWrap(true)
		voiceHelp:SetAutoHeight(true)
		voiceHelp:SetText(("Un fichier .ogg déposé sur le site ou dans mrp_content, dossier %s. Elle démarre %s s " ..
			"après le début du plan, et la musique descend pendant qu'elle parle."):format(
			string.sub(CFG.VoiceDir, 7), CFG.VoiceDelay))

		local voice = form:Add("MRPComboBox")
		voice:AddChoice("Aucune", "", not shot.voice)

		 
		 
		local paths, seen = {}, {}

		local function offer(path)
			if path and not seen[path] then
				seen[path] = true
				paths[#paths + 1] = path
			end
		end

		for _, path in ipairs(MRP_Intro.SiteVoices) do offer(path) end

		for _, name in ipairs(file.Find(CFG.VoiceDir .. "*", "GAME") or {}) do
			offer(MRP_Intro.CleanVoice(CFG.VoiceDir .. name))
		end

		table.sort(paths)

		local listed = false

		for _, path in ipairs(paths) do
			voice:AddChoice(string.GetFileFromFilename(path), path, path == shot.voice)
			listed = listed or path == shot.voice
		end

		 
		 
		if shot.voice and not listed then
			voice:AddChoice(string.GetFileFromFilename(shot.voice) .. " - absente", shot.voice, true)
		end

		voice.OnSelect = function(_, _, data)
			shot.voice = data ~= "" and data or nil
			changed(shot)
		end

		local voiceRow = form:Add("MRPRow")
		voiceRow:SetGap(MRP.Space.XS)

		local listen = voiceRow:Add("MRPButton")
		listen:SetVariant("secondary")
		listen:SetIcon("mic")
		listen:SetLabel("Écouter")
		listen:SizeToLabel()
		listen.DoClick = function()
			if IsValid(MRP_Intro.VoiceTest) then MRP_Intro.VoiceTest:Stop() end

			if not shot.voice then return MRP.Notify("Aucune voix sur ce plan.", "info") end

			MRP_Intro.OpenSound(shot.voice, "", function(channel)
				if not IsValid(channel) then
					return MRP.Notify("Voix introuvable, ni sur le site ni dans mrp_content.", "error")
				end

				channel:SetVolume(MRP_Intro.VoiceVolume())
				MRP_Intro.VoiceTest = channel
			end)
		end

		local fit = voiceRow:Add("MRPButton")
		fit:SetVariant("ghost")
		fit:SetIcon("clock")
		fit:SetLabel("Caler la durée")
		fit:SizeToLabel()
		fit:MRPTooltip("Durée du plan = attente + voix + marge avant la sortie")
		fit.DoClick = function()
			if not shot.voice then return MRP.Notify("Aucune voix sur ce plan.", "info") end

			MRP_Intro.OpenSound(shot.voice, "noplay noblock", function(channel)
				if not IsValid(channel) then
					return MRP.Notify("Voix introuvable, ni sur le site ni dans mrp_content.", "error")
				end

				local length = channel:GetLength()
				channel:Stop()

				if length <= 0 then return MRP.Notify("Durée de la voix illisible.", "error") end

				 
				local needed = math.ceil((CFG.VoiceDelay + length + CFG.VoiceTail) * 2) / 2

				shot.duration = math.Clamp(needed, CFG.MinDuration, CFG.MaxDuration)
				changed(shot)

				MRP.Notify(("Voix de %.1f s : plan réglé à %s s."):format(length, shot.duration), "success")

				refreshList()
				loadShot()
			end)
		end

		 
		sectionTitle(form, "Caméra")

		keysList = form:Add("MRPColumn")
		keysList:SetGap(MRP.Space.XXS)

		refreshKeys()

		local frameShot = form:Add("MRPButton")
		frameShot:SetIcon("pin")
		frameShot:SetLabel("Cadrer dans la ville")
		frameShot:SetFullWidth(true)
		frameShot.DoClick = function()
			frame:SetVisible(false)

			MRP_Intro.Capture(shot, "keys", function()
				if not IsValid(frame) then return end

				frame:SetVisible(true)
				frame:MakePopup()

				refreshList()
				loadShot()
				updateSubtitle()
			end)
		end

		 
		sectionTitle(form, "Repère sur un lieu")

		local markerHelp = form:Add("MRPLabel")
		markerHelp:SetRole("Small")
		markerHelp:SetColor(MRP.Color.TextMuted)
		markerHelp:SetWrap(true)
		markerHelp:SetAutoHeight(true)
		markerHelp:SetText(shot.marker
			and ("Posé en %d, %d, %d."):format(shot.marker[1], shot.marker[2], shot.marker[3])
			or "Un anneau et une étiquette accrochés à un point de la ville, qui suivent la caméra.")

		local markerLabel = form:Add("MRPTextEntry")
		markerLabel:SetPlaceholder("Étiquette : Banque, Commissariat…")
		markerLabel:SetValue(shot.marker and shot.marker[4] or "")
		markerLabel.OnChange = function(self)
			if not shot.marker then return end

			shot.marker[4] = MRP.CleanLine(self:GetValue(), CFG.MaxLabel)
			changed(shot)
		end

		local markerRow = form:Add("MRPRow")
		markerRow:SetGap(MRP.Space.XS)

		local place = markerRow:Add("MRPButton")
		place:SetVariant("secondary")
		place:SetIcon("pin")
		place:SetLabel(shot.marker and "Déplacer le repère" or "Poser en visant")
		place:SizeToLabel()
		place.DoClick = function()
			local label = MRP.CleanLine(markerLabel:GetValue(), CFG.MaxLabel)

			if label ~= "" and shot.marker then shot.marker[4] = label end

			frame:SetVisible(false)

			MRP_Intro.Capture(shot, "marker", function()
				if not IsValid(frame) then return end

				if shot.marker and label ~= "" then shot.marker[4] = label end

				frame:SetVisible(true)
				frame:MakePopup()
				loadShot()
			end)
		end

		if shot.marker then
			local clear = markerRow:Add("MRPButton")
			clear:SetVariant("ghost")
			clear:SetIcon("close")
			clear:SetLabel("Retirer")
			clear:SizeToLabel()
			clear.DoClick = function()
				shot.marker = nil
				changed(shot)
				loadShot()
			end
		end
	end

	 
	local function hideDuring(run)
		frame:SetVisible(false)

		run(function()
			if not IsValid(frame) then return end

			frame:SetVisible(true)
			frame:MakePopup()
		end)
	end

	local function playable(shots)
		local out = {}

		for _, shot in ipairs(bare(shots)) do
			if #shot.keys > 0 then out[#out + 1] = shot end
		end

		return out
	end

	local previewShot = footer:Add("MRPButton")
	previewShot:SetVariant("ghost")
	previewShot:SetIcon("chevronright")
	previewShot:SetLabel("Aperçu du plan")
	previewShot:SizeToLabel()
	previewShot.DoClick = function()
		if not selected or #selected.keys == 0 then
			return MRP.Notify("Ce plan n'a encore aucun point de caméra.", "info")
		end

		local shots = playable({ selected })

		 
		hideDuring(function(back) MRP_Intro.Preview(shots, back) end)
	end

	local previewAll = footer:Add("MRPButton")
	previewAll:SetVariant("ghost")
	previewAll:SetIcon("chevronright")
	previewAll:SetLabel("Aperçu complet")
	previewAll:SizeToLabel()
	previewAll:MRPTooltip("Lecture locale : les véhicules et PNJ éloignés n'y apparaissent pas. " ..
		"« Voir comme un joueur » les montre, une fois enregistré.")
	previewAll.DoClick = function()
		local shots = playable(work.shots)

		if #shots == 0 then return MRP.Notify("Aucun plan cadré pour l'instant.", "info") end

		hideDuring(function(back) MRP_Intro.Preview(shots, back) end)
	end

	local revert = footer:Add("MRPButton")
	revert:SetVariant("ghost")
	revert:SetIcon("refresh")
	revert:SetLabel("Annuler")
	revert:SizeToLabel()
	revert:MRPTooltip("Revenir à la version enregistrée")
	revert.DoClick = function()
		if not work.dirty then return end

		MRP.Confirm("Annuler les modifications",
			"Le brouillon est remplacé par la version enregistrée sur le serveur.", function()
				MRP_Intro.Draft = nil
				MRP_Intro.OpenEditor()
			end)
	end

	local live = footer:Add("MRPButton")
	live:SetVariant("secondary")
	live:SetIcon("users")
	live:SetLabel("Voir comme un joueur")
	live:SizeToLabel()
	live:MRPTooltip("Lancée par le serveur : ville complète, musique, comme à une première connexion " ..
		"(mais passable)")
	live.DoClick = function()
		if work.dirty then
			return MRP.Notify("Enregistrez d'abord : c'est la version du serveur qui est jouée.", "warning")
		end

		frame:Close()
		RunConsoleCommand("mrp_intro")
	end

	local save = footer:Add("MRPButton")
	save:SetIcon("check")
	save:SetLabel("Enregistrer")
	save:SizeToLabel()
	save.DoClick = function()
		local shots = bare(work.shots)

		local unframed = 0

		for _, shot in ipairs(shots) do
			if #shot.keys == 0 then unframed = unframed + 1 end
		end

		local function send()
			net.Start("mrp_intro.Save")

			if not MRP.Net.WriteTable(shots) then
				net.SendToServer()    

				return MRP.Notify("Intro trop volumineuse : raccourcissez les textes.", "danger")
			end

			net.SendToServer()

			work.dirty = false
			work.pendingSave = true
			updateSubtitle()
		end

		if unframed > 0 then
			return MRP.Confirm("Plans sans caméra",
				("%d plan(s) n'ont aucun point de caméra : ils ne seront pas enregistrés."):format(unframed),
				send)
		end

		send()
	end

	 
	 
	 
	 
	MRP.Sync.OnChange(MRP_Intro.SyncKey, "editor", function()
		if not IsValid(frame) then return end

		if work.pendingSave or not work.dirty then
			local index = selected and table.KeyFromValue(work.shots, selected)

			MRP_Intro.Draft = freshDraft()
			work = MRP_Intro.Draft
			renumber(work.shots)

			selected = index and work.shots[index] or nil

			refreshList()
			loadShot()
		end
	end)

	frame.OnClose = function()
		MRP.Sync.StopListening(MRP_Intro.SyncKey, "editor")
	end

	refreshList()
	loadShot()
end

net.Receive("mrp_intro.OpenEditor", function()
	MRP_Intro.OpenEditor()
end)

concommand.Add("mrp_intro_editor", function()
	MRP_Intro.OpenEditor()
end, nil, "Ouvre l'editeur de l'intro (le serveur refusera d'enregistrer sans le privilege)")

 
endCapture()

