-- oink.industries
-- lua source: addons/mrp_quests/lua/mrp_quests/cl_menu.lua

















MRP_Quests = MRP_Quests or {}

 
 
 
 
MRP_Quests.UI = MRP_Quests.UI or {}

local frame

 
 
 

local CARD_H = 86






local function rarityColor(rarity)
	if rarity == "legend" then return MRP.Color.Rarity[5] end
	if rarity == "epic" then return MRP.Color.Rarity[4] end
	if rarity == "rare" then return MRP.Color.Rarity[3] end

	return nil
end

local STEP_H = 22
local OBJ_H = 19

 
local function stepsHeight(view)
	if not view.steps then return 0 end

	 
	 
	if view.steps == 1 and #view.objectives <= 1 then return 0 end

	local h = MRP.S(10) + MRP.S(STEP_H) * view.steps

	if not view.done then h = h + MRP.S(OBJ_H) * #view.objectives end

	return h
end

 
 
local function paintSteps(view, x, y, w)
	local def = view.def

	for index, step in ipairs(def.steps) do
		local passed = view.done or index < view.step
		local current = not view.done and index == view.step
		local tone = passed and MRP.Color.Success or (current and MRP.Color.Text or MRP.Color.TextMuted)
		local dot = MRP.S(8)

		if passed then
			MRP.Icon("check", x, y + MRP.S(3), MRP.S(12), MRP.Color.Success)
		else
			MRP.Draw.RoundedBox(x + MRP.S(2), y + MRP.S(5), dot, dot, dot * 0.5,
				current and MRP.Color.Text or MRP.Color.ControlBg)
		end

		local label = step.label or (step.objectives[1] and step.objectives[1].label) or ("Étape " .. index)

		draw.SimpleText(MRP.Truncate(("%d. %s"):format(index, label), current and MRP.Font.SmallStrong or MRP.Font.Small, w - MRP.S(24)),
			current and MRP.Font.SmallStrong or MRP.Font.Small, x + MRP.S(20), y, tone, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		y = y + MRP.S(STEP_H)

		if current then
			for _, o in ipairs(view.objectives) do
				local counter = MRP_Quests.ObjCounter(o)
				local cw = MRP.TextWidth(counter, MRP.Font.Micro) + MRP.S(8)
				local text = o.label or ""

				if o.ctx then text = text .. " - " .. o.ctx end

				draw.SimpleText(MRP.Truncate(text, MRP.Font.Micro, w - MRP.S(36) - cw), MRP.Font.Micro,
					x + MRP.S(32), y, o.done and MRP.Color.Success or MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

				draw.SimpleText(counter, MRP.Font.Micro, x + w, y,
					o.done and MRP.Color.Success or MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

				y = y + MRP.S(OBJ_H)
			end
		end
	end
end

local function buildCard(parent, view)
	local def = view.def
	local title, descr = MRP_Quests.Title(def)
	local secret = def.hidden and not MRP_Quests.Me.reveal[tostring(def.id)]
	local extraH = stepsHeight(view)
	local pinnable = def.kind ~= "achievement" and not view.done

	 
	if (not descr or descr == "") and def.text and not secret and extraH == 0 then descr = def.text end

	local card = parent:Add("MRPPanel")
	card:SetTall(MRP.S(CARD_H) + extraH)
	card:SetVariant(view.done and "outline" or "surface")

	if descr and descr ~= "" then card:MRPTooltip(descr) end

	 
	local pinSize = MRP.S(16)

	local function pinRect(w)
		return w - MRP.S(14) - pinSize, MRP.S(CARD_H) - MRP.S(24)
	end

	if pinnable then
		card:SetCursor("hand")

		card.OnMousePressed = function(self, code)
			if code ~= MOUSE_LEFT then return end

			local px, py = pinRect(self:GetWide())
			local mx, my = self:CursorPos()

			if mx >= px - MRP.S(6) and mx <= px + pinSize + MRP.S(6)
				and my >= py - MRP.S(6) and my <= py + pinSize + MRP.S(6) then
				MRP_Quests.SetPinned(def.id, not MRP_Quests.IsPinned(def.id))
				MRP.Play("Click")
			end
		end
	end

	card.Paint = function(self, w, h)
		local pad = MRP.S(14)

		local fullH = h

		h = MRP.S(CARD_H)

		MRP.PaintSurface(self, 0, 0, w, fullH, view.done and "outline" or "surface", MRP.S(MRP.Radius.MD))

		local tint = rarityColor(def.rarity)

		 
		 
		if tint then
			MRP.Draw.RoundedBox(0, MRP.S(10), MRP.S(3), h - MRP.S(20), MRP.S(MRP.Radius.XS), tint)
		end

		 
		local box = MRP.S(38)
		local bx, by = pad, (h - box) * 0.5

		 
		if view.done then
			MRP.Draw.RoundedBox(bx, by, box, box, MRP.S(MRP.Radius.MD), MRP.Alpha(MRP.Color.Success, 40))
			MRP.Icon("check", bx + box * 0.5 - MRP.S(8), by + box * 0.5 - MRP.S(8),
				MRP.S(16), MRP.Color.Success)
		else
			MRP.Draw.RoundedBox(bx, by, box, box, MRP.S(MRP.Radius.MD), MRP.Color.ControlBg)
			MRP.Icon(secret and "lock" or def.icon, bx + box * 0.5 - MRP.S(8),
				by + box * 0.5 - MRP.S(8), MRP.S(16), MRP.Color.TextMuted)
		end

		 
		local tx = bx + box + MRP.S(12)
		local right = w - pad
		local counterW = MRP.S(96)
		local textW = right - tx - counterW - MRP.S(10)

		draw.SimpleText(MRP.Truncate(title, MRP.Font.BodyStrong, textW),
			MRP.Font.BodyStrong, tx, MRP.S(16), MRP.Color.Text,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		if descr and descr ~= "" then
			draw.SimpleText(MRP.Truncate(descr, MRP.Font.Small, textW),
				MRP.Font.Small, tx, MRP.S(38), MRP.Color.TextMuted,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end

		 
		local barY = h - MRP.S(22)
		local barW = textW
		local barH = MRP.S(5)
		local frac = MRP.Motion(self, "frac", view.frac, MRP.Speed.Base)

		MRP.Draw.RoundedBox(tx, barY, barW, barH, barH * 0.5, MRP.Color.ControlBg)

		 
		if frac > 0 then
			MRP.Draw.RoundedBox(tx, barY, math.max(barH, barW * frac), barH, barH * 0.5,
				view.done and MRP.Color.Success or MRP.Color.Text)
		end

		 
		local counter = view.steps and (view.done and "Terminée"
			or (view.steps > 1 and ("Étape %d/%d"):format(view.step, view.steps))
			or MRP_Quests.ObjCounter(MRP_Quests.NextObjective(view)))
			or MRP_Quests.Counter(def, view.count, view.goal)

		draw.SimpleText(counter, MRP.Font.SmallStrong, right, MRP.S(18),
			view.done and MRP.Color.Success or MRP.Color.Text,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

		local reward = MRP_Quests.Reward(def, view.tier)
		local gain = reward and MRP_Quests.RewardText(reward, nil, true) or ""

		if gain ~= "" then
			draw.SimpleText(gain, MRP.Font.Micro, right, MRP.S(40),
				MRP.Color.TextSoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
		end

		if pinnable then
			local px, py = pinRect(w)
			local on = MRP_Quests.IsPinned(def.id)

			MRP.Icon("pin", px, py, pinSize, on and MRP.Color.Text or MRP.Color.TextMuted)
		end

		if extraH > 0 then
			paintSteps(view, MRP.S(66), MRP.S(CARD_H) - MRP.S(4), w - MRP.S(66) - pad)
		end

		 
		 
		if def.tiers and #def.tiers > 1 then
			local dot = MRP.S(5)
			local gap = MRP.S(4)
			local total = #def.tiers * dot + (#def.tiers - 1) * gap
			local dx = right - total

			for index = 1, #def.tiers do
				local filled = index <= view.tier

				MRP.Draw.RoundedBox(dx, h - MRP.S(22), dot, dot, dot * 0.5,
					filled and MRP.Color.Success or MRP.Color.ControlBg)

				dx = dx + dot + gap
			end
		end
	end

	return card
end

 
 
 

 
 
 
 
 
 
 
function MRP_Quests.UI.Page(page, kind)
	page:GetCanvas():Clear()

	local views = MRP_Quests.List(kind)

	if #views == 0 then
		local empty = page:Add("MRPEmptyState")
		empty:SetIcon(MRP_Quests.Kinds[kind].icon)
		empty:SetTitle(kind == "achievement" and "Aucun succès pour l'instant"
			or (kind == "gang" and "Aucune quête d'organisation" or "Aucune quête en cours"))
		empty:SetDescription(kind == "achievement"
			and "Ils apparaîtront ici dès qu'il y en aura à décrocher."
			or (kind == "gang" and "Elles se font à plusieurs, pour le coffre : rejoignez une organisation pour les voir."
				or "De nouvelles quêtes sont tirées à chaque réinitialisation."))

		return
	end

	local cards = {}

	for _, view in ipairs(views) do
		cards[#cards + 1] = buildCard(page, view)
	end

	MRP.StaggerIn(cards, 0.025)
end

 
 
 

 
 
 
 
 
 
 
function MRP_Quests.UI.Header(parent)
	local head = vgui.Create("MRPPanel", parent)
	head:Dock(TOP)
	head:DockMargin(0, 0, 0, MRP.S(12))
	head:SetTall(MRP.S(64))
	head:SetVariant("elevated")

	 
	 
	head.Paint = function(self, w, h)
		MRP.PaintSurface(self, 0, 0, w, h, "elevated", MRP.S(MRP.Radius.MD))

		local pad = MRP.S(16)
		local me = MRP_Quests.Me

		 
		MRP.Icon("sparkle", pad, h * 0.5 - MRP.S(11), MRP.S(22),
			me.streak > 0 and MRP.Color.Accent or MRP.Color.TextMuted)

		local sx = pad + MRP.S(32)

		draw.SimpleText(("Série de %d jour%s"):format(me.streak, me.streak > 1 and "s" or ""),
			MRP.Font.BodyStrong, sx, MRP.S(14), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		local sub = me.mult > 1
			and ("Récompenses ×%.1f, meilleure série : %d"):format(me.mult, me.best)
			or "Terminez vos journalières pour la faire monter"

		 
		 
		for _, b in ipairs(me.boosts or {}) do
			local left = math.max(0, (b.left or 0) - (RealTime() - me.at))

			if left > 0 then
				sub = sub .. (", +%d %% %s (%s)"):format(b.pct, b.kind == "salary" and "de salaire" or "d'XP",
					MRP_Quests.Countdown(left))
			end
		end

		draw.SimpleText(sub, MRP.Font.Small, sx, MRP.S(36),
			MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		 
		local left = MRP_Quests.Left("daily")

		draw.SimpleText("RÉINITIALISATION", MRP.Font.Micro, w - pad, MRP.S(14),
			MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

		draw.SimpleText(MRP_Quests.Countdown(left), MRP.Font.Title, w - pad, MRP.S(30),
			MRP.Color.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
	end

	 
	local titleBtn = vgui.Create("MRPButton", head)
	titleBtn:SetVariant("ghost")
	titleBtn:SetButtonSize("sm")
	titleBtn:SetIcon("star")

	local function relabel()
		local me = MRP_Quests.Me

		titleBtn:SetVisible(#(me.titles or {}) > 0)
		titleBtn:SetLabel(me.title and ("Titre : " .. me.title) or "Choisir un titre")
		titleBtn:SizeToLabel()
		head:InvalidateLayout()
	end

	relabel()

	titleBtn.Think = function(self)
		if self.lastTitle ~= MRP_Quests.Me.title or self.lastCount ~= #(MRP_Quests.Me.titles or {}) then
			self.lastTitle, self.lastCount = MRP_Quests.Me.title, #(MRP_Quests.Me.titles or {})
			relabel()
		end
	end

	 
	 
	local hudBtn = vgui.Create("MRPButton", head)
	hudBtn:SetVariant("ghost")
	hudBtn:SetButtonSize("sm")
	hudBtn:SetIcon("eye")

	hudBtn.Think = function(self)
		local hidden = MRP_Quests.HUDHidden and MRP_Quests.HUDHidden() or false

		if self.lastHidden ~= hidden then
			self.lastHidden = hidden
			self:SetLabel(hidden and "Afficher le suivi" or "Masquer le suivi")
			self:SizeToLabel()
			head:InvalidateLayout()
		end
	end

	hudBtn.DoClick = function()
		if MRP_Quests.ToggleHUD then MRP_Quests.ToggleHUD() end
	end

	head.PerformLayout = function(self, w, h)
		local gap = MRP.S(8)
		local shown = titleBtn:IsVisible()
		local total = hudBtn:GetWide() + (shown and titleBtn:GetWide() + gap or 0)
		local x = w * 0.5 - total * 0.5

		if shown then
			titleBtn:SetPos(x, (h - titleBtn:GetTall()) * 0.5)
			x = x + titleBtn:GetWide() + gap
		end

		hudBtn:SetPos(x, (h - hudBtn:GetTall()) * 0.5)
	end

	titleBtn.DoClick = function()
		local titles = table.Copy(MRP_Quests.Me.titles or {})

		table.sort(titles)

		local choices = { { label = "Aucun titre", icon = "close" } }

		for _, t in ipairs(titles) do choices[#choices + 1] = { label = t, icon = "star" } end

		MRP.Choose("Titre affiché", choices, function(index)
			MRP_Quests.Wear(index == 1 and "" or titles[index - 1])
		end)
	end

	return head
end

 
 
 

local function refresh()
	if not IsValid(frame) or not IsValid(frame.Content) then return end

	MRP_Quests.UI.Page(frame.Content, frame.Tabs:GetActiveTab())
end

 
 
 
 
 
 
 
function MRP_Quests.Open()
	if MRP_F4 and MRP_F4.Open then
		return MRP_F4.Open("quests")
	end

	return MRP_Quests.OpenWindow()
end

 
function MRP_Quests.OpenWindow()
	if IsValid(frame) then
		frame:Close()

		return
	end

	MRP_Quests.Ask()

	frame = vgui.Create("MRPFrame")
	frame:SetTitle("Quêtes et succès")
	frame:SetSubtitle("Ce qu'il y a à faire aujourd'hui, et ce qui reste à décrocher")
	frame:SetIcon("star")
	frame:SetResponsiveSize(0.52, 0.74, 700, 540, 1060, 900)
	frame:Open()

	MRP_Quests.UI.Header(frame.Body)

	frame.Tabs = vgui.Create("MRPTabs", frame.Body)
	frame.Tabs:Dock(TOP)

	local tabs = {}

	for _, kind in ipairs(MRP_Quests.KindOrder) do
		local info = MRP_Quests.Kinds[kind]

		tabs[kind] = frame.Tabs:AddTab(kind, info.plural, info.icon)
	end

	 
	 
	 
	 
	frame.Tabs.Think = function()
		for kind, tab in pairs(tabs) do
			local done, total = MRP_Quests.Tally(kind)

			tab.label = total > 0
				and ("%s  %d/%d"):format(MRP_Quests.Kinds[kind].plural, done, total)
				or MRP_Quests.Kinds[kind].plural
		end
	end

	frame.Content = vgui.Create("MRPScrollPanel", frame.Body)
	frame.Content:Dock(FILL)
	frame.Content:SetItemSpacing(MRP.Space.XS)

	frame.Tabs.OnTabChanged = refresh

	refresh()
end

concommand.Add("mrp_quests", MRP_Quests.Open, nil, "Ouvre le menu des quêtes et des succès")

net.Receive("mrp_quests.Open", function() MRP_Quests.Open() end)

 
 
hook.Add("MRP_Quests.StateChanged", "MRP_Quests.Menu", refresh)
hook.Add("MRP_Quests.CatalogChanged", "MRP_Quests.Menu", refresh)

