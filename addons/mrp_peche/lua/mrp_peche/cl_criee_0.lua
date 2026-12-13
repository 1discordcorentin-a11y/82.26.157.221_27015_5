-- oink.industries
-- lua source: addons/mrp_peche/lua/mrp_peche/cl_criee.lua


















local P = MRP_Peche





local function vif(name, ...)
	local V = MRP.Vif
	local f = V and V[name]
	if f then return f(...) end
end

local UI = P.UI

local ACT = { VENDRE = 1 }

 
 
 

local ENT = {}
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Criée"
ENT.Author = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:Draw()
	self:DrawModel()
end









function P.AttachCrieePlate(ent)
	if not (MRP.World and MRP.World.Attach) then return end

	MRP.World.Attach(ent, {
		icon = "food",
		maxDist = 260,
		speed = 9,
		update = function(p, e)
			p.title = e:GetNWString("mrp_peche_nom", "La criée")
			p.subtitle = "Poissonnier - vente de la pêche"
		end,
	})
end

function ENT:Initialize()
	P.AttachCrieePlate(self)
end

function ENT:OnRemove()
	if MRP.World and MRP.World.Detach then MRP.World.Detach(self) end
end

scripted_ents.Register(ENT, P.CrieeClass)

 
for _, e in ipairs(ents.FindByClass(P.CrieeClass)) do
	if MRP.World and MRP.World.Detach then MRP.World.Detach(e) end
	P.AttachCrieePlate(e)
end

 
 
 

local function S(v) return MRP.S and MRP.S(v) or v end
local function font(role) return (MRP.Font and (MRP.Font[role] or MRP.Font.Body)) or "DermaDefault" end
local function play(nom) if MRP.Play then MRP.Play(nom) end end

local function money(n)
	return DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(n) or (tostring(n) .. " $")
end

local function act(a, id)
	net.Start("mrp_peche.CrieeAct")
		net.WriteUInt(a, 3)
		if id then net.WriteString(id) end
	net.SendToServer()
end

 
 
 

local win

local function fermer()
	if IsValid(win) then
		play("Close")
		win:Remove()
	end
end

local function ardoise(parent)
	local p = vgui.Create("Panel", parent)

	function p:Paint(w, h)
		local data = win.data or {}
		local x, y, iw, ih = UI.ArdoiseBox(0, 0, w, h, S(14))
		local pad = S(22)
		x, y, iw = x + pad, y + pad, iw - pad * 2

		draw.SimpleText(MRP.Upper and MRP.Upper("Ardoise du jour") or "ARDOISE DU JOUR", font("SmallStrong"), x, y, UI.CraieDouce)
		draw.SimpleText(("Glacière %d / %d"):format(data.n or 0, data.max or 0), font("SmallStrong"), x + iw, y, UI.CraieDouce, TEXT_ALIGN_RIGHT)
		y = y + S(34)

		local lignes = data.lignes or {}
		if #lignes == 0 then
			draw.SimpleText("Glacière vide.", font("H3"), x, y + S(10), UI.Craie)
			draw.SimpleText("Revenez avec du poisson : le prix dépend", font("Body"), x, y + S(56), UI.CraieDouce)
			draw.SimpleText("de l'espèce et de la taille.", font("Body"), x, y + S(82), UI.CraieDouce)
			return
		end

		local rowH = math.min(S(52), (ih - S(200)) / math.max(1, #lignes))
		for _, row in ipairs(lignes) do
			local e = P.Especes[row.index]
			if e then
				local col = e.rarete >= 3 and (MRP.Color.Rarity and MRP.Color.Rarity[e.rarete] or MRP.Brand.Peach) or UI.Craie
				UI.Poisson(x + S(22), y + rowH * 0.45, S(36), col, false, 0)
				draw.SimpleText(("%s  ×%d"):format(e.nom, row.n), font("BodyStrong"), x + S(52), y + rowH * 0.45, UI.Craie, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				if (row.best or 0) > 0 then
					draw.SimpleText(("le plus grand : %d cm"):format(row.best), font("Micro"), x + S(52), y + rowH * 0.45 + S(18), UI.CraieDouce, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
				draw.SimpleText(money(row.val or 0), font("BodyStrong"), x + iw, y + rowH * 0.45, UI.Craie, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				y = y + rowH
			end
		end

		 
		y = y + S(8)
		surface.SetDrawColor(UI.CraieDouce)
		for dx = 0, iw - S(8), S(16) do surface.DrawRect(x + dx, y, S(10), math.max(1, S(2))) end
		y = y + S(16)
		draw.SimpleText("Total", font("H3"), x, y, UI.Craie)
		draw.SimpleText(money(data.total or 0), font("H2"), x + iw, y - S(4), UI.Craie, TEXT_ALIGN_RIGHT)
	end

	 
	local b = vgui.Create("DButton", p)
	b:SetText("")
	function b:Paint(w, h)
		local data = win.data or {}
		local on = (data.n or 0) > 0
		local r = h / 2
		 
		local hover = MRP.Motion(self, "hover", (on and self:IsHovered()) and 1 or 0, MRP.Speed.Fast)
		local press = MRP.Motion(self, "press", (on and self:IsDown()) and 1 or 0, MRP.Speed.Snap)
		local pushed = vif("BeginPress", self, w, h, hover, press, 0)
		if on then
			MRP.Draw.GradientRounded(0, 0, w, h, r, MRP.Grad.Brand, 0)
			if hover > 0.01 then MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Alpha(MRP.Brand.Paper, 28 * hover)) end
			vif("Glint", 0, 0, w, h, r, 0)
		else
			MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Alpha(MRP.Brand.Paper, 18))
		end
		local t = on and ("Vendre la glacière pour " .. money(data.total or 0)) or "Rien à vendre"
		draw.SimpleText(t, font("BodyStrong"), w / 2, h / 2, on and MRP.Brand.Ink or UI.CraieDouce, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		if pushed then vif("EndPress", true) end
	end
	function b:DoClick()
		if ((win.data or {}).n or 0) <= 0 then return end
		play("Select")
		act(ACT.VENDRE)
	end

	function p:PerformLayout(w, h)
		local m = S(10) + S(22)
		b:SetSize(w - m * 2, S(54))
		b:SetPos(m, h - m - S(54))
	end

	return p
end

local function creer()
	local f = vgui.Create("EditablePanel")
	win = f
	f:SetSize(math.min(S(620), ScrW() - S(40)), math.min(S(680), ScrH() - S(40)))
	f:Center()
	f:MakePopup()
	f:SetKeyboardInputEnabled(true)
	f.t0 = RealTime()
	 
	f.vif = MRP.Vif ~= nil and MRP.Vif.OpenWindow ~= nil
	vif("OpenWindow", f)
	play("Open")
	if MRP.Overlay and MRP.Overlay.Enter then MRP.Overlay.Enter("mrp_peche.criee") end

	function f:OnRemove()
		if MRP.Overlay and MRP.Overlay.Leave then MRP.Overlay.Leave("mrp_peche.criee") end
	end
	function f:OnKeyCodePressed(k)
		if k == KEY_ESCAPE or k == KEY_E then fermer() end
	end
	function f:Think()
		if input.IsKeyDown(KEY_ESCAPE) then
			gui.HideGameUI()
			fermer()
			return
		end
		 
		if IsValid(self.ent) and LocalPlayer():GetPos():DistToSqr(self.ent:GetPos()) > 300 * 300 then fermer() end
	end

	function f:Paint(w, h)
		local base = surface.GetAlphaMultiplier()
		local a = self.vif and 1 or math.Clamp((RealTime() - self.t0) * 6, 0, 1)
		surface.SetAlphaMultiplier(base * a)
		UI.Planche(0, 0, w, h, S(18), 21, { planche = S(68) })
		local pad = S(28)
		draw.SimpleText(self.titre or "La criée", font("H2"), pad, S(22), MRP.Brand.Paper)
		draw.SimpleText("Poissonnerie du port : on achète au poids et à la taille", font("Body"), pad, S(62), MRP.Alpha(MRP.Brand.Paper, 170))
		surface.SetAlphaMultiplier(base)
	end

	 
	local x = vgui.Create("DButton", f)
	x:SetText("")
	function x:Paint(w, h)
		local fond = UI.Bois()
		UI.Cercle(w / 2, h / 2, w / 2, self:IsHovered() and MRP.Brand.Coral or MRP.Mix(fond, MRP.Brand.Ink, 0.3))
		draw.SimpleText("×", font("H3"), w / 2, h / 2 - S(2), MRP.Brand.Paper, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	x.DoClick = fermer

	local gauche = ardoise(f)

	function f:PerformLayout(w, h)
		local pad = S(28)
		local top = S(100)
		x:SetSize(S(36), S(36))
		x:SetPos(w - pad - S(36), S(24))
		gauche:SetPos(pad, top)
		gauche:SetSize(w - pad * 2, h - top - pad)
	end

	return f
end

 
local function montrer(ent, data)
	if not (MRP.Draw and MRP.Font and UI) then
		if MRP.Notify then MRP.Notify("La criée n'est pas prête, réessayez.", "info", 3) end
		return
	end

	local neuf = not IsValid(win)
	if neuf then creer() end

	win.data = data
	win.ent = IsValid(ent) and ent or win.ent
	win.titre = IsValid(ent) and ent:GetNWString("mrp_peche_nom", "La criée") or win.titre or "La criée"
end

net.Receive("mrp_peche.Criee", function()
	local ent = net.ReadEntity()
	local data = net.ReadTable() or {}
	montrer(ent, data)
end)

 
 
 
 
 
 
 
 
 
 
 
 
 

local function decimal(v)
	local s = string.format("%.2f", v):gsub("0+$", ""):gsub("%.$", "")
	return (s:gsub("%.", ","))
end

 
local function effet(id, v)
	if id == "canne" then return "Portée ×" .. decimal(v or 1) end
	if id == "moulinet" then return "Ligne ×" .. decimal(v or 1) end
	local n = 1 + math.floor(v or 0)
	return ("%d appât%s"):format(n, n > 1 and "s" or "")
end

local TITRES = { canne = "La canne", moulinet = "Le moulinet", appats = "La boîte d'appâts" }

 
local function couper(txt, police, w)
	surface.SetFont(police)
	if surface.GetTextSize(txt) <= w then return txt end
	local n = utf8.len(txt) or #txt
	while n > 1 do
		n = n - 1
		local t = string.sub(txt, 1, (utf8.offset(txt, n + 1) or (#txt + 1)) - 1) .. "…"
		if surface.GetTextSize(t) <= w then return t end
	end
	return "…"
end

local function etat()
	local M = MRP.Metiers
	return M and M.BureauEtat and M.BureauEtat[P.Metier]
end

local function acheter(id)
	net.Start("mrp_metiers.Acheter")
		MRP.Net.WriteString(P.Metier, 32)
		MRP.Net.WriteString(id, 48)
	net.SendToServer()
end

function P.ConstruireAtelier(body)
	local board = vgui.Create("Panel", body)
	board:Dock(FILL)
	board.outils, board.niveaux = {}, {}
	board.survol = nil

	 
	function board:Paint(w, h)
		UI.Planche(0, 0, w, h, S(14), 21, { planche = S(68) })
		draw.SimpleText("Atelier de la canne", font("H2"), S(26), S(18), MRP.Brand.Paper)
		local lvl = self.niveaux
		local c = P.NomsNiveaux.canne[(lvl.canne or 0) + 1] or ""
		local m = P.NomsNiveaux.moulinet[(lvl.moulinet or 0) + 1] or ""
		draw.SimpleText(c .. " - " .. m, font("Body"), S(26), S(58), MRP.Alpha(MRP.Brand.Paper, 170))
	end

	local page = vgui.Create("Panel", board)
	function page:Paint(w, h) UI.Papier(0, 0, w, h, S(10)) end

	 
	local vue = vgui.Create("DModelPanel", page)
	vue:SetMouseInputEnabled(false)
	vue:SetModel(P.CanneModele or P.Model("canne"))
	vue:SetAmbientLight(Color(90, 86, 80))
	vue:SetDirectionalLight(BOX_TOP, Color(255, 244, 228))
	vue:SetDirectionalLight(BOX_FRONT, Color(170, 170, 176))
	vue:SetDirectionalLight(BOX_RIGHT, Color(110, 110, 120))

	





	local function cadrer(w, h)
		local ent = vue:GetEntity()
		if not IsValid(ent) then return end
		ent:SetupBones()
		local b = ent:LookupBone("canne_1")
		local mtx = b and ent:GetBoneMatrix(b)
		local axe, haut, centre
		if mtx then
			axe, haut = mtx:GetForward(), mtx:GetUp()
			 
			centre = mtx:GetTranslation() + axe * 7.5 - haut * 1.6
		else
			local mn, mx = ent:GetRenderBounds()
			axe, haut, centre = Vector(1, 0, 0), Vector(0, 0, 1), (mn + mx) / 2
		end
		local cote = haut:Cross(axe)
		local fov = 24
		local large = math.max(84, 20 * (w / math.max(1, h)))
		local dist = (large / 2) / math.tan(math.rad(fov / 2))
		vue:SetFOV(fov)
		vue:SetCamPos(centre - cote * dist)
		vue:SetLookAng(cote:AngleEx(haut))
	end
	function vue:LayoutEntity(e)
		local lvl = board.niveaux
		local c, m = lvl.canne or 0, lvl.moulinet or 0
		if board.survol == "canne" then c = math.min(3, c + 1) end
		if board.survol == "moulinet" then m = math.min(3, m + 1) end
		P.AppliquerNiveaux(e, c, m)
	end

	 
	local lignes = {}
	for _, a in ipairs(P.Ameliorations) do
		local row = vgui.Create("DButton", page)
		row:SetText("")
		row.id = a.id
		lignes[#lignes + 1] = row

		function row:OnCursorEntered() board.survol = self.id end
		function row:OnCursorExited() if board.survol == self.id then board.survol = nil end end

		function row:Paint(w, h)
			local o = board.outils[self.id]
			if not o then return end
			local fond, bord, ink, soft = UI.Page()
			local hover = self:IsHovered() and o.prix and not o.verrou
			MRP.Draw.RoundedBox(0, 0, w, h, S(10), MRP.Alpha(bord, hover and 150 or 70))

			 
			local f = self.flash and (RealTime() - self.flash) or 9
			if f < 0.8 then MRP.Draw.RoundedBox(0, 0, w, h, S(10), MRP.Alpha(MRP.Brand.Coral, 90 * (1 - f / 0.8))) end

			 
			local pad = S(16)
			local bw, bh = S(124), S(32)
			local gauche = w - pad * 2 - bw - S(14)
			local noms = P.NomsNiveaux[self.id] or {}

			draw.SimpleText(TITRES[self.id] or o.nom or self.id, font("BodyStrong"), pad, S(12), ink)

			local niveau = noms[o.niveau + 1] or ""
			if o.prix and noms[o.niveau + 2] then niveau = niveau .. "  →  " .. noms[o.niveau + 2] end
			draw.SimpleText(couper(niveau, font("Small"), gauche), font("Small"), pad, S(38), soft)

			local cy = h - S(20)
			for i = 1, o.max do
				local cx = pad + S(6) + (i - 1) * S(18)
				UI.Cercle(cx, cy, S(6), i <= o.niveau and MRP.Brand.Coral or bord)
				if i > o.niveau then UI.Cercle(cx, cy, S(4), fond) end
			end
			local ex = pad + S(6) + o.max * S(18)
			local eff = effet(self.id, o.niveau > 0 and o.valeur or (self.id == "appats" and 0 or 1))
			if o.prix then eff = eff .. "  →  " .. effet(self.id, o.suivante) end
			draw.SimpleText(couper(eff, font("Micro"), gauche - (ex - pad)), font("Micro"), ex, cy, soft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			if o.verrou then
				draw.SimpleText(couper(o.verrou, font("SmallStrong"), bw + S(60)), font("SmallStrong"), w - pad, h / 2, soft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			elseif o.prix then
				draw.SimpleText(money(o.prix), font("BodyStrong"), w - pad, S(12), ink, TEXT_ALIGN_RIGHT)
				local bx, by = w - pad - bw, h - bh - S(10)
				MRP.Draw.RoundedBox(bx, by, bw, bh, bh / 2, hover and ink or bord)
				if not hover then MRP.Draw.RoundedBox(bx + 2, by + 2, bw - 4, bh - 4, bh / 2 - 2, fond) end
				draw.SimpleText(o.niveau == 0 and "Acheter" or "Améliorer", font("SmallStrong"), bx + bw / 2, by + bh / 2, hover and fond or ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			else
				draw.SimpleText("Niveau maximum", font("SmallStrong"), w - pad, h / 2, MRP.Brand.CoralInk or ink, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
		end

		function row:DoClick()
			local o = board.outils[self.id]
			if not (o and o.prix) or o.verrou then return end
			play("Select")
			acheter(self.id)
		end
	end

	function board:PerformLayout(w, h)
		local pad = S(22)
		local top = S(96)
		page:SetPos(pad, top)
		page:SetSize(w - pad * 2, h - top - pad)
	end

	function page:PerformLayout(w, h)
		local pad = S(18)
		local rowH, gap = S(90), S(10)
		local bas = h - pad - (#lignes * rowH + (#lignes - 1) * gap)
		vue:SetPos(pad, pad)
		vue:SetSize(w - pad * 2, math.max(S(60), bas - pad - gap))
		cadrer(vue:GetWide(), vue:GetTall())
		for i, row in ipairs(lignes) do
			row:SetPos(pad, bas + (i - 1) * (rowH + gap))
			row:SetSize(w - pad * 2, rowH)
		end
	end

	 
	local function lire(data)
		local avant = board.lu and board.outils
		board.outils, board.niveaux = {}, {}
		for _, o in ipairs(data.outils or {}) do
			board.outils[o.id] = o
			board.niveaux[o.id] = o.niveau
			if avant and avant[o.id] and o.niveau > avant[o.id].niveau then
				for _, row in ipairs(lignes) do
					if row.id == o.id then row.flash = RealTime() end
				end
				play("Brand")
			end
		end
		board.lu = true
	end

	function board:Think()
		local data = etat()
		if data and data ~= self.data then
			self.data = data
			lire(data)
		end
	end

	if MRP.Metiers and MRP.Metiers.DemanderBureau then MRP.Metiers.DemanderBureau(P.Metier) end
	return board
end

