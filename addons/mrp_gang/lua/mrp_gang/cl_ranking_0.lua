-- oink.industries
-- lua source: addons/mrp_gang/lua/mrp_gang/cl_ranking.lua









local Pages = MRP_Gang.Pages

MRP_Gang.RankingData = MRP_Gang.RankingData or nil
MRP_Gang.RankingView = MRP_Gang.RankingView or "current"

local asked = 0

net.Receive("mrp_gang.Ranking", function()
	local data = MRP.Net.ReadTable(60000)

	if not istable(data) then return end

	data.stamp = CurTime()
	MRP_Gang.RankingData = data

	 
	if MRP_Gang.Notify then MRP_Gang.Notify() end
end)

local function ask()
	if CurTime() - asked < 10 then return end

	asked = CurTime()
	MRP_Gang.Send("ranking")
end

 
local function held(seconds)
	seconds = tonumber(seconds) or 0

	if seconds >= 3600 then return ("%d h"):format(math.floor(seconds / 3600)) end

	return ("%d min"):format(math.floor(seconds / 60))
end

local function points(n)
	n = tonumber(n) or 0

	return n == 1 and "1 pt" or (string.Comma(n) .. " pts")
end

local VIEWS = {
	{ id = "current",   label = "Saison" },
	{ id = "all",       label = "Depuis toujours" },
	{ id = "champions", label = "Palmarès" },
}

function Pages.ranking(parent, state)
	ask()

	local data = MRP_Gang.RankingData

	local scroll = vgui.Create("MRPScrollPanel", parent)
	scroll:Dock(FILL)

	local column = vgui.Create("MRPColumn", scroll)
	column:Dock(TOP)
	column:SetGap(MRP.Space.SM)

	if not data then
		local empty = column:Add("MRPEmptyState")
		empty:SetIcon("star")
		empty:SetTitle("Classement en chargement")
		empty:SetDescription("Les chiffres arrivent du serveur.")

		return
	end

	 
	local switch = column:Add("MRPRow")
	switch:SetTall(MRP.S(40))
	switch:SetGap(MRP.Space.XS)

	for _, view in ipairs(VIEWS) do
		local b = switch:Add("MRPButton")
		b:SetVariant(MRP_Gang.RankingView == view.id and "secondary" or "ghost")
		b:SetButtonSize("sm")
		b:SetLabel(view.id == "current" and ("Saison %d"):format(data.season or 1) or view.label)
		b:SizeToLabel(MRP.Space.MD)
		b.DoClick = function()
			MRP_Gang.RankingView = view.id

			if MRP_Gang.Notify then MRP_Gang.Notify() end
		end
	end

	local view = MRP_Gang.RankingView

	if view == "champions" then
		local list = data.champions or {}

		if #list == 0 then
			local empty = column:Add("MRPEmptyState")
			empty:SetIcon("star")
			empty:SetTitle("Aucune saison terminée")
			empty:SetDescription("Le premier champion sera inscrit ici à la fin de la saison en cours.")
		end

		for _, champ in ipairs(list) do
			local item = column:Add("MRPListItem")
			item:SetTall(MRP.S(58))
			item:SetIcon("star")
			item:SetLabel(("Saison %d  -  [%s] %s"):format(champ.season, champ.tag, champ.name))
			item:SetMeta(points(champ.points))
			item:SetMetaColor(MRP_Gang.Color(champ.color))
			item:SetCursor("arrow")
		end

		return
	end

	local board = view == "all" and data.all or data.current or {}
	local mine = board.mine

	 
	local head = column:Add("MRPPanel")
	head:SetVariant("surface")
	head:SetTall(MRP.S(96))
	head.PaintOver = function(_, w, h)
		local pad = MRP.S(MRP.Space.SM)

		draw.SimpleText(MRP.Upper(view == "all" and "Votre place depuis toujours"
			or ("Votre place, saison %d"):format(data.season or 1)), MRP.Font.Caption,
			pad, pad, MRP.Color.TextSoft)

		draw.SimpleText(mine and ("%de sur %d"):format(mine.place, board.count or 0) or "Pas encore classée",
			MRP.Font.H3, pad, pad + MRP.S(20), MRP.Color.Text)

		if mine then
			draw.SimpleText(points(mine.points), MRP.Font.H3, w - pad, pad + MRP.S(20),
				MRP.Color.Text, TEXT_ALIGN_RIGHT)
			draw.SimpleText(("%s de territoire  -  %d prise(s)  -  %d défense(s)  -  %d guerre(s)")
				:format(held(mine.hold), (mine.take_gang or 0) + (mine.take_free or 0),
					mine.defense or 0, mine.war or 0),
				MRP.Font.Small, pad, h - pad - MRP.S(16), MRP.Color.TextMuted)
		end

		if view ~= "all" and data.seasonLeft then
			local left = math.max(0, data.seasonLeft - (CurTime() - (data.stamp or CurTime())))

			draw.SimpleText(("Fin dans %s"):format(MRP.FormatDuration(left)), MRP.Font.Small,
				w - pad, h - pad - MRP.S(16), MRP.Color.TextMuted, TEXT_ALIGN_RIGHT)
		end
	end

	if #(board.top or {}) == 0 then
		local empty = column:Add("MRPEmptyState")
		empty:SetIcon("pin")
		empty:SetTitle("Personne n'a encore marqué")
		empty:SetDescription("Tenez un territoire : chaque heure compte.")
	end

	for _, entry in ipairs(board.top or {}) do
		local item = column:Add("MRPListItem")
		item:SetTall(MRP.S(58))
		item:SetIcon(entry.place == 1 and "star" or "shield")
		item:SetLabel(("%d.  [%s] %s"):format(entry.place, entry.tag, entry.name))
		item:SetMeta(points(entry.points))
		item:SetMetaColor(entry.id == state.id and MRP.Color.Success or MRP_Gang.Color(entry.color))
		item:SetSelected(entry.id == state.id)
		item:SetCursor("arrow")
	end

	local w = data.weights or {}
	local prizes = data.prizes or {}

	local help = column:Add("MRPLabel")
	help:SetRole("Small")
	help:SetWrap(true)
	help:SetAutoHeight(true)
	help:SetColor(MRP.Color.TextMuted)
	help:SetText(("Chaque heure où vous tenez un territoire rapporte %s, connecté ou non. " ..
		"Une zone prise à une organisation : %s, une zone libre : %s, une prise repoussée : %s, " ..
		"une guerre gagnée : %s. Le classement repart de zéro à chaque saison du passe ; " ..
		"les trois premières reçoivent au coffre %s, %s et %s.")
		:format(points(w.hold), points(w.take), points(w.take_free), points(w.defense),
			points(w.war), MRP.Money(prizes[1] or 0), MRP.Money(prizes[2] or 0),
			MRP.Money(prizes[3] or 0)))
end

