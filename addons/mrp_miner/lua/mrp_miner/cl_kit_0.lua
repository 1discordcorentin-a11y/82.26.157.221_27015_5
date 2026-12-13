-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/cl_kit.lua


































local M = MRP_Miner

local OP_LIST, OP_REMOVE_AIMED = 0, 3

local function send(op)
	net.Start("mrp_miner.Build")
		net.WriteUInt(op, 3)
	net.SendToServer()
end

 
 
 

 
local ROLE = {
	crusher = "Broie le minerai brut. Il reçoit les tapis par la Rampe de concasseur, à l'arrière.",
	smelter = "Fond le concassé. Entrée par la Rampe de fonderie, sortie par les tuyaux du bas.",
	press = "Coule et frappe les lingots. Le métal arrive par la Colonne de presse.",
	packer = "Se colle devant la presse : il range les lingots en caisse.",
	hub = "Le départ de l'installation : on y vide son minerai brut, elle l'envoie sur les tapis.",
	splitter = "Sur un tapis : envoie chaque minerai tout droit, à gauche ou à droite.",
	plant = "Obligatoire : brûle le charbon et alimente les machines autour d'elle.",
	pole = "Porte le courant plus loin : se relie tout seul aux poteaux voisins.",
	pipe_press = "Le dernier tuyau : passe derrière la presse et entre par le dessus.",
	pipe_elbow = "Fait tourner le tuyau d'un quart de tour.",
	pipe_96 = "Tuyau droit, de la fonderie vers la presse.",
	pipe_48 = "Tuyau droit, de la fonderie vers la presse.",
	pipe_24 = "Tuyau droit, de la fonderie vers la presse.",
	conveyor_64 = "Tapis droit : transporte le minerai.",
	conveyor_128 = "Tapis droit : transporte le minerai.",
	conveyor_rise = "Monte le concassé au-dessus de l'entonnoir de la fonderie.",
	conveyor_turn = "Fait tourner le tapis d'un quart de tour.",
	conveyor_rise_c = "Monte le minerai brut au-dessus de la trémie du concasseur.",
}

 
local TABS = {
	{ id = "machines", label = "Machines", icon = "settings",
	  items = { "crusher", "smelter", "press", "packer", "hub" } },
	{ id = "pipes", label = "Tuyaux", icon = "mrp_miner_pipes", repli = "tool",
	  items = { "pipe_press", "pipe_elbow", "pipe_96", "pipe_48", "pipe_24" } },
	{ id = "belts", label = "Tapis", icon = "arrowright",
	  items = { "conveyor_64", "conveyor_128", "conveyor_rise", "conveyor_turn", "conveyor_rise_c", "splitter" } },
	{ id = "power", label = "Électricité", icon = "mrp_miner_power", repli = "gauge",
	  items = { "plant", "pole" } },
	{ id = "take", label = "Reprendre", icon = "refresh", action = true },
	{ id = "guide", label = "Guide", icon = "info", guide = true },
}

local function poserIcones()
	local pipes = MRP.IconFile("tuning_exhaust_line", "tuning_exhaust_line.png")
	if pipes then MRP.IconImage("mrp_miner_pipes", pipes) end
	local power = MRP.IconFile("dash_battery", nil)
	if power then MRP.IconImage("mrp_miner_power", power) end
	for _, t in ipairs(TABS) do
		t.dessin = (t.icon == "mrp_miner_pipes" and not pipes or t.icon == "mrp_miner_power" and not power) and t.repli or t.icon
	end
end

local catalog, byKey    

local function partIndex(id)
	for i, part in ipairs(M.Parts) do
		if part.id == id and not part.hidden then return i, part end
	end
end

local function buildCatalog()
	local allowed = {}
	for _, b in ipairs(M.BuildKinds or {}) do allowed[b.kind] = true end

	catalog, byKey = {}, {}
	for _, t in ipairs(TABS) do
		t.list = {}
		for _, key in ipairs(t.items or {}) do
			local it
			if M.Placeable[key] then
				if allowed[key] then it = { kind = key, variant = 1, name = M.Placeable[key].name } end
			else
				local i, part = partIndex(key)
				if i and allowed.part then it = { kind = "part", variant = i, name = part.name } end
			end
			if it then
				it.key = key
				it.model = M.PlaceModel(it.kind, it.variant)
				it.role = ROLE[key] or ""
				catalog[#catalog + 1] = it
				it.cell = #catalog
				byKey[key] = it
				t.list[#t.list + 1] = it
			end
		end
	end
end

 
local function refresh(it)
	it.price = M.Int("build_price_" .. it.kind)
	it.sub = it.price > 0 and MRP.Money(it.price) or "Gratuit"
	return it
end

 
local function etat(it)
	local max = M.Int("build_max_" .. it.kind)
	local n = M.MyBuildCount and M.MyBuildCount(it.kind) or 0
	if n >= max then return false, ("Maximum atteint (%d)"):format(max) end
	if it.price > 0 and not (MRP.PeutPayer and MRP.PeutPayer(LocalPlayer(), it.price) or LocalPlayer():canAfford(it.price)) then return false, "Pas assez d'argent" end
	return true
end

 
 
 

local function metres(u) return math.max(1, math.Round(u * 0.01905)) end

local function pages()
	local use = MRP.Keys.Bind("+use")
	local supply, reach = metres(M.Num("power_supply")), metres(M.Num("power_reach"))
	return {
		{ "Avant tout : le courant", ("Sans courant, aucune machine ne tourne. Posez une Centrale à charbon (onglet Électricité), approchez-vous de son écran et appuyez sur %s : « Verser tout mon charbon », puis « Démarrer la centrale ». Le charbon se pioche sur les gisements de charbon. Soute vide, tout s'arrête : pensez à la remplir."):format(use),
		  { "plant" } },
		{ "Amener le courant", ("La centrale alimente les machines à environ %d m autour d'elle. Plus loin, plantez des Poteaux électriques : à moins de %d m l'un de l'autre, ils se relient tout seuls, et chacun alimente %d m autour. Une machine sans courant affiche « Sans courant » et sa balise passe au rouge."):format(supply, reach, supply),
		  { "plant", "pole" } },
		{ "La centrale de tri", "Le départ de l'installation : videz-y le minerai brut de votre sac. Elle l'envoie sur ses sorties, vers vos tapis, et son tableau règle la sortie de chaque minerai. Sur le trajet, un Répartiteur envoie chaque minerai tout droit, à gauche ou à droite.",
		  { "hub", "splitter" } },
		{ "Le concasseur", "Il broie le minerai brut. Les tapis y arrivent par la Rampe de concasseur, qui monte au-dessus de sa trémie, par l'arrière. Vous pouvez aussi le charger à la main depuis son écran. Le concassé ressort sur un tapis.",
		  { "crusher", "conveyor_rise_c" } },
		{ "La fonderie", "Elle fond le concassé. Le tapis qui sort du concasseur la rejoint par la Rampe de fonderie, posée au-dessus de son entonnoir. Le métal fondu repart par la goulotte du bas : branchez-y vos tuyaux.",
		  { "smelter", "conveyor_rise" } },
		{ "La presse à lingots", "Tirez des tuyaux (droits, ou Coude 90° pour tourner) de la fonderie jusqu'à la presse. Le dernier morceau est la Colonne de presse : elle passe derrière la presse et entre par le dessus. La presse coule le métal et frappe les lingots.",
		  { "pipe_96", "pipe_press", "press" } },
		{ "L'emballeur", ("Collez-le devant la presse : il range les lingots dans une caisse de %d. Sortez la caisse depuis son écran, posez-la devant le Négociant et vendez-la."):format(M.Int("crate_size")),
		  { "packer" } },
		{ "Raccorder et reprendre", ("Un point blanc marque chaque raccord libre : visez-le, la pièce s'y aimante et l'aperçu passe au vert. %s ou la molette tourne la pièce. « Reprendre » rend %d %% du prix d'une de vos constructions ; %s sur elle la déplace, sans frais."):format(MRP.Keys.Bind("+reload"), M.Int("build_refund"), MRP.Keys.Bind("+use")),
		  {} },
	}
end

 
 
 

local G = {
	Anneau   = 104,    
	Disque   = 56,     
	Pastille = 20,     
	Arc      = 250,    
	Bulle    = 46,     
	Places   = 6,      
	Etiquette = 140,   
	Fiche    = 58,     
	Ecart    = 10,     
}
local PAS = 180 / (G.Places - 1)

local kit = {
	tab = 1,           
	page = 1,          
	deploi = 0,        
}

local menu                 
local atlas                
local iconsPending
local taking               
local clicker              

M.Kit = M.Kit or {}

local function holdingKit()
	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() then return false end
	local w = me:GetActiveWeapon()
	return IsValid(w) and w:GetClass() == M.KitClass
end

local function setClicker(on)
	if on == (clicker == true) then return end
	clicker = on or nil
	gui.EnableScreenClicker(on)
end

local function taille()
	return MRP.S((G.Arc + G.Etiquette / 2) * 2), MRP.S(G.Fiche + MRP.Space.SM + G.Arc + G.Bulle + G.Anneau)
end

local function polaire(cx, cy, r, deg)
	local a = math.rad(deg)
	return cx + math.cos(a) * r, cy - math.sin(a) * r
end

 
 
 

local open, close, startPose, startTake, startMove

local PANNEAU = {}

function PANNEAU:Init()
	self:SetMouseInputEnabled(true)
	self:SetKeyboardInputEnabled(false)
	self:MRPFadeIn()
end

function PANNEAU:Tab() return TABS[kit.tab] end

function PANNEAU:Centre()
	return self:GetWide() / 2, self:GetTall() - MRP.S(G.Anneau)
end

function PANNEAU:AnglePastille(j)
	return 90 - (j - 1) * 360 / #TABS
end

 
function PANNEAU:PastilleSous(mx, my)
	local cx, cy = self:Centre()
	local d = math.Distance(mx, my, cx, cy)
	if d <= MRP.S(G.Disque) then return "centre" end
	if d > MRP.S(G.Anneau) then return nil end
	local r = MRP.S((G.Anneau + G.Disque) / 2)
	local best, dist
	for j = 1, #TABS do
		local px, py = polaire(cx, cy, r, self:AnglePastille(j))
		local dd = math.Distance(mx, my, px, py)
		if not dist or dd < dist then best, dist = j, dd end
	end
	return best
end

 
function PANNEAU:Bulles()
	local t = self:Tab()
	local list = t.list or {}
	local out = {}
	if #list == 0 then return out end

	local cx, cy = self:Centre()
	local k = MRP.Ease and MRP.Ease.OutCubic and MRP.Ease.OutCubic(kit.deploi) or kit.deploi
	local rayon = MRP.S(G.Anneau) + (MRP.S(G.Arc) - MRP.S(G.Anneau)) * k
	 
	local decal = (G.Places - math.min(#list, G.Places)) / 2
	for i, it in ipairs(list) do
		if i > G.Places then break end
		local bx, by = polaire(cx, cy, rayon, 180 - ((i - 1) + decal) * PAS)
		out[i] = { it = it, x = bx, y = by }
	end
	return out
end

function PANNEAU:BulleSous(mx, my)
	if kit.deploi < 0.9 then return nil end
	local r = MRP.S(G.Bulle)
	for _, b in ipairs(self:Bulles()) do
		if math.Distance(mx, my, b.x, b.y) <= r then return b.it end
	end
end

 
function PANNEAU:CadreGuide()
	local cx, cy = self:Centre()
	local h = cy - MRP.S(G.Anneau) - MRP.S(12)
	return 0, 0, self:GetWide(), h
end

function PANNEAU:PerformLayout()
	local w, h = taille()
	self:SetSize(w, h)
	self:SetPos(math.floor((ScrW() - w) / 2), ScrH() - MRP.S(G.Ecart) - h)
end

function PANNEAU:Think()
	local t = self:Tab()
	kit.deploi = MRP.Approach(kit.deploi, (t.list and #t.list > 0) and 1 or 0, MRP.Speed.Base)

	local w, h = taille()
	if self:GetWide() ~= w or self:GetTall() ~= h or self:GetY() ~= ScrH() - MRP.S(G.Ecart) - h then
		self:InvalidateLayout()
	end

	local mx, my = self:CursorPos()
	local over = self:IsHovered() and self:BulleSous(mx, my) or nil
	if over ~= self.survol then
		self.survol = over
		if over then MRP.Play("Hover") end
	end
end

function PANNEAU:Choisir(j)
	local t = TABS[j]
	if not t then return end
	MRP.Play("Click")
	if t.action then return startTake() end
	if j ~= kit.tab then
		kit.tab = j
		kit.deploi = 0
	end
end

 
 
function PANNEAU:Tourner(sens)
	local t = self:Tab()
	if t.guide then
		local mx, my = self:CursorPos()
		local x, y, w, h = self:CadreGuide()
		if my >= y and my <= y + h then
			local n = #pages()
			kit.page = math.Clamp(kit.page + sens, 1, n)
			MRP.Play("Tab")
			return
		end
	end

	local j = kit.tab
	repeat j = ((j - 1 + sens) % #TABS) + 1 until not TABS[j].action
	kit.tab, kit.deploi = j, 0
	MRP.Play("Tab")
end

function PANNEAU:OnMouseWheeled(delta)
	self:Tourner(delta > 0 and -1 or 1)
	return true
end

function PANNEAU:OnMousePressed(code)
	if code == MOUSE_RIGHT then return close(true) end
	if code ~= MOUSE_LEFT then return end

	local mx, my = self:CursorPos()
	local j = self:PastilleSous(mx, my)
	if j == "centre" then return end
	if j then return self:Choisir(j) end

	local t = self:Tab()
	if t.guide then
		local x, y, w, h = self:CadreGuide()
		if my >= y and my <= y + h then
			 
			local n = #pages()
			local p = math.Clamp(kit.page + (mx < w / 2 and -1 or 1), 1, n)
			if p ~= kit.page then kit.page = p MRP.Play("Tab") end
		end
		return
	end

	local it = self:BulleSous(mx, my)
	if not it then return end
	refresh(it)
	local ok = etat(it)
	if not ok then return MRP.Play("Warning") end
	MRP.Play("Click")
	startPose(it)
end

local function peindreAnneau(self)
	local cx, cy = self:Centre()
	local R, D = MRP.S(G.Anneau), MRP.S(G.Disque)
	local mx, my = self:CursorPos()
	local survol = self:IsHovered() and self:PastilleSous(mx, my) or nil

	MRP.Draw.Circle(cx, cy, R, MRP.Color.OverlayBg)
	MRP.Draw.Arc(cx, cy, R, MRP.S(MRP.Stroke.Hair), 0, 360, MRP.Color.OverlayBorder)
	MRP.Draw.Circle(cx, cy, D, MRP.Color.OverlayGlass)
	MRP.Draw.Arc(cx, cy, D, MRP.S(MRP.Stroke.Hair), 0, 360, MRP.Color.OverlayBorder)

	local rp = MRP.S(G.Pastille)
	local rm = MRP.S((G.Anneau + G.Disque) / 2)
	local ic = MRP.S(20)
	for j, t in ipairs(TABS) do
		local px, py = polaire(cx, cy, rm, self:AnglePastille(j))
		local choisi = j == kit.tab
		if choisi then
			 
			MRP.Draw.GradientRounded(px - rp, py - rp, rp * 2, rp * 2, rp, MRP.Grad.Brand)
		elseif survol == j then
			MRP.Draw.Circle(px, py, rp, MRP.Color.OverlayRaise)
		end
		local col = choisi and MRP.Color.OverlayInk or MRP.Alpha(MRP.Color.OverlayText, survol == j and 255 or 210)
		MRP.Icon(t.dessin or t.icon, px - ic / 2, py - ic / 2, ic, col)
	end

	 
	local montre = (isnumber(survol) and TABS[survol]) or self:Tab()
	local sous
	if montre.action then sous = "viser, cliquer"
	elseif montre.guide then sous = "comment ça marche"
	elseif montre.id == "power" then sous = "obligatoire"
	else
		local n = #(montre.list or {})
		sous = n .. " " .. (n > 1 and "objets" or "objet")
	end
	MRP.Draw.Text(MRP.Truncate(montre.label, MRP.Font.SmallStrong, D * 1.8), MRP.Font.SmallStrong, cx, cy - MRP.S(8), MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	MRP.Draw.Text(sous, MRP.Font.Micro, cx, cy + MRP.S(12), MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function peindreBulles(self)
	local br = MRP.S(G.Bulle)
	local a = kit.deploi
	surface.SetAlphaMultiplier(a)
	for _, b in ipairs(self:Bulles()) do
		local it = refresh(b.it)
		local ok = etat(it)
		local over = self.survol == it

		 
		 
		 
		if atlas then
			MRP.Draw.Mask(function()
				MRP.Draw.Circle(b.x, b.y, br, color_white)
			end, function()
				M.DrawEditorIcon(it.cell, b.x - br, b.y - br, br * 2, atlas)
			end)
		else
			MRP.Draw.Circle(b.x, b.y, br, MRP.Color.OverlayBg)
		end
		if over then MRP.Draw.Circle(b.x, b.y, br, MRP.Color.OverlayTrack) end
		MRP.Draw.Arc(b.x, b.y, br, MRP.S(MRP.Stroke.Hair), 0, 360, over and MRP.Color.OverlayTrack or MRP.Color.OverlayBorder)

		local cw = MRP.S(G.Etiquette)
		local y = b.y + br + MRP.S(4)
		MRP.Draw.Text(MRP.Truncate(it.name, MRP.Font.Caption, cw), MRP.Font.Caption, b.x, y, ok and MRP.Color.OverlayText or MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		MRP.Draw.Text(it.sub, MRP.Font.Micro, b.x, y + MRP.S(19), ok and MRP.Color.OverlaySoft or MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

		if not ok then
			local ic = MRP.S(16)
			MRP.Icon("lock", b.x + br * 0.7 - ic / 2, b.y + br * 0.7 - ic / 2, ic, MRP.Color.OverlayMuted)
		end
	end
	surface.SetAlphaMultiplier(1)
end

 
local function peindreFiche(self, w)
	local l1, l2, c2
	local it = self.survol
	if it then
		refresh(it)
		local ok, why = etat(it)
		local n, max = M.MyBuildCount and M.MyBuildCount(it.kind) or 0, M.Int("build_max_" .. it.kind)
		local count = it.kind == "part" and ("pièces : %d/%d"):format(n, max) or ("vous en avez %d/%d"):format(n, max)
		l1 = it.name .. " - " .. it.sub .. " - " .. count
		l2, c2 = ok and it.role or why, ok and MRP.Color.OverlaySoft or MRP.Color.Warning
	else
		local quit = MRP.Keys.Bind("+use")
		l1 = "Survolez un objet pour savoir à quoi il sert"
		l2, c2 = ("Clic : construire, molette : changer d'onglet, clic droit ou %s : ranger"):format(quit), MRP.Color.OverlayMuted
	end

	local pad = MRP.S(14)
	local f1, f2 = MRP.Font.SmallStrong, MRP.Font.Caption
	l1 = MRP.Truncate(l1, f1, w - pad * 2)
	l2 = MRP.Truncate(l2, f2, w - pad * 2)
	local fw = math.max(MRP.TextWidth(l1, f1), MRP.TextWidth(l2, f2)) + pad * 2
	local fh = MRP.S(G.Fiche)
	surface.SetAlphaMultiplier(kit.deploi)
	MRP.Draw.RoundedBox((w - fw) / 2, 0, fw, fh, MRP.S(MRP.Radius.LG), MRP.Color.OverlayBg)
	MRP.Draw.Outline((w - fw) / 2, 0, fw, fh, MRP.S(MRP.Radius.LG), MRP.S(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
	MRP.Draw.Text(l1, f1, w / 2, fh * 0.32, MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	MRP.Draw.Text(l2, f2, w / 2, fh * 0.70, c2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	surface.SetAlphaMultiplier(1)
end

local function peindreGuide(self)
	local list = pages()
	kit.page = math.Clamp(kit.page, 1, #list)
	local page = list[kit.page]
	local x, y, w, h = self:CadreGuide()
	local r = MRP.S(MRP.Radius.LG)

	MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayBg)
	MRP.Draw.Outline(x, y, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

	local pad = MRP.S(20)
	local icons = page[3]
	local icol = #icons > 0 and MRP.S(76) or 0
	local tx, tw = x + pad, w - pad * 2 - icol

	MRP.Draw.Text(("%d/%d"):format(kit.page, #list), MRP.Font.Micro, tx, y + pad, MRP.Color.OverlayMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	MRP.Draw.Text(MRP.Truncate(page[1], MRP.Font.Title, tw), MRP.Font.Title, tx, y + pad + MRP.S(20), MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	local f = MRP.Font.Small
	local lh = MRP.S(22)
	local ly = y + pad + MRP.S(54)
	for _, line in ipairs(MRP.WrapText(page[2], f, tw)) do
		if ly + lh > y + h - MRP.S(26) then break end
		MRP.Draw.Text(line, f, tx, ly, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		ly = ly + lh
	end

	 
	if atlas and #icons > 0 then
		local side = MRP.S(64)
		local ix = x + w - pad - side
		local iy = y + pad
		for _, key in ipairs(icons) do
			local it = byKey[key]
			if it and iy + side <= y + h - MRP.S(20) then
				local cx0, cy0 = ix, iy
				MRP.Draw.Mask(function()
					MRP.Draw.RoundedBox(cx0, cy0, side, side, MRP.S(MRP.Radius.MD), color_white)
				end, function()
					M.DrawEditorIcon(it.cell, cx0, cy0, side, atlas)
				end)
				iy = iy + side + MRP.S(8)
			end
		end
	end

	 
	local dot, gap = MRP.S(6), MRP.S(8)
	local total = #list * dot + (#list - 1) * gap
	local dx, dy = x + (w - total) / 2, y + h - MRP.S(16)
	for i = 1, #list do
		MRP.Draw.Circle(dx + (i - 1) * (dot + gap) + dot / 2, dy, dot / 2, i == kit.page and MRP.Color.OverlayText or MRP.Color.OverlayTrack)
	end
	local ic = MRP.S(16)
	if kit.page > 1 then MRP.Icon("chevronleft", x + MRP.S(4), dy - ic / 2, ic, MRP.Color.OverlaySoft) end
	if kit.page < #list then MRP.Icon("chevronright", x + w - MRP.S(4) - ic, dy - ic / 2, ic, MRP.Color.OverlaySoft) end
end

function PANNEAU:Paint(w, h)
	if self:Tab().guide then
		peindreGuide(self)
	else
		peindreFiche(self, w)
		peindreBulles(self)
	end
	peindreAnneau(self)

	 
	local cx, cy = self:Centre()
	local R = MRP.S(G.Anneau)
	MRP.Draw.Spark(cx - R, cy - R, MRP.Spark.Small)
end

vgui.Register("MRPMinerKit", PANNEAU, "EditablePanel")

 
 
 

 
 
close = function(user)
	local had = IsValid(menu) or taking
	if IsValid(menu) then
		local m = menu
		m:SetMouseInputEnabled(false)
		m:MRPFadeOut(MRP.Duration and MRP.Duration.Fast or 0.12, function() if IsValid(m) then m:Remove() end end)
	end
	menu, taking = nil, nil
	setClicker(false)
	if user then
		local w = IsValid(LocalPlayer()) and LocalPlayer():GetActiveWeapon()
		if IsValid(w) and w:GetClass() == M.KitClass then w.mrpClosed = true end
	end
	if had then MRP.Play("Close") end
end

open = function(again)
	if not holdingKit() or gui.IsGameUIVisible() then return end
	if IsValid(menu) then return end
	taking = nil

	if not catalog then
		poserIcones()
		buildCatalog()
	end
	 
	iconsPending = true
	if not again then send(OP_LIST) end

	menu = vgui.Create("MRPMinerKit")
	menu:InvalidateLayout(true)
	setClicker(true)
	if not again then MRP.Play("Open") end
end

 
startPose = function(it)
	if IsValid(menu) then menu:Remove() end
	menu = nil
	setClicker(false)

	M.StartEditor("build", { item = refresh(it), onLeave = function()
		if holdingKit() then open(true) end
	end })
	M.EditorByTool = true
end

 
startTake = function()
	if IsValid(menu) then menu:Remove() end
	menu = nil
	setClicker(false)
	taking = {}
end

 
startMove = function(t)
	if not catalog then buildCatalog() end
	local key = t.kind == "part" and (M.Parts[t.variant] or {}).id or t.kind
	local it = byKey[key]
	if not it then return MRP.Notify and MRP.Notify("Cette construction ne se déplace pas.", "warning", 3) end
	taking = nil
	M.StartEditor("build", { item = refresh(it), move = { id = t.id, ent = t.ent }, onLeave = function()
		if holdingKit() then taking = {} end
	end })
	M.EditorByTool = true
end

 
 
local function aimedOwn()
	local tr = LocalPlayer():GetEyeTrace()
	local ent = tr.Entity
	if not IsValid(ent) then return nil end
	if IsValid(ent:GetParent()) then ent = ent:GetParent() end
	local pos = ent:GetPos()
	for _, p in ipairs(M.PlacedList or {}) do
		if p.mine and p.pos:DistToSqr(pos) < 16 * 16 then
			local name = p.kind == "part" and (M.Parts[p.variant] or M.Parts[1]).name or (M.Placeable[p.kind] and M.Placeable[p.kind].name or p.kind)
			local back = math.floor(M.Int("build_price_" .. p.kind) * M.Num("build_refund") / 100)
			return { name = name, back = back, id = p.id, kind = p.kind, variant = p.variant, ent = ent }
		end
	end
	return { foreign = true }
end

function M.Kit.Open() open() end
function M.Kit.Close() close() end
function M.Kit.IsOpen() return IsValid(menu) end
 
function M.Kit.Busy() return IsValid(menu) or taking ~= nil end

 
 
 

local takeHint = { icon = "refresh", maxWidth = 640 }

hook.Add("HUDPaint", "MRP_Miner.Kit", function()
	if iconsPending and catalog then
		iconsPending = false
		 
		atlas = M.RenderIconAtlas("mrp_miner_kit_icons", catalog, 1.35)
	end
	if not taking or not MRP.World or not MRP.World.DrawPlate then return end

	local t = taking.target
	local quit = MRP.Keys.Bind("+use")
	if t and t.name then
		takeHint.title = "Reprendre : " .. t.name
		takeHint.subtitle = ("Clic gauche : reprendre (%s rendus) - %s : déplacer - Clic droit : retour au menu"):format(MRP.Money(t.back), quit)
		takeHint.tone = "success"
	else
		takeHint.title = "Reprendre une construction"
		takeHint.subtitle = ((t and t.foreign) and "Ce n'est pas une de vos constructions - " or "Visez une de vos constructions - ")
			.. ("Clic droit : retour au menu - %s : ranger l'outil"):format(quit)
		takeHint.tone = "danger"
	end
	local w, h = MRP.World.PlateWidth(takeHint), MRP.World.PlateHeight(takeHint)
	MRP.World.DrawPlate((ScrW() - w) / 2, ScrH() - h - MRP.S(40), takeHint, 255)
end)

hook.Add("Think", "MRP_Miner.Kit", function()
	if not IsValid(menu) and not taking then return end
	if not holdingKit() or gui.IsGameUIVisible() then return close() end
	if taking then taking.target = aimedOwn() end
end)

hook.Add("PlayerBindPress", "MRP_Miner.Kit", function(_, bind, pressed)
	if not IsValid(menu) and not taking then return end
	bind = string.lower(bind)

	if IsValid(menu) then
		if bind == "invnext" then if pressed then menu:Tourner(1) end return true end
		if bind == "invprev" then if pressed then menu:Tourner(-1) end return true end
		if string.find(bind, "+use", 1, true) then if pressed then close(true) end return true end
		return
	end

	 
	if string.find(bind, "+attack2", 1, true) then
		if pressed then
			taking = nil
			open(true)
		end
		return true
	elseif string.find(bind, "+attack", 1, true) then
		 
		 
		 
		if pressed and taking.target and taking.target.name and CurTime() >= (taking.nextAt or 0) then
			taking.nextAt = CurTime() + 0.35
			send(OP_REMOVE_AIMED)
		end
		return true
	elseif string.find(bind, "+use", 1, true) then
		 
		if pressed then
			local t = taking.target
			if t and t.name and t.id then startMove(t) else close(true) end
		end
		return true
	end
end)

 
hook.Add("GUIMousePressed", "MRP_Miner.Kit", function(code)
	if IsValid(menu) and code == MOUSE_RIGHT then close(true) end
end)

 
hook.Add("PlayerSwitchWeapon", "MRP_Miner.Kit", function(ply, _, new)
	if ply ~= LocalPlayer() or (not IsValid(menu) and not taking) then return end
	if not IsValid(new) or new:GetClass() ~= M.KitClass then close() end
end)

