-- oink.industries
-- lua source: addons/mrp_level/lua/mrp_level/cl_menu.lua





















MRP_Level = MRP_Level or {}

local CFG = MRP_Level.Config

 
 
 

local function header(parent)
	local card = vgui.Create("MRPPanel", parent)
	card:Dock(TOP)
	card:SetVariant("gradient")
	card:SetTall(MRP.S(132))
	card:SetPadding(MRP.Space.MD)
	card:DockMargin(0, 0, 0, MRP.S(MRP.Space.MD))

	 
	 
	 
	card.Paint = function(self, w, h)
		local level, into, need = MRP_Level.LevelAt(MRP_Level.MyXP())
		local _, tier = MRP_Level.TierOf(level)
		local maxed = level >= CFG.MaxLevel

		MRP.PaintSurface(self, 0, 0, w, h, "gradient", MRP.S(MRP.Radius.LG),
			MRP.Grad.Brand, 25)

		local pad = MRP.S(MRP.Space.MD)

		 
		 
		 
		 
		local soft = MRP.Alpha(MRP.Color.TextOnBrand, 205)

		draw.SimpleText("NIVEAU " .. level, MRP.Font.Display,
			pad, pad, MRP.Color.TextOnBrand)

		draw.SimpleText("Palier " .. tier, MRP.Font.Small,
			w - pad, pad + MRP.S(6), soft,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

		local text = maxed
			and "Progression terminée"
			or string.format("%s / %s XP, encore %s avant le niveau %d",
				MRP.Number(into), MRP.Number(need),
				MRP.Number(need - into), level + 1)

		draw.SimpleText(text, MRP.Font.Body, pad, h - pad,
			soft, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end

	local bar = vgui.Create("MRPProgress", card)
	bar:Dock(BOTTOM)
	bar:DockMargin(0, 0, 0, MRP.S(MRP.Space.LG))
	bar:SetFraction(MRP_Level.Fraction(MRP_Level.MyXP()))

	bar.Think = function(self)
		self:SetFraction(MRP_Level.Fraction(MRP_Level.MyXP()))
	end

	 
	 
	 
	bar.Paint = function(self, w, h)
		local barH = math.max(MRP.S(10), h)
		local r = barH / 2
		local shown = MRP.Motion(self, "fill", self.m_fraction or 0, self.m_speed or MRP.Speed.Base)

		MRP.Draw.RoundedBox(0, 0, w, barH, r, MRP.Alpha(MRP.Color.TextOnBrand, 50))

		if w * shown > 1 then
			MRP.Draw.RoundedBox(0, 0, math.max(barH, w * shown), barH, r, MRP.Color.TextOnBrand)
		end
	end

	return card
end

 
 
 

local function sources(parent)
	local total = 0

	for _, n in pairs(MRP_Level.My.earned or {}) do total = total + n end

	local title = vgui.Create("MRPSectionTitle", parent)
	title:Dock(TOP)
	title:SetText("D'où vient votre expérience")

	if total <= 0 then
		local empty = vgui.Create("MRPEmptyState", parent)
		empty:Dock(TOP)
		empty:SetTitle("Rien encore")
		empty:SetDescription("Jouez quelques minutes : la barre bouge toute seule.")

		return
	end

	 
	 
	local ordered = {}

	for source, n in pairs(MRP_Level.My.earned) do
		ordered[#ordered + 1] = { source = source, xp = n }
	end

	table.sort(ordered, function(a, b) return a.xp > b.xp end)

	for _, entry in ipairs(ordered) do
		local def = MRP_Level.Sources[entry.source] or MRP_Level.Sources.autre

		local row = vgui.Create("MRPListItem", parent)
		row:Dock(TOP)
		row:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))
		row:SetLabel(def.label)
		row:SetIcon(def.icon)
		row:SetMeta(string.format("%s XP - %d %%",
			MRP.Number(entry.xp), math.Round(entry.xp / total * 100)))
		row:SetCursor("arrow")
		row.DoClick = function() end
	end
end

 
 
 

local TIER_TEXT = {
	[1] = "Armes T0-T1, entités T1, deux-roues et citadine",
	[2] = "Armes T2, entités T2, utilitaire et berline, métiers spécialisés",
	[3] = "Armes T3, entités T3, sportive puis supercar, métiers d'organisation",
	[4] = "Armes T4, hypercar, métiers de direction, statut",
}

local function tiers(parent)
	local title = vgui.Create("MRPSectionTitle", parent)
	title:Dock(TOP)
	title:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	title:SetText("Ce que les niveaux ouvrent")

	local level = MRP_Level.My.level or 1

	for _, t in ipairs(MRP_Level.Tiers) do
		local reached = level >= t.from

		local row = vgui.Create("MRPListItem", parent)
		row:Dock(TOP)
		row:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))
		row:SetLabel(string.format("Niveau %d : palier %s", t.from, t.label))
		row:SetIcon(reached and "check" or "lock")
		row:SetMuted(not reached)
		row:SetMeta(reached and "Atteint" or
			MRP.Number(math.max(0, MRP_Level.CumTo(t.from) - MRP_Level.MyXP())) .. " XP")
		row:SetMetaColor(reached and MRP.Color.Success or nil)
		row:SetCursor("arrow")
		row.DoClick = function() end

		row:SetTooltip(TIER_TEXT[t.tier])
	end
end

 
 
 

local function ranking(parent)
	local top = MRP.Sync.Get(MRP_Level.SyncTop)

	if not istable(top) or #top == 0 then return end

	local title = vgui.Create("MRPSectionTitle", parent)
	title:Dock(TOP)
	title:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	title:SetText("Les dix plus avancés")

	 
	 
	local me = LocalPlayer():SteamID()

	if istable(MRP_Char) and isfunction(MRP_Char.GetId) then
		me = "p" .. tostring(MRP_Char.GetId(LocalPlayer()) or 0)
	end

	for rank, entry in ipairs(top) do
		local row = vgui.Create("MRPListItem", parent)
		row:Dock(TOP)
		row:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))
		row:SetLabel(string.format("%d. %s", rank,
			entry.nick ~= "" and entry.nick or "Joueur"))
		row:SetMeta("Niveau " .. tostring(entry.level))
		row:SetSelected(entry.sid == me)
		row:SetCursor("arrow")
		row.DoClick = function() end
	end
end

 
 
 

function MRP_Level.OpenMenu()
	if IsValid(MRP_Level.Menu) then
		MRP_Level.Menu:Close()
		MRP_Level.Menu = nil

		return
	end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Progression")
	f:SetSubtitle("Votre niveau, ce qui le fait monter, et ce qu'il ouvre")
	f:SetIcon("star")
	f:SetResponsiveSize(0.42, 0.68, 520, 420, 820, 860)
	f:Open()

	MRP_Level.Menu = f

	header(f.Body)

	local scroll = vgui.Create("MRPScrollPanel", f.Body)
	scroll:Dock(FILL)

	sources(scroll)
	tiers(scroll)
	ranking(scroll)
	 
	 
	 
	 
end

