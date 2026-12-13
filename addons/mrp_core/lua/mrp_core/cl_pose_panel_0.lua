-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_pose_panel.lua























local P = MRP.Pose
local C = P.C
local UI = P.UI
local UIT = MRP.PoseUI

local root, sheet, pill






if IsValid(UI.rootPanel) then UI.rootPanel:Remove() end
if IsValid(UI.sheetPanel) then UI.sheetPanel:Remove() end
if IsValid(UI.pillPanel) then UI.pillPanel:Remove() end

 
 
local handles = {}

local function keep(h)
	if h then handles[#handles + 1] = h end

	return h
end

 
 
 

local function S(n) return MRP.S(n) end

 
local function keyboardThink(panel)
	if not IsValid(panel) then return end

	local focus = vgui.GetKeyboardFocus()
	local typing = IsValid(focus) and focus:GetClassName() == "TextEntry" and focus:HasParent(panel)

	if input.IsMouseDown(MOUSE_LEFT) and panel:IsMouseInputEnabled() then
		local hovered = vgui.GetHoveredPanel()

		if IsValid(hovered) and hovered:GetClassName() == "TextEntry" and hovered:HasParent(panel) then
			if not panel:IsKeyboardInputEnabled() then
				panel:SetKeyboardInputEnabled(true)
				hovered:RequestFocus()
			end

			return
		end
	end

	if not typing and panel:IsKeyboardInputEnabled() then panel:SetKeyboardInputEnabled(false) end
end

 
local function paintCard(w, h)
	local r = S(MRP.Radius.XL)

	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Base)
	MRP.Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Hair), MRP.Color.Border)
end

 
 
 
 
 
 
 
 
 
 
 

UI.Families = {
	{ id = "metiers", label = "Métiers", icon = "briefcase", addons = {
		"mrp_metiers", "mrp_spawns", "mrp_btp", "mrp_bucheron", "mrp_cityworker", "mrp_deratiseur",
		"mrp_eboueur", "mrp_livreur", "mrp_peche", "mrp_chasse", "mrp_tresors", "mrp_miner",
	} },
	{ id = "secours", label = "Ordre et secours", icon = "shield", addons = {
		"mrp_police", "mrp_armory", "mrp_cctv", "mrp_medic", "mrp_incendie", "mrp_legiste",
	} },
	{ id = "illegal", label = "Illégal", icon = "warning", addons = {
		"mrp_heist", "mrp_jewelry", "mrp_casino_heist", "mrp_hangar", "mrp_growop", "mrp_fentanyl",
		"mrp_receleur", "mrp_egouts", "mrp_gang", "mrp_cascadeur",
	} },
	{ id = "commerces", label = "Commerces", icon = "bag", addons = {
		"mrp_bank", "mrp_npcstore", "mrp_gunshop", "mrp_concession", "mrp_tuning", "mrp_casino",
		"mrp_style", "mrp_tatouage", "mrp_accessories", "mrp_character", "mrp_vendor",
	} },
	{ id = "ville", label = "Ville", icon = "home", addons = {
		"mrp_mairie", "mrp_property", "vip_appartements", "mrp_heist_access", "mrp_permis",
		"mrp_trotloc", "mrp_glide", "mrp_gps", "mrp_radio", "mrp_events", "mrp_classement",
		"mrp_inventory",
	} },
}

local OTHERS = { id = "autres", label = "Autres", icon = "layers" }

local familyOfAddon = {}

for _, fam in ipairs(UI.Families) do
	for _, addon in ipairs(fam.addons) do familyOfAddon[addon] = fam.id end
end

local familyById = { [OTHERS.id] = OTHERS }

for _, fam in ipairs(UI.Families) do familyById[fam.id] = fam end

function UI.FamilyOf(tab)
	local info = MRP.Settings and MRP.Settings.Addons[tab]
	local own = info and info.family

	if isstring(own) and familyById[own] then return own end

	return familyOfAddon[tab] or OTHERS.id
end

 
local function familiesShown()
	local used = {}

	for _, t in ipairs(C.tabs or {}) do used[UI.FamilyOf(t.id)] = true end

	local out = {}

	for _, fam in ipairs(UI.Families) do
		if used[fam.id] then out[#out + 1] = fam end
	end

	if used[OTHERS.id] then out[#out + 1] = OTHERS end

	return out
end

 
 
local lastTabOf = UI.lastTabOf or {}
UI.lastTabOf = lastTabOf

local function currentFamily()
	if C.tab then return UI.FamilyOf(C.tab) end

	return MRP.Recall.Get("pose.family", UI.Families[1].id)
end

function UI.SelectFamily(id)
	local target = lastTabOf[id]

	if not (target and C.tabById and C.tabById[target]) then
		target = nil

		for _, t in ipairs(C.tabs or {}) do
			if UI.FamilyOf(t.id) == id then target = t.id break end
		end
	end

	MRP.Recall.Set("pose.family", id)

	if target then P.SelectTab(target) end
end

 
 
 
 
 
 
 
 

local function searching()
	return C.query ~= nil and MRP.Fold(C.query) ~= ""
end

local cache = { query = nil, catalog = nil }

 
local function results()
	local query = MRP.Fold(C.query or "")

	if cache.query == query and cache.catalog == C.catalog and cache.tabs == C.tabs then return cache end

	local cats, kinds = {}, {}

	if query ~= "" then
		for _, t in ipairs(C.tabs or {}) do
			local fam = familyById[UI.FamilyOf(t.id)]
			local named = string.find(MRP.Fold(t.title .. " " .. t.id .. " " .. fam.label), query, 1, true) ~= nil
			local entry = { tab = t, hits = 0, named = named, kinds = {} }

			for _, kind in ipairs(t.kinds) do
				local hay = MRP.Fold((kind.label or "") .. " " .. (kind.help or "") .. " " .. kind.id)

				if string.find(hay, query, 1, true) then
					entry.hits = entry.hits + 1
					entry.kinds[#entry.kinds + 1] = kind
				elseif named then
					entry.kinds[#entry.kinds + 1] = kind
				end
			end

			if named or entry.hits > 0 then cats[#cats + 1] = entry end
		end

		 
		table.sort(cats, function(a, b)
			if a.named ~= b.named then return a.named end
			if a.hits ~= b.hits then return a.hits > b.hits end

			return MRP.Fold(a.tab.title) < MRP.Fold(b.tab.title)
		end)

		 
		for _, e in ipairs(cats) do
			for _, kind in ipairs(e.kinds) do kinds[#kinds + 1] = kind end
		end
	end

	cache = { query = query, catalog = C.catalog, tabs = C.tabs, cats = cats, kinds = kinds }

	return cache
end

local function kindsShown()
	if searching() then return results().kinds end

	local t = C.tabById and C.tabById[C.tab or ""]

	return t and t.kinds or {}
end

 
local function chipsShown()
	local out = {}

	if searching() then
		for _, e in ipairs(results().cats) do out[#out + 1] = e end

		return out
	end

	local fam = currentFamily()

	for _, t in ipairs(C.tabs or {}) do
		if UI.FamilyOf(t.id) == fam then out[#out + 1] = { tab = t, hits = 0, named = true } end
	end

	return out
end

 
local function openTab(id)
	C.query = nil

	if IsValid(root) and IsValid(root.search) then root.search:SetValue("") end

	MRP.Recall.Set("pose.family", UI.FamilyOf(id))
	P.SelectTab(id)
end

 
 
 
 
 
 
 
 

local function vifStyle() return MRP.VifStyle or {} end

 
local function entering(since, i)
	if not since then return 1 end

	local st = vifStyle()
	local delay = math.min((i - 1) * (st.Stagger or 0.022), st.StaggerMax or 0.16)
	local t = math.Clamp((RealTime() - since - delay) / (st.Item or 0.22), 0, 1)

	return (MRP.Vif and MRP.Vif.Ease and MRP.Vif.Ease.out(t)) or t
end

 
local function beginItem(panel, x, y, w, h, enter, press)
	if not (MRP.Vif and MRP.Vif.Scale) then return false end

	local st = vifStyle()
	local scale = ((st.ItemScale or 0.95) + (1 - (st.ItemScale or 0.95)) * enter) * (1 - (st.Press or 0.05) * press)

	if math.abs(scale - 1) < 0.001 then return false end

	return MRP.Vif.Scale(panel, x + w / 2, y + h / 2, scale)
end

local function endItem(pushed)
	if pushed and MRP.Vif then MRP.Vif.EndPress(true) end
end

 
 
local function edgeFade(x, h, right)
	local strips, sw = 8, S(4)
	local col = MRP.Color.Base

	 
	for i = 1, strips do
		surface.SetDrawColor(col.r, col.g, col.b, col.a * (strips - i + 1) / strips)
		surface.DrawRect(right and (x - i * sw) or (x + (i - 1) * sw), 0, sw, h)
	end
end

 
local function signature(list, field)
	local ids = {}

	for i, v in ipairs(list) do ids[i] = field(v) end

	return table.concat(ids, ",")
end

 
 
 

local CHIPS = {}

function CHIPS:Init()
	self.m_scroll = 0
	self:SetCursor("hand")
end

function CHIPS:Geometry()
	local out, x = {}, 0
	local pad = S(MRP.Space.SM)
	local icon = S(16)
	local font = MRP.Font.SmallStrong

	for _, e in ipairs(chipsShown()) do
		local t = e.tab
		local w = pad + icon + S(MRP.Space.XS) + MRP.TextWidth(t.title, font) + pad

		if e.hits > 0 then w = w + S(MRP.Space.XS) + MRP.TextWidth(tostring(e.hits), MRP.Font.Caption) + S(10) end

		out[#out + 1] = { entry = e, tab = t, x = x - self.m_scroll, w = w }
		x = x + w + S(MRP.Space.XS)
	end

	return out, x
end

function CHIPS:OnMouseWheeled(delta)
	local _, total = self:Geometry()

	self.m_scroll = math.Clamp(self.m_scroll - delta * S(120), 0, math.max(0, total - self:GetWide()))

	return true
end

function CHIPS:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	local mx = self:CursorPos()

	for _, g in ipairs(self:Geometry()) do
		if mx >= g.x and mx <= g.x + g.w then
			MRP.Play("Tab")
			openTab(g.tab.id)
			return
		end
	end
end

 
function CHIPS:Reveal()
	local geo, total = self:Geometry()

	self.m_scroll = math.Clamp(self.m_scroll, 0, math.max(0, total - self:GetWide()))

	for _, g in ipairs(geo) do
		if g.tab.id == C.tab then
			local x = g.x + self.m_scroll

			if x < self.m_scroll then
				self.m_scroll = x
			elseif x + g.w > self.m_scroll + self:GetWide() then
				self.m_scroll = x + g.w - self:GetWide()
			end
		end
	end
end

function CHIPS:Paint(w, h)
	local geo, total = self:Geometry()
	local sig = signature(geo, function(g) return g.tab.id end)

	if sig ~= self.m_sig then
		self.m_sig, self.m_since = sig, RealTime()
		self.m_scroll = 0
		self:Reveal()
		geo, total = self:Geometry()
	end

	if #geo == 0 then
		MRP.Draw.Text(searching() and "Aucune catégorie ni aucun objet ne porte ce mot." or "Chargement…",
			MRP.Font.Small, 0, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		return
	end

	local mx, my = self:CursorPos()
	local hovered = self:IsHovered()
	local down = input.IsMouseDown(MOUSE_LEFT)
	local search = searching()
	local r = S(MRP.Radius.MD)
	local baseAlpha = surface.GetAlphaMultiplier()

	for i, g in ipairs(geo) do
		if g.x + g.w >= 0 and g.x <= w then
			local t, e = g.tab, g.entry
			local active = t.id == C.tab and not search
			local over = hovered and mx >= g.x and mx <= g.x + g.w and my >= 0 and my <= h
			local hover = MRP.Motion(self, "h" .. t.id, over and 1 or 0, MRP.Speed.Fast)
			local press = MRP.Motion(self, "p" .. t.id, (over and down) and 1 or 0, MRP.Speed.Snap)
			local enter = entering(self.m_since, i)

			surface.SetAlphaMultiplier(baseAlpha * enter)

			local pushed = beginItem(self, g.x, 0, g.w, h, enter, press)

			local fg

			if active then
				MRP.Draw.RoundedBox(g.x, 0, g.w, h, r, MRP.Color.Text)
				fg = MRP.Color.TextInverse
			else
				MRP.Draw.RoundedBox(g.x, 0, g.w, h, r, MRP.Mix(MRP.Color.Surface, MRP.Color.SurfaceHover, hover))
				MRP.Draw.Outline(g.x, 0, g.w, h, r, S(MRP.Stroke.Hair),
					MRP.Mix(MRP.Color.Border, MRP.Color.PrimaryEdge, hover))

				 
				 
				fg = (search and not e.named) and MRP.Mix(MRP.Color.TextMuted, MRP.Color.Text, hover)
					or MRP.Mix(MRP.Color.TextSoft, MRP.Color.Text, hover)
			end

			local x = g.x + S(MRP.Space.SM)
			local is = S(16)

			MRP.Icon(t.icon or familyById[UI.FamilyOf(t.id)].icon, x, (h - is) / 2, is,
				active and fg or MRP.Mix(MRP.Color.TextMuted, MRP.Color.Primary, hover))

			x = x + is + S(MRP.Space.XS)

			MRP.Draw.Text(t.title, MRP.Font.SmallStrong, x, h / 2, fg, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			 
			if e.hits > 0 then
				local n = tostring(e.hits)
				local bw = MRP.TextWidth(n, MRP.Font.Caption) + S(10)
				local bh = S(18)
				local bx = x + MRP.TextWidth(t.title, MRP.Font.SmallStrong) + S(MRP.Space.XS)

				MRP.Draw.RoundedBox(bx, (h - bh) / 2, bw, bh, bh / 2, MRP.Color.Primary)
				MRP.Draw.Text(n, MRP.Font.Caption, bx + bw / 2, h / 2, MRP.Color.Ink,
					TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end

			endItem(pushed)
		end
	end

	surface.SetAlphaMultiplier(baseAlpha)

	 
	if self.m_scroll > 1 then edgeFade(0, h, false) end

	if total - self.m_scroll > w + 1 then
		edgeFade(w, h, true)
		MRP.Icon("chevronright", w - S(16), (h - S(16)) / 2, S(16), MRP.Color.TextMuted)
	end
end

vgui.Register("MRPPoseTabs", CHIPS, "Panel")

 
 
 

local CARDS = {}

 
local CARD_PAD = 6

function CARDS:Init()
	self.m_scroll = 0
	self:SetCursor("hand")
end

function CARDS:Geometry()
	local out = {}
	local w, gap = S(UIT.CardW), S(MRP.Space.SM)
	local pad = S(CARD_PAD)

	for i, kind in ipairs(kindsShown()) do
		out[i] = { kind = kind, x = pad + (i - 1) * (w + gap) - self.m_scroll, w = w }
	end

	return out, pad + #out * (w + gap)
end

function CARDS:OnMouseWheeled(delta)
	local _, total = self:Geometry()

	self.m_scroll = math.Clamp(self.m_scroll - delta * S(UIT.CardW), 0, math.max(0, total - self:GetWide()))

	return true
end

function CARDS:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	local mx = self:CursorPos()

	for _, g in ipairs(self:Geometry()) do
		if mx >= g.x and mx <= g.x + g.w then
			MRP.Play("Select")

			if C.tool and C.kind == g.kind.id then
				P.StopTool()
			else
				P.SelectKind(g.kind.id)
			end

			return
		end
	end
end

function CARDS:Paint(w, h)
	local geo = self:Geometry()
	local sig = signature(geo, function(g) return g.kind.id end)

	if sig ~= self.m_sig then
		self.m_sig, self.m_since = sig, RealTime()
		self.m_scroll = 0
		geo = self:Geometry()
	end

	if #geo == 0 then
		if MRP.Vif then MRP.Vif.Spark(self, false) end

		local text = searching() and "Aucun objet ne porte ce mot : essayez le nom de l'addon."
			or (#(C.catalog or {}) == 0 and "Chargement…" or "Rien à poser pour cet addon.")

		MRP.Draw.Text(text, MRP.Font.Small, w / 2, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end

	local mx, my = self:CursorPos()
	local hovered = self:IsHovered()
	local down = input.IsMouseDown(MOUSE_LEFT)
	local search = searching()
	local pad = S(CARD_PAD)
	local top, ch = pad, h - pad
	local r = S(MRP.Radius.LG)
	local labelH = S(40)
	local baseAlpha = surface.GetAlphaMultiplier()
	local chosen

	for i, g in ipairs(geo) do
		if g.x + g.w >= 0 and g.x <= w then
			local kind = g.kind
			local selected = (C.tool == "place" or C.tool == "tag") and C.kind == kind.id
			local over = hovered and mx >= g.x and mx <= g.x + g.w and my >= top and my <= h
			local hover = MRP.Motion(self, "h" .. kind.id, over and 1 or 0, MRP.Speed.Fast)
			local press = MRP.Motion(self, "p" .. kind.id, (over and down) and 1 or 0, MRP.Speed.Snap)
			local sel = MRP.Motion(self, "s" .. kind.id, selected and 1 or 0, MRP.Speed.Fast)
			local enter = entering(self.m_since, i)
			local y = top + (1 - enter) * S(vifStyle().ItemDY or 10)

			surface.SetAlphaMultiplier(baseAlpha * enter)

			local pushed = beginItem(self, g.x, y, g.w, ch, enter, press)

			 
			MRP.Draw.RoundedBox(g.x, y, g.w, ch, r,
				MRP.Mix(MRP.Color.Surface, MRP.Color.SurfaceHover, math.max(hover * 0.6, sel)))
			MRP.Draw.Outline(g.x, y, g.w, ch, r, S(sel > 0.5 and MRP.Stroke.Thin or MRP.Stroke.Hair),
				MRP.Mix(MRP.Mix(MRP.Color.Border, MRP.Color.PrimaryEdge, hover), MRP.Color.Primary, sel))

			 
			local imgH = ch - labelH

			if kind.model and kind.category ~= "point" and kind.category ~= "zone" then
				MRP.Thumb.Draw(kind.model, g.x + S(6), y + S(6), g.w - S(12), imgH - S(6))
			else
				local s = S(40)

				MRP.Icon(kind.icon or (kind.category == "point" and "target" or "box"),
					g.x + (g.w - s) / 2, y + (imgH - s) / 2, s,
					MRP.Mix(MRP.Color.TextSoft, MRP.Color.Primary, math.max(hover, sel)))
			end

			MRP.Draw.Text(MRP.Truncate(kind.label, MRP.Font.SmallStrong, g.w - S(12)), MRP.Font.SmallStrong,
				g.x + g.w / 2, y + imgH + S(12), MRP.Color.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

			 
			local meta

			if search then
				meta = kind.tabTitle or kind.tab
			elseif kind.category == "delegated" then
				meta = "outil dédié"
			else
				local n = kind.count or 0

				meta = kind.rules and kind.rules.max and ("%d / %d posés"):format(n, kind.rules.max)
					or (n == 0 and "aucun posé" or ("%d posé%s"):format(n, n > 1 and "s" or ""))
			end

			MRP.Draw.Text(MRP.Truncate(meta, MRP.Font.Caption, g.w - S(12)), MRP.Font.Caption,
				g.x + g.w / 2, y + imgH + S(30), search and MRP.Color.Primary or MRP.Color.TextMuted,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

			endItem(pushed)

			if selected then chosen = g end
		end
	end

	surface.SetAlphaMultiplier(baseAlpha)

	local _, total = self:Geometry()

	if self.m_scroll > 1 then edgeFade(0, h, false) end
	if total - self.m_scroll > w + 1 then edgeFade(w, h, true) end

	 
	if MRP.Vif then
		MRP.Vif.Spark(self, chosen ~= nil, chosen and chosen.x or 0, top)
	end
end

vgui.Register("MRPPoseCards", CARDS, "Panel")

 
 
 

local function buildList(parent)
	parent:Clear()

	local scroll = parent:Add("MRPScrollPanel")

	scroll:Dock(FILL)
	scroll:SetItemSpacing(MRP.Space.XXS)

	local rows = table.Copy(C.lists[C.tab or ""] or {})
	local origin = LocalPlayer():GetPos()

	table.sort(rows, function(a, b) return a.pos:DistToSqr(origin) < b.pos:DistToSqr(origin) end)

	if #rows == 0 then
		local empty = scroll:Add("MRPLabel")

		empty:SetRole("Small")
		empty:SetColor(MRP.Color.TextMuted)
		empty:SetText("Rien n'est posé pour cet addon sur cette carte.")
		empty:SetTall(S(30))

		return
	end

	for _, r in ipairs(rows) do
		local kind = C.byId[r.kind]
		local line = scroll:Add("MRPRow")

		line:SetTall(S(42))
		line:SetAlign("between")

		local text = line:Add("MRPLabel")

		text:SetRole("SmallStrong")
		text:SetText(("%s%s - %d m"):format(kind and kind.label or r.kind,
			(r.title and r.title ~= "") and (" - " .. r.title) or "",
			math.floor(math.sqrt(r.pos:DistToSqr(origin)) / 52.5)))
		text:SizeToContentsX()

		local actions = line:Add("MRPRow")

		actions:SetGap(MRP.Space.XS)

		local function button(label, icon, variant, fn)
			local b = actions:Add("MRPButton")

			b:SetButtonSize("sm")
			b:SetVariant(variant or "ghost")
			b:SetLabel(label)
			if icon then b:SetIcon(icon) end
			b:SizeToLabel()
			b.DoClick = fn

			return b
		end

		button("Fiche", "edit", nil, function() P.OpenSheet(r.kind, r.ref) end)
		button("Y aller", "arrowright", nil, function() P.GoTo(r.kind, r.ref) end)
		local rk = C.byId[r.kind]

		if not (rk and rk.caps and rk.caps.remove == false) then
			button("Retirer", "trash", "danger", function() P.Remove(r.kind, r.ref) end)
		end

		actions:SizeToChildren()
		actions:SetWide(S(380))
	end
end

 
 
 

local function hintText()
	if C.mode == "cursor" then return "{touche:gm_showspare1} : viser, {touche:@mrp_pose} : fermer" end

	if C.grab then return "Clic : reposer ici, molette : tourner, clic droit : lâcher, {touche:gm_showspare1} : curseur" end

	if C.tool == "tag" then
		return "Clic : marquer / démarquer l'entité visée, clic droit : arrêter, Ctrl+Z annule, {touche:gm_showspare1} : curseur"
	end

	if C.tool == "place" then
		return "Clic : poser, molette : tourner (Maj : fin), {touche:+reload} : face à moi, clic droit : arrêter, {touche:gm_showspare1} : curseur"
	end

	return "Visez un objet : clic déplace, {touche:+use} ouvre sa fiche, Suppr retire ; Ctrl+Z annule, {touche:gm_showspare1} : curseur"
end

local function layoutRoot()
	if not IsValid(root) then return end

	local w = math.min(S(UIT.PanelW), ScrW() - S(32))
	local pad = S(MRP.Space.SM)
	local h = pad * 2 + S(UIT.TabH) + S(MRP.Space.SM) + S(UIT.ChipH or 34) + S(MRP.Space.SM)
		+ S(UIT.CardH) + S(MRP.Space.SM) + S(UIT.FootH)

	root:SetSize(w, h)
	root:SetPos(math.floor((ScrW() - w) / 2), ScrH() - h - S(UIT.PanelBottom))
end

function UI.Build()
	UI.Destroy()

	root = vgui.Create("EditablePanel")
	UI.rootPanel = root

	









	root:MakePopup()
	root:SetKeyboardInputEnabled(false)
	root:DockPadding(S(MRP.Space.SM), S(MRP.Space.SM), S(MRP.Space.SM), S(MRP.Space.SM))

	layoutRoot()

	root.Paint = function(self, w, h)
		paintCard(w, h)

		 
		if not IsValid(sheet) or not sheet:IsVisible() then MRP.Draw.Spark(0, 0, MRP.Spark.Small) end
	end

	root.Think = function(self)
		keyboardThink(self)

		if self.m_w ~= ScrW() or self.m_h ~= ScrH() then
			self.m_w, self.m_h = ScrW(), ScrH()
			layoutRoot()
		end
	end

	 

	local top = vgui.Create("Panel", root)

	top:Dock(TOP)
	top:SetTall(S(UIT.TabH))

	local search = vgui.Create("MRPSearch", top)

	search:Dock(LEFT)
	search:SetWide(S(UIT.SearchW or 300))
	search:SetPlaceholder("Chercher un addon ou un objet…")

	search.OnSearch = function(_, text)
		C.query = text

		if IsValid(root.cards) then root.cards.m_scroll = 0 end
	end

	 
	search.OnEnter = function()
		if not searching() then return end

		local res = results()
		local first = res.cats[1]

		if first then
			MRP.Play("Tab")
			openTab(first.tab.id)
		elseif res.kinds[1] then
			MRP.Play("Select")
			P.SelectKind(res.kinds[1].id)
		end
	end

	root.search = search

	 
	local families = vgui.Create("MRPTabs", top)

	families:Dock(FILL)
	families:DockMargin(S(MRP.Space.SM), 0, 0, 0)

	families.OnTabChanged = function(_, id)
		C.query = nil
		search:SetValue("")
		UI.SelectFamily(id)
	end

	 
	families.OnActiveClicked = function(_, id)
		if searching() then families:OnTabChanged(id) end
	end

	 
	families.Think = function(self)
		local want = searching() and 0.45 or 1

		self.m_dim = MRP.Approach(self.m_dim or 1, want, MRP.Speed.Fast)
		self:SetAlpha(255 * self.m_dim)
	end

	root.families = families

	 

	local tabs = vgui.Create("MRPPoseTabs", root)

	tabs:Dock(TOP)
	tabs:SetTall(S(UIT.ChipH or 34))
	tabs:DockMargin(0, S(MRP.Space.SM), 0, 0)

	root.tabs = tabs

	 

	local foot = vgui.Create("Panel", root)

	foot:Dock(BOTTOM)
	foot:SetTall(S(UIT.FootH))
	foot:DockMargin(0, S(MRP.Space.SM), 0, 0)

	local hint = vgui.Create("Panel", foot)

	hint:Dock(FILL)
	hint.Paint = function(_, w, h)
		MRP.Draw.Text(MRP.Truncate(hintText(), MRP.Font.Caption, w), MRP.Font.Caption, w, h / 2,
			MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	local actions = vgui.Create("MRPRow", foot)

	actions:Dock(LEFT)
	actions:SetWide(S(420))
	actions:SetGap(MRP.Space.XS)

	local listBtn = actions:Add("MRPButton")

	listBtn:SetButtonSize("sm")
	listBtn:SetVariant("ghost")
	listBtn:SetIcon("menu")
	listBtn:SetLabel("Liste")
	listBtn:SizeToLabel()
	listBtn.DoClick = function()
		root.showList = not root.showList

		 
		if root.showList and C.tab then P.Request("list", { tab = C.tab }) end

		UI.Refresh()
	end

	root.listBtn = listBtn

	local cfgBtn = actions:Add("MRPButton")

	cfgBtn:SetButtonSize("sm")
	cfgBtn:SetVariant("ghost")
	cfgBtn:SetIcon("settings")
	cfgBtn:SetLabel("Configurer l'addon")
	cfgBtn:SizeToLabel()
	cfgBtn.DoClick = function()
		local tab = C.tab

		P.Close()

		if tab and MRP.OpenConfig then MRP.OpenConfig(tab) end
	end

	actions:SizeToChildren()

	 

	local body = vgui.Create("Panel", root)

	body:Dock(FILL)
	body:DockMargin(0, S(MRP.Space.SM), 0, 0)

	local cards = vgui.Create("MRPPoseCards", body)

	cards:Dock(FILL)

	root.body, root.cards = body, cards

	local listHost = vgui.Create("Panel", body)

	listHost:Dock(FILL)
	listHost:SetVisible(false)

	root.listHost = listHost

	 
	 
	UI.Refresh()

	root:MRPFadeIn()
end

function UI.Destroy()
	if IsValid(pill) then pill:Remove() end
	if IsValid(sheet) then sheet:Remove() end
	if IsValid(root) then root:Remove() end

	pill, sheet, root = nil, nil, nil
end

 
 
 
 
 
 
 
 
 
 
local function muteTree(panel)
	for _, child in ipairs(panel:GetChildren()) do
		if IsValid(child) then
			if child:IsMouseInputEnabled() then
				child.m_poseMuted = true
				child:SetMouseInputEnabled(false)
			end

			muteTree(child)
		end
	end
end

local function unmuteTree(panel)
	for _, child in ipairs(panel:GetChildren()) do
		if IsValid(child) then
			if child.m_poseMuted then
				child.m_poseMuted = nil
				child:SetMouseInputEnabled(true)
			end

			unmuteTree(child)
		end
	end
end










local function foreignPanels()
	local out = {}

	for _, p in ipairs(vgui.GetWorldPanel():GetChildren()) do
		if IsValid(p) and p.m_mrpFrame and not p.m_closing and p:IsVisible() then
			out[#out + 1] = p
		end
	end

	return out
end

local function setForeign(on)
	for _, f in ipairs(foreignPanels()) do
		if f.m_backdrop then f:DropBackdrop() end

		if on then
			if f.m_poseAsleep then
				f.m_poseAsleep = nil
				f:MakePopup()
				f:SetMouseInputEnabled(true)
				f:SetKeyboardInputEnabled(true)
				unmuteTree(f)
			end
		else
			 
			 
			f.m_poseAsleep = true
			f:SetMouseInputEnabled(false)
			f:SetKeyboardInputEnabled(false)
			muteTree(f)
		end
	end
end

 
function UI.ReleaseForeign()
	setForeign(true)
end

 
 
function UI.SetInteractive(on, deep)
	for _, panel in ipairs({ root, sheet, pill }) do
		if IsValid(panel) then
			if on then
				panel:MakePopup()
				panel:SetKeyboardInputEnabled(false)
				panel:SetMouseInputEnabled(true)
				unmuteTree(panel)
			else
				panel:SetMouseInputEnabled(false)
				panel:SetKeyboardInputEnabled(false)
				if deep then muteTree(panel) end
			end
		end
	end

	 
	setForeign(on)

	 
	if not on then
		local focus = vgui.GetKeyboardFocus()

		if IsValid(focus) and IsValid(sheet) and (focus == sheet or focus:HasParent(sheet)) then
			focus:KillFocus()
		end
	end
end

 
function UI.Diag()
	local function one(name, panel)
		if not IsValid(panel) then return name .. " : absent" end

		local x, y = panel:GetPos()

		return ("%s : visible=%s souris=%s clavier=%s pos=%d,%d taille=%dx%d"):format(name,
			tostring(panel:IsVisible()), tostring(panel:IsMouseInputEnabled()),
			tostring(panel:IsKeyboardInputEnabled()), x, y, panel:GetWide(), panel:GetTall())
	end

	return { one("panneau", root), one("fiche", sheet) }
end

 
function UI.Refresh()
	if not IsValid(root) then return end

	if IsValid(root.families) then
		local shown = familiesShown()
		local sig = signature(shown, function(f) return f.id end)

		if root.families.m_sig ~= sig then
			root.families.m_sig = sig
			root.families:Clear()

			for _, fam in ipairs(shown) do root.families:AddTab(fam.id, fam.label, fam.icon) end
		end

		root.families:SetActiveTab(currentFamily(), true)
	end

	if C.tab then lastTabOf[UI.FamilyOf(C.tab)] = C.tab end

	if IsValid(root.tabs) then root.tabs:Reveal() end

	local listing = root.showList == true

	root.cards:SetVisible(not listing)
	root.listHost:SetVisible(listing)

	root.listBtn:SetVariant(listing and "secondary" or "ghost")

	if listing then buildList(root.listHost) end
end

 
 
 

 
local modelInfo = {}

local function infoOf(model)
	if not isstring(model) or model == "" then return nil end

	local info = modelInfo[model]
	if info then return info end

	local ent = ClientsideModel(model, RENDERGROUP_OPAQUE)
	if not IsValid(ent) then return nil end

	info = { skins = ent:SkinCount() or 1, groups = {} }

	for _, g in ipairs(ent:GetBodyGroups() or {}) do
		if g.num > 1 then info.groups[#info.groups + 1] = { id = g.id, name = g.name, num = g.num } end
	end

	ent:Remove()

	modelInfo[model] = info

	return info
end

 
local function sheetState()
	local s = C.sheet
	if not s then return end

	local kind = C.byId[s.kind]
	if not kind then return end

	if s.draft then
		local draft = C.draft or {}

		return kind, {
			draft = true,
			fields = draft.fields or {},
			look = draft.look or {},
			model = draft.look and draft.look.model or kind.model,
		}
	end

	if not s.row then return kind, nil end

	return kind, {
		fields = s.row.fields or {},
		look = s.row.look or {},
		model = (s.row.look and s.row.look.model) or s.row.model or kind.model,
	}
end

 
local function pushLook(patch, onAck)
	local s = C.sheet
	if not s then return end

	if s.draft then
		C.draft = C.draft or {}
		C.draft.look = C.draft.look or {}

		for k, v in pairs(patch) do C.draft.look[k] = v end

		if patch.model then C.draft.look.bg = nil end

		if onAck then onAck(true) end

		return UI.ShowSheet()
	end

	P.Request("update", { kind = s.kind, ref = s.ref, look = patch }, function(ok, reason)
		if onAck then onAck(ok, reason) end
		if not ok then MRP.Notify(reason or "Apparence refusée.", "warning") end
	end)
end

 
local function fieldBinding(def)
	return {
		lock = false,

		get = function()
			local _, st = sheetState()
			local v = st and st.fields[def.key]

			if v == nil then v = def.default end

			return v
		end,

		push = function(value, onAck)
			local s = C.sheet
			if not s then return end

			if s.draft then
				C.draft = C.draft or {}
				C.draft.fields = C.draft.fields or {}
				C.draft.fields[def.key] = value

				if onAck then onAck(true, nil, value) end

				return
			end

			P.Request("update", { kind = s.kind, ref = s.ref, fields = { [def.key] = value } }, function(ok, reason)
				if onAck then onAck(ok, reason, ok and value or nil) end
			end)
		end,
	}
end

 
 
 

local playerModels

local function allPlayerModels()
	if playerModels then return playerModels end

	local seen, out = {}, {}

	for name, path in pairs(player_manager.AllValidModels()) do
		path = string.lower(path)

		if not seen[path] then
			seen[path] = true
			out[#out + 1] = { model = path, name = name }
		end
	end

	table.sort(out, function(a, b) return a.name < b.name end)

	playerModels = out

	return out
end

local function modelTile(parent, model, name, current, onPick)
	local tile = parent:Add("Panel")

	tile:SetCursor("hand")
	tile:MRPTooltip(model)

	tile.Paint = function(self, w, h)
		local r = S(MRP.Radius.MD)

		MRP.Draw.RoundedBox(0, 0, w, h, r, self:IsHovered() and MRP.Color.SurfaceHover or MRP.Color.Surface)
		MRP.Thumb.Draw(model, S(4), S(4), w - S(8), h - S(26))

		MRP.Draw.Text(MRP.Truncate(name, MRP.Font.Caption, w - S(8)), MRP.Font.Caption, w / 2, h - S(12),
			MRP.Color.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		if model == current then
			MRP.Draw.Outline(0, 0, w, h, r, math.max(2, S(MRP.Stroke.Thin)), MRP.Color.Accent)
		end
	end

	tile.OnMousePressed = function(_, code)
		if code ~= MOUSE_LEFT then return end

		MRP.Play("Select")
		onPick(model)
	end

	return tile
end

 
 
local function buildPicker(scroll, kind, current)
	local policy = kind.look and kind.look.policy or "free"
	local query = ""

	local head = scroll:Add("MRPRow")

	head:SetTall(S(44))
	head:SetAlign("between")

	local back = head:Add("MRPButton")

	back:SetButtonSize("sm")
	back:SetVariant("ghost")
	back:SetIcon("chevronleft")
	back:SetLabel("Retour")
	back:SizeToLabel()
	back.DoClick = function()
		C.picking = false
		UI.ShowSheet()
	end

	local search = head:Add("MRPSearch")

	search:SetSize(S(240), S(40))
	search:SetPlaceholder("Chercher un modèle…")

	local grids = {}

	local function section(title, list)
		if #list == 0 then return end

		local label = scroll:Add("MRPLabel")

		label:SetRole("Caption")
		label:SetColor(MRP.Color.TextMuted)
		label:SetText(string.upper(title))

		local grid = scroll:Add("MRPGrid")

		grid:SetColumns(4)
		grid:SetGap(MRP.Space.XS)
		grid:SetRowHeight(118)

		for _, m in ipairs(list) do
			local tile = modelTile(grid, m.model, m.name, current, function(model)
				C.picking = false
				pushLook({ model = model })
				UI.ShowSheet()
			end)

			tile.m_hay = MRP.Fold(m.name .. " " .. m.model)
		end

		grids[#grids + 1] = grid
	end

	local suggested = {}

	for _, m in ipairs(kind.look and kind.look.suggest or {}) do
		suggested[#suggested + 1] = { model = string.lower(m), name = string.GetFileFromFilename(m):gsub("%.mdl$", "") }
	end

	section("Conseillés pour ce type", suggested)

	if policy == "player" or policy == "free" then
		section("Tous les modèles de joueur", allPlayerModels())
	end

	search.OnSearch = function(_, text)
		query = MRP.Fold(text)

		for _, grid in ipairs(grids) do
			for _, tile in ipairs(grid:GetChildren()) do
				tile:SetVisible(query == "" or string.find(tile.m_hay or "", query, 1, true) ~= nil)
			end

			grid:InvalidateLayout()
		end
	end

	 
	if policy == "free" or policy == "player" then
		local label = scroll:Add("MRPLabel")

		label:SetRole("Caption")
		label:SetColor(MRP.Color.TextMuted)
		label:SetText("CHEMIN LIBRE")

		local row = scroll:Add("MRPRow")

		row:SetTall(S(54))

		local entry = row:Add("MRPTextEntry")

		entry:SetSize(S(UIT.SheetW) - S(160), S(54))
		entry:SetPlaceholder("models/…/….mdl")

		local use = row:Add("MRPButton")

		use:SetVariant("secondary")
		use:SetLabel("Utiliser")
		use:SizeToLabel()
		use.DoClick = function()
			local model = P.CleanModelPath(entry:GetValue())

			if not model then return MRP.Notify("Chemin de modèle invalide.", "warning") end

			C.picking = false
			pushLook({ model = model })
			UI.ShowSheet()
		end
	end
end

 
 
 

local function sheetButton(parent, label, icon, variant, fn)
	local b = parent:Add("MRPButton")

	b:SetButtonSize("sm")
	b:SetVariant(variant or "secondary")
	b:SetLabel(label)
	if icon then b:SetIcon(icon) end
	b:SizeToLabel()
	b.DoClick = fn

	return b
end

local function buildLook(scroll, kind, st)
	local look = st.look or {}
	local model = st.model

	local title = scroll:Add("MRPLabel")

	title:SetRole("Caption")
	title:SetColor(MRP.Color.TextMuted)
	title:SetText("APPARENCE")

	 
	local row = scroll:Add("MRPRow")

	row:SetTall(S(96))
	row:SetGap(MRP.Space.SM)

	local thumb = row:Add("Panel")

	thumb:SetSize(S(96), S(96))
	thumb.Paint = function(_, w, h)
		MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.MD), MRP.Color.Surface)
		if model then MRP.Thumb.Draw(model, S(4), S(4), w - S(8), h - S(8)) end
	end

	local col = row:Add("MRPColumn")

	col:SetWide(S(UIT.SheetW) - S(96) - S(MRP.Space.SM) * 3)
	col:SetGap(MRP.Space.XS)

	local path = col:Add("MRPLabel")

	path:SetRole("Small")
	path:SetColor(MRP.Color.TextSoft)
	path:SetText(MRP.Truncate(model or "(modèle de l'addon)", MRP.Font.Small, col:GetWide()))

	if kind.look.policy ~= "fixed" then
		local actions = col:Add("MRPRow")

		actions:SetTall(S(42))

		sheetButton(actions, "Changer le modèle", "image", "secondary", function()
			C.picking = true
			UI.ShowSheet()
		end)
	end

	 
	if not st.draft and hook.Run("MRP.Pose.CanDress", model, kind) then
		local dress = scroll:Add("MRPRow")

		dress:SetTall(S(42))

		sheetButton(dress, "Tenue aléatoire", "refresh", "secondary", function()
			local s = C.sheet
			if not s or s.draft then return end

			P.Request("dress", { kind = s.kind, ref = s.ref }, function(ok, reason)
				if not ok then MRP.Notify(reason or "Tenue refusée.", "warning") end
			end)
		end)
	end

	local info = infoOf(model)
	if not info then return end

	 
	if info.skins > 1 then
		local def = { key = "_skin", type = "number", label = "Skin", min = 0, max = info.skins - 1, decimals = 0 }

		keep(MRP.ConfigUI.Build(scroll, def, {
			lock = false,
			get = function()
				local _, cur = sheetState()

				return cur and cur.look and cur.look.skin or 0
			end,
			push = function(v, onAck) pushLook({ skin = math.floor(v) }, onAck) end,
		}))
	end

	





	local function bgOf(cur)
		local out = {}

		for id, value in pairs(cur and cur.look and cur.look.bg or {}) do
			out[tostring(id)] = value
		end

		return out
	end

	for _, g in ipairs(info.groups) do
		local def = { key = "_bg" .. g.id, type = "number", label = "Bodygroup - " .. g.name,
			min = 0, max = g.num - 1, decimals = 0 }

		keep(MRP.ConfigUI.Build(scroll, def, {
			lock = false,
			get = function()
				local _, cur = sheetState()

				return bgOf(cur)[tostring(g.id)] or 0
			end,
			push = function(v, onAck)
				local _, cur = sheetState()
				local bg = bgOf(cur)

				bg[tostring(g.id)] = math.floor(v)

				pushLook({ bg = bg }, onAck)
			end,
		}))
	end
end








local NAME_KEYS = { title = true, name = true }

local function plateEntity(st)
	local s = C.sheet
	local ent = s and s.row and s.row.ent and Entity(s.row.ent)

	return IsValid(ent) and ent or nil
end

local function hasPlate(kind, st)
	 
	 
	local ent = plateEntity(st)

	if ent then return MRP.World ~= nil and MRP.World.Get(ent) ~= nil end

	 
	return kind.category == "npc"
end

local function buildPlate(scroll, kind, st)
	if not hasPlate(kind, st) then return end

	local ent = plateEntity(st)
	local plate = ent and MRP.World.Get(ent)

	 
	local named = false

	for _, def in ipairs(kind.fields or {}) do
		if NAME_KEYS[def.key] then named = true end
	end

	local title = scroll:Add("MRPLabel")

	title:SetRole("Caption")
	title:SetColor(MRP.Color.TextMuted)
	title:SetText("PANNEAU AU-DESSUS")

	local rows = {}

	if not named then
		rows[#rows + 1] = { key = "pt", label = "Titre", max = 48,
			own = plate and MRP.World.OwnText(plate, "title") }
	end

	rows[#rows + 1] = { key = "ps", label = "Sous-titre", max = 96,
		own = plate and MRP.World.OwnText(plate, "subtitle"),
		help = "Les états du moment (fermé, braquage…) passent devant." }

	for _, r in ipairs(rows) do
		local def = {
			key = r.key, type = "text", label = r.label, maxlen = r.max, help = r.help,
			placeholder = (isstring(r.own) and r.own ~= "") and r.own or "Texte de l'addon",
		}

		keep(MRP.ConfigUI.Build(scroll, def, {
			lock = false,

			get = function()
				local _, cur = sheetState()

				return cur and cur.look and cur.look[r.key] or ""
			end,

			push = function(value, onAck)
				local s = C.sheet
				if not s then return end

				value = MRP.Cut(string.Trim(tostring(value or "")), r.max)

				if s.draft then
					C.draft = C.draft or {}
					C.draft.look = C.draft.look or {}
					C.draft.look[r.key] = value ~= "" and value or nil

					if onAck then onAck(true, nil, value) end

					return
				end

				P.Request("update", { kind = s.kind, ref = s.ref, look = { [r.key] = value } }, function(ok, reason)
					if onAck then onAck(ok, reason, ok and value or nil) end
				end)
			end,
		}))
	end
end

local function fillSheet(scroll, kind, st)
	local s = C.sheet

	 
	if not st.draft then
		local actions = scroll:Add("MRPRow")

		actions:SetTall(S(44))
		actions:SetGap(MRP.Space.XS)

		if kind.caps.move then
			sheetButton(actions, "Déplacer", "arrowright", "secondary", function()
				P.StartMove(s.kind, s.ref, s.row and s.row.ent and Entity(s.row.ent) or nil, st.model, true)
			end)
		end

		sheetButton(actions, "Y aller", "target", "ghost", function() P.GoTo(s.kind, s.ref) end)
		 
		if kind.caps.remove ~= false then
			sheetButton(actions, "Retirer", "trash", "danger", function() P.Remove(s.kind, s.ref) end)
		end

		 
		if C.tool == "place" and C.kind == kind.id then
			local next = scroll:Add("MRPRow")

			next:SetTall(S(44))

			sheetButton(next, "Régler la prochaine pose", "edit", "ghost", P.EditDraft)
		end
	else
		local hint = scroll:Add("MRPLabel")

		hint:SetRole("Small")
		hint:SetColor(MRP.Color.TextMuted)
		hint:SetWrap(true)
		hint:SetAutoHeight(true)
		hint:SetText("Réglez avant de poser : chaque objet posé part avec ces valeurs. Clic gauche pour poser, autant de fois qu'il faut ; la fiche passe ensuite à l'objet posé.")
	end

	if kind.look then buildLook(scroll, kind, st) end

	buildPlate(scroll, kind, st)

	if #(kind.fields or {}) > 0 then
		local title = scroll:Add("MRPLabel")

		title:SetRole("Caption")
		title:SetColor(MRP.Color.TextMuted)
		title:SetText("RÉGLAGES DE CET OBJET")

		for _, def in ipairs(kind.fields) do
			if MRP.ConfigUI.CanBuild(def) then
				keep(MRP.ConfigUI.Build(scroll, def, fieldBinding(def)))
			end
		end
	end
end

 
 
 
 
function UI.UpdateSheet()
	local kind, st = sheetState()

	if not IsValid(sheet) or not kind or not st or not sheet.loaded or C.picking ~= sheet.picking
		or sheet.kindId ~= kind.id or sheet.ref ~= (C.sheet and C.sheet.ref) or sheet.model ~= st.model then
		return UI.ShowSheet()
	end

	for _, h in ipairs(handles) do
		if IsValid(h) then h:Sync() end
	end
end

function UI.HideSheet()
	if IsValid(sheet) then sheet:Remove() end

	sheet = nil
	C.picking = false
end

function UI.ShowSheet()
	if not IsValid(root) then return end

	local kind, st = sheetState()

	if not kind then return UI.HideSheet() end

	local keepScroll = 0

	if IsValid(sheet) and IsValid(sheet.scroll) and sheet.scroll.VBar then
		keepScroll = sheet.scroll.VBar:GetScroll()
	end

	if IsValid(sheet) then sheet:Remove() end

	handles = {}

	sheet = vgui.Create("EditablePanel")
	UI.sheetPanel = sheet

	sheet.kindId = kind.id
	sheet.ref = C.sheet and C.sheet.ref
	sheet.model = st and st.model
	sheet.loaded = st ~= nil
	sheet.picking = C.picking

	 
	sheet:MakePopup()
	sheet:SetKeyboardInputEnabled(false)

	local function settle()
		if IsValid(sheet) then sheet:SetMouseInputEnabled(C.mode == "cursor") end
	end

	local w = S(UIT.SheetW)
	local h = math.min(S(UIT.SheetMaxH), root:GetY() - S(MRP.Space.LG) * 2)
	local ry = select(2, root:GetPos())

	 
	 
	sheet:SetSize(w, h)
	sheet:SetPos(ScrW() - w - S(MRP.Space.LG), ry - h - S(MRP.Space.SM))
	sheet:DockPadding(S(MRP.Space.MD), S(MRP.Space.MD), S(MRP.Space.MD), S(MRP.Space.MD))

	sheet.Paint = function(_, pw, ph)
		paintCard(pw, ph)
		MRP.Draw.Spark(0, 0, MRP.Spark.Small)
	end

	sheet.Think = function(self)
		keyboardThink(self)

		for _, h in ipairs(handles) do
			if IsValid(h) then h:Settle() end
		end
	end

	 

	local head = vgui.Create("MRPRow", sheet)

	head:Dock(TOP)
	head:SetTall(S(44))
	head:SetAlign("between")

	local title = head:Add("MRPLabel")

	title:SetRole("Title")

	local name = kind.label

	if st and st.draft then
		name = "Prochaine pose - " .. name
	elseif C.sheet.placed then
		name = "Posé - " .. name
	elseif C.sheet.row and C.sheet.row.title and C.sheet.row.title ~= "" then
		name = name .. " - " .. C.sheet.row.title
	end

	title:SetText(MRP.Truncate(name, MRP.Font.Title, w - S(110)))
	title:SizeToContentsX()

	local close = head:Add("MRPIconButton")

	close:SetIcon("close")
	close:SetButtonSize(36)
	close.DoClick = function()
		if C.sheet and C.sheet.draft then P.StopTool() else P.CloseSheet() end
	end

	local sub = vgui.Create("MRPLabel", sheet)

	sub:Dock(TOP)
	sub:SetRole("Caption")
	sub:SetColor(MRP.Color.TextMuted)
	sub:SetText(kind.tabTitle or kind.tab)
	sub:DockMargin(0, 0, 0, S(MRP.Space.SM))

	local scroll = vgui.Create("MRPScrollPanel", sheet)

	scroll:Dock(FILL)
	scroll:SetItemSpacing(MRP.Space.SM)

	sheet.scroll = scroll

	if not st then
		local wait = scroll:Add("MRPLabel")

		wait:SetRole("Small")
		wait:SetColor(MRP.Color.TextMuted)
		wait:SetText(C.sheet.failed and "Le serveur ne renvoie pas cette fiche : l'objet a peut-être été retiré. Refermez et rouvrez-la."
			or "Chargement de la fiche…")
		wait:SetWrap(true)
		wait:SetAutoHeight(true)

		return settle()
	end

	if C.picking and kind.look then
		buildPicker(scroll, kind, st.model)
	else
		fillSheet(scroll, kind, st)
	end

	settle()

	 
	if keepScroll > 0 and not C.picking then
		timer.Simple(0, function()
			if IsValid(scroll) and scroll.VBar then
				scroll:InvalidateLayout(true)
				scroll.VBar:SetScroll(keepScroll)
			end
		end)
	end
end

 
 
 
 
 
 
 

local function pillText(info)
	local top = info.tabTitle or info.tab or "?"
	local bottom = info.label or ""

	if info.ent and info.kind then
		local title = ""

		for _, r in ipairs(P.VisibleRows()) do
			if r.kind == info.kind and r.ref == info.ref then title = r.title or "" break end
		end

		if title ~= "" and title ~= bottom then bottom = bottom .. " - " .. title end
	end

	return top, bottom
end

 
function UI.PillMenu()
	local info = C.pill
	if not info then return end

	local items = {
		{ label = "Configurer l'addon", icon = "settings", onClick = function()
			local tab = info.tab

			P.Close()

			if tab and MRP.OpenConfig then MRP.OpenConfig(tab) end
		end },
	}

	if info.kind then
		items[#items + 1] = { label = "Ouvrir la fiche", icon = "edit", onClick = function()
			if info.ref and info.ref ~= "" then
				P.SelectTab(info.tab)
				P.OpenSheet(info.kind, info.ref)
			elseif IsValid(info.ent) then
				P.Request("pick", { ent = info.ent:EntIndex() })
			end
		end }

		if info.ref and info.ref ~= "" then
			local kind = C.byId[info.kind]

			if kind and kind.caps and kind.caps.move then
				items[#items + 1] = { label = "Déplacer", icon = "arrowright", onClick = function()
					P.StartMove(info.kind, info.ref, info.ent, nil, false)
				end }
			end

			if not (kind and kind.caps and kind.caps.remove == false) then
				items[#items + 1] = { separator = true }
				items[#items + 1] = { label = "Retirer", icon = "trash", variant = "danger", onClick = function()
					P.Remove(info.kind, info.ref)
				end }
			end
		end
	end

	MRP.Menu(items)
end

local function buildPill()
	pill = vgui.Create("EditablePanel")
	UI.pillPanel = pill

	 
	pill:MakePopup()
	pill:SetKeyboardInputEnabled(false)
	pill:SetMouseInputEnabled(C.mode == "cursor")
	pill:SetCursor("hand")

	pill.Paint = function(self, w, h)
		local info = C.pill
		if not info then return end

		local hover = MRP.Motion(self, "hover", (C.mode == "cursor" and self:IsHovered()) and 1 or 0, MRP.Speed.Fast)
		local r = S(MRP.Radius.MD)

		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Mix(MRP.Color.OverlayBg, MRP.Color.OverlayRaise, hover))
		MRP.Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Hair),
			MRP.Mix(MRP.Color.Border, MRP.Color.Accent, hover))

		local top, bottom = pillText(info)
		local pad = S(MRP.Space.SM)
		local icon = S(16)
		local room = w - pad * 3 - icon

		MRP.Draw.Text(MRP.Truncate(top, MRP.Font.SmallStrong, room), MRP.Font.SmallStrong, pad, h * 0.34,
			MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(MRP.Truncate(bottom, MRP.Font.Caption, room), MRP.Font.Caption, pad, h * 0.70,
			MRP.Color.OverlayMuted or MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		 
		if C.mode == "cursor" then
			MRP.Icon("more", w - pad - icon, (h - icon) / 2, icon, MRP.Mix(MRP.Color.OverlayText, MRP.Color.Accent, hover))
		else
			MRP.Draw.Text("{touche:gm_showspare1}", MRP.Font.Caption, w - pad, h / 2, MRP.Color.OverlayMuted or MRP.Color.TextMuted,
				TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end

	pill.OnMousePressed = function(_, code)
		if code ~= MOUSE_LEFT and code ~= MOUSE_RIGHT then return end

		MRP.Play("Select")
		UI.PillMenu()
	end
end

 
function UI.UpdatePill()
	local info = C.pill

	if not info or not IsValid(info.ent) or not IsValid(root) then
		if IsValid(pill) then pill:SetVisible(false) end
		return
	end

	if not IsValid(pill) then buildPill() end

	




	local cursor = C.mode == "cursor"

	if pill:IsMouseInputEnabled() ~= cursor then pill:SetMouseInputEnabled(cursor) end
	if cursor and not IsValid(vgui.GetKeyboardFocus()) then pill:MoveToFront() end

	local ent = info.ent
	local top = ent:LocalToWorld(Vector(0, 0, ent:OBBMaxs().z + 8))
	local sp = top:ToScreen()

	if not sp.visible then
		pill:SetVisible(false)
		return
	end

	local a, b = pillText(info)
	local w = math.Clamp(math.max(MRP.TextWidth(a, MRP.Font.SmallStrong), MRP.TextWidth(b, MRP.Font.Caption))
		+ S(MRP.Space.SM) * 3 + S(16), S(140), S(UIT.PillW))
	local h = S(46)

	pill:SetSize(w, h)
	pill:SetPos(math.Clamp(sp.x - w / 2, S(8), ScrW() - w - S(8)), math.Clamp(sp.y - h - S(6), S(8), ScrH() - h - S(8)))
	pill:SetVisible(true)
end

 
if C.open then
	timer.Simple(0, function()
		if not C.open then return end

		UI.Build()
		UI.Refresh()
		if C.sheet then UI.ShowSheet() end
		P.SetMode(C.mode or "aim")
	end)
end

