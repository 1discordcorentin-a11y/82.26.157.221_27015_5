-- oink.industries
-- lua source: addons/mrp_gang/lua/mrp_gang/cl_pages.lua














MRP_Gang.Pages = MRP_Gang.Pages or {}

local Pages = MRP_Gang.Pages

 
 
 

 
 
 
 
 
 
local DISSOLVE_WAIT = 5

local function disbandLosses(state)
	local lines = {}
	local others = math.max(0, #(state.members or {}) - 1)

	if others > 0 then
		lines[#lines + 1] = others == 1 and "1 membre perd sa place."
			or ("%d membres perdent leur place."):format(others)
	end

	if (state.vault or 0) > 0 then
		lines[#lines + 1] = ("Le coffre (%s) vous revient."):format(DarkRP.formatMoney(state.vault))
	end

	local zones = 0

	for _, zone in ipairs(MRP_Gang.ZoneList or {}) do
		if zone.owner == state.id then zones = zones + 1 end
	end

	if zones > 0 then
		lines[#lines + 1] = zones == 1 and "Son territoire est abandonné."
			or ("Ses %d territoires sont abandonnés."):format(zones)
	end

	local pacts = 0

	for _, pact in ipairs(MRP_Gang.Pacts and MRP_Gang.Pacts() or {}) do
		if pact.a == state.id or pact.b == state.id then pacts = pacts + 1 end
	end

	if pacts > 0 then
		lines[#lines + 1] = pacts == 1 and "Son alliance ou sa guerre prend fin."
			or ("Ses %d alliances et guerres prennent fin."):format(pacts)
	end

	lines[#lines + 1] = "Ses rangs et son journal sont effacés."
	lines[#lines + 1] = "Ce qu'a coûté sa fondation n'est pas rendu."

	if MRP_Gang.MaxGangs and MRP_Gang.MaxGangs() > 0 then
		lines[#lines + 1] = "Sa place revient à la première organisation qui sera fondée."
	end

	return lines
end

local function disbandDialog(state)
	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Dissoudre l'organisation")
	frame:SetSubtitle("Ce geste est définitif.")
	frame:SetBodyPadding(MRP.Space.LG)
	frame:SetDraggable(false)
	frame:SetSize(MRP.S(460), MRP.S(200))

	local labels = {}

	local function label(text, role, color, gap)
		local l = vgui.Create("MRPLabel", frame.Body)
		l:Dock(TOP)
		l:SetRole(role)
		l:SetColor(color)
		l:SetWrap(true)
		l:SetText(text)
		l:DockMargin(0, 0, 0, MRP.S(gap or MRP.Space.XS))
		labels[#labels + 1] = l

		return l
	end

	label(("« %s » disparaîtra pour de bon."):format(state.name), "Body", MRP.Color.Text, MRP.Space.SM)

	for _, line in ipairs(disbandLosses(state)) do
		label(line, "Small", MRP.Color.TextSoft)
	end

	label(("Pour confirmer, recopiez son nom : %s"):format(state.name), "Small", MRP.Color.TextMuted)
		:DockMargin(0, MRP.S(MRP.Space.MD), 0, MRP.S(MRP.Space.XS))

	local entry = vgui.Create("MRPTextEntry", frame.Body)
	entry:Dock(TOP)
	entry:SetPlaceholder(state.name)
	entry:RequestFocus()

	local row = vgui.Create("Panel", frame.Body)
	row:Dock(BOTTOM)
	row:SetTall(MRP.S(44))
	row:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	row.Paint = function() end

	local confirm = vgui.Create("MRPButton", row)
	confirm:Dock(RIGHT)
	confirm:SetVariant("danger")
	confirm:SetLabel("Dissoudre")
	confirm:SizeToLabel(MRP.Space.MD)
	confirm:SetEnabled(false)

	local cancel = vgui.Create("MRPButton", row)
	cancel:Dock(RIGHT)
	cancel:DockMargin(0, 0, MRP.S(MRP.Space.SM), 0)
	cancel:SetVariant("ghost")
	cancel:SetLabel("Annuler")
	cancel:SizeToLabel(MRP.Space.MD)
	cancel.DoClick = function() frame:Close() end

	local target = MRP.Fold(string.Trim(state.name))
	local matchedAt, shown

	local function typed() return string.Trim(entry:GetValue() or "") end

	 
	confirm.Think = function(self)
		local ok = typed() ~= "" and MRP.Fold(typed()) == target

		if not ok then matchedAt = nil
		elseif not matchedAt then matchedAt = RealTime() end

		local left = matchedAt and math.max(0, math.ceil(DISSOLVE_WAIT - (RealTime() - matchedAt))) or nil
		local text = (left and left > 0) and ("Dissoudre (%d)"):format(left) or "Dissoudre"

		if text ~= shown then
			shown = text
			self:SetLabel(text)
			self:SizeToLabel(MRP.Space.MD)
			row:InvalidateLayout()
		end

		self:SetEnabled(left == 0)
	end

	confirm.DoClick = function(self)
		if not self:IsEnabled() then return end

		frame:Close()
		MRP_Gang.Send("disband", { confirm = typed() })
	end

	 
	frame:InvalidateLayout(true)
	frame.Body:InvalidateLayout(true)

	for _, l in ipairs(labels) do l:SizeToContentsY() end

	frame.Body:InvalidateLayout(true)

	local tall = 0

	for _, child in ipairs(frame.Body:GetChildren()) do
		if child:IsVisible() then
			local _, top, _, bottom = child:GetDockMargin()
			tall = tall + child:GetTall() + (top or 0) + (bottom or 0)
		end
	end

	frame:SetTall(math.min(frame:HeaderHeight() + frame:BodyPadding() * 2 + tall, ScrH() * 0.9))
	frame:Open()

	return frame
end


 
local function scroller(parent)
	local scroll = vgui.Create("MRPScrollPanel", parent)
	scroll:Dock(FILL)

	local column = vgui.Create("MRPColumn", scroll)
	column:Dock(TOP)
	column:SetGap(MRP.Space.SM)

	return column, scroll
end

 
local function stamp(at)
	if not at or at <= 0 then return "Date inconnue" end

	return os.date("%d/%m/%Y à %H:%M", at)
end

 
local function since(at)
	if not at or at <= 0 then return "à une date inconnue" end

	local days = math.floor((os.time() - at) / 86400)

	if days <= 0 then return "aujourd'hui" end
	if days == 1 then return "hier" end
	if days < 31 then return ("il y a %d jours"):format(days) end
	if days < 365 then return ("il y a %d mois"):format(math.floor(days / 30)) end

	return ("il y a %d an(s)"):format(math.floor(days / 365))
end

 
 
 
 
local function banner(parent, state)
	local color = MRP_Gang.Color(state.color)

	local head = parent:Add("MRPPanel")
	head:SetVariant("elevated")
	head:SetTall(MRP.S(112))

	local emblem = vgui.Create("MRPImage", head)
	emblem:SetIcon("shield")
	emblem:SetFit("cover")
	emblem:SetRadius(MRP.Radius.MD)

	if state.emblem and state.emblem ~= "" then emblem:SetURL(state.emblem) end

	head.PerformLayout = function(_, w, h)
		local pad = MRP.S(MRP.Space.MD)
		local size = h - pad * 2

		emblem:SetPos(pad, pad)
		emblem:SetSize(size, size)
	end

	head.PaintOver = function(_, w, h)
		local pad = MRP.S(MRP.Space.MD)
		local x = pad * 2 + (h - pad * 2)
		local y = pad

		 
		 
		 
		MRP.Draw.RoundedBox(x, y, MRP.S(3), h - pad * 2, MRP.S(2), color)

		x = x + MRP.S(MRP.Space.SM) + MRP.S(3)

		draw.SimpleText(state.name, MRP.Font.H2, x, y, MRP.Color.Text)

		local wide = MRP.TextWidth(state.name, MRP.Font.H2)

		draw.SimpleText("[" .. state.tag .. "]", MRP.Font.BodyStrong,
			x + wide + MRP.S(MRP.Space.XS), y + MRP.S(6), color)

		y = y + MRP.S(34)

		if state.motto ~= "" then
			draw.SimpleText(state.motto, MRP.Font.Body, x, y, MRP.Color.TextMuted)
			y = y + MRP.S(24)
		end

		draw.SimpleText(("%d membre(s), fondée %s")
			:format(#state.members, since(state.created)),
			MRP.Font.Small, x, y, MRP.Color.TextSoft)
	end

	return head
end

 
 
 
 
 
 
 
 
 
 
 
 
local function notice(parent, text, tone)
	local panel = parent:Add("MRPPanel")
	panel:SetVariant("outline")

	local pad = MRP.S(MRP.Space.SM)
	local lines, width

	panel.PerformLayout = function(_, w)
		local inner = w - pad * 2

		if inner <= 0 or width == inner then return end

		width = inner
		lines = MRP.WrapText(text, MRP.Font.Small, inner)

		panel:SetTall(#lines * MRP.LineHeight("Small") + pad * 2)
		panel:InvalidateParent()
	end

	panel.PaintOver = function(_, w, h)
		if not lines then return end

		local lh = MRP.LineHeight("Small")

		for i, line in ipairs(lines) do
			MRP.Draw.Text(line, MRP.Font.Small, pad, pad + (i - 1) * lh,
				tone or MRP.Color.TextMuted)
		end
	end

	return panel
end

 
 
 

local LOG = {
	found        = function(e) return ("%s fonde l'organisation"):format(e.actorName) end,
	join         = function(e) return ("%s rejoint l'organisation"):format(e.actorName) end,
	leave        = function(e) return ("%s quitte l'organisation"):format(e.actorName) end,
	kick         = function(e) return ("%s exclut %s"):format(e.actorName, e.detail) end,
	promote      = function(e) return ("%s promeut %s"):format(e.actorName, e.detail) end,
	demote       = function(e) return ("%s rétrograde %s"):format(e.actorName, e.detail) end,
	transfer     = function(e) return ("%s transmet l'organisation à %s"):format(e.actorName, e.detail) end,
	rename       = function(e) return ("%s renomme l'organisation en %s"):format(e.actorName, e.detail) end,
	identity     = function(e) return ("%s retouche l'identité"):format(e.actorName) end,
	reveal       = function(e) return ("%s rend l'organisation publique"):format(e.actorName) end,
	hide         = function(e) return ("%s fait rentrer l'organisation dans l'ombre"):format(e.actorName) end,
	rank_new     = function(e) return ("%s crée le rang %s"):format(e.actorName, e.detail) end,
	rank_edit    = function(e) return ("%s modifie le rang %s"):format(e.actorName, e.detail) end,
	rank_del     = function(e) return ("%s supprime le rang %s"):format(e.actorName, e.detail) end,
	apply_accept = function(e) return ("%s accepte la candidature de %s"):format(e.actorName, e.detail) end,
	apply_deny   = function(e) return ("%s décline la candidature de %s"):format(e.actorName, e.detail) end,
	deposit      = function(e) return ("%s dépose %s au coffre"):format(e.actorName, MRP.Money(tonumber(e.detail) or 0)) end,
	withdraw     = function(e) return ("%s retire %s du coffre"):format(e.actorName, MRP.Money(tonumber(e.detail) or 0)) end,
	zone_take    = function(e) return ("L'organisation prend %s"):format(e.detail) end,
	zone_lost    = function(e) return ("L'organisation perd %s"):format(e.detail) end,
	raid_start   = function(e) return ("%s lance la prise de %s"):format(e.actorName, e.detail) end,
	raid_failed  = function(e) return ("La prise de %s échoue"):format(e.detail) end,
	raid_held    = function(e) return ("L'organisation repousse une prise sur %s"):format(e.detail) end,
	season_prize = function(e)
		local season, place, amount = string.match(e.detail or "", "^(%d+)|(%d+)|(%d+)$")

		return ("Saison %s terminée à la %s place : prime de %s"):format(season or "?",
			place == "1" and "1re" or ((place or "?") .. "e"), MRP.Money(tonumber(amount) or 0))
	end,
	ally_offer   = function(e) return ("%s propose une alliance à %s"):format(e.actorName, e.detail) end,
	ally_deny    = function(e) return ("%s décline l'alliance de %s"):format(e.actorName, e.detail) end,
	ally         = function(e) return ("Alliance avec %s"):format(e.detail) end,
	ally_break   = function(e) return ("Alliance rompue avec %s"):format(e.detail) end,
	war          = function(e) return ("Guerre avec %s"):format(e.detail) end,
	truce_offer  = function(e) return ("%s propose une trêve à %s"):format(e.actorName, e.detail) end,
	truce        = function(e) return ("Trêve avec %s"):format(e.detail) end,
	war_win      = function(e) return ("Victoire sur %s"):format(e.detail) end,
	war_lose     = function(e) return ("Défaite face à %s"):format(e.detail) end,
	outfit_set   = function(e) return ("%s pose la tenue des %s"):format(e.actorName, e.detail) end,
	outfit_clear = function(e) return ("%s efface la tenue des %s"):format(e.actorName, e.detail) end,
	outfit_call  = function(e) return ("%s lance un appel en tenue"):format(e.actorName) end,
	outfit_pay   = function(e)
		return ("Le coffre habille %s : %s"):format(e.actorName ~= "" and e.actorName or "un membre",
			MRP.Money(tonumber(e.detail) or 0))
	end,
	livery_set   = function(e) return ("%s pose les couleurs des véhicules, d'après sa %s"):format(e.actorName, e.detail) end,
	livery_clear = function(e) return ("%s efface les couleurs des véhicules"):format(e.actorName) end,
	livery_pay   = function(e)
		return ("Le coffre paie la peinture de %s : %s"):format(e.actorName ~= "" and e.actorName or "un membre",
			MRP.Money(tonumber(e.detail) or 0))
	end,
	slots        = function(e) return ("%s agrandit l'organisation : %s"):format(e.actorName ~= "" and e.actorName or "Un membre", e.detail) end,
	complete     = function(e) return ("%s fait passer l'organisation en organisation complète"):format(e.actorName ~= "" and e.actorName or "L'équipe") end,
	base         = function(e) return "L'organisation redevient une organisation de base" end,
	outfit_policy = function(e)
		local cap = tonumber(e.detail) or 0

		return cap > 0 and ("%s : le coffre paie les couleurs des membres, jusqu'à %s par semaine"):format(e.actorName, MRP.Money(cap))
			or ("%s : chacun paie ses couleurs"):format(e.actorName)
	end,
}

local LOG_ICON = {
	found = "sparkle", join = "user", leave = "logout", kick = "error",
	promote = "arrowup", demote = "arrowdown", transfer = "shield",
	rename = "edit", identity = "edit", reveal = "unlock", hide = "lock",
	rank_new = "plus", rank_edit = "edit", rank_del = "trash",
	apply_accept = "check", apply_deny = "close",
	deposit = "money", withdraw = "wallet",
	zone_take = "pin", zone_lost = "pin",
	raid_start = "flag", raid_failed = "close", raid_held = "shield", season_prize = "star",
	ally_offer = "message", ally_deny = "close", ally = "shield",
	ally_break = "unlock", war = "error", truce_offer = "message",
	truce = "check", war_win = "star", war_lose = "warning",
	outfit_set = "user", outfit_clear = "trash", outfit_call = "bell", outfit_pay = "money",
	outfit_policy = "bank", livery_set = "palette", livery_clear = "trash", livery_pay = "money", slots = "users", complete = "star", base = "lock",
}

local function logText(entry)
	local fn = LOG[entry.action]

	if fn then return fn(entry) end

	return ("%s, %s"):format(entry.actorName or "?", entry.action)
end

 
MRP_Gang.LogText = logText
MRP_Gang.LogIcon = LOG_ICON

 
 
 

function Pages.home(parent, state)
	local column = scroller(parent)

	banner(column, state)

	if MRP_Gang.Asleep() then
		notice(column, "Vous portez l'uniforme : votre appartenance est en sommeil. " ..
			"Vous ne portez plus les couleurs et ne pouvez rien décider tant que " ..
			"vous n'avez pas repris un métier civil. Rien n'est perdu.",
			MRP.Color.Warning)
	end

	if state.desc ~= "" then
		local desc = column:Add("MRPLabel")
		desc:SetRole("Body")
		desc:SetWrap(true)
		desc:SetAutoHeight(true)
		desc:SetColor(MRP.Color.TextMuted)
		desc:SetText(state.desc)
	end

	 
	local stats = column:Add("MRPGrid")
	stats:SetColumns(3)
	stats:SetGap(MRP.Space.SM)

	local rank = MRP_Gang.MyRank()

	local cards = {
		{ label = "Effectif", value = state.maxMembers and ("%d / %d"):format(#state.members, state.maxMembers)
			or tostring(#state.members), icon = "users" },
		{ label = "Votre rang", value = rank and rank.name or "Aucun", icon = "shield" },
		{ label = "Coffre", value = MRP.Money(state.vault or 0), icon = "bank" },
	}

	for _, def in ipairs(cards) do
		local card = vgui.Create("MRPPanel", stats)
		card:SetVariant("surface")
		card:SetTall(MRP.S(84))

		card.PaintOver = function(_, w, h)
			local pad = MRP.S(MRP.Space.SM)

			MRP.Icon(def.icon, pad, pad, MRP.S(18), MRP.Color.TextSoft)
			draw.SimpleText(MRP.Upper(def.label), MRP.Font.Caption,
				pad + MRP.S(24), pad + MRP.S(2), MRP.Color.TextSoft)
			draw.SimpleText(def.value, MRP.Font.H3, pad, h - pad - MRP.S(26),
				MRP.Color.Text)
		end
	end

	 
	 
	 
	local nxt = MRP_Gang.NextSlotTier and MRP_Gang.NextSlotTier(state.paliers)
	local locked = istable(state.locked) and state.locked or {}

	 
	 
	 
	local upPrice = MRP_Gang.UpgradeGold and MRP_Gang.UpgradeGold() or 0

	if state.complete == false and upPrice > 0 and MRP_Shop and isfunction(MRP_Shop.Open)
		and MRP_Gold and MRP_Gold.FormatCourt then
		local opens = {}

		for _, f in ipairs(MRP_Gang.FullFeatures or {}) do
			if locked[f.key] then opens[#opens + 1] = string.lower(f.label) end
		end

		local up = column:Add("MRPPanel")
		up:SetVariant("outline")
		up:SetTall(MRP.S(76))

		local buy = vgui.Create("MRPButton", up)
		buy:SetVariant("secondary")
		buy:SetIcon("star")
		buy:SetLabel(("Organisation complète pour %s"):format(MRP_Gold.FormatCourt(upPrice)))
		buy:SizeToLabel(MRP.Space.MD)
		buy.DoClick = function() MRP_Shop.Open({ key = "gang_complete:complete" }) end

		up.PerformLayout = function(_, w, h)
			buy:SetPos(w - buy:GetWide() - MRP.S(MRP.Space.MD), (h - buy:GetTall()) / 2)
		end

		local line = #opens > 0 and ("Améliorez-la pour tout ouvrir : %s, plus de membres et de territoires.")
			:format(table.concat(opens, ", ")) or "Améliorez-la pour plus de membres et de territoires."

		up.PaintOver = function(_, w, h)
			local pad = MRP.S(MRP.Space.MD)

			draw.SimpleText("Organisation de base", MRP.Font.BodyStrong, pad, h / 2 - MRP.S(11), MRP.Color.Text,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(MRP.Truncate(line, MRP.Font.Small, w - pad * 3 - buy:GetWide()),
				MRP.Font.Small, pad, h / 2 + MRP.S(11), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	if locked.places or (nxt and not (nxt.ug > 0)) then nxt = nil end

	if nxt and MRP_Shop and isfunction(MRP_Shop.Open) and MRP_Gold and MRP_Gold.FormatCourt then
		local grow = column:Add("MRPPanel")
		grow:SetVariant("outline")
		grow:SetTall(MRP.S(76))

		local buy = vgui.Create("MRPButton", grow)
		buy:SetVariant("secondary")
		buy:SetIcon("users")
		buy:SetLabel(("+%d places pour %s"):format(nxt.places, MRP_Gold.FormatCourt(nxt.ug)))
		buy:SizeToLabel(MRP.Space.MD)
		buy.DoClick = function() MRP_Shop.Open({ key = "gang_places:" .. nxt.n }) end

		grow.PerformLayout = function(_, w, h)
			buy:SetPos(w - buy:GetWide() - MRP.S(MRP.Space.MD), (h - buy:GetTall()) / 2)
		end

		local full = state.maxMembers and #state.members >= state.maxMembers

		grow.PaintOver = function(_, w, h)
			local pad = MRP.S(MRP.Space.MD)

			draw.SimpleText(full and "Votre organisation est au complet" or "Agrandir l'organisation",
				MRP.Font.BodyStrong, pad, h / 2 - MRP.S(11), full and MRP.Color.Warning or MRP.Color.Text,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(MRP.Truncate(("Palier %d : %d membres au plus après l'achat, pour toute l'organisation.")
				:format(nxt.n, (state.maxMembers or 0) + nxt.places), MRP.Font.Small, w - pad * 3 - buy:GetWide()),
				MRP.Font.Small, pad, h / 2 + MRP.S(11), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	 
	 
	local title = column:Add("MRPSectionTitle")
	title:SetText("Activité récente")

	if #state.log == 0 then
		local empty = column:Add("MRPEmptyState")
		empty:SetIcon("clock")
		empty:SetTitle("Rien à raconter")
		empty:SetDescription("Les arrivées, les départs et les promotions s'écriront ici.")
	else
		for index = 1, math.min(6, #state.log) do
			local entry = state.log[index]
			local row = column:Add("MRPListItem")
			row:SetIcon(LOG_ICON[entry.action] or "info")
			row:SetLabel(logText(entry))
			row:SetMeta(since(entry.at))
			row:SetCursor("arrow")
		end
	end

	 
	local actions = vgui.Create("MRPRow", parent)
	actions:Dock(BOTTOM)
	actions:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	actions:SetAlign("between")

	local leave = actions:Add("MRPButton")
	leave:SetVariant("ghost")
	leave:SetLabel(MRP_Gang.IsLeader() and "Dissoudre" or "Quitter l'organisation")
	leave:SetIcon("logout")
	leave:SizeToLabel()
	leave.DoClick = function()
		if MRP_Gang.IsLeader() then return disbandDialog(state) end

		MRP.Confirm("Quitter l'organisation",
			("Vous quittez « %s ». Il faudra une nouvelle invitation pour y revenir.")
				:format(state.name),
			function() MRP_Gang.Send("leave", {}) end,
			{ variant = "danger", confirmLabel = "Quitter" })
	end

	if MRP_Gang.Can("INVITE") then
		local invite = actions:Add("MRPButton")
		invite:SetLabel("Inviter un joueur")
		invite:SetIcon("plus")
		invite:SizeToLabel()
		invite.DoClick = function() MRP_Gang.InviteDialog() end
	end
end

 
 
 

function Pages.members(parent, state)
	local column, scroll = scroller(parent)

	local ranks = {}

	for _, rank in ipairs(state.ranks) do ranks[rank.id] = rank end

	for _, member in ipairs(state.members) do
		local rank = ranks[member.rank]
		local row = column:Add("MRPListItem")
		row:SetTall(MRP.S(60))
		row:SetLabel(member.nick ~= "" and member.nick or member.steamid)

		if member.asleep then
			row:SetMeta("en uniforme")
			row:SetMetaColor(MRP.Color.Warning)
		elseif member.online then
			row:SetMeta(rank and rank.name or "Sans rang")
			row:SetMetaColor(MRP.Color.Success)
		else
			row:SetMeta(rank and rank.name or "Sans rang")
			row:SetMuted(true)
		end

		row:SetIcon(rank and rank.order == 0 and "star" or "user")

		 
		 
		 
		row.DoClick = function()
			local items = {}

			if MRP_Gang.Can("PROMOTE") and MRP_Gang.Outranks(member) then
				for _, target in ipairs(state.ranks) do
					if target.order > 0 and target.id ~= member.rank
						and target.order > (MRP_Gang.MyRank() or {}).order then
						items[#items + 1] = {
							label = ("Passer %s"):format(target.name),
							icon = "shield",
							onClick = function()
								MRP_Gang.Send("rank_set",
									{ steamid = member.steamid, rank = target.id })
							end,
						}
					end
				end
			end

			if MRP_Gang.IsLeader() and member.steamid ~= MRP_Gang.KeyOf(LocalPlayer()) then
				items[#items + 1] = { separator = true }
				items[#items + 1] = {
					label = "Transmettre l'organisation",
					icon = "star",
					onClick = function()
						MRP.Confirm("Transmettre l'organisation",
							("%s prendra la tête de « %s », et vous redescendrez " ..
								"au rang suivant. C'est sans retour : il faudra " ..
								"qu'on vous la rende.")
								:format(member.nick, state.name),
							function()
								MRP_Gang.Send("transfer", { steamid = member.steamid })
							end, { variant = "danger", confirmLabel = "Transmettre" })
					end,
				}
			end

			if MRP_Gang.Can("KICK") and MRP_Gang.Outranks(member) then
				items[#items + 1] = { separator = true }
				items[#items + 1] = {
					label = "Exclure",
					icon = "trash",
					variant = "danger",
					onClick = function()
						MRP.Confirm("Exclure un membre",
							("%s sera renvoyé de l'organisation. Le journal gardera " ..
								"votre nom en face de cette décision.")
								:format(member.nick),
							function()
								MRP_Gang.Send("kick", { steamid = member.steamid })
							end, { variant = "danger", confirmLabel = "Exclure" })
					end,
				}
			end

			if #items == 0 then
				items[#items + 1] = {
					label = "Aucune action sur ce membre",
					enabled = false,
				}
			end

			MRP.Menu(items)
		end
	end

	if #state.members <= 1 then
		notice(column, "Vous êtes seul pour l'instant. Une organisation se sent " ..
			"à partir du moment où quelqu'un d'autre porte le même tag.")
	end
end

 
 
 

function Pages.recruit(parent, state)
	local column = scroller(parent)

	if not MRP_Gang.Can("INVITE") and not MRP_Gang.Can("APPLICATIONS") then
		local empty = column:Add("MRPEmptyState")
		empty:SetIcon("lock")
		empty:SetTitle("Le recrutement ne vous revient pas")
		empty:SetDescription("Votre rang ne porte ni le droit d'inviter, ni celui de traiter " ..
			"les candidatures.")

		return
	end

	if MRP_Gang.Can("INVITE") then
		local title = column:Add("MRPSectionTitle")
		title:SetText("Inviter")

		notice(column, "Votre organisation est connue de tous : on peut aussi vous " ..
			"trouver au mur des organisations et postuler de lui-même.")

		local invite = column:Add("MRPButton")
		invite:SetLabel("Choisir un joueur connecté")
		invite:SetIcon("plus")
		invite.DoClick = function() MRP_Gang.InviteDialog() end
	end

	if not MRP_Gang.Can("APPLICATIONS") then return end

	local title = column:Add("MRPSectionTitle")
	title:SetText(("Candidatures (%d)"):format(#state.applies))

	if #state.applies == 0 then
		local empty = column:Add("MRPEmptyState")
		empty:SetIcon("bell")
		empty:SetTitle("Personne en attente")
		empty:SetDescription("Les joueurs qui vous trouvent au mur des organisations arriveront ici.")

		return
	end

	for _, apply in ipairs(state.applies) do
		local card = column:Add("MRPPanel")
		card:SetVariant("surface")

		local body = vgui.Create("MRPColumn", card)
		body:Dock(TOP)
		body:DockMargin(MRP.S(MRP.Space.SM), MRP.S(MRP.Space.SM),
			MRP.S(MRP.Space.SM), MRP.S(MRP.Space.SM))
		body:SetGap(MRP.Space.XS)

		local who = body:Add("MRPLabel")
		who:SetRole("BodyStrong")
		who:SetText(("%s, %s"):format(apply.nick, since(apply.created)))

		if apply.motive ~= "" then
			local motive = body:Add("MRPLabel")
			motive:SetRole("Small")
			motive:SetWrap(true)
			motive:SetAutoHeight(true)
			motive:SetColor(MRP.Color.TextMuted)
			motive:SetText("« " .. apply.motive .. " »")
		end

		local row = body:Add("MRPRow")
		row:SetAlign("right")
		row:SetGap(MRP.Space.XS)

		local deny = row:Add("MRPButton")
		deny:SetVariant("ghost")
		deny:SetLabel("Décliner")
		deny:SizeToLabel()
		deny.DoClick = function()
			MRP_Gang.Send("apply_answer", { apply = apply.id, accept = false })
		end

		 
		 
		 
		local accept = row:Add("MRPButton")
		accept:SetVariant("success")
		accept:SetLabel("Accepter")
		accept:SetIcon("check")
		accept:SizeToLabel()
		accept.DoClick = function()
			MRP_Gang.Send("apply_answer", { apply = apply.id, accept = true })
		end

		card.PerformLayout = function(_, w, h)
			card:SetTall(body:GetTall() + MRP.S(MRP.Space.SM) * 2)
		end
	end
end

 
 
 

function Pages.log(parent, state)
	local column = scroller(parent)

	if #state.log == 0 then
		local empty = column:Add("MRPEmptyState")
		empty:SetIcon("clock")
		empty:SetTitle("Journal vide")
		empty:SetDescription("Tout ce qui engage l'organisation s'écrit ici, avec le nom " ..
			"de qui l'a décidé.")

		return
	end

	for _, entry in ipairs(state.log) do
		local row = column:Add("MRPListItem")
		row:SetIcon(LOG_ICON[entry.action] or "info")
		row:SetLabel(logText(entry))
		row:SetMeta(stamp(entry.at))
		row:SetCursor("arrow")
	end
end

