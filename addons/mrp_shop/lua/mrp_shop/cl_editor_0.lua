-- oink.industries
-- lua source: addons/mrp_shop/lua/mrp_shop/cl_editor.lua

















local Shop = MRP_Shop
local S = MRP.S

local frame

local function row(parent, tall)
	local r = parent:Add("Panel")
	r:SetTall(S(tall or 46))
	r.Paint = function(_, w, h)
		MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.MD), MRP.Color.ControlBg)
	end

	return r
end

local function iconBox(parent, icon)
	local p = vgui.Create("Panel", parent)
	p:Dock(LEFT)
	p:SetWide(S(40))
	p:SetMouseInputEnabled(false)
	p.Paint = function(_, w, h)
		local is = S(20)
		MRP.Icon(isfunction(icon) and icon() or icon, (w - is) / 2, (h - is) / 2, is, MRP.Color.Accent)
	end

	return p
end

local function hint(parent, text)
	local l = parent:Add("MRPLabel")
	l:SetRole("Small")
	l:SetColor(MRP.Color.TextMuted)
	l:SetWrap(true)
	l:SetAutoHeight(true)
	l:SetText(text)

	return l
end

 
 
 

local function buildCats(body, draft, rebuild)
	hint(body, "L'ordre ici est celui des onglets de la boutique. Une catégorie sans article n'apparaît pas aux joueurs.")

	for i, c in ipairs(draft.cats) do
		local r = row(body)

		local icon = vgui.Create("MRPComboBox", r)
		icon:Dock(LEFT)
		icon:SetWide(S(150))
		icon:DockMargin(S(MRP.Space.XS), S(MRP.Space.XS), S(MRP.Space.XS), S(MRP.Space.XS))

		for _, name in ipairs(Shop.CatIcons) do icon:AddChoice(name, name, name == c.icon) end
		icon:SetIcon(c.icon)
		icon.OnSelect = function(self, _, data)
			c.icon = data
			self:SetIcon(data)
		end

		local del = vgui.Create("MRPIconButton", r)
		del:Dock(RIGHT)
		del:SetWide(S(40))
		del:SetIcon("trash")
		del.DoClick = function()
			if #draft.cats <= 1 then return MRP.Notify("Il faut au moins une catégorie.", "warning") end

			table.remove(draft.cats, i)
			rebuild()
		end

		for _, dir in ipairs({ { "chevrondown", 1 }, { "chevronup", -1 } }) do
			local b = vgui.Create("MRPIconButton", r)
			b:Dock(RIGHT)
			b:SetWide(S(40))
			b:SetIcon(dir[1])
			b.DoClick = function()
				local j = i + dir[2]
				if j < 1 or j > #draft.cats then return end

				draft.cats[i], draft.cats[j] = draft.cats[j], draft.cats[i]
				rebuild()
			end
		end

		local name = vgui.Create("MRPTextEntry", r)
		name:Dock(FILL)
		name:DockMargin(0, S(MRP.Space.XS), S(MRP.Space.XS), S(MRP.Space.XS))
		name:SetPlaceholder("Nom de la catégorie")
		name:SetValue(c.label)
		name:SetUpdateOnType(true)
		name.OnValueChange = function(_, v) c.label = v end
	end

	local add = body:Add("MRPButton")
	add:SetVariant("secondary")
	add:SetIcon("plus")
	add:SetLabel("Ajouter une catégorie")
	add:SizeToLabel(MRP.Space.MD)
	add:Dock(TOP)
	add:DockMargin(0, S(MRP.Space.SM), 0, 0)
	add.DoClick = function()
		if #draft.cats >= Shop.MaxCats then return MRP.Notify("Seize catégories au plus.", "warning") end

		draft.cats[#draft.cats + 1] = { id = "cat" .. os.time() % 100000 .. #draft.cats, label = "Nouvelle catégorie", icon = "star" }
		rebuild()
	end
end

 
 
 

local function buildSections(body, draft)
	hint(body, "Un rayon regroupe ce qu'un addon vend en Gold. Il n'apparaît que si son addon est installé. "
		.. "Retiré, il disparaît de la boutique ; les vendeurs de la ville le vendent toujours.")

	for _, sec in ipairs(Shop.Sections) do
		local r = row(body, 52)
		iconBox(r, sec.icon)

		local on = vgui.Create("MRPCheckBox", r)
		on:Dock(RIGHT)
		on:SetWide(S(130))
		on:DockMargin(S(MRP.Space.SM), 0, S(MRP.Space.SM), 0)
		on:SetLabel("En vente")
		on:SetChecked(not Shop.SectionOff(draft, sec.id), true)
		on.OnChange = function(_, v)
			draft.sections[sec.id] = draft.sections[sec.id] or {}
			draft.sections[sec.id].off = (not v) or nil
		end

		local cat = vgui.Create("MRPComboBox", r)
		cat:Dock(RIGHT)
		cat:SetWide(S(220))
		cat:DockMargin(0, S(MRP.Space.XS), 0, S(MRP.Space.XS))

		local current = Shop.CatOf(draft, sec.id)
		for _, c in ipairs(draft.cats) do cat:AddChoice(c.label, c.id, c.id == current) end
		cat.OnSelect = function(_, _, id)
			draft.sections[sec.id] = draft.sections[sec.id] or {}
			draft.sections[sec.id].cat = id
		end

		local label = vgui.Create("Panel", r)
		label:Dock(FILL)
		label:SetMouseInputEnabled(false)
		label.Paint = function(_, w, h)
			MRP.Draw.Text(sec.label, MRP.Font.BodyStrong, 0, h / 2 - MRP.LineHeight("Small") / 2, MRP.Color.Text,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			MRP.Draw.Text(sec.where, MRP.Font.Small, 0, h / 2 + MRP.LineHeight("BodyStrong") / 2, MRP.Color.TextMuted,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end
end

 
 
 

local function flag(draft, key, name, value)
	local f = draft.items[key] or {}
	f[name] = value or nil
	draft.items[key] = next(f) and f or nil
end

local function buildItems(body, draft, filter)
	local data = Shop.Data

	if not data then
		local e = body:Add("MRPEmptyState")
		e:SetIcon("refresh")
		e:SetTitle("Le catalogue arrive…")
		e:SetDescription("Rouvrez cet onglet dans un instant.")
		e:SetTall(S(240))
		return
	end

	local needle = filter ~= "" and MRP.Fold(filter) or nil
	local shown = 0

	for _, sec in ipairs(Shop.Sections) do
		for _, it in ipairs(data.items) do
			if it.s == sec.id and (not needle
				or string.find(MRP.Fold((it.n or "") .. " " .. sec.label .. " " .. (it.u or "")), needle, 1, true)) then
				shown = shown + 1

				 
				if shown > 150 then break end

				local f = Shop.Flags(draft, it.k)
				local r = row(body, 46)
				iconBox(r, sec.icon)

				local hide = vgui.Create("MRPCheckBox", r)
				hide:Dock(RIGHT)
				hide:SetWide(S(110))
				hide:DockMargin(S(MRP.Space.SM), 0, S(MRP.Space.XS), 0)
				hide:SetLabel("Masqué")
				hide:SetChecked(f.hide == true, true)
				hide.OnChange = function(_, v) flag(draft, it.k, "hide", v) end

				local star = vgui.Create("MRPCheckBox", r)
				star:Dock(RIGHT)
				star:SetWide(S(120))
				star:SetLabel("À la une")
				star:SetChecked(f.star == true, true)
				star.OnChange = function(_, v) flag(draft, it.k, "star", v) end

				local label = vgui.Create("Panel", r)
				label:Dock(FILL)
				label:SetMouseInputEnabled(false)
				label.Paint = function(_, w, h)
					local sub = ("%s - %s%s"):format(sec.label, MRP_Gold.Format(it.p), it.u and (" - " .. it.u) or "")

					MRP.Draw.Text(MRP.Truncate(it.n or it.k, MRP.Font.BodyStrong, w), MRP.Font.BodyStrong,
						0, h / 2 - MRP.LineHeight("Small") / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					MRP.Draw.Text(MRP.Truncate(sub, MRP.Font.Small, w), MRP.Font.Small,
						0, h / 2 + MRP.LineHeight("BodyStrong") / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
			end
		end
	end

	if shown == 0 then
		local e = body:Add("MRPEmptyState")
		e:SetIcon("search")
		e:SetTitle("Aucun article")
		e:SetDescription(needle and "Rien ne correspond à cette recherche." or "Aucun addon ne vend en Gold pour le moment.")
		e:SetTall(S(240))
	elseif shown > 150 then
		hint(body, "Liste coupée à 150 articles : affinez la recherche.")
	end
end

 
 
 

function Shop.OpenEditor()
	if IsValid(frame) then frame:Close() end

	local draft = table.Copy(Shop.Layout())
	draft.sections = draft.sections or {}
	draft.items = draft.items or {}

	Shop.Ask()    

	frame = vgui.Create("MRPFrame")
	frame:SetTitle("Boutique en jeu")
	frame:SetSubtitle("Catégories, rayons et mises à la une - les prix restent ceux de chaque addon")
	frame:SetIcon("bag")
	frame:SetResponsiveSize(0.56, 0.78, 860, 600, 1200, 940)
	frame:Open()

	local foot = vgui.Create("MRPRow", frame.Body)
	foot:Dock(BOTTOM)
	foot:DockMargin(0, S(MRP.Space.SM), 0, 0)
	foot:SetAlign("right")

	local cancel = foot:Add("MRPButton")
	cancel:SetVariant("ghost")
	cancel:SetLabel("Annuler")
	cancel:SizeToLabel(MRP.Space.MD)
	cancel.DoClick = function() frame:Close() end

	local save = foot:Add("MRPButton")
	save:SetLabel("Enregistrer")
	save:SetIcon("check")
	save:SizeToLabel(MRP.Space.MD)
	save.DoClick = function()
		local clean = Shop.Clean(draft)

		net.Start("mrp_shop.Save")
			MRP.Net.WriteTable(clean)
		net.SendToServer()

		frame:Close()
	end

	local tabs = vgui.Create("MRPTabs", frame.Body)
	tabs:Dock(TOP)
	tabs:SetTall(S(44))
	tabs:DockMargin(0, 0, 0, S(MRP.Space.SM))
	tabs:AddTab("cats", "Catégories", "layers")
	tabs:AddTab("sections", "Rayons", "bag")
	tabs:AddTab("items", "Articles", "star")
	tabs:SetMemory("mrp_shop.editor")

	local search = vgui.Create("MRPSearch", frame.Body)
	search:Dock(TOP)
	search:SetTall(S(40))
	search:DockMargin(0, 0, 0, S(MRP.Space.SM))
	search:SetPlaceholder("Chercher un article, un rayon…")

	local body = vgui.Create("MRPScrollPanel", frame.Body)
	body:Dock(FILL)
	body:SetItemSpacing(MRP.Space.XXS)

	local function rebuild()
		if not IsValid(body) then return end

		body:Clear()

		local tab = tabs:GetActiveTab()

		search:SetVisible(tab == "items")
		frame.Body:InvalidateLayout()

		if tab == "cats" then
			buildCats(body, draft, rebuild)
		elseif tab == "sections" then
			buildSections(body, draft)
		else
			buildItems(body, draft, search:GetValue() or "")
		end
	end

	tabs.OnTabChanged = rebuild
	search.OnSearch = rebuild

	 
	hook.Add("MRP_Shop.Catalog", "mrp_shop.editor", function()
		if not IsValid(frame) then return hook.Remove("MRP_Shop.Catalog", "mrp_shop.editor") end
		if tabs:GetActiveTab() == "items" then rebuild() end
	end)

	rebuild()
end

