-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_interact.lua














































MRP = MRP or {}
MRP.Interact = MRP.Interact or {}

local I = MRP.Interact

local MAX_DIST = 200
local REFRESH = 0.25    

local function enabledOf(act, ent)
	if not act.enabled then return true end
	return act.enabled(ent) ~= false
end

local function whyOf(act, ent)
	if not act.why then return nil end
	local w = act.why(ent)
	return isstring(w) and w ~= "" and w or nil
end

 
local function shownActions(def, ent)
	local out = {}
	for _, act in ipairs(def.actions or {}) do
		if not act.visible or act.visible(ent) ~= false then out[#out + 1] = act end
	end
	return out
end

local function visibleTabs(def, ent)
	local out = {}
	for _, t in ipairs(def.tabs or {}) do
		if not t.visible or t.visible(ent) ~= false then out[#out + 1] = t end
	end
	return out
end

 
function I.Current()
	return IsValid(I.Panel) and I.Panel or nil
end

function I.Close()
	if IsValid(I.Panel) then I.Panel:Close() end
end

 
 
 

 
 
local function signature(def, ent)
	local parts = {}
	for i, act in ipairs(shownActions(def, ent)) do
		parts[i] = (act.label or "") .. (enabledOf(act, ent) and "1" or "0") .. (whyOf(act, ent) or "")
	end
	return table.concat(parts, "|")
end

local function trigger(frame, def, act, ent)
	if not enabledOf(act, ent) then
		MRP.Play("Warning")
		local why = whyOf(act, ent)
		if why then MRP.Notify(why, "warning", 3) end
		return
	end

	if act.keepOpen then
		if act.onUse then act.onUse(ent, act) end
		return
	end

	frame:Close()
	timer.Simple(0, function()
		if act.onUse and (not def.ent or IsValid(ent)) then act.onUse(ent, act) end
	end)
end

local function buildActions(parent, frame, def, ent)
	parent:Clear()

	local list = shownActions(def, ent)

	if #list == 0 then
		local empty = parent:Add("MRPEmptyState")
		empty:Dock(FILL)
		empty:SetIcon("info")
		empty:SetTitle("Rien à faire ici pour l'instant")
		return
	end

	 
	 
	local primary
	for i, act in ipairs(list) do
		if enabledOf(act, ent) then primary = i break end
	end

	for i, act in ipairs(list) do
		local on = enabledOf(act, ent)

		local b = parent:Add("MRPButton")
		b:Dock(TOP)
		b:DockMargin(0, i > 1 and MRP.S(MRP.Space.XS) or 0, 0, 0)
		b:SetButtonSize("md")
		b:SetLabel(act.label or "")
		if act.icon then b:SetIcon(act.icon) end
		b:SetVariant(i == primary and (act.tone == "danger" and "danger" or "primary")
			or (act.tone == "danger" and "outline" or "secondary"))
		b:SetEnabled(on)
		b.DoClick = function() trigger(frame, def, act, ent) end

		local why = not on and whyOf(act, ent)
		if why then
			local l = parent:Add("MRPLabel")
			l:Dock(TOP)
			l:DockMargin(MRP.S(MRP.Space.SM), MRP.S(2), 0, 0)
			l:SetRole("Caption")
			l:SetColor(MRP.Color.TextMuted)
			l:SetWrap(true)
			l:SetText(why)
		end
	end
end

 
local function actionsTall(def, ent)
	local list = shownActions(def, ent)
	local n = #list
	if n == 0 then return MRP.S(140) end

	local btn = MRP.S(54)
	local h = n * btn + (n - 1) * MRP.S(MRP.Space.XS)
	for _, act in ipairs(list) do
		if not enabledOf(act, ent) and whyOf(act, ent) then h = h + MRP.LineHeight("Caption") * 2 end
	end
	return h
end

 
 
 

 
 
 
 
 
function I.Build(parent, def, host)
	local ent = def.ent
	local tabs = visibleTabs(def, ent)
	local hasActions = #shownActions(def, ent) > 0
	local view = { tabs = #tabs > 0 }
	local sig = signature(def, ent)

	if #tabs == 0 then
		local body = parent:Add("Panel")
		body:Dock(FILL)
		view.actions = body
		buildActions(body, host, def, ent)
	else
		local nav = parent:Add("MRPTabs")
		nav:SetVertical(true)
		nav:Dock(LEFT)
		nav:SetWide(MRP.S(220))
		nav:DockMargin(0, 0, MRP.S(MRP.Space.LG), 0)

		local content = parent:Add("Panel")
		content:Dock(FILL)

		local pages = {}

		local function show(id)
			for k, p in pairs(pages) do p:SetVisible(k == id) end
			if pages[id] then
				local t = pages[id].mrpTab
				if t and t.onShow then pcall(t.onShow, pages[id], ent, host) end
				return
			end

			local page = content:Add("Panel")
			page:Dock(FILL)
			pages[id] = page

			if id == "_actions" then
				view.actions = page
				buildActions(page, host, def, ent)
				return
			end

			for _, t in ipairs(tabs) do
				if t.id == id and t.build then
					page.mrpTab = t
					local ok, err = pcall(t.build, page, ent, host)
					if not ok then ErrorNoHaltWithStack("[MRP.Interact] onglet " .. tostring(id) .. " : " .. tostring(err)) end
				end
			end
		end

		if hasActions then nav:AddTab("_actions", def.actionsLabel or "Actions", def.actionsIcon or "play") end
		for _, t in ipairs(tabs) do nav:AddTab(t.id, t.label or t.id, t.icon or "menu") end

		nav.OnTabChanged = function(_, id) show(id) end
		if def.memory then nav:SetMemory("interact." .. def.memory) end

		local first = (def.memory and nav:GetMemory()) or (hasActions and "_actions") or tabs[1].id
		nav:SetActiveTab(first, true)
		show(nav:GetActiveTab() or first)
		view.show = show
	end

	function view.refresh()
		if def.update then pcall(def.update, def, ent) end
		local s = signature(def, ent)
		if s ~= sig and IsValid(view.actions) then
			sig = s
			buildActions(view.actions, host, def, ent)
		end
	end

	return view
end

 
 
 

 
 
 
function I.Open(def)
	I.Close()

	local ent = def.ent
	local tabs = visibleTabs(def, ent)

	local f = vgui.Create("MRPFrame")
	f:SetTitle(def.title or "Interaction")
	if def.subtitle and def.subtitle ~= "" then f:SetSubtitle(def.subtitle) end
	if def.icon then f:SetIcon(def.icon) end
	f:SetVeil(false)

	I.Panel = f
	f.mrpInteract = def

	if #tabs == 0 then
		local w = MRP.S(def.width or 460)
		local h = f:HeaderHeight() + actionsTall(def, ent) + MRP.S(MRP.Space.XL) * 2
		f:SetSize(w, math.min(h, ScrH() * 0.8))
	else
		f:SetSize(MRP.WindowSize(0.5, 0.62, 720, 460, 980, 760))
	end

	local view = I.Build(f.Body, def, f)
	f:Open()

	local opened = RealTime()
	local nextRefresh = 0
	local maxDist = def.maxDist or MAX_DIST
	local baseThink = f.Think

	f.Think = function(self)
		if baseThink then baseThink(self) end
		if self.m_closing then return end

		local lp = LocalPlayer()
		if not IsValid(lp) or not lp:Alive() then return self:Close() end

		if ent ~= nil then
			if not IsValid(ent) then return self:Close() end
			local pos = ent.NearestPoint and ent:NearestPoint(lp:EyePos()) or ent:GetPos()
			if lp:EyePos():DistToSqr(pos) > maxDist * maxDist then return self:Close() end
		end

		local now = RealTime()
		if now < nextRefresh then return end
		nextRefresh = now + REFRESH
		view.refresh()
	end

	 
	local baseKey = f.OnKeyCodePressed
	f.OnKeyCodePressed = function(self, key)
		local use = input.LookupBinding("+use")
		if use and RealTime() - opened > 0.2 and input.GetKeyCode(use) == key then
			return self:Close()
		end
		if baseKey then return baseKey(self, key) end
	end

	return f
end

 
 
 
 
function I.FromPlate(ent, opts)
	if not IsValid(ent) then return end

	local def = {
		ent = ent,
		title = opts.interactTitle or opts.title,
		subtitle = opts.interactSubtitle or opts.subtitle,
		icon = opts.icon,
		tabs = opts.tabs,
		maxDist = opts.interactDist,
		memory = opts.memory,
		width = opts.interactWidth,
		actionsLabel = opts.actionsLabel,
	}

	 
	 
	def.actions = opts.actions
	def.update = function(d, e)
		if opts.update then opts.update(opts, e) end
		d.actions = opts.actions
		d.title = opts.interactTitle or opts.title
	end

	MRP.Play("Click")
	return I.Open(def)
end

