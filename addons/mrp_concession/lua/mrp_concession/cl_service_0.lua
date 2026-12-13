-- oink.industries
-- lua source: addons/mrp_concession/lua/mrp_concession/cl_service.lua















MRP_Concession = MRP_Concession or {}

local C = MRP_Concession

local function S(n) return MRP.S(n) end

 
 
 

local function buildPage(page, frame)
	local UI = C.UI
	local list, center, side = UI.columns(page)

	local count = vgui.Create("MRPLabel", list)
	count:Dock(TOP)
	count:SetRole("Caption")
	count:SetColor(MRP.Color.TextMuted)
	count:SetTall(S(22))
	count:DockMargin(0, 0, 0, S(MRP.Space.XS))

	list.Scroll = vgui.Create("MRPScrollPanel", list)
	list.Scroll:Dock(FILL)

	local empty = vgui.Create("MRPEmptyState", center)
	empty:Dock(FILL)
	empty:SetIcon("key")
	empty:SetTitle("Aucun véhicule")
	empty:SetDescription("Ce catalogue est vide pour le moment.")
	empty:SetVisible(false)

	local head = UI.titleBlock(center)
	local viewer = UI.stage(center, frame)

	local sideTitle = vgui.Create("MRPSectionTitle", side)
	sideTitle:Dock(TOP)
	sideTitle:SetText("Fiche technique")

	local action = vgui.Create("MRPButton", side)
	action:Dock(BOTTOM)
	action:SetButtonSize("lg")

	local note = vgui.Create("MRPLabel", side)
	note:Dock(BOTTOM)
	note:SetRole("Caption")
	note:SetWrap(true)
	note:SetAutoHeight(true)
	note:SetColor(MRP.Color.Warning)
	note:DockMargin(0, 0, 0, S(MRP.Space.SM))

	local body = vgui.Create("MRPScrollPanel", side)
	body:Dock(FILL)
	body:DockMargin(0, S(MRP.Space.XS), 0, 0)

	local gauges = {}

	for _, def in ipairs(C.Gauges) do
		local g = body:Add("MRPConcessionGauge")
		g:Dock(TOP)
		g:DockMargin(0, S(MRP.Space.SM), 0, 0)
		gauges[def.key] = g
	end

	local divider = body:Add("MRPDivider")
	divider:Dock(TOP)
	divider:DockMargin(0, S(MRP.Space.MD), 0, S(MRP.Space.SM))

	local facts = body:Add("MRPConcessionFacts")
	facts:Dock(TOP)

	local state = { selected = nil }

	local function updateAction()
		local data, v = frame.SvcData or {}, state.selected

		if data.out then
			action:SetIcon("key")
			action:SetLabel("Ranger : " .. tostring(data.out.name or "mon véhicule"))
			action:SetEnabled(true)
			note:SetText("Un véhicule de service à la fois. Ramenez-le devant la concession pour le ranger.")
		elseif (data.wait or 0) > 0 then
			action:SetIcon("clock")
			action:SetLabel(("En réparation : %d s"):format(data.wait))
			action:SetEnabled(false)
			note:SetText("")
		elseif v and v.why then
			action:SetIcon("lock")
			action:SetLabel("Indisponible")
			action:SetEnabled(false)
			note:SetText(v.why)
		elseif v then
			action:SetIcon("key")
			action:SetLabel(v.price > 0 and ("Sortir - " .. MRP.Money(v.price)) or "Sortir le véhicule")
			action:SetEnabled(true)
			note:SetText("")
		end

		note:SetVisible(note:GetText() ~= "")
	end

	local function show(v)
		state.selected = v

		for _, row in ipairs(list.Scroll:GetCanvas():GetChildren()) do
			if row.SetSelected then row:SetSelected(row.m_item == v) end
		end

		head.m_kicker = v.category or ""
		head.m_title = v.name

		viewer:SetVehicle(v.view, v.class)
		viewer:SetSkin(v.skin or 0)
		viewer:SetPaint(color_white)

		local spec, r = v.spec or {}, state.ranges or {}

		for _, def in ipairs(C.Gauges) do
			gauges[def.key]:Set(def.label, C.FormatGauge(def, spec[def.key]), UI.fraction(def, spec[def.key], r[def.key]))
		end

		facts:SetItems({
			{ "Type", C.TypeLabels[v.vtype] or "-" },
			{ "Transmission", spec.drive },
			{ "Places", spec.seats and tostring(spec.seats) or nil },
			{ "Réservoir", spec.fuel and (spec.fuel .. " L") or nil },
		})
		body:InvalidateLayout()

		updateAction()
	end

	local function refresh()
		local data = frame.SvcData or {}
		local items = data.lines or {}

		state.ranges = UI.ranges(items)

		local keep

		for _, v in ipairs(items) do
			if state.selected and v.class == state.selected.class then keep = v end
		end

		keep = keep or items[1]

		UI.rowsFor(list, items, keep, function(row, v)
			row:SetLabel(v.name)
			row:SetMeta(v.why and "Indisponible" or (v.price > 0 and MRP.Money(v.price) or "Disponible"))
			if not v.why then row:SetMetaColor(MRP.Color.Success) end
			row:SetMuted(v.why ~= nil)

			row.DoClick = function()
				surface.PlaySound("ui/buttonclick.wav")
				show(v)
			end
		end)

		count:SetText(#items .. (#items > 1 and " véhicules" or " véhicule"))

		local has = keep ~= nil

		empty:SetVisible(not has)
		head:SetVisible(has)
		center.Stage:SetVisible(has)
		side:SetVisible(has or data.out ~= nil)

		if has then show(keep) else updateAction() end
	end

	action.DoClick = function()
		local data, v = frame.SvcData or {}, state.selected

		if data.out then
			net.Start("mrp_concession.SvcStore")
			net.SendToServer()
		elseif v and not v.why then
			net.Start("mrp_concession.SvcOut")
				net.WriteUInt(v.index, 8)
			net.SendToServer()
		end
	end

	page.Refresh = refresh

	refresh()
end

function C.OpenServiceWindow(data)
	if IsValid(C.Window) then C.Window:Remove() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle(data.title or "Concession de service")
	f:SetSubtitle("Véhicules de service")
	f:SetShowLogo(true)
	f:SetSize(ScrW(), ScrH())
	f:SetRadius(0)
	f:SetDraggable(false)
	f.m_noWorld = true
	f.m_stages = {}
	f.SvcData = data

	 
	C.Window = f

	local page = vgui.Create("Panel", f.Body)
	page:Dock(FILL)

	buildPage(page, f)

	if MRP.HasAccess(LocalPlayer(), C.PRIV_MANAGE) then
		local manage = vgui.Create("MRPButton", f.Header)
		manage:SetVariant("ghost")
		manage:SetButtonSize("sm")
		manage:SetIcon("edit")
		manage:SetLabel("Gérer ce catalogue")
		manage:SizeToLabel()
		manage.PerformLayout = function(self)
			local parent = self:GetParent()
			self:SetPos(parent:GetWide() - self:GetWide() - S(84), (parent:GetTall() - self:GetTall()) * 0.5)
		end
		manage.DoClick = function() C.Admin("svc_editor", { id = data.id }) end
	end

	f.Pages = { svc = page }
	f:Open()
end

net.Receive("mrp_concession.SvcOpen", function()
	local open = net.ReadBool()
	local data = MRP.Net.ReadTable(65000)
	if not istable(data) then return end

	local f = C.Window

	if open or not (IsValid(f) and f.SvcData) then
		if open then C.OpenServiceWindow(data) end
		return
	end

	f.SvcData = data
	if f.Pages and f.Pages.svc and f.Pages.svc.Refresh then f.Pages.svc.Refresh() end
end)

 
 
 

local FILTERS = {
	{ label = "Dans ce catalogue", fn = function(v, line) return line ~= nil end },
	{ label = "Tous les véhicules", fn = function() return true end },
}

local function field(parent, label, placeholder)
	local title = vgui.Create("MRPLabel", parent)
	title:Dock(TOP)
	title:SetRole("Small")
	title:SetColor(MRP.Color.TextSoft)
	title:SetText(label)
	title:SetTall(S(26))
	title:DockMargin(0, S(MRP.Space.SM), 0, S(MRP.Space.XXS))

	local entry = vgui.Create("MRPTextEntry", parent)
	entry:Dock(TOP)
	entry:SetPlaceholder(placeholder or "")

	return entry
end

 
 
 
 
 
 
 
 
local function jobPicker(parent, f)
	local ROW_H = 32

	local title = vgui.Create("MRPLabel", parent)
	title:Dock(TOP)
	title:SetRole("Small")
	title:SetColor(MRP.Color.TextSoft)
	title:SetText("Métiers autorisés (aucun coché : ceux de la concession)")
	title:SetTall(S(26))
	title:DockMargin(0, S(MRP.Space.SM), 0, S(MRP.Space.XXS))

	local wrap = vgui.Create("MRPPanel", parent)
	wrap:Dock(TOP)
	wrap:SetVariant("sunken")
	wrap:SetPadding(MRP.Space.SM)

	local picker = { chosen = {}, order = {} }

	local function options()
		local served = C.SvcJobSet(f.Data.jobs)
		local all = next(served) == nil
		local out, seen = {}, {}

		for _, job in SortedPairs(RPExtraTeams or {}) do
			local cmd = string.lower(job.command or "")
			local name = string.lower(job.name or "")

			if cmd ~= "" and (all or served[cmd] or served[name]) and not seen[cmd] then
				seen[cmd] = true
				out[#out + 1] = { command = job.command, name = job.name or job.command }
			end
		end

		for _, id in ipairs(picker.order) do
			if not seen[id] then
				seen[id] = true
				out[#out + 1] = { command = picker.chosen[id], name = picker.chosen[id] .. " (introuvable)" }
			end
		end

		return out
	end

	local function rebuild()
		wrap:Clear()

		local height = S(MRP.Space.SM) * 2

		for _, job in ipairs(options()) do
			local id = string.lower(job.command)
			local box = wrap:Add("MRPCheckBox")

			box:Dock(TOP)
			box:SetTall(S(ROW_H))
			box:SetLabel(job.name)
			box:SetChecked(picker.chosen[id] ~= nil, true)
			if box.MRPTooltip then box:MRPTooltip("Commande : " .. job.command) end

			box.OnChange = function(_, on)
				if on then
					if not picker.chosen[id] then picker.order[#picker.order + 1] = id end
					picker.chosen[id] = job.command
				else
					picker.chosen[id] = nil
					table.RemoveByValue(picker.order, id)
				end

				if picker.OnChange then picker.OnChange(picker:Get()) end
			end

			height = height + S(ROW_H)
		end

		wrap:SetTall(height)
		parent:InvalidateLayout(true)
	end

	function picker:Set(text)
		self.chosen, self.order = {}, {}

		for cmd in string.gmatch(tostring(text or ""), "[^,;]+") do
			cmd = string.Trim(cmd)
			local id = string.lower(cmd)

			if cmd ~= "" and not self.chosen[id] then
				self.chosen[id] = cmd
				self.order[#self.order + 1] = id
			end
		end

		rebuild()
	end

	function picker:Get()
		local out = {}

		for _, id in ipairs(self.order) do
			if self.chosen[id] then out[#out + 1] = self.chosen[id] end
		end

		return table.concat(out, ", ")
	end

	rebuild()

	return picker
end

local function buildEditor(f)
	local body = f.Body
	local state = { selected = nil, filter = 1, query = "" }

	local function lineOf(class)
		for _, l in ipairs(f.Data.lines or {}) do
			if l.class == class then return l end
		end
	end

	local list = vgui.Create("Panel", body)
	list:Dock(LEFT)
	list:SetWide(S(380))
	list:DockMargin(0, 0, S(MRP.Space.LG), 0)

	local side = vgui.Create("MRPPanel", body)
	side:Dock(RIGHT)
	side:SetWide(S(420))
	side:SetVariant("surface")
	side:SetPadding(MRP.Space.LG)
	side:DockMargin(S(MRP.Space.LG), 0, 0, 0)

	local center = vgui.Create("Panel", body)
	center:Dock(FILL)

	local search = vgui.Create("MRPSearch", list)
	search:Dock(TOP)
	search:SetPlaceholder("Classe ou nom")

	local filterBox = vgui.Create("MRPComboBox", list)
	filterBox:Dock(TOP)
	filterBox:DockMargin(0, S(MRP.Space.SM), 0, S(MRP.Space.SM))

	for i, flt in ipairs(FILTERS) do filterBox:AddChoice(flt.label, i, i == 1) end

	local scroll = vgui.Create("MRPScrollPanel", list)
	scroll:Dock(FILL)

	local head = vgui.Create("Panel", center)
	head:Dock(TOP)
	head:SetTall(S(78))
	head.m_kicker, head.m_title = "", ""
	head.Paint = function(self)
		MRP.Draw.Text(self.m_kicker, MRP.Font.Caption, 0, 0, MRP.Color.TextMuted)
		MRP.Draw.Text(self.m_title, MRP.Font.H1, 0, S(22), MRP.Color.Text)
	end

	local viewer = vgui.Create("MRPConcessionViewer", center)
	viewer:Dock(FILL)

	local title = vgui.Create("MRPSectionTitle", side)
	title:Dock(TOP)

	local form = vgui.Create("MRPScrollPanel", side)
	form:Dock(FILL)

	local nameEntry = field(form, "Nom affiché", "")
	local catEntry = field(form, "Catégorie", "")
	local jobsPick = jobPicker(form, f)

	local gradeLabel = vgui.Create("MRPLabel", form)
	gradeLabel:Dock(TOP)
	gradeLabel:SetRole("Small")
	gradeLabel:SetColor(MRP.Color.TextSoft)
	gradeLabel:SetText("Grade minimum")
	gradeLabel:SetTall(S(26))
	gradeLabel:DockMargin(0, S(MRP.Space.SM), 0, S(MRP.Space.XXS))

	local gradeBox = vgui.Create("MRPComboBox", form)
	gradeBox:Dock(TOP)

	local maxEntry = field(form, "Maximum sur la carte (0 : sans limite)", "0")
	maxEntry:SetNumeric(true)

	local skinLabel = vgui.Create("MRPLabel", form)
	skinLabel:Dock(TOP)
	skinLabel:SetRole("Small")
	skinLabel:SetColor(MRP.Color.TextSoft)
	skinLabel:SetText("Skin / livrée")
	skinLabel:SetTall(S(26))
	skinLabel:DockMargin(0, S(MRP.Space.SM), 0, S(MRP.Space.XXS))

	 
	 
	local skinBox = vgui.Create("MRPComboBox", form)
	skinBox:Dock(TOP)

	 
	 
	local groupsWrap = vgui.Create("Panel", form)
	groupsWrap:Dock(TOP)
	groupsWrap:SetTall(0)
	groupsWrap.Paint = function() end

	local priceEntry = field(form, "Prix par sortie (0 : gratuit)", "0")
	priceEntry:SetNumeric(true)

	 
	local ultraBox = vgui.Create("MRPCheckBox", form)
	ultraBox:Dock(TOP)
	ultraBox:SetTall(S(32))
	ultraBox:DockMargin(0, S(MRP.Space.SM), 0, 0)
	ultraBox:SetLabel("Réservé à l'Ultra")

	local save = vgui.Create("MRPButton", side)
	save:Dock(BOTTOM)
	save:SetIcon("check")
	save:DockMargin(0, S(MRP.Space.SM), 0, 0)

	local remove = vgui.Create("MRPButton", side)
	remove:Dock(BOTTOM)
	remove:SetVariant("danger")
	remove:SetIcon("trash")
	remove:SetLabel("Retirer du catalogue")
	remove:DockMargin(0, S(MRP.Space.SM), 0, 0)

	 
	 
	local function fillGrades(jobsText, current)
		local set = C.SvcJobSet(jobsText ~= "" and jobsText or f.Data.jobs)
		local ladder = C.SvcLadderOf(set)

		gradeBox:Clear()
		gradeBox:AddChoice("Aucun", 0, (current or 0) <= 1)

		if ladder then
			for i = 2, #ladder do gradeBox:AddChoice(i .. " - " .. tostring(ladder[i]), i, current == i) end
		else
			for i = 2, 10 do gradeBox:AddChoice("Grade " .. i, i, current == i) end
		end

		gradeBox.m_grade = current or 0
	end

	gradeBox.OnSelect = function(self, _, data) self.m_grade = tonumber(data) or 0 end

	local function fillSkins(count, current)
		count = math.max(1, tonumber(count) or 1)
		current = math.max(0, tonumber(current) or 0)

		skinBox:Clear()

		for i = 0, count - 1 do
			skinBox:AddChoice(i == 0 and "Skin 0 (d'origine)" or ("Skin " .. i), i, i == current)
		end

		 
		if current >= count then skinBox:AddChoice("Skin " .. current .. " (absent du modèle)", current, true) end

		skinBox.m_skin = current
		viewer:SetSkin(current)
	end

	skinBox.OnSelect = function(self, _, data)
		self.m_skin = tonumber(data) or 0
		viewer:SetSkin(self.m_skin)
	end

	




	local chosenGroups = {}    

	local function fillGroups(v, line)
		groupsWrap:Clear()
		chosenGroups = {}

		for _, g in ipairs(line and line.bodygroups or {}) do
			chosenGroups[tonumber(g.i)] = tonumber(g.v)
		end

		 
		local lights = C.SvcSirenGroups(v.class)
		for _, id in ipairs(v.lights or {}) do lights[tonumber(id)] = true end

		local groups = C.SvcGroupsOf(v.view and v.view.model or C.SvcModel(v.class), lights)
		local h = 0

		if #groups > 0 then
			local label = vgui.Create("MRPLabel", groupsWrap)
			label:Dock(TOP)
			label:SetRole("Small")
			label:SetColor(MRP.Color.TextSoft)
			label:SetText("Pièces imposées")
			label:SetTall(S(26))
			label:DockMargin(0, S(MRP.Space.SM), 0, 0)
			h = h + S(26) + S(MRP.Space.SM)
		end

		for _, g in ipairs(groups) do
			local box = vgui.Create("MRPComboBox", groupsWrap)
			box:Dock(TOP)
			box:DockMargin(0, S(MRP.Space.XXS), 0, 0)

			local current = chosenGroups[g.index]
			local name = g.name ~= "" and g.name or ("Bodygroup " .. g.index)

			box:AddChoice(name .. " : au hasard", -1, current == nil)

			for k = 0, g.count - 1 do
				box:AddChoice(name .. " : " .. (g.empty[k] and "sans" or ("variante " .. k)), k, current == k)
			end

			box.OnSelect = function(_, _, data)
				data = tonumber(data) or -1
				chosenGroups[g.index] = data >= 0 and data or nil
				viewer:SetBodygroups(chosenGroups)
			end

			h = h + box:GetTall() + S(MRP.Space.XXS)
		end

		groupsWrap:SetTall(h)
		viewer:SetBodygroups(chosenGroups)
	end
	jobsPick.OnChange = function(text) fillGrades(text, gradeBox.m_grade) end

	local function show(v)
		state.selected = v

		for _, row in ipairs(scroll:GetCanvas():GetChildren()) do
			if row.SetSelected then row:SetSelected(row.m_item == v) end
		end

		local line = lineOf(v.class)

		head.m_kicker = v.class
		head.m_title = v.label

		viewer:SetVehicle(v.view)
		viewer:SetPaint(color_white)

		nameEntry:SetPlaceholder(v.label)
		nameEntry:SetValue(line and line.name or "")
		catEntry:SetPlaceholder(v.defaultCategory or "")
		catEntry:SetValue(line and line.category or "")
		jobsPick:Set(line and line.jobs or "")
		maxEntry:SetValue(line and tostring(line.max or 0) or "0")
		fillSkins(v.skins, line and line.skin or 0)
		fillGroups(v, line)
		priceEntry:SetValue(line and tostring(line.price or 0) or "0")
		ultraBox:SetChecked(line ~= nil and line.ultra == true, true)

		fillGrades(line and line.jobs or "", line and line.grade or 0)

		title:SetText(line and "Dans le catalogue" or "Pas dans le catalogue")
		save:SetLabel(line and "Enregistrer" or "Ajouter au catalogue")
		remove:SetVisible(line ~= nil)
		side:InvalidateLayout()
	end

	local function refresh()
		local q = string.lower(string.Trim(state.query or ""))
		local items = {}

		for _, v in ipairs(f.Data.vehicles or {}) do
			local okQ = q == "" or string.find(string.lower(v.class), q, 1, true)
				or string.find(string.lower(v.label), q, 1, true)

			if okQ and FILTERS[state.filter].fn(v, lineOf(v.class)) then items[#items + 1] = v end
		end

		scroll:Clear()

		local keep

		for _, v in ipairs(items) do
			if state.selected and v.class == state.selected.class then keep = v end
		end

		keep = keep or items[1]

		for _, v in ipairs(items) do
			local line = lineOf(v.class)
			local row = scroll:Add("MRPListItem")
			row:Dock(TOP)
			row:DockMargin(0, 0, 0, S(MRP.Space.XXS))
			row:SetLabel(line and line.name ~= "" and line.name or v.label)
			row:SetMeta(line and ((line.price or 0) > 0 and MRP.Money(line.price) or "Gratuit") or "-")
			row:SetMuted(line == nil)

			if line then row:SetMetaColor(MRP.Color.Success) end

			row.m_item = v
			row:SetSelected(v == keep)
			row.DoClick = function() show(v) end
		end

		if keep then
			show(keep)
		elseif state.filter == 1 then
			 
			state.filter = 2
			filterBox:ChooseOptionID(2)
			refresh()
		end
	end

	search.OnSearch = function(_, text)
		state.query = text or ""
		refresh()
	end

	filterBox.OnSelect = function(_, _, data)
		state.filter = data or 1
		refresh()
	end

	save.DoClick = function()
		local v = state.selected
		if not v then return end

		C.Admin("svc_set", {
			id = f.Data.id,
			class = v.class,
			name = nameEntry:GetValue(),
			category = catEntry:GetValue(),
			jobs = jobsPick:Get(),
			grade = gradeBox.m_grade or 0,
			max = tonumber(maxEntry:GetValue()) or 0,
			skin = skinBox.m_skin or 0,
			bodygroups = (function()
				local out = {}
				for i, val in SortedPairs(chosenGroups) do out[#out + 1] = { i = i, v = val } end
				return out
			end)(),
			price = tonumber(priceEntry:GetValue()) or 0,
			ultra = ultraBox:GetChecked() == true,
		})
	end

	remove.DoClick = function()
		local v = state.selected
		if not v then return end

		MRP.Confirm("Retirer " .. v.label, "Il ne sera plus proposé par les PNJ de ce catalogue.",
			function() C.Admin("svc_remove", { id = f.Data.id, class = v.class }) end)
	end

	f.Refresh = refresh
end

function C.OpenServiceEditor(data)
	local f = C.SvcEditorWindow

	if IsValid(f) and f.Data and f.Data.id == data.id then
		f.Data = data
		f.Refresh()

		return
	end

	if IsValid(f) then f:Remove() end

	f = vgui.Create("MRPFrame")
	f:SetTitle("Catalogue - " .. tostring(data.title))
	f:SetSubtitle("Véhicules de service : métiers, grade, Ultra, plafond, livrée")
	f:SetResponsiveSize(0.88, 0.84, 1100, 660, 1720, 980)
	f.Data = data

	C.SvcEditorWindow = f

	buildEditor(f)
	f:Open()
	f.Refresh()
end

net.Receive("mrp_concession.SvcEditor", function()
	local data = MRP.Net.ReadTable(65000)
	if not istable(data) then return end

	C.OpenServiceEditor(data)
end)

