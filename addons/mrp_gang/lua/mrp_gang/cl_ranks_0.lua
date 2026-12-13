-- oink.industries
-- lua source: addons/mrp_gang/lua/mrp_gang/cl_ranks.lua

















local Pages = MRP_Gang.Pages

 
local function permNames(mask, order)
	if order == 0 then return { "Tous les droits" } end

	local out = {}

	for _, entry in ipairs(MRP_Gang.PermList) do
		if MRP_Gang.HasPerm(mask, entry.key) then out[#out + 1] = entry.label end
	end

	if #out == 0 then out[1] = "Aucun droit particulier" end

	return out
end

 
 
 

 
 
function MRP_Gang.RankEditor(rank)
	local frame = vgui.Create("MRPFrame")
	frame:SetTitle(rank and ("Rang « %s »"):format(rank.name) or "Nouveau rang")
	frame:SetSubtitle("Ce que ce rang permet de faire")
	frame:SetResponsiveSize(0.34, 0.56, 420, 400, 620, 720)
	frame:Open()

	 
	 
	local actions = vgui.Create("MRPRow", frame.Body)
	actions:Dock(BOTTOM)
	actions:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	actions:SetAlign("right")
	actions:SetGap(MRP.Space.XS)

	local scroll = vgui.Create("MRPScrollPanel", frame.Body)
	scroll:Dock(FILL)

	local column = vgui.Create("MRPColumn", scroll)
	column:Dock(TOP)
	column:SetGap(MRP.Space.SM)

	local name = column:Add("MRPTextEntry")
	name:SetPlaceholder("Nom du rang")
	name:SetValue(rank and rank.name or "")

	local isLeader = rank and rank.order == 0

	if isLeader then
		local help = column:Add("MRPLabel")
		help:SetRole("Small")
		help:SetWrap(true)
		help:SetAutoHeight(true)
		help:SetColor(MRP.Color.TextMuted)
		help:SetText("Le rang de chef porte tous les droits, et ne peut pas en " ..
			"perdre : il faut toujours quelqu'un capable de tout faire. Seul son " ..
			"nom et son salaire se changent.")
	end

	local boxes = {}
	local take, salary
	local mine = MRP_Gang.MyRank()

	if not isLeader then
		local title = column:Add("MRPSectionTitle")
		title:SetText("Droits")

		for _, entry in ipairs(MRP_Gang.PermList) do
			 
			 
			 
			if MRP_Gang.Can(entry.key) then
				local box = column:Add("MRPToggle")
				box:SetLabel(entry.label)
				box:SetDescription(entry.help)
				 
				if rank then
					box:SetChecked(MRP_Gang.HasPerm(rank.perms, entry.key), true)
				else
					box:SetChecked(entry.default == true, true)
				end

				boxes[entry.key] = box
			end
		end

		





		if boxes.VAULT_TAKE then
			local limitTitle = column:Add("MRPSectionTitle")
			limitTitle:SetText("Plafond de retrait")

			local help = column:Add("MRPLabel")
			help:SetRole("Small")
			help:SetWrap(true)
			help:SetAutoHeight(true)
			help:SetColor(MRP.Color.TextMuted)
			help:SetText("Par tranche de 24 heures glissantes, et par membre. " ..
				"Un plafond par retrait ne protégerait de rien : il suffirait " ..
				"de retirer dix fois.")

			take = column:Add("MRPTextEntry")
			take:SetNumeric(true)
			take:SetIcon("wallet")
			take:SetPlaceholder("Montant en dollars")
			take:SetValue(tostring(rank and rank.takeLimit
				or MRP_Gang.TakeDefault()))

			 
			 
			if mine and mine.order > 0 then
				local ceiling = column:Add("MRPLabel")
				ceiling:SetRole("Small")
				ceiling:SetWrap(true)
				ceiling:SetAutoHeight(true)
				ceiling:SetColor(MRP.Color.TextSoft)
				ceiling:SetText(("Votre propre plafond est de %s : un rang ne peut " ..
					"pas recevoir davantage."):format(MRP.Money(mine.takeLimit or 0)))
			end

			boxes.VAULT_TAKE.OnChange = function(_, checked)
				take:SetVisible(checked)
				limitTitle:SetVisible(checked)
				help:SetVisible(checked)
				column:InvalidateLayout()
			end

			local on = boxes.VAULT_TAKE:GetChecked()

			take:SetVisible(on)
			limitTitle:SetVisible(on)
			help:SetVisible(on)
		end
	end

	





	local imLeader = mine and mine.order == 0

	if not isLeader or imLeader then
		local salaryTitle = column:Add("MRPSectionTitle")
		salaryTitle:SetText("Salaire")

		local salaryHelp = column:Add("MRPLabel")
		salaryHelp:SetRole("Small")
		salaryHelp:SetWrap(true)
		salaryHelp:SetAutoHeight(true)
		salaryHelp:SetColor(MRP.Color.TextMuted)
		salaryHelp:SetText(("Pris au coffre toutes les %s, pour chaque membre connecté. 0 : aucun.")
			:format(MRP.FormatDuration(MRP_Gang.SalaryPeriod())))

		salary = column:Add("MRPTextEntry")
		salary:SetNumeric(true)
		salary:SetIcon("wallet")
		salary:SetPlaceholder("Montant en dollars")
		salary:SetValue(tostring(rank and MRP_Gang.RankSalary(rank)
			or MRP_Gang.SalaryDefault()))

		if mine and mine.order > 0 then
			local ceiling = column:Add("MRPLabel")
			ceiling:SetRole("Small")
			ceiling:SetWrap(true)
			ceiling:SetAutoHeight(true)
			ceiling:SetColor(MRP.Color.TextSoft)
			ceiling:SetText(("Votre propre salaire est de %s : un rang ne peut " ..
				"pas recevoir davantage."):format(MRP.Money(MRP_Gang.RankSalary(mine))))
		end
	end

	local cancel = actions:Add("MRPButton")
	cancel:SetVariant("ghost")
	cancel:SetLabel("Annuler")
	cancel:SizeToLabel()
	cancel.DoClick = function() frame:Close() end

	local save = actions:Add("MRPButton")
	save:SetLabel(rank and "Enregistrer" or "Créer")
	save:SetIcon("check")
	save:SizeToLabel()
	save.DoClick = function()
		local clean, err = MRP_Gang.CheckRankName(name:GetValue())

		if not clean then return MRP.Notify(err, "warning") end

		local mask = 0

		for key, box in pairs(boxes) do
			if box:GetChecked() then mask = bit.bor(mask, MRP_Gang.Perm[key]) end
		end

		MRP_Gang.Send("rank_save", {
			rank = rank and rank.id or 0,
			name = clean,
			perms = mask,
			take = take and math.max(0, math.floor(tonumber(take:GetValue()) or 0)) or 0,
			salary = salary and math.max(0, math.floor(tonumber(salary:GetValue()) or 0))
				or MRP_Gang.RankSalary(rank),
		})

		frame:Close()
	end
end

 
 
 

function Pages.ranks(parent, state)
	local scroll = vgui.Create("MRPScrollPanel", parent)
	scroll:Dock(FILL)

	local column = vgui.Create("MRPColumn", scroll)
	column:Dock(TOP)
	column:SetGap(MRP.Space.SM)

	local mine = MRP_Gang.MyRank()
	local myOrder = mine and mine.order or 9999
	local canEdit = MRP_Gang.Can("RANKS")

	for index, rank in ipairs(state.ranks) do
		local card = column:Add("MRPPanel")
		 
		 
		 
		card:SetVariant("surface")
		if rank.order == 0 then card:SetBackgroundColor(MRP.Color.SurfaceHover) end

		 
		 
		 
		local extra = (MRP_Gang.RankTakeLimit(rank) ~= 0 and 1 or 0)
			+ (MRP_Gang.RankSalary(rank) > 0 and 1 or 0)

		card:SetTall(MRP.S(78 + extra * 20))

		 
		 
		 
		local editable = canEdit and (rank.order > myOrder or rank.order == 0 and myOrder == 0)

		card.PaintOver = function(_, w, h)
			local pad = MRP.S(MRP.Space.SM)
			local textCol = MRP.Color.Text
			local softCol = MRP.Color.TextSoft

			if rank.order == 0 then
				MRP.Draw.Outline(0, 0, w, h, MRP.S(MRP.Radius.LG), MRP.S(MRP.Stroke.Thin), MRP.Color.Text)
			end

			draw.SimpleText(("%d."):format(index), MRP.Font.Small, pad, pad, softCol)
			draw.SimpleText(rank.name, MRP.Font.BodyStrong,
				pad + MRP.S(24), pad - MRP.S(2), textCol)
			draw.SimpleText(table.concat(permNames(rank.perms, rank.order), ", "),
				MRP.Font.Small, pad + MRP.S(24), pad + MRP.S(26), softCol)

			local limit = MRP_Gang.RankTakeLimit(rank)
			local y = pad + MRP.S(46)

			if limit ~= 0 then
				draw.SimpleText(limit < 0 and "Coffre : sans plafond"
					or ("Coffre : %s / 24 h"):format(MRP.Money(limit)),
					MRP.Font.Small, pad + MRP.S(24), y, softCol)
				y = y + MRP.S(20)
			end

			local pay = MRP_Gang.RankSalary(rank)

			if pay > 0 then
				draw.SimpleText(("Salaire : %s / %s"):format(MRP.Money(pay),
					MRP.FormatDuration(MRP_Gang.SalaryPeriod())),
					MRP.Font.Small, pad + MRP.S(24), y, MRP.Color.Money or softCol)
			end
		end

		local buttons = vgui.Create("MRPRow", card)
		buttons:SetGap(MRP.Space.XS)
		buttons:SetAlign("right")

		card.PerformLayout = function(_, w, h)
			local pad = MRP.S(MRP.Space.SM)

			buttons:SetSize(MRP.S(180), h - pad * 2)
			buttons:SetPos(w - MRP.S(180) - pad, pad)
		end

		if editable then
			local function iconButton(icon, tip, fn)
				local button = buttons:Add("MRPIconButton")
				button:SetIcon(icon)
				button:MRPTooltip(tip)
				button.DoClick = fn

				return button
			end

			if rank.order > 0 then
				iconButton("arrowup", "Monter", function()
					MRP_Gang.Send("rank_move", { rank = rank.id, up = true })
				end)

				iconButton("arrowdown", "Descendre", function()
					MRP_Gang.Send("rank_move", { rank = rank.id, up = false })
				end)
			end

			iconButton("edit", "Modifier", function() MRP_Gang.RankEditor(rank) end)

			if rank.order > 0 and #state.ranks > 2 then
				iconButton("trash", "Supprimer", function()
					MRP.Confirm("Supprimer le rang",
						("« %s » disparaîtra, et ceux qui le portaient repasseront " ..
							"au rang le plus bas.")
							:format(rank.name),
						function() MRP_Gang.Send("rank_del", { rank = rank.id }) end,
						{ variant = "danger", confirmLabel = "Supprimer" })
				end)
			end
		end
	end

	if not canEdit then
		local help = column:Add("MRPLabel")
		help:SetRole("Small")
		help:SetWrap(true)
		help:SetAutoHeight(true)
		help:SetColor(MRP.Color.TextMuted)
		help:SetText("Votre rang ne permet pas de modifier la hiérarchie.")

		return
	end

	local add = vgui.Create("MRPButton", parent)
	add:Dock(BOTTOM)
	add:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	add:SetLabel(("Créer un rang (%d / %d)"):format(#state.ranks, MRP_Gang.MaxRanks()))
	add:SetIcon("plus")
	add:SetVariant("outline")
	add.DoClick = function()
		if #state.ranks >= MRP_Gang.MaxRanks() then
			return MRP.Notify("Le nombre de rangs est atteint.", "warning")
		end

		MRP_Gang.RankEditor(nil)
	end
end

