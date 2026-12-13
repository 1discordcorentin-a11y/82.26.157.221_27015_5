-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_painteditor.lua



















MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning
local S = function(v) return MRP.S(v) end

local function parseAmount(text)
	local n = tonumber((string.gsub(text or "", "[%s$]", "")))

	return n and math.floor(n) or nil
end

local PREMIUM_TIP = "Finition premium : sa catégorie se débloque dans la Boutique (prix en Gold dans les réglages de Préparation automobile). Le prix saisi ici est celui d'une pose, en dollars."

 
 
local function premiumTag(r, premium)
	local l = vgui.Create("MRPLabel", r)
	l:Dock(LEFT)
	l:DockMargin(S(MRP.Space.SM), 0, 0, 0)
	l:SetWide(S(170))
	l:SetRole("Caption")
	l:SetColor(MRP.Color.Accent)
	l:SetText(premium and "Premium (catégorie Boutique)" or "")
	if premium then l:SetMouseInputEnabled(true) l:MRPTooltip(PREMIUM_TIP) end

	return l
end

 
local function row(list, label, sub)
	local r = list:Add("Panel")
	r:SetTall(S(44))

	local l = vgui.Create("MRPLabel", r)
	l:Dock(LEFT)
	l:SetWide(S(220))
	l:SetRole("SmallStrong")
	l:SetText(label .. (sub and (" - " .. sub) or ""))

	return r
end

local function field(r, wide, value, placeholder)
	local e = vgui.Create("MRPTextEntry", r)
	e:Dock(LEFT)
	e:DockMargin(S(MRP.Space.XS), S(2), 0, S(2))
	e:SetWide(S(wide))
	e:SetPlaceholder(placeholder or "")
	e:SetValue(value or "")

	return e
end

local function check(r, label, value)
	local c = vgui.Create("MRPCheckBox", r)
	c:Dock(LEFT)
	c:DockMargin(S(MRP.Space.SM), S(10), 0, S(10))
	c:SetWide(S(110))
	if c.SetLabel then c:SetLabel(label) end
	c:SetChecked(value == true)

	return c
end

local function section(list, title, help)
	local t = list:Add("MRPLabel")
	t:SetRole("H3")
	t:SetText(title)

	if help then
		local h = list:Add("MRPLabel")
		h:SetRole("Caption")
		h:SetColor(MRP.Color.TextMuted)
		h:SetWrap(true)
		h:SetAutoHeight(true)
		h:SetText(help)
	end
end

function T.OpenPaintEditor()
	if IsValid(T.PaintEditorUI) then T.PaintEditorUI:Remove() end

	local o = table.Copy(T.PaintOverrides())
	o.families = o.families or {}
	o.patterns = o.patterns or {}
	o.layers = o.layers or {}
	o.glass = o.glass or {}
	o.stickers = o.stickers or {}
	o.colors = o.colors or { added = {}, removed = {} }
	o.colors.added = o.colors.added or {}
	 
	 
	local removedSet = {}
	for k, v in pairs(o.colors.removed or {}) do
		if isstring(v) then removedSet[v] = true elseif v == true and isstring(k) then removedSet[k] = true end
	end
	o.colors.removed = removedSet

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Nuancier de carrosserie")
	frame:SetSubtitle("Prix (en dollars) et accès par famille, motif et couche ; teintes du nuancier")
	frame:SetShowLogo(true)
	frame:SetResponsiveSize(0.6, 0.86, 860, 600, 1200, 1040)
	frame:Open()

	T.PaintEditorUI = frame
	frame.OnClose = function() T.PaintEditorUI = nil end

	local save = vgui.Create("MRPButton", frame.Body)
	save:Dock(BOTTOM)
	save:DockMargin(0, S(MRP.Space.SM), 0, 0)
	save:SetFullWidth(true)
	save:SetIcon("check")
	save:SetLabel("Enregistrer le nuancier")

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XS)

	local readers = {}    

	 
	section(list, "Remise " .. T.UltraName(), "Part retirée du prix pour un joueur " .. T.UltraName() .. ", sur toute la carrosserie (0,15 = 15 %).")
	local rv = row(list, "Remise")
	local vipField = field(rv, 120, tostring(T.PaintVIPDiscount()))
	readers[#readers + 1] = function()
		o.vipDiscount = tonumber((string.gsub(vipField:GetValue(), ",", ".")))
	end

	 
	section(list, "Familles de peinture", "Prix d'une teinte du nuancier / d'une teinte libre, en dollars (une pose). « " .. T.UltraName() .. " » réserve la famille à l'" .. T.UltraName() .. ", « Libre " .. T.UltraName() .. " » ne réserve que la teinte libre ; niveau : niveau minimal. Chrome et Caméléon sont premium : leur catégorie se débloque dans la Boutique.")

	for _, fam in ipairs(T.PaintFamilies) do
		local f = o.families[fam.key] or {}
		 
		local stale = f.currency == "gold"
		local premium = T.UnlockOf and T.UnlockOf(fam.id) ~= nil
		local r = row(list, fam.name, "$")

		local named = field(r, 110, tostring((not stale and f.named) or fam.named), "nuancier")
		local free = field(r, 110, tostring((not stale and f.free) or fam.free), "libre")

		local vip = check(r, T.UltraName(), f.vip)
		local fvip = check(r, "Libre " .. T.UltraName(), f.freeVip)
		local lvl = field(r, 70, f.level and tostring(f.level) or "", "niveau")

		premiumTag(r, premium)

		readers[#readers + 1] = function()
			o.families[fam.key] = {
				named = parseAmount(named:GetValue()), free = parseAmount(free:GetValue()),
				vip = vip:GetChecked() or nil, freeVip = fvip:GetChecked() or nil,
				level = tonumber(lvl:GetValue()),
			}
		end
	end

	 
	section(list, "Sièges, nacrage, néons, phares, fumée", "Prix d'une couleur de la liste / d'une couleur libre, en dollars. Les sièges ne se proposent que sur les modèles qui les séparent.")

	for _, l in ipairs(T.PaintLayers) do
		if l.named then
			local lo = o.layers[l.id] or {}
			local r = row(list, l.name)
			local named = field(r, 110, tostring(lo.named or l.named), "liste")
			local free = field(r, 110, tostring(lo.free or l.free), "libre")
			local vip = check(r, T.UltraName(), lo.vip)
			local lvl = field(r, 70, lo.level and tostring(lo.level) or "", "niveau")

			readers[#readers + 1] = function()
				o.layers[l.id] = {
					named = parseAmount(named:GetValue()), free = parseAmount(free:GetValue()),
					vip = vip:GetChecked() or nil, level = tonumber(lvl:GetValue()),
				}
			end
		end
	end

	 
	local skinLayer = T.PaintLayerByID and T.PaintLayerByID.skin

	if skinLayer then
		section(list, "Livrées", "Prix d'une livrée du modèle (Zenden Cup et autres voitures à plusieurs livrées), en dollars. Revenir à la livrée d'origine est gratuit.")

		local lo = o.layers.skin or {}
		local r = row(list, skinLayer.name)
		local price = field(r, 110, tostring(lo.named or skinLayer.price or 3000), "prix")
		local vip = check(r, T.UltraName(), lo.vip)
		local lvl = field(r, 70, lo.level and tostring(lo.level) or "", "niveau")

		readers[#readers + 1] = function()
			o.layers.skin = {
				named = parseAmount(price:GetValue()), vip = vip:GetChecked() or nil, level = tonumber(lvl:GetValue()),
			}
		end
	end

	 
	section(list, "Teinte des vitres")
	local rg = row(list, "Léger, foncé, limousine")
	local glassFields = {}
	for i, t in ipairs(T.WindowTints) do
		glassFields[i] = field(rg, 110, tostring(o.glass[i] or t.price))
	end
	readers[#readers + 1] = function()
		for i in ipairs(T.WindowTints) do o.glass[i] = parseAmount(glassFields[i]:GetValue()) end
	end

	 
	 
	 
	 
	section(list, "Motifs", "Prix d'une pose en dollars, dans une teinte du nuancier / dans une teinte libre, et accès. Zones, taille, opacité et finition ne changent pas le prix. Un motif premium demande en plus sa catégorie, débloquée dans la Boutique (lecture seule ici).")

	for _, p in ipairs(T.Patterns) do
		local po = o.patterns[p.id] or {}
		 
		local stale = po.gold == true
		local r = row(list, p.name, "$")
		local mul = T.PatternFreeMul or 1.5
		local shown = (not stale and tonumber(po.price)) or p.price
		local price = field(r, 110, tostring(shown), "nuancier")
		local free = field(r, 110, tostring((not stale and tonumber(po.free)) or p.free or math.floor(shown * mul)), "libre")
		local vip = check(r, T.UltraName(), po.vip)
		local lvl = field(r, 70, po.level and tostring(po.level) or "", "niveau")

		premiumTag(r, p.premium == true)

		readers[#readers + 1] = function()
			local named = parseAmount(price:GetValue())
			local libre = parseAmount(free:GetValue())

			 
			 
			if libre and libre == (p.free or math.floor((named or p.price) * mul)) then libre = nil end

			o.patterns[p.id] = {
				price = named, free = libre,
				vip = vip:GetChecked() or nil, level = tonumber(lvl:GetValue()),
			}
		end
	end

	 
	 
	if T.Stickers and #T.Stickers > 0 then
		section(list, "Stickers", "Prix d'une pose en dollars (0 : offert), et accès. Décochez « Proposé » pour retirer un sticker de la vente : ceux déjà posés restent sur les voitures.")

		for _, st in ipairs(T.Stickers) do
			local so = o.stickers[st.id] or {}
			local r = row(list, st.name)
			local price = field(r, 110, tostring(tonumber(so.price) or st.price or 0))
			local vip = check(r, T.UltraName(), so.vip)
			local lvl = field(r, 70, so.level and tostring(so.level) or "", "niveau")
			local on = check(r, "Proposé", so.enabled ~= false)

			readers[#readers + 1] = function()
				local entry = {
					price = parseAmount(price:GetValue()),
					vip = vip:GetChecked() or nil, level = tonumber(lvl:GetValue()),
				}

				if not on:GetChecked() then entry.enabled = false end

				o.stickers[st.id] = entry
			end
		end
	end

	 
	section(list, "Teintes du nuancier", "Ajouter une teinte nommée à une nuance, ou retirer une teinte (par son code). Les teintes déjà achetées restent débloquées chez les joueurs.")

	local addRow = row(list, "Ajouter")
	local addName = field(addRow, 200, "", "Nom, ex. Vert sapin")
	local addHex = field(addRow, 110, "", "Code, ex. 1f4d2b")

	local addShade = vgui.Create("MRPComboBox", addRow)
	addShade:Dock(LEFT)
	addShade:DockMargin(S(MRP.Space.XS), S(2), 0, S(2))
	addShade:SetWide(S(150))
	for i, sh in ipairs(T.PaintShades) do addShade:AddChoice(sh.name, sh.id, i == 1) end

	local addBtn = vgui.Create("MRPButton", addRow)
	addBtn:Dock(LEFT)
	addBtn:DockMargin(S(MRP.Space.XS), S(2), 0, S(2))
	addBtn:SetIcon("plus")
	addBtn:SetLabel("Ajouter")
	addBtn:SizeToLabel()

	local remRow = row(list, "Retirer")
	local remHex = field(remRow, 110, "", "Code")

	local remBtn = vgui.Create("MRPButton", remRow)
	remBtn:Dock(LEFT)
	remBtn:DockMargin(S(MRP.Space.XS), S(2), 0, S(2))
	remBtn:SetVariant("danger")
	remBtn:SetIcon("trash")
	remBtn:SetLabel("Retirer du nuancier")
	remBtn:SizeToLabel()

	local summary = list:Add("MRPLabel")
	summary:SetRole("Small")
	summary:SetColor(MRP.Color.TextSoft)
	summary:SetWrap(true)
	summary:SetAutoHeight(true)

	local function refreshSummary()
		local added, removed = {}, {}
		for _, a in ipairs(o.colors.added) do added[#added + 1] = a[1] .. " #" .. string.upper(a[2]) end
		for h in pairs(o.colors.removed) do removed[#removed + 1] = "#" .. string.upper(h) end

		summary:SetText(("Ajoutées : %s\nRetirées : %s"):format(
			#added > 0 and table.concat(added, ", ") or "aucune",
			#removed > 0 and table.concat(removed, ", ") or "aucune"))
	end

	refreshSummary()

	addBtn.DoClick = function()
		local h = string.match(string.lower(addHex:GetValue() or ""), "^#?(%x%x%x%x%x%x)$")
		local name = addName:GetValue() or ""
		local _, shade = addShade:GetSelected()

		if not h or name == "" then return MRP.Notify("Un nom et un code à six chiffres", "warning") end

		o.colors.added[#o.colors.added + 1] = { name, h, shade or T.PaintShades[1].id }
		o.colors.removed[h] = nil
		addName:SetValue("")
		addHex:SetValue("")
		refreshSummary()
	end

	remBtn.DoClick = function()
		local h = string.match(string.lower(remHex:GetValue() or ""), "^#?(%x%x%x%x%x%x)$")
		if not h then return MRP.Notify("Un code à six chiffres", "warning") end

		for i = #o.colors.added, 1, -1 do
			if o.colors.added[i][2] == h then table.remove(o.colors.added, i) end
		end

		o.colors.removed[h] = true
		remHex:SetValue("")
		refreshSummary()
	end

	save.DoClick = function()
		for _, read in ipairs(readers) do read() end

		local send = table.Copy(o)
		send.colors.removed = {}
		for h in pairs(o.colors.removed) do send.colors.removed[#send.colors.removed + 1] = h end

		net.Start("mrp_tuning.SavePaintCatalog")
			MRP.Net.WriteTable(send)
		net.SendToServer()
	end
end

 
hook.Add("MRP_Tuning.Catalog", "mrp_tuning.PaintNames", function()
	if T.ResetPaletteNames then T.ResetPaletteNames() end
end)

