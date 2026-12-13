-- oink.industries
-- lua source: addons/mrp_metiers/lua/mrp_metiers/cl_metiers.lua












local M = MRP.Metiers

local function S(n) return MRP.S(n) end
local function CS() return MRP.FxStyle.Carnet end

local NET_CARNET, NET_ATELIER, NET_ACHETER = "mrp_metiers.Carnet", "mrp_metiers.Atelier", "mrp_metiers.Acheter"

 
function M.OuvrirCarnet(metier)
	net.Start(NET_CARNET)
	MRP.Net.WriteString(tostring(metier or ""), 32)
	net.SendToServer()
end

 
 
 

local function fmt(v)
	v = tonumber(v) or 0
	if math.floor(v) == v then return tostring(v) end
	return (string.gsub(string.format("%.1f", v), "%.", ","))
end

local function recordsText(data, rec)
	local parts = {}
	for _, r in ipairs(data.records or {}) do
		local v = rec and rec[r.cle]
		if v then parts[#parts + 1] = ("%s : %s%s"):format(r.nom or r.cle, fmt(v), r.unite and (" " .. r.unite) or "") end
	end
	return parts
end

local function woodGrain(x, y, w, h, col, seed)
	surface.SetDrawColor(col.r, col.g, col.b, 120)
	local n = math.floor(h / S(9))
	for i = 1, n do
		local yy = y + i * h / (n + 1) + math.sin(i * 1.7 + seed) * S(3)
		local x0 = x + math.abs(math.sin(i * 2.3 + seed)) * w * 0.3
		surface.DrawRect(x0, yy, w * (0.4 + 0.5 * math.abs(math.cos(i * 0.9 + seed))), math.max(1, S(1)))
	end
end





local function vif(name, ...)
	local V = MRP.Vif
	local f = V and V[name]
	if f then return f(...) end
end

local carnet

local function tile(parent, data, o, onSelect)
	local p = vgui.Create("DButton", parent)
	p:SetText("")
	p.obj = o
	local found = (o.nombre or 0) > 0
	local rcol = MRP.Color.Rarity[o.rarete] or MRP.Color.Rarity[1]

	if isstring(o.modele) and o.modele ~= "" and util.IsValidModel(o.modele) then
		local mp = vgui.Create("DModelPanel", p)
		mp:SetMouseInputEnabled(false)
		mp:SetModel(o.modele)
		local ent = mp:GetEntity()
		if MRP.Fx and MRP.Fx.CadrerModele then
			MRP.Fx.CadrerModele(mp, o.modeleAngles, o.modeleVue, 36, Vector(1.4, 1.0, 0.6))
		elseif IsValid(ent) then
			local mn, mx = ent:GetRenderBounds()
			local size = math.max(mx.x - mn.x, mx.y - mn.y, mx.z - mn.z, 1)
			mp:SetFOV(36)
			mp:SetCamPos(Vector(size * 1.4, size * 1.0, size * 0.6))
			mp:SetLookAt((mn + mx) / 2)
		end
		 
		if not found then
			local ink, black = CS().Ink, color_black
			mp:SetColor(ink)
			mp:SetAmbientLight(black)
			mp:SetDirectionalLight(BOX_TOP, black)
			mp:SetDirectionalLight(BOX_FRONT, black)
			mp:SetAlpha(70)
		end
		function mp:LayoutEntity() end
		p.model = mp
	end

	function p:PerformLayout(w, h)
		if IsValid(self.model) then
			self.model:SetPos(S(10), S(10))
			self.model:SetSize(w - S(20), h - S(54))
		end
	end

	function p:Paint(w, h)
		local cs = CS()
		local sel = carnet and carnet.sel == o.id
		local hov = self:IsHovered()
		 
		 
		local hover = MRP.Motion(self, "hover", hov and 1 or 0, MRP.Speed.Fast)
		local press = MRP.Motion(self, "press", self:IsDown() and 1 or 0, MRP.Speed.Snap)
		local pushed = vif("BeginPress", self, w, h, hover, press, 0)
		MRP.Draw.RoundedBox(0, 0, w, h, S(8), sel and cs.PageEdge or MRP.Alpha(cs.PageEdge, 90 + 70 * hover))
		if not IsValid(self.model) then
			local is = math.floor(math.min(w, h - S(44)) * 0.55)
			local ix, iy = w / 2 - is / 2, (h - S(44)) / 2 - is / 2 + S(6)
			local popped = vif("PopBegin", self, "vifIcon", hov, ix + is / 2, iy + is / 2, 0.12)
			MRP.Icon(o.icone or "star", ix, iy, is, found and rcol or cs.Silhouette)
			if popped then vif("EndPress", true) end
		end
		draw.SimpleText(found and o.nom or "???", MRP.Font.SmallStrong, w / 2, h - S(30),
			found and cs.Ink or cs.InkSoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		if found then
			draw.SimpleText(("x%d"):format(o.nombre), MRP.Font.Caption, w / 2, h - S(12), cs.InkSoft,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			 
			local txt = MRP.Upper(M.Raretes[o.rarete] or "")
			 
			 
			local m = Matrix()
			local cx, cy = w - S(38), S(20)
			local sx, sy = self:LocalToScreen(cx, cy)
			m:Translate(Vector(sx, sy, 0)) m:Rotate(Angle(0, 12, 0)) m:Translate(Vector(-sx, -sy, 0))
			cam.PushModelMatrix(m, true)
				local tw = MRP.TextWidth(txt, MRP.Font.Micro) + S(10)
				surface.SetDrawColor(rcol.r, rcol.g, rcol.b, 230)
				surface.DrawOutlinedRect(cx - tw / 2, cy - S(10), tw, S(20), math.max(1, S(2)))
				draw.SimpleText(txt, MRP.Font.Micro, cx, cy, rcol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			cam.PopModelMatrix()
		end
		if pushed then vif("EndPress", true) end
		vif("Spark", self, sel, 0, 0, 18)
	end

	p.DoClick = function()
		MRP.Play("Select")
		onSelect(o)
	end
	return p
end

local PER_PAGE = 6

local function openCarnet(data)
	if IsValid(carnet) then carnet:Remove() end
	local cs = CS()
	local cov = cs.Couvertures[data.couverture] or cs.Couvertures.bois

	local f = vgui.Create("EditablePanel")
	carnet = f
	f:SetSize(math.min(S(cs.W), ScrW() - S(40)), math.min(S(cs.H), ScrH() - S(40)))
	f:Center()
	f:MakePopup()
	f:SetKeyboardInputEnabled(true)
	f.data = data
	f.page = 1
	f.t0 = RealTime()
	 
	f.vif = MRP.Vif ~= nil and MRP.Vif.OpenWindow ~= nil
	vif("OpenWindow", f)
	MRP.Play("Open")
	if MRP.Overlay and MRP.Overlay.Enter then MRP.Overlay.Enter("mrp_metiers.carnet") end

	local found = 0
	for _, o in ipairs(data.objets) do if (o.nombre or 0) > 0 then found = found + 1 end end
	f.found = found
	f.sel = nil
	for _, o in ipairs(data.objets) do if (o.nombre or 0) > 0 then f.sel = o.id break end end

	function f:OnRemove()
		if MRP.Overlay and MRP.Overlay.Leave then MRP.Overlay.Leave("mrp_metiers.carnet") end
	end
	function f:OnKeyCodePressed(k)
		if k == KEY_ESCAPE or k == KEY_E or k == KEY_TAB then MRP.Play("Close") self:Remove() end
	end
	function f:Think()
		if input.IsKeyDown(KEY_ESCAPE) then
			gui.HideGameUI()
			MRP.Play("Close")
			self:Remove()
		end
	end

	local pad, spine = S(cs.Pad), S(cs.Spine)

	function f:Paint(w, h)
		 
		 
		local base = surface.GetAlphaMultiplier()
		local a = self.vif and 1 or math.Clamp((RealTime() - self.t0) * 6, 0, 1)
		surface.SetAlphaMultiplier(base * a)
		 
		MRP.Draw.RoundedBox(0, 0, w, h, S(cs.Radius), cov[1])
		woodGrain(S(6), S(6), w - S(12), h - S(12), cov[2], #data.metier)
		surface.SetDrawColor(cov[3])
		surface.DrawOutlinedRect(S(8), S(8), w - S(16), h - S(16), math.max(1, S(2)))
		 
		local px, py, pw, ph = pad, pad, (w - pad * 2 - spine) / 2, h - pad * 2
		MRP.Draw.RoundedBox(px, py, pw, ph, S(6), cs.Page)
		MRP.Draw.RoundedBox(px + pw + spine, py, pw, ph, S(6), cs.Page)
		 
		surface.SetDrawColor(cov[2])
		surface.DrawRect(px + pw, py - S(4), spine, ph + S(8))
		surface.SetAlphaMultiplier(base)
		if MRP.Vif and MRP.Vif.WithPanel then MRP.Vif.WithPanel(self, MRP.Draw.Spark, 0, 0) else MRP.Draw.Spark(0, 0) end
	end

	local w, h = f:GetSize()
	local pw, ph = (w - pad * 2 - spine) / 2, h - pad * 2
	local inner = S(24)

	 
	local left = vgui.Create("Panel", f)
	left:SetPos(pad + inner, pad + inner)
	left:SetSize(pw - inner * 2, ph - inner * 2)
	function left:Paint(lw, lh)
		draw.SimpleText(data.titre, MRP.Font.H2, 0, 0, cs.Ink)
		draw.SimpleText(("%d / %d trouvés"):format(f.found, #data.objets), MRP.Font.Body, 0, S(40), cs.InkSoft)
		 
		local bw, bh = lw, S(8)
		MRP.Draw.RoundedBox(0, S(72), bw, bh, bh / 2, cs.PageEdge)
		if f.found > 0 then
			MRP.Draw.RoundedBox(0, S(72), math.max(bh, bw * f.found / math.max(1, #data.objets)), bh, bh / 2, MRP.Brand.Coral)
		end

		local o
		for _, x in ipairs(data.objets) do if x.id == f.sel then o = x end end
		local y = S(110)
		if not o then
			draw.SimpleText("Rien de trouvé pour l'instant.", MRP.Font.BodyStrong, 0, y, cs.InkSoft)
			draw.SimpleText("Chaque trouvaille s'inscrit ici, avec ses records.", MRP.Font.Body, 0, y + S(28), cs.InkSoft)
			return
		end
		local rcol = MRP.Color.Rarity[o.rarete] or MRP.Color.Rarity[1]
		draw.SimpleText(o.nom, MRP.Font.H3, 0, y, cs.Ink)
		draw.SimpleText(MRP.Upper(M.Raretes[o.rarete] or ""), MRP.Font.SmallStrong, 0, y + S(34), rcol)
		y = y + S(70)
		if o.description then
			local lines = MRP.WrapText and MRP.WrapText(o.description, MRP.Font.Body, lw) or { o.description }
			for _, l in ipairs(lines) do
				draw.SimpleText(l, MRP.Font.Body, 0, y, cs.Ink)
				y = y + S(24)
			end
			y = y + S(10)
		end
		draw.SimpleText(("Trouvé %d fois"):format(o.nombre or 0), MRP.Font.BodyStrong, 0, y, cs.Ink)
		y = y + S(26)
		if (o.premiere or 0) > 0 then
			draw.SimpleText("Première fois le " .. os.date("%d/%m/%Y", o.premiere), MRP.Font.Body, 0, y, cs.InkSoft)
			y = y + S(26)
		end
		local recs = recordsText(data, o.records)
		if #recs > 0 then
			y = y + S(10)
			draw.SimpleText(MRP.Upper("Records"), MRP.Font.SmallStrong, 0, y, cs.InkSoft)
			y = y + S(24)
			for _, r in ipairs(recs) do
				draw.SimpleText(r, MRP.Font.BodyStrong, 0, y, cs.Ink)
				y = y + S(24)
			end
		end
	end

	 
	local right = vgui.Create("Panel", f)
	right:SetPos(pad + pw + spine + inner, pad + inner)
	right:SetSize(pw - inner * 2, ph - inner * 2)
	right.Paint = function() end

	local function build()
		right:Clear()
		local rw, rh = right:GetSize()
		local cols, rows = 2, 3
		local gap = S(12)
		local navH = #data.objets > PER_PAGE and S(36) or 0
		local tw = (rw - gap * (cols - 1)) / cols
		local th = (rh - navH - gap * (rows - 1)) / rows
		local first = (f.page - 1) * PER_PAGE
		for i = 1, PER_PAGE do
			local o = data.objets[first + i]
			if not o then break end
			local t = tile(right, data, o, function(obj) if (obj.nombre or 0) > 0 then f.sel = obj.id end end)
			local c, r = (i - 1) % cols, math.floor((i - 1) / cols)
			t:SetPos(c * (tw + gap), r * (th + gap))
			t:SetSize(tw, th)
		end
		if navH > 0 then
			local pages = math.ceil(#data.objets / PER_PAGE)
			local nav = vgui.Create("Panel", right)
			nav:SetPos(0, rh - navH)
			nav:SetSize(rw, navH)
			function nav:Paint(nw, nh)
				draw.SimpleText(("Page %d / %d"):format(f.page, pages), MRP.Font.SmallStrong, nw / 2, nh / 2,
					cs.InkSoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			for _, d in ipairs({ { -1, "chevronleft", 0 }, { 1, "chevronright", rw - navH } }) do
				local b = vgui.Create("DButton", nav)
				b:SetText("")
				b:SetPos(d[3], 0)
				b:SetSize(navH, navH)
				function b:Paint(bw, bh) MRP.Icon(d[2], S(6), S(6), bw - S(12), self:IsHovered() and cs.Ink or cs.InkSoft) end
				b.DoClick = function()
					f.page = math.Clamp(f.page + d[1], 1, pages)
					MRP.Play("Tab")
					build()
				end
			end
		end
	end
	build()

	 
	local close = vgui.Create("DButton", f)
	close:SetText("")
	close:SetSize(S(30), S(30))
	close:SetPos(w - S(30) - S(10), S(10))
	function close:Paint(cw, ch) MRP.Icon("close", 0, 0, cw, self:IsHovered() and cs.Page or cs.PageEdge) end
	close.DoClick = function() MRP.Play("Close") f:Remove() end
end

net.Receive(NET_CARNET, function()
	local data = MRP.Net.ReadTable(64000)
	if istable(data) and istable(data.objets) then openCarnet(data) end
end)

 
function M.CarnetExemple()
	openCarnet({
		metier = "exemple", titre = "Carnet de pêche", couverture = "bois",
		records = { { cle = "taille", nom = "Taille", unite = "cm" }, { cle = "poids", nom = "Poids", unite = "kg" } },
		objets = {
			{ id = "truite", nom = "Truite", rarete = 1, icone = "star", nombre = 12, premiere = os.time() - 86400 * 3,
			  description = "La plus commune du lac, mais jamais deux fois la même.", records = { taille = 42, poids = 1.3 } },
			{ id = "perche", nom = "Perche", rarete = 1, icone = "star", nombre = 4, premiere = os.time() - 86400, records = { taille = 31 } },
			{ id = "brochet", nom = "Brochet", rarete = 2, icone = "star", nombre = 1, premiere = os.time(), records = { taille = 78, poids = 4.2 } },
			{ id = "silure", nom = "Silure", rarete = 3, icone = "star", nombre = 0 },
			{ id = "esturgeon", nom = "Esturgeon", rarete = 4, icone = "star", nombre = 0 },
			{ id = "carpe_koi", nom = "Carpe koï", rarete = 4, icone = "star", nombre = 0 },
			{ id = "botte", nom = "Vieille botte", rarete = 1, icone = "star", nombre = 2, premiere = os.time() },
		},
	})
end

concommand.Add("mrp_carnet", function(_, _, args)
	if args[1] then M.OuvrirCarnet(args[1]) end
end, nil, "Ouvre un carnet de collection (mrp_carnet <métier>)")

 
 
 

local atelier

 
 
 
 
function M.RemplirAtelier(scroll, data)
	scroll:Clear()
	local list = data.outils or {}
	if #list == 0 then
		local e = scroll:Add("MRPEmptyState")
		if IsValid(e) then
			e:Dock(TOP)
			if e.SetTitle then e:SetTitle("Aucune amélioration pour ce métier") end
			e:SetTall(S(200))
		end
		return
	end
	for _, o in ipairs(list) do
		local row = scroll:Add("Panel")
		row:Dock(TOP)
		row:DockMargin(0, 0, 0, S(MRP.Space.SM))
		row:SetTall(S(96))
		function row:Paint(w, h)
			 
			self.vifCard = vif("CardBegin", self, w, h, { radius = MRP.Radius.MD })
			if not self.vifCard then MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.MD), MRP.Color.Surface) end
			MRP.Icon(o.icone or "tool", S(16), h / 2 - S(16), S(32), MRP.Color.Text)
			draw.SimpleText(o.nom, MRP.Font.Title, S(64), S(18), MRP.Color.Text)
			local lv = ("Niveau %d / %d"):format(o.niveau, o.max)
			if o.niveau > 0 and not o.cache then lv = lv .. (", ×%s"):format(fmt(o.valeur)) end
			draw.SimpleText(lv, MRP.Font.Small, S(64), S(46), MRP.Color.TextMuted or MRP.Color.Text)
			if o.description then
				draw.SimpleText(o.description, MRP.Font.Small, S(64), S(68), MRP.Color.TextMuted or MRP.Color.Text)
			end
			vif("CardEnd", self, self.vifCard)
		end
		local b = vgui.Create("MRPButton", row)
		if o.verrou then
			b:SetLabel(o.verrou)
			b:SetVariant("secondary")
			b:SetEnabled(false)
		elseif o.prix then
			b:SetLabel((o.niveau == 0 and "Acheter pour " or "Améliorer pour ") .. MRP.Money(o.prix))
			b:SetVariant("secondary")
			b.DoClick = function()
				net.Start(NET_ACHETER)
				MRP.Net.WriteString(data.metier, 32)
				MRP.Net.WriteString(o.id, 48)
				net.SendToServer()
			end
		else
			b:SetLabel("Niveau maximum")
			b:SetVariant("secondary")
			b:SetEnabled(false)
		end
		b:SizeToLabel()
		function row:PerformLayout(w, h) b:SetPos(w - b:GetWide() - S(16), h / 2 - b:GetTall() / 2) end
	end
end

local function openAtelier(data)
	if IsValid(atelier) then
		atelier.data = data
		atelier:Rebuild()
		return
	end

	local f = vgui.Create("MRPFrame")
	atelier = f
	f.data = data
	f:SetTitle("Améliorations")
	f:SetSubtitle(data.titre)
	f:SetResponsiveSize(0.4, 0.6, 560, 420, 820, 760)
	f:Open()

	local scroll = vgui.Create("MRPScrollPanel", f.Body)
	scroll:Dock(FILL)

	function f:Rebuild() M.RemplirAtelier(scroll, self.data) end
	f:Rebuild()
end
M.OuvrirAtelierFenetre = openAtelier

net.Receive(NET_ATELIER, function()
	local data = MRP.Net.ReadTable(32000)
	if istable(data) then openAtelier(data) end
end)

