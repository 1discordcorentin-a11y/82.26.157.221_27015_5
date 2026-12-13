-- oink.industries
-- lua source: addons/mrp_gang/lua/mrp_gang/cl_found.lua











local Pages = MRP_Gang.Pages

 
 
 

 
 
 
 
local function foundPrice()
	local gold = MRP_Gang.FoundGold and MRP_Gang.FoundGold() or 0

	if gold > 0 and MRP_Gold and MRP_Gold.Format then
		return {
			gold = true,
			prepaid = LocalPlayer():GetNW2Int("mrp_gang_credit", 0) > 0,
			cost = gold,
			text = MRP_Gold.Format(gold),
		}
	end

	local cost = MRP_Gang.FoundCost()

	return { gold = false, prepaid = false, cost = cost, text = MRP.Money(cost) }
end

 
local function placesLeft()
	local max = MRP_Gang.MaxGangs and MRP_Gang.MaxGangs() or 0
	if max <= 0 then return nil, 0 end

	return math.max(0, max - GetGlobal2Int("mrp_gang_count", 0)), max
end

 
 
function MRP_Gang.FoundWindow(dollar)
	local frame = vgui.Create("MRPFrame")
	local twoWays = MRP_Gang.DollarFounding and MRP_Gang.DollarFounding()
	frame:SetTitle(dollar and "Fonder en dollars : organisation de base"
		or twoWays and "Fonder en Gold : organisation complète" or "Fonder une organisation")
	frame:SetSubtitle("Un nom, des couleurs, et de quoi se reconnaître")
	frame:SetResponsiveSize(0.40, 0.76, 520, 520, 720, 900)
	frame:Open()

	local scroll = vgui.Create("MRPScrollPanel", frame.Body)
	scroll:Dock(FILL)

	local column = vgui.Create("MRPColumn", scroll)
	column:Dock(TOP)
	column:SetGap(MRP.Space.SM)

	local read = MRP_Gang.IdentityForm(column, { color = math.random(#MRP_Gang.Palette) })

	local fp = foundPrice()

	if dollar then
		local c = MRP_Gang.FoundCost()
		fp = { gold = false, prepaid = false, cost = c, text = MRP.Money(c) }
	end

	local cost = fp.prepaid and 0 or fp.cost

	local footer = vgui.Create("MRPRow", frame.Body)
	footer:Dock(BOTTOM)
	footer:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	footer:SetAlign("between")

	local price = footer:Add("MRPLabel")
	price:SetRole("BodyStrong")
	price:SetText(fp.prepaid and "Fondation déjà payée"
		or cost > 0 and ("Coût : %s"):format(fp.text) or "Gratuit")

	 
	 
	 
	 
	 
	 
	 
	price:SizeToContentsX()

	local create = footer:Add("MRPButton")
	create:SetLabel("Fonder")
	create:SetIcon("sparkle")
	create:SizeToLabel()
	create.DoClick = function()
		local values = read()
		local name, err = MRP_Gang.CheckName(values.name)

		if not name then return MRP.Notify(err, "warning") end

		local tag
		tag, err = MRP_Gang.CheckTag(values.tag)

		if not tag then return MRP.Notify(err, "warning") end

		local fmtG = MRP_Gold and MRP_Gold.FormatCourt
		local base = dollar and ("\n\nOrganisation de base : %d membres et %d territoire(s) au plus. Vous pourrez "
			.. "la passer complète plus tard pour %s, si vous le voulez. Pour l'organisation complète tout de suite, "
			.. "fondez plutôt en Gold (%s) : sans ces dollars."):format(
			MRP_Gang.BaseMembers(), math.min(MRP_Gang.BaseZones(), MRP_Gang.MaxZones() > 0 and MRP_Gang.MaxZones() or 99),
			fmtG and fmtG(MRP_Gang.UpgradeGold()) or "du Gold", fmtG and fmtG(MRP_Gang.FoundGold()) or "Gold")
			or twoWays and "\n\nC'est l'organisation complète, tout compris : aucun dollar à payer." or ""

		MRP.Confirm("Fonder l'organisation",
			("« %s » [%s] sera fondée%s.\n\nVous en serez le chef, et vous ne " ..
				"pourrez pas en rejoindre une autre tant que vous y serez.%s")
				:format(name, tag,
					cost > 0 and (", pour " .. fp.text) or "", base),
			function()
				values.dollar = dollar == true or nil
				MRP_Gang.Send("found", values)
				frame:Close()
			end, { confirmLabel = "Fonder" })
	end
end

 
 
 

 
 
 
 
local function known(ply)
	if not MRP_ID or not MRP_ID.Met then return true end
	if MRP_ID.Enabled and not MRP_ID.Enabled() then return true end
	if MRP_ID.Hidden(ply) then return false end

	return MRP_ID.Met(ply)
end

 
function MRP_Gang.InviteDialog()
	local choices = {}

	for _, ply in ipairs(player.GetAll()) do
		if ply ~= LocalPlayer() and not MRP_Gang.IsMate(ply) and known(ply) then
			 
			 
			 
			if ply:GetNWString("mrp_gang_tag", "") == "" then
				choices[#choices + 1] = {
					label = ply:Nick(),
					data = ply:UserID(),
					icon = "user",
				}
			end
		end
	end

	if #choices == 0 then
		return MRP.Notify("Personne à inviter parmi les gens à qui vous vous êtes présenté.", "warning")
	end

	MRP.Choose("Inviter un joueur", choices, function(_, _, userid)
		MRP_Gang.Send("invite", { userid = userid })
	end, { subtitle = "Il recevra une proposition, et décidera lui-même." })
end

 
 
 

local function directoryCard(parent, entry)
	local color = MRP_Gang.Color(entry.color)

	local card = parent:Add("MRPPanel")
	card:SetVariant("surface")
	card:SetTall(MRP.S(96))

	local emblem = vgui.Create("MRPImage", card)
	emblem:SetIcon("shield")
	emblem:SetFit("cover")
	emblem:SetRadius(MRP.Radius.SM)

	if entry.emblem and entry.emblem ~= "" then emblem:SetURL(entry.emblem) end

	local apply = vgui.Create("MRPButton", card)
	apply:SetLabel("Postuler")
	apply:SetVariant("outline")
	apply:SetButtonSize("sm")
	apply:SizeToLabel()
	apply.DoClick = function()
		MRP.Prompt(("Postuler chez « %s »"):format(entry.name),
			"Un mot pour vous présenter (facultatif)",
			function(text)
				MRP_Gang.Send("apply", { gang = entry.id, motive = text })
			end, {
				allowEmpty = true,
				confirmLabel = "Envoyer",
				subtitle = "Un gradé de l'organisation le lira, et décidera.",
			})
	end

	card.PerformLayout = function(_, w, h)
		local pad = MRP.S(MRP.Space.SM)
		local size = h - pad * 2

		emblem:SetPos(pad, pad)
		emblem:SetSize(size, size)

		apply:SetPos(w - apply:GetWide() - pad, h - apply:GetTall() - pad)
	end

	card.PaintOver = function(_, w, h)
		local pad = MRP.S(MRP.Space.SM)
		local x = pad * 2 + (h - pad * 2)

		draw.SimpleText(entry.name, MRP.Font.BodyStrong, x, pad, MRP.Color.Text)

		local wide = MRP.TextWidth(entry.name, MRP.Font.BodyStrong)

		draw.SimpleText("[" .. entry.tag .. "]", MRP.Font.Small,
			x + wide + MRP.S(MRP.Space.XS), pad + MRP.S(4), color)

		if entry.motto ~= "" then
			draw.SimpleText(MRP.Truncate(entry.motto, MRP.Font.Small, w - x - pad * 2),
				MRP.Font.Small, x, pad + MRP.S(26), MRP.Color.TextMuted)
		end

		draw.SimpleText(("%d membre(s)"):format(entry.members), MRP.Font.Small,
			x, h - pad - MRP.S(18), MRP.Color.TextSoft)
	end

	return card
end

 
 
 

function Pages.none(parent)
	local scroll = vgui.Create("MRPScrollPanel", parent)
	scroll:Dock(FILL)

	local column = vgui.Create("MRPColumn", scroll)
	column:Dock(TOP)
	column:SetGap(MRP.Space.SM)

	local intro = column:Add("MRPLabel")
	intro:SetRole("H3")
	intro:SetText("Vous n'appartenez à aucune organisation")

	local text = column:Add("MRPLabel")
	text:SetRole("Body")
	text:SetWrap(true)
	text:SetAutoHeight(true)
	text:SetColor(MRP.Color.TextMuted)
	text:SetText("Une organisation, c'est un nom, des couleurs et des gens qui les " ..
		"portent. On n'en rejoint qu'une : c'est ce qui donne du poids au choix.")

	if MRP_Gang.IsLawEnforcement and MRP_Gang.IsLawEnforcement(LocalPlayer()) then
		local warn = column:Add("MRPPanel")
		warn:SetVariant("outline")
		warn:SetTall(MRP.S(58))
		warn.PaintOver = function(_, w, h)
			local pad = MRP.S(MRP.Space.SM)

			MRP.Icon("shield", pad, h / 2 - MRP.S(10), MRP.S(20), MRP.Color.Warning)
			draw.SimpleText("Vous portez l'uniforme : aucune organisation ne vous est ouverte.",
				MRP.Font.Small, pad + MRP.S(28), h / 2 - MRP.S(8), MRP.Color.Warning)
		end
	end

	









	local fp = foundPrice()
	local hours = MRP_Gang.FoundPlaytime()
	local mine = MRP.Playtime and MRP.Playtime.Hours(LocalPlayer()) or 0
	local eligible = hours <= 0 or mine >= hours

	local function reglage(addon, cle, defaut)
		local v = MRP.Settings and tonumber(MRP.Settings.Get(addon, cle))
		return v or defaut
	end

	local maxMembres = reglage("mrp_gang", "max_members", 20)
	local maxZones = reglage("mrp_gang", "max_zones", 3)

	






	local twoWays = MRP_Gang.DollarFounding and MRP_Gang.DollarFounding() and fp.gold and not fp.prepaid

	local HERO_H, COL_W = twoWays and 400 or 330, 340

	local found = column:Add("MRPPanel")
	found:SetVariant("elevated")
	found:SetRadius(MRP.Radius.XL)
	found:SetTall(MRP.S(HERO_H))

	local start = vgui.Create("MRPButton", found)
	start:SetLabel(twoWays and "Fonder en Gold" or "Fonder une organisation")
	start:SetIcon("sparkle")
	start:SetVariant("primary")
	start:SetButtonSize("lg")
	start.DoClick = function()
		if not eligible then
			return MRP.Notify(("Il faut %d h de jeu ; vous en avez %.1f.")
				:format(hours, mine), "warning")
		end

		MRP_Gang.FoundWindow()
	end

	 
	 
	local obtain

	if fp.gold and not fp.prepaid and MRP_Gold.PeutObtenir and MRP_Gold.PeutObtenir() then
		obtain = vgui.Create("MRPButton", found)
		obtain:SetLabel("Obtenir du Gold")
		obtain:SetIcon("gold")
		obtain:SetVariant("secondary")
		obtain:SetButtonSize("lg")
		obtain:SetVisible(false)
		obtain.Think = function(b)
			local m = MRP_Gold.ManqueLocal(fp.cost)
			local on = m ~= nil and m > 0

			b.m_manque = m
			if b:IsVisible() ~= on then b:SetVisible(on) end
		end
		obtain.DoClick = function(b) MRP_Gold.Obtenir("orga", b.m_manque) end
	end

	 
	 
	 
	local dollar

	if twoWays then
		dollar = vgui.Create("MRPButton", found)
		dollar:SetLabel(("Fonder en dollars : %s"):format(MRP.Money(MRP_Gang.FoundCost())))
		dollar:SetIcon("wallet")
		dollar:SetVariant("secondary")
		dollar.DoClick = function()
			if not eligible then
				return MRP.Notify(("Il faut %d h de jeu ; vous en avez %.1f."):format(hours, mine), "warning")
			end

			MRP_Gang.FoundWindow(true)
		end
	end

	found.PerformLayout = function(_, w, h)
		local pad = MRP.S(MRP.Space.LG)
		local cw = MRP.S(COL_W)
		local x = w - pad - cw
		local gap = MRP.S(MRP.Space.SM)
		local y = h - pad

		 
		 
		if dollar then
			dollar:SetWide(cw)
			y = y - dollar:GetTall()
			dollar:SetPos(x, y)
			found.m_dollarY = y
			y = y - gap - MRP.LineHeight("Small") - gap
			found.m_orY = y + gap
		end

		if obtain then
			obtain:SetWide(cw)

			if obtain:IsVisible() then
				y = y - obtain:GetTall()
				obtain:SetPos(x, y)
				y = y - gap
			end
		end

		start:SetWide(cw)
		start:SetPos(x, y - start:GetTall())
	end

	 
	local function conditions()
		local list = {}

		if fp.prepaid then
			list[#list + 1] = { icon = "gold", label = "Fondation payée", ok = true }
		elseif fp.gold then
			MRP_Gold.DemanderSiVide()

			local mien = MRP_Gold.Mien()
			 
			local have = math.max(tonumber(mien.coffre) or 0, tonumber(mien.poche) or 0)

			list[#list + 1] = {
				icon = "gold",
				label = MRP_Gold.FormatCourt and MRP_Gold.FormatCourt(fp.cost) or fp.text,
				ok = not mien.ok or have >= fp.cost,
				gap = ("il manque %s"):format(MRP_Gold.Format(fp.cost - have)),
			}
		elseif fp.cost > 0 then
			local money = LocalPlayer():getDarkRPVar("money") or 0

			list[#list + 1] = {
				icon = "wallet",
				label = MRP.Money(fp.cost),
				ok = money >= fp.cost,
				gap = ("il manque %s"):format(MRP.Money(fp.cost - money)),
			}
		end

		local left, max = placesLeft()

		if left then
			list[#list + 1] = {
				icon = "shield",
				label = left == 1 and "1 place libre" or ("%d places libres sur %d"):format(left, max),
				ok = left > 0,
				gap = "revenez quand une organisation aura disparu",
			}
			if left == 0 then list[#list].label = ("%d organisations sur %d"):format(max, max) end
		end

		if hours > 0 then
			list[#list + 1] = {
				icon = "clock",
				label = ("%d h de jeu"):format(hours),
				ok = mine >= hours,
				gap = ("vous en avez %.1f"):format(mine),
			}
		end

		return list
	end

	 
	local prix = fp.gold and MRP_Gold.FormatCourt and MRP_Gold.FormatCourt(fp.cost) or fp.text

	local LEAD = "Un nom, un tag et des couleurs que toute la ville reconnaît. Un rôle et des salons privés sur le "
		.. "Discord, un QG, des quartiers qui rapportent, un coffre et des rangs : tout ce qu'il faut pour peser en ville."

	found.PaintOver = function(_, w, h)
		local pad = MRP.S(MRP.Space.LG)
		local cw = MRP.S(COL_W)
		local tw = w - pad * 3 - cw
		local y = pad

		 
		draw.SimpleText(MRP.Upper("Fonder une organisation"), MRP.Font.Label, pad, y, MRP.Color.Accent)
		y = y + MRP.LineHeight("Label") + MRP.S(MRP.Space.XS)
		draw.SimpleText(MRP.Truncate("Votre nom, vos couleurs, votre territoire", MRP.Font.H2, tw), MRP.Font.H2, pad, y, MRP.Color.Text)
		y = y + MRP.LineHeight("H2") + MRP.S(MRP.Space.SM)

		for _, line in ipairs(MRP.WrapText(LEAD, MRP.Font.Body, tw)) do
			draw.SimpleText(line, MRP.Font.Body, pad, y, MRP.Color.TextMuted)
			y = y + MRP.LineHeight("Body")
		end

		 
		local x = w - pad - cw
		local py = pad

		if twoWays then
			 
			 
			draw.SimpleText(MRP.Upper("Au choix : en Gold ou en dollars"), MRP.Font.Label, x, py, MRP.Color.TextMuted)
			py = py + MRP.LineHeight("Label") + MRP.S(MRP.Space.XS)
			draw.SimpleText(prix, MRP.Font.MoneyLarge, x, py, MRP.Color.Text)
			py = py + MRP.LineHeight("MoneyLarge")

			for _, line in ipairs(MRP.WrapText("Organisation complète, tout compris. Aucun dollar à payer.", MRP.Font.Small, cw)) do
				draw.SimpleText(line, MRP.Font.Small, x, py, MRP.Color.TextSoft)
				py = py + MRP.LineHeight("Small")
			end

			if found.m_orY then
				local up = MRP_Gang.UpgradeGold and MRP_Gang.UpgradeGold() or 0
				local note = up > 0 and MRP_Gold.FormatCourt
					and ("ou : organisation de base, limitée (complète plus tard pour %s)"):format(MRP_Gold.FormatCourt(up))
					or "ou : organisation de base, limitée"

				draw.SimpleText(MRP.Truncate(note, MRP.Font.Small, cw), MRP.Font.Small, x, found.m_orY,
					MRP.Color.TextMuted)
			end
		else
			draw.SimpleText(MRP.Upper("Prix de fondation"), MRP.Font.Label, x, py, MRP.Color.TextMuted)
			py = py + MRP.LineHeight("Label") + MRP.S(MRP.Space.XS)
			draw.SimpleText(fp.prepaid and "Déjà payée" or prix, MRP.Font.MoneyLarge, x, py, MRP.Color.Text)
			py = py + MRP.LineHeight("MoneyLarge")
			draw.SimpleText("Une seule fois, pour toute la vie de l'organisation", MRP.Font.Small, x, py, MRP.Color.TextMuted)
		end

		 
		local list = conditions()
		local chipH = MRP.S(36)
		local cy = h - pad - chipH

		if #list == 0 then
			draw.SimpleText("Sans condition", MRP.Font.Small, pad, cy + chipH / 2,
				MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			return
		end

		local cx = pad
		local icon = MRP.S(18)
		local inner = MRP.S(MRP.Space.SM)

		surface.SetFont(MRP.Font.Small)

		 
		 
		local lignes, courante, largeur = {}, {}, 0

		for _, c in ipairs(list) do
			local text = c.ok and c.label or (c.label .. ", " .. c.gap)
			local chipW = inner + icon + MRP.S(MRP.Space.XS) + surface.GetTextSize(text) + inner + icon + inner

			if #courante > 0 and largeur + chipW > tw then
				lignes[#lignes + 1] = courante
				courante, largeur = {}, 0
			end

			courante[#courante + 1] = { c = c, text = text, w = chipW }
			largeur = largeur + chipW + MRP.S(MRP.Space.SM)
		end

		lignes[#lignes + 1] = courante
		cy = cy - (#lignes - 1) * (chipH + MRP.S(MRP.Space.XS))

		for _, ligne in ipairs(lignes) do
			cx = pad

			for _, e in ipairs(ligne) do
				local c, text, chipW = e.c, e.text, e.w
				local tone = c.ok and MRP.Color.Success or MRP.Color.Warning

				MRP.Draw.RoundedBox(cx, cy, chipW, chipH, MRP.Radius.Pill,
					c.ok and MRP.Color.SuccessSoft or MRP.Color.WarningSoft)

				MRP.Icon(c.icon, cx + inner, cy + (chipH - icon) / 2, icon, MRP.Color.TextSoft)
				draw.SimpleText(text, MRP.Font.Small, cx + inner + icon + MRP.S(MRP.Space.XS),
					cy + chipH / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				MRP.Icon(c.ok and "check" or "close", cx + chipW - inner - icon,
					cy + (chipH - icon) / 2, icon, tone)

				cx = cx + chipW + MRP.S(MRP.Space.SM)
			end

			cy = cy + chipH + MRP.S(MRP.Space.XS)
		end
	end

	 
	 
	 
	local perksTitle = column:Add("MRPSectionTitle")
	perksTitle:SetText("Ce que votre organisation débloque")

	local PERKS = {
		{ "message", "Votre QG sur le Discord",
			"Un rôle à vos couleurs, un salon texte et un salon vocal privés, ouverts dès 3 membres liés." },
		{ "home", "Un hangar rien qu'à vous",
			"Un QG fermé à acquérir et à améliorer, avec une imprimante qui verse au coffre." },
		{ "flag", "Des quartiers à tenir",
			("Jusqu'à %d territoires, pris sur le terrain, qui remplissent le coffre tant que vous les tenez."):format(maxZones) },
		{ "bank", "Un coffre et des rangs",
			("Jusqu'à %d membres, des rangs sur mesure, un coffre commun au relevé nominatif."):format(maxMembres) },
		{ "weapon", "Armes et tenue d'équipe",
			"Des armes à vie réservées aux membres, une tenue commune que le coffre peut payer." },
		{ "combat", "Guerres et alliances",
			"Déclarez la guerre, ou scellez une alliance pour tenir un quartier à plusieurs." },
		{ "target", "Quêtes d'organisation",
			"Des objectifs à remplir ensemble, renouvelés chaque semaine." },
		{ "star", "Au classement de la saison",
			"Votre nom face aux autres organisations, au tableau d'honneur de la mairie." },
		{ "mobile", "Toujours en contact",
			"Canal privé /o, votre tag au-dessus de vos camarades, l'organisation dans le téléphone." },
	}

	local grid = column:Add("MRPGrid")
	grid:SetColumns(3)
	grid:SetGap(MRP.Space.SM)
	grid:SetRowHeight(132)

	for _, perk in ipairs(PERKS) do
		local card = grid:Add("MRPPanel")
		card:SetVariant("surface")
		card:SetRadius(MRP.Radius.LG)
		card:SetTall(MRP.S(132))
		card:SetMouseInputEnabled(false)
		card.PaintOver = function(_, w, h)
			local pad = MRP.S(MRP.Space.MD)
			local tile = MRP.S(36)
			local is = MRP.S(20)

			MRP.Draw.RoundedBox(pad, pad, tile, tile, MRP.S(MRP.Radius.MD), MRP.Color.PrimarySoft)
			MRP.Icon(perk[1], pad + (tile - is) / 2, pad + (tile - is) / 2, is, MRP.Color.Accent)

			local tx = pad + tile + MRP.S(MRP.Space.SM)
			draw.SimpleText(MRP.Truncate(perk[2], MRP.Font.BodyStrong, w - tx - pad), MRP.Font.BodyStrong,
				tx, pad + tile / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			local y = pad + tile + MRP.S(MRP.Space.SM)

			for _, line in ipairs(MRP.WrapText(perk[3], MRP.Font.Small, w - pad * 2)) do
				if y + MRP.LineHeight("Small") > h - MRP.S(MRP.Space.XS) then break end
				draw.SimpleText(line, MRP.Font.Small, pad, y, MRP.Color.TextMuted)
				y = y + MRP.LineHeight("Small")
			end
		end
	end

	 
	local cmpTitle = column:Add("MRPSectionTitle")
	cmpTitle:SetText("Seul ou en organisation")

	local ROWS = {
		{ "Sur le Discord", "Les salons publics", "Un rôle et des salons privés" },
		{ "Où se retrouver", "Chacun chez soi", "Un hangar pour toute l'équipe" },
		{ "Revenus", "Votre métier", "Votre métier, les territoires, l'imprimante" },
		{ "L'argent", "Votre compte", "Un coffre commun, des rangs" },
		{ "L'arsenal", "L'armurier", "L'armurier et les armes d'organisation" },
		{ "Entre vous", "Le chat de la ville", "Un canal privé et votre tag" },
	}

	local HEAD_H, ROW_H = 46, 42

	local cmp = column:Add("MRPPanel")
	cmp:SetVariant("elevated")
	cmp:SetRadius(MRP.Radius.XL)
	cmp:SetTall(MRP.S(HEAD_H + ROW_H * #ROWS + MRP.Space.SM))
	cmp:SetMouseInputEnabled(false)
	cmp.PaintOver = function(_, w, h)
		local pad = MRP.S(MRP.Space.LG)
		local c1 = w * 0.24
		local c2 = w * 0.44
		local headH, rowH = MRP.S(HEAD_H), MRP.S(ROW_H)
		local is = MRP.S(16)

		 
		MRP.Draw.RoundedBox(c2 - MRP.S(MRP.Space.SM), MRP.S(MRP.Space.XS), w - c2 - pad + MRP.S(MRP.Space.SM) * 2,
			h - MRP.S(MRP.Space.XS) * 2, MRP.S(MRP.Radius.LG), MRP.Color.PrimarySoft)

		draw.SimpleText(MRP.Upper("Seul"), MRP.Font.Label, c1, headH / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(MRP.Upper("En organisation"), MRP.Font.Label, c2, headH / 2, MRP.Color.Accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		for i, r in ipairs(ROWS) do
			local y = headH + (i - 1) * rowH

			MRP.Draw.Box(pad, y, w - pad * 2, MRP.S(1), MRP.Color.BorderSoft)

			local cy = y + rowH / 2
			draw.SimpleText(MRP.Truncate(r[1], MRP.Font.BodyStrong, c1 - pad - MRP.S(MRP.Space.SM)), MRP.Font.BodyStrong,
				pad, cy, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(MRP.Truncate(r[2], MRP.Font.Small, c2 - c1 - MRP.S(MRP.Space.MD)), MRP.Font.Small,
				c1, cy, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			MRP.Icon("check", c2, cy - is / 2, is, MRP.Color.Success)
			draw.SimpleText(MRP.Truncate(r[3], MRP.Font.BodyStrong, w - pad - c2 - is - MRP.S(MRP.Space.SM)), MRP.Font.BodyStrong,
				c2 + is + MRP.S(MRP.Space.SM), cy, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	





	if MRP_Gang.DollarFounding and MRP_Gang.DollarFounding() then
		local fmtGold = MRP_Gold and (MRP_Gold.FormatCourt or MRP_Gold.Format)
		 
		 
		local goldText = fmtGold and fmtGold(MRP_Gang.FoundGold()) or "Gold"
		local upText = fmtGold and fmtGold(MRP_Gang.UpgradeGold()) or "du Gold"
		local dollarText = MRP.Money(MRP_Gang.FoundCost())
		local tiers = MRP_Gang.SlotTiers and MRP_Gang.SlotTiers() or {}
		local fullMembers = MRP_Gang.MaxMembers and MRP_Gang.MaxMembers() or maxMembres
		local topMembers = MRP_Gang.MaxMembersOf and MRP_Gang.MaxMembersOf(#tiers) or fullMembers

		local function locked(key)
			for _, f in ipairs(MRP_Gang.FullFeatures or {}) do
				if f.key == key then return MRP.Settings and MRP.Settings.Get("mrp_gang", f.setting) == true end
			end

			return false
		end

		local base, baseZones = MRP_Gang.BaseMembers(), MRP_Gang.BaseZones()

		 
		local CMP = {
			{ "Nom, tag, couleurs et rangs", "Oui", true, "Oui" },
			{ "Coffre commun et canal /o", "Oui", true, "Oui" },
			{ "Membres", ("%d au plus"):format(base), true,
				topMembers > fullMembers and ("%d, jusqu'à %d avec les places"):format(fullMembers, topMembers)
					or ("%d au plus"):format(fullMembers) },
			{ "Territoires", baseZones > 0 and ("%d au plus"):format(baseZones) or "Aucun", baseZones > 0,
				("%d au plus"):format(maxZones) },
		}

		for _, f in ipairs(MRP_Gang.FullFeatures or {}) do
			local closed = locked(f.key)
			CMP[#CMP + 1] = { f.label, closed and "Non" or "Oui", not closed, "Oui" }
		end

		CMP[#CMP + 1] = { "Passer complète", ("Plus tard si vous voulez, %s"):format(upText), true, "Déjà incluse" }

		local cmp2Title = column:Add("MRPSectionTitle")
		cmp2Title:SetText("Fonder en dollars ou en Gold : l'un ou l'autre")

		local cmpHint = column:Add("MRPLabel")
		cmpHint:SetRole("Small")
		cmpHint:SetColor(MRP.Color.TextSoft)
		cmpHint:SetWrap(true)
		cmpHint:SetAutoHeight(true)
		cmpHint:SetText(("Fonder en Gold (%s) donne tout de suite l'organisation complète : aucun dollar à payer. "
			.. "Fonder en dollars (%s) donne une organisation de base, que vous pourrez passer complète plus tard "
			.. "pour %s."):format(goldText, dollarText, upText))

		local C_HEAD, C_ROW = 58, 42

		local cmp2 = column:Add("MRPPanel")
		cmp2:SetVariant("elevated")
		cmp2:SetRadius(MRP.Radius.XL)
		cmp2:SetTall(MRP.S(C_HEAD + C_ROW * #CMP + MRP.Space.SM))
		cmp2:SetMouseInputEnabled(false)
		cmp2.PaintOver = function(_, w, h)
			local pad = MRP.S(MRP.Space.LG)
			local c1 = w * 0.30
			local c2 = w * 0.62
			local headH, rowH = MRP.S(C_HEAD), MRP.S(C_ROW)
			local is = MRP.S(16)
			local gap = MRP.S(MRP.Space.SM)

			 
			MRP.Draw.RoundedBox(c2 - gap, MRP.S(MRP.Space.XS), w - c2 - pad + gap * 2,
				h - MRP.S(MRP.Space.XS) * 2, MRP.S(MRP.Radius.LG), MRP.Color.PrimarySoft)

			local ty = headH / 2 - MRP.S(9)
			draw.SimpleText(MRP.Upper("En dollars : de base"), MRP.Font.Label, c1, ty, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(dollarText, MRP.Font.Small, c1, ty + MRP.S(20), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(MRP.Upper("En Gold : complète"), MRP.Font.Label, c2, ty, MRP.Color.Accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(goldText .. ", sans dollars", MRP.Font.Small, c2, ty + MRP.S(20), MRP.Color.Accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			for i, r in ipairs(CMP) do
				local y = headH + (i - 1) * rowH

				MRP.Draw.Box(pad, y, w - pad * 2, MRP.S(1), MRP.Color.BorderSoft)

				local cy = y + rowH / 2
				draw.SimpleText(MRP.Truncate(r[1], MRP.Font.BodyStrong, c1 - pad - gap), MRP.Font.BodyStrong,
					pad, cy, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

				MRP.Icon(r[3] and "check" or "close", c1, cy - is / 2, is, r[3] and MRP.Color.Success or MRP.Color.TextMuted)
				draw.SimpleText(MRP.Truncate(r[2], MRP.Font.Small, c2 - c1 - is - gap * 3), MRP.Font.Small,
					c1 + is + gap, cy, r[3] and MRP.Color.Text or MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

				MRP.Icon("check", c2, cy - is / 2, is, MRP.Color.Success)
				draw.SimpleText(MRP.Truncate(r[4], MRP.Font.BodyStrong, w - pad - c2 - is - gap), MRP.Font.BodyStrong,
					c2 + is + gap, cy, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end
	end

	 
	local title = column:Add("MRPSectionTitle")
	title:SetText("Le mur des organisations")

	local directory = MRP_Gang.Directory()

	if #directory == 0 then
		local empty = column:Add("MRPEmptyState")
		empty:SetIcon("search")
		empty:SetTitle("Aucune organisation")
		empty:SetDescription("Aucune organisation n'existe pour l'instant : " ..
			"fondez la première.")

		return
	end

	for _, entry in ipairs(directory) do
		directoryCard(column, entry)
	end
end

