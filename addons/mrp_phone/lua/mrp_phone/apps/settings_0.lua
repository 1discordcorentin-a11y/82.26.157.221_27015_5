-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/apps/settings.lua









local P = MRP_Phone

local app = P.RegisterApp("settings", {
	name = "Réglages",
	icon = "settings",
	accent = "graphite",
	order = 1000,
	dock = true,
	system = true,
	desc = "Personnaliser son téléphone.",
})

if SERVER then return end

local Draw = MRP.Draw
local T = MRP.Phone
local UI = P.UI

local function nameOf(list, id)
	for _, e in ipairs(list) do
		if e.id == id then return e.name end
	end
	return ""
end

local function choices(list, kind)
	local out = {}
	for _, e in ipairs(list) do
		out[#out + 1] = { id = e.id, name = e.name, locked = kind and P.Locked(kind, e.id) or false }
	end
	return out
end

 
local function help(page, text)
	local lbl = page:Add("MRPPanel", MRP.Space.MD)
	lbl.Paint = function(_, w)
		local lines = MRP.WrapText(text, P.F("caption"), w - P.S(12))
		local lh = draw.GetFontHeight(P.F("caption"))
		for i, l in ipairs(lines) do
			Draw.Text(l, P.F("caption"), P.S(6), (i - 1) * lh, MRP.Color.TextMuted)
		end

		local want = #lines * lh
		if math.abs(lbl:GetTall() - want) > 0.5 then lbl:SetTall(want) end
	end
	lbl:SetTall(draw.GetFontHeight(P.F("caption")))
	return lbl
end

 
 
 






local function paintWallThumb(it, x, y, w, h, r)
	local wall = P.WallOf(it.id)
	Draw.GradientRounded(x, y, w, h, r, wall.grad)

	if wall.animated and wall.blobs then
		local t = RealTime() * T.Blob.Speed * 3

		for i, col in ipairs(wall.blobs) do
			local br = w * 0.26
			local u = 0.5 + math.sin(t * (1 + i * 0.4) + i * 2) * 0.12
			local v = 0.5 + math.cos(t * (0.8 + i * 0.3) + i * 3) * 0.2
			local cx, cy = x + w * u, y + h * v

			for k = 6, 1, -1 do
				Draw.Circle(cx, cy, br * k / 6, MRP.Alpha(col, col.a / 6 * 1.2))
			end
		end
	end

	 
	local s = w * 0.2
	for i = 0, 2 do
		Draw.RoundedBox(x + w * 0.12 + i * (s + w * 0.08), y + h * 0.18, s, s, s * 0.3, MRP.Alpha(T.OnWall, 70))
	end
end

local function wallPage(page, A)
	page:Section("Fonds")

	local items = {}
	for _, wall in ipairs(T.Walls) do
		items[#items + 1] = { id = wall.id, name = wall.name, locked = P.Locked("wall", wall.id) }
	end

	local tiles = page:Add("MRPPhoneTiles")
	tiles:Setup(items, P.Prefs.wall, 3, 0.55, paintWallThumb, function(id)
		P.SetPref("wall", id)
		if P.Prefs.url ~= "" then P.SetPref("url", "") end
	end)

	help(page, "Les fonds « Nuées », « Nébuleuse » et « Abysses » bougent lentement.")

	page:Section("Image personnelle")
	local g = page:Group()
	local locked = P.Locked("url")

	g:Row({
		icon = "image", accent = "lilas", title = "Depuis une adresse",
		sub = P.Prefs.url ~= "" and P.Prefs.url or "PNG ou JPEG, en https",
		chevron = true, locked = locked,
		onClick = function()
			A:Push("Image personnelle", function(pg)
				pg:Section("Adresse de l'image")

				local entry = pg:Add("MRPTextEntry", MRP.Space.SM)
				entry:SetPlaceholder("https://…")
				entry:SetValue(P.Prefs.url or "")

				local preview = pg:Add("MRPImage", MRP.Space.SM)
				preview:SetRatio(9 / 16)
				preview:SetFit("cover")
				preview:SetIcon("image")
				if P.Prefs.url ~= "" then preview:SetURL(P.Prefs.url) end

				local row = pg:Add("MRPRow", MRP.Space.SM)
				row:SetTall(P.S(46))
				row:SetAlign("between")

				local clear = UI.Button(row, "Retirer", "trash", function()
					P.SetPref("url", "")
					entry:SetText("")  
					P.OS.Toast("Image retirée.")
				end, "secondary")
				clear:SizeToLabel()

				local apply = UI.Button(row, "Appliquer", "check", function()
					local url = string.Trim(entry:GetValue() or "")

					if url == "" or not MRP.ValidURL(url, P.Limits.Url) then
						MRP.Play("Warning")
						return P.OS.Toast("Adresse invalide.", "warning")
					end

					preview:SetURL(url)
					P.SetPref("url", url)
					P.OS.Toast("Fond appliqué.", "success")
				end)
				apply:SizeToLabel()

				help(pg, "L'image est téléchargée par votre jeu, et vous seul la voyez. Si elle ne se charge pas, le fond choisi plus haut reste affiché.")
			end)
		end,
	})
end

 
 
 

local function paintAccent(it, x, y, w, h)
	local a = P.AccentOf(it.id)
	local s = math.min(w, h)
	Draw.GradientRounded(x + (w - s) / 2, y + (h - s) / 2, s, s, s / 2, a.grad)
end

local function accentPage(page)
	page:Section("Couleur d'accent")

	local items = {}
	for _, a in ipairs(MRP.Accent) do items[#items + 1] = { id = a.id, name = a.name } end

	page:Add("MRPPhoneTiles"):Setup(items, P.Prefs.accent, 4, 1, paintAccent, function(id)
		P.SetPref("accent", id)
	end)

	help(page, "L'accent colore le bouton principal, les interrupteurs et, si vous le souhaitez, les icônes et le cadre.")
end

local function iconsPage(page)
	page:Section("Forme")

	local shapes = {}
	for _, s in ipairs(T.Shapes) do shapes[#shapes + 1] = { id = s.id, name = s.name } end

	page:Add("MRPPhoneTiles"):Setup(shapes, P.Prefs.shape, 3, 1, function(it, x, y, w, h, tr)
		local s = math.min(w, h) * 0.72
		local r
		for _, sh in ipairs(T.Shapes) do if sh.id == it.id then r = sh.r end end
		Draw.RoundedBox(x, y, w, h, tr, MRP.Color.Surface)
		Draw.GradientRounded(x + (w - s) / 2, y + (h - s) / 2, s, s, s * r, P.Accent().grad)
		MRP.Icon("home", x + (w - s * 0.5) / 2, y + (h - s * 0.5) / 2, s * 0.5, P.Accent().ink)
	end, function(id) P.SetPref("shape", id) end)

	page:Section("Couleur des icônes")
	page:Add("MRPPhoneSegmented"):Setup(choices(P.IconStyles), P.Prefs.icons, function(id) P.SetPref("icons", id) end)

	page:Section("Grille de l'accueil")
	page:Add("MRPPhoneSegmented"):Setup(choices(P.Grids, "grid"), P.Prefs.grid, function(id) P.SetPref("grid", id) end)
	help(page, "Changer de grille range à nouveau les icônes qui ne tiennent plus.")

	local g = page:Group()
	g:Row({ title = "Noms sous les icônes", toggle = P.Prefs.labels, onToggle = function(_, on) P.SetPref("labels", on) end })
end

local function paintFrame(it, x, y, w, h, r)
	local frame
	for _, f in ipairs(T.Frames) do if f.id == it.id then frame = f end end

	local fw = math.min(w * 0.62, h * 0.5)
	local fh = fw * 2
	local fx, fy = x + (w - fw) / 2, y + (h - fh) / 2

	Draw.RoundedBox(x, y, w, h, r, MRP.Color.Surface)

	if frame.id == "accent" then
		Draw.GradientRounded(fx, fy, fw, fh, fw * 0.24, P.Accent().grad)
	else
		Draw.RoundedBox(fx, fy, fw, fh, fw * 0.24, frame.col)
	end

	local b = fw * 0.08
	Draw.GradientRounded(fx + b, fy + b, fw - b * 2, fh - b * 2, fw * 0.18, P.Wall().grad)
end

local function framePage(page)
	page:Section("Coloris")

	local items = {}
	for _, f in ipairs(T.Frames) do items[#items + 1] = { id = f.id, name = f.name, locked = P.Locked("frame", f.id) } end

	page:Add("MRPPhoneTiles"):Setup(items, P.Prefs.frame, 3, 0.8, paintFrame, function(id) P.SetPref("frame", id) end)
	help(page, "La coque se voit aussi dans votre main, par les autres joueurs. Le coloris « Accent » reprend la couleur choisie et la suit quand elle change.")
end

 
 
 

local function tonePage(page)
	page:Section("Sonnerie des notifications")
	local g = page:Group()
	local rows = {}

	for _, tone in ipairs(P.Tones) do
		rows[tone.id] = g:Row({
			title = tone.name,
			check = P.Prefs.tone == tone.id,
			locked = P.Locked("tone", tone.id),
			onClick = function()
				P.SetPref("tone", tone.id)
				P.PlayTone(tone)
				for id, r in pairs(rows) do r:SetCheck(id == tone.id) end
			end,
		})
	end
end

 
 
 

function app.build(page, A)
	




	local hero = page:Add("MRPPanel")
	hero:SetTall(P.S(84))
	hero.Paint = function(_, w, h)
		Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Color.Surface)
		local s = P.S(46)
		 
		P.DrawAppIcon(app, P.S(T.Pad), (h - s) / 2, s, P.Prefs.icons == "glass" and "app" or nil)
		Draw.Text("Mon téléphone", P.F("title"), P.S(T.Pad) + s + P.S(12), h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		Draw.Text(P.VIP and "Rang VIP : tout est débloqué" or "Personnalisez-le à votre goût", P.F("sub"),
			P.S(T.Pad) + s + P.S(12), h / 2, MRP.Color.TextMuted)
	end

	page:Section("Apparence")
	local look = page:Group()

	local rWall = look:Row({ icon = "image", accent = "aurora", title = "Fond d'écran", value = "", chevron = true,
		onClick = function() A:Push("Fond d'écran", wallPage) end })
	local rAccent = look:Row({ icon = "palette", accent = P.Prefs.accent, title = "Couleur d'accent", value = "", chevron = true,
		onClick = function() A:Push("Couleur d'accent", accentPage) end })
	look:Row({ icon = "home", accent = "azur", title = "Icônes et accueil", chevron = true,
		onClick = function() A:Push("Icônes et accueil", iconsPage) end })
	local rFrame = look:Row({ icon = "phone", accent = "graphite", title = "Coque", value = "", chevron = true,
		onClick = function() A:Push("Coque", framePage) end })

	page:Section("Accueil")
	local home = page:Group()
	home:Row({ icon = "edit", accent = "lagon", title = "Modifier l'accueil", sub = "Déplacer les icônes, ajouter des widgets",
		chevron = true, onClick = function()
			P.OS.CloseApp()
			timer.Simple(0.25, function()
				local root = P.OS.Root()
				if root then root.Home:SetEdit(true) end
			end)
		end })
	home:Row({ icon = "refresh", danger = true, title = "Disposition d'origine", onClick = function()
		MRP.Confirm("Disposition d'origine", "Remettre les icônes et les widgets à leur place de départ ?", function()
			P.ResetLayout()
			P.OS.Toast("Accueil réinitialisé.", "success")
		end)
	end })

	page:Section("Notifications")
	local notif = page:Group()
	local rTone = notif:Row({ icon = "bell", accent = "corail", title = "Sonnerie", value = "", chevron = true,
		onClick = function() A:Push("Sonnerie", tonePage) end })
	notif:Row({ icon = "mic", accent = "framboise", title = "Silencieux", toggle = P.Prefs.silent,
		onToggle = function(_, on) P.SetPref("silent", on) end })
	notif:Row({ icon = "lock", accent = "indigo", title = "Aperçu sur l'écran verrouillé", toggle = P.Prefs.lockNotifs,
		onToggle = function(_, on) P.SetPref("lockNotifs", on) end })

	page:Section("Affichage")
	page:Add("MRPPhoneSegmented", MRP.Space.SM):Setup(choices(P.TextSizes), P.Prefs.text, function(id) P.SetPref("text", id) end)

	local slider = page:Add("MRPSlider", MRP.Space.SM)
	slider:SetLabel("Taille du téléphone")
	slider:SetMin(85)
	slider:SetMax(115)
	slider:SetDecimals(0)
	slider:SetSuffix(" %")
	 
	 
	slider:SetValue(math.Round((P.Prefs.size or 1) * 100))
	slider.OnValueCommitted = function(_, v) P.SetPref("size", math.Round(v) / 100) end

	page:Section("À propos")
	local about = page:Group()
	about:Row({ title = "Version", value = P.Version })
	about:Row({ title = "Applications", value = tostring(#P.AppsFor(LocalPlayer())) })

	 
	local function sync()
		if not IsValid(rWall) then return end

		rWall:SetValue(P.Prefs.url ~= "" and "Image" or nameOf(T.Walls, P.Prefs.wall))
		rAccent:SetValue(P.Accent().name)
		rAccent.m_accent = P.Accent()
		rFrame:SetValue(nameOf(T.Frames, P.Prefs.frame))
		rTone:SetValue(nameOf(P.Tones, P.Prefs.tone))
	end

	sync()
	A:Every(0.5, sync)
end

