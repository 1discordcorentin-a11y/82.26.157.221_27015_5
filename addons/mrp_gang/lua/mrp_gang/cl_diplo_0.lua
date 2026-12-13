-- oink.industries
-- lua source: addons/mrp_gang/lua/mrp_gang/cl_diplo.lua











local Pages = MRP_Gang.Pages

 
function MRP_Gang.Pacts()
	return MRP.Sync.Get("mrp_gang.pacts") or {}
end

 
 
 
function MRP_Gang.Relation(a, b)
	if not a or not b or a == 0 or b == 0 then return "none" end
	if a == b then return "self" end

	for _, pact in ipairs(MRP_Gang.Pacts()) do
		if (pact.a == a and pact.b == b) or (pact.a == b and pact.b == a) then
			return pact.kind
		end
	end

	return "none"
end

 
function MRP_Gang.RelationTo(ply)
	local mine = MRP_Gang.Mine()

	if not mine or not IsValid(ply) then return "none" end

	local id = ply:GetNWInt("mrp_gang_id", 0)

	if id == 0 then return "none" end

	return MRP_Gang.Relation(mine.id, id)
end

 
function MRP_Gang.RelationColor(relation)
	if relation == "ally" then return MRP.Color.Success end
	if relation == "war" then return MRP.Color.Danger end

	return nil
end

 
 
 

local function timeLeft(ends)
	local left = (ends or 0) - os.time()

	if left <= 0 then return "terminée" end

	return MRP.FormatDuration(left)
end

 
local function warCard(column, state, pact)
	local mineIsA = pact.a == state.id
	local mine = mineIsA and pact.scoreA or pact.scoreB
	local theirs = mineIsA and pact.scoreB or pact.scoreA
	local other = {
		name = mineIsA and pact.bName or pact.aName,
		tag = mineIsA and pact.bTag or pact.aTag,
		color = mineIsA and pact.bColor or pact.aColor,
	}

	local card = column:Add("MRPPanel")
	card:SetVariant("surface")
	card:SetTall(MRP.S(118))

	card.PaintOver = function(_, w, h)
		local pad = MRP.S(MRP.Space.SM)
		local color = MRP_Gang.Color(other.color)

		MRP.Icon("error", pad, pad, MRP.S(20), MRP.Color.Danger)
		draw.SimpleText(("Guerre contre [%s] %s"):format(other.tag, other.name),
			MRP.Font.BodyStrong, pad + MRP.S(28), pad, MRP.Color.Text)

		 
		 
		local scoreY = pad + MRP.S(34)

		draw.SimpleText(tostring(mine), MRP.Font.H2, pad, scoreY, MRP.Color.Success)
		draw.SimpleText("à", MRP.Font.H3, pad + MRP.S(46), scoreY + MRP.S(4),
			MRP.Color.TextSoft)
		draw.SimpleText(tostring(theirs), MRP.Font.H2, pad + MRP.S(74), scoreY, color)

		local lead = mine > theirs and "Vous menez"
			or mine < theirs and "Vous êtes menés"
			or "À égalité"

		draw.SimpleText(("%s, fin dans %s"):format(lead, timeLeft(pact.ends)),
			MRP.Font.Small, pad, h - pad - MRP.S(16), MRP.Color.TextMuted)

		if pact.truce and pact.truce ~= 0 then
			draw.SimpleText(pact.truce == state.id and "Trêve proposée"
				or "Trêve demandée en face", MRP.Font.Small,
				w - pad, pad + MRP.S(2), MRP.Color.Warning, TEXT_ALIGN_RIGHT)
		end
	end

	if not MRP_Gang.Can("DIPLOMACY") then return end

	local truce = vgui.Create("MRPButton", card)
	truce:SetVariant("outline")
	truce:SetButtonSize("sm")
	truce:SetLabel(pact.truce == state.id and "Trêve envoyée"
		or pact.truce ~= 0 and "Accepter la trêve" or "Proposer une trêve")
	truce:SizeToLabel(MRP.Space.MD)
	truce.DoClick = function()
		if pact.truce == state.id then
			return MRP.Notify("Votre trêve attend leur réponse.", "info")
		end

		MRP.Confirm("Trêve",
			pact.truce ~= 0
				and ("Accepter la trêve met fin à la guerre contre %s : personne " ..
					"ne l'emporte, et aucun butin ne change de mains.")
					:format(other.name)
				or ("Proposer une trêve à %s. Elle ne prendra effet que s'ils " ..
					"l'acceptent ; d'ici là, la guerre continue.")
					:format(other.name),
			function() MRP_Gang.Send("truce", { pact = pact.id }) end,
			{ confirmLabel = pact.truce ~= 0 and "Accepter" or "Proposer" })
	end

	card.PerformLayout = function(_, w, h)
		local pad = MRP.S(MRP.Space.SM)

		truce:SetPos(w - truce:GetWide() - pad, h - truce:GetTall() - pad)
	end
end

 
local function allyCard(column, state, pact)
	local mineIsA = pact.a == state.id
	local other = {
		name = mineIsA and pact.bName or pact.aName,
		tag = mineIsA and pact.bTag or pact.aTag,
		color = mineIsA and pact.bColor or pact.aColor,
	}

	local row = column:Add("MRPListItem")
	row:SetTall(MRP.S(56))
	row:SetIcon("shield")
	row:SetLabel(("[%s] %s"):format(other.tag, other.name))
	row:SetMeta("alliés")
	row:SetMetaColor(MRP.Color.Success)
	row:SetCursor(MRP_Gang.Can("DIPLOMACY") and "hand" or "arrow")

	row.DoClick = function()
		if not MRP_Gang.Can("DIPLOMACY") then return end

		MRP.Menu({
			{
				label = "Rompre l'alliance",
				icon = "close",
				variant = "danger",
				onClick = function()
					MRP.Confirm("Rompre l'alliance",
						("L'alliance avec %s prendra fin immédiatement. Ils en " ..
							"seront informés, et pourront de nouveau vous disputer " ..
							"un territoire.")
							:format(other.name),
						function() MRP_Gang.Send("ally_break", { pact = pact.id }) end,
						{ variant = "danger", confirmLabel = "Rompre" })
				end,
			},
		})
	end
end

local function plural(n, one, many) return ("%d %s"):format(n, n > 1 and many or one) end

 
local function count(n, one, many)
	if n == 0 then return "aucune " .. one end

	return plural(n, one, many)
end

 
local function placeholder(parent, icon, title, text) return MRP.UI.Placeholder(parent, icon, title, text) end

 
local function offerCard(body, offer)
	local card = body:Add("MRPPanel")
	card:SetVariant("elevated")
	card:SetTall(MRP.S(68))

	card.PaintOver = function(_, w, h)
		local pad = MRP.S(MRP.Space.SM)
		local s = MRP.S(40)

		MRP.Draw.IconTile("shield", pad, (h - s) / 2, s, false, MRP_Gang.Color(offer.color))

		local x = pad + s + pad

		draw.SimpleText(("[%s] %s"):format(offer.tag, offer.name),
			MRP.Font.BodyStrong, x, h / 2 - MRP.S(11), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(offer.incoming and "vous propose une alliance"
			or "attend votre proposition d'alliance",
			MRP.Font.Small, x, h / 2 + MRP.S(12), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	if not (offer.incoming and MRP_Gang.Can("DIPLOMACY")) then return end

	local actions = vgui.Create("MRPRow", card)
	actions:SetGap(MRP.Space.XS)
	actions:SetAlign("right")

	local deny = actions:Add("MRPButton")
	deny:SetVariant("ghost")
	deny:SetButtonSize("sm")
	deny:SetLabel("Décliner")
	deny:SizeToLabel(MRP.Space.MD)
	deny.DoClick = function()
		MRP_Gang.Send("ally_answer", { pact = offer.id, accept = false })
	end

	 
	 
	local accept = actions:Add("MRPButton")
	accept:SetVariant("success")
	accept:SetButtonSize("sm")
	accept:SetLabel("Accepter")
	accept:SizeToLabel(MRP.Space.MD)
	accept.DoClick = function()
		MRP_Gang.Send("ally_answer", { pact = offer.id, accept = true })
	end

	card.PerformLayout = function(_, w, h)
		local pad = MRP.S(MRP.Space.SM)

		actions:SetSize(MRP.S(220), MRP.S(32))
		actions:SetPos(w - MRP.S(220) - pad, (h - MRP.S(32)) / 2)
	end
end





function Pages.diplo(parent, state)
	local scroll = vgui.Create("MRPScrollPanel", parent)
	scroll:Dock(FILL)

	local column = vgui.Create("MRPColumn", scroll)
	column:Dock(TOP)
	column:SetGap(MRP.Space.SM)

	local wars, allies = {}, {}

	for _, pact in ipairs(MRP_Gang.Pacts()) do
		if pact.a == state.id or pact.b == state.id then
			if pact.kind == "war" then wars[#wars + 1] = pact else allies[#allies + 1] = pact end
		end
	end

	local proposals = state.proposals or {}

	 
	 
	if istable(state.locked) and state.locked.diplo and #wars == 0 and #allies == 0 and #proposals == 0 then
		local empty = column:Add("MRPEmptyState")
		empty:SetIcon("lock")
		empty:SetTitle("Réservé à l'organisation complète")
		empty:SetDescription("Les guerres et les alliances s'ouvrent quand l'organisation passe en organisation "
			.. "complète : un membre peut l'améliorer depuis l'accueil, ou dans la boutique Gold (rayon Organisation).")

		return
	end

	local can = MRP_Gang.Can("DIPLOMACY")
	local incoming = 0

	for _, offer in ipairs(proposals) do if offer.incoming then incoming = incoming + 1 end end

	 
	do
		local head = column:Add("MRPCard")
		head:SetVariant("elevated")

		local tag, tone

		if incoming > 0 then
			tag, tone = plural(incoming, "proposition", "propositions"), "brand"
		elseif #wars > 0 then
			tag, tone = "En guerre", "danger"
		else
			tag, tone = "En paix", "success"
		end

		local summary = ("%s, %s"):format(count(#wars, "guerre", "guerres"), count(#allies, "alliance", "alliances"))

		head:SetHeading("flag", "Diplomatie", summary:sub(1, 1):upper() .. summary:sub(2), tag, tone)

		if not can then
			placeholder(head:Body(), "lock", "Rang insuffisant",
				"Votre rang ne permet pas d'engager l'organisation : vous suivez ses pactes.")
		end
	end

	 
	if #proposals > 0 then
		local card = column:Add("MRPCard")
		card:SetHeading("message", "Propositions", "Alliances en attente d'une réponse",
			tostring(#proposals), "brand")

		for _, offer in ipairs(proposals) do offerCard(card:Body(), offer) end
	end

	 
	do
		local grid = column:Add("MRPGrid")
		grid:SetColumns(2)
		grid:SetGap(MRP.Space.SM)

		local warsCard = grid:Add("MRPCard")
		warsCard:SetHeading("error", "Guerres", "Le perdant cède une part de son coffre",
			#wars > 0 and ("%d en cours"):format(#wars) or "Aucune", #wars > 0 and "danger" or "neutral",
			MRP.Color.Danger)

		if #wars == 0 then
			placeholder(warsCard:Body(), "error", "Aucune guerre",
				can and "Déclarez-la depuis « Traiter avec », plus bas" or "Seul un gradé peut la déclarer")
		else
			for _, pact in ipairs(wars) do warCard(warsCard:Body(), state, pact) end
		end

		local alliesCard = grid:Add("MRPCard")
		alliesCard:SetHeading("shield", "Alliances", "Un allié ne vous dispute pas un territoire",
			#allies > 0 and tostring(#allies) or "Aucune", #allies > 0 and "success" or "neutral",
			MRP.Color.Success)

		if #allies == 0 then
			placeholder(alliesCard:Body(), "shield", "Aucune alliance",
				can and "Proposez-la depuis « Traiter avec », plus bas" or "Seul un gradé peut la proposer")
		else
			for _, pact in ipairs(allies) do allyCard(alliesCard:Body(), state, pact) end
		end
	end

	if not can then return end

	 
	local directory = MRP_Gang.Directory()
	local others = 0

	for _, entry in ipairs(directory) do
		if entry.id ~= state.id then others = others + 1 end
	end

	local deal = column:Add("MRPCard")
	deal:SetHeading("users", "Traiter avec", "Les organisations déclarées publiquement",
		others > 0 and tostring(others) or nil, "neutral")

	local body = deal:Body()

	for _, entry in ipairs(directory) do
		if entry.id ~= state.id then
			local relation = MRP_Gang.Relation(state.id, entry.id)
			local row = body:Add("MRPListItem")
			row:SetIcon("users")
			row:SetLabel(("[%s] %s"):format(entry.tag, entry.name))
			row:SetMeta(relation == "war" and "en guerre"
				or relation == "ally" and "alliés" or plural(entry.members, "membre", "membres"))

			if relation == "war" then row:SetMetaColor(MRP.Color.Danger)
			elseif relation == "ally" then row:SetMetaColor(MRP.Color.Success) end

			row.DoClick = function()
				local items = {}

				if relation == "none" then
					items[#items + 1] = {
						label = "Proposer une alliance",
						icon = "shield",
						onClick = function()
							MRP_Gang.Send("ally_offer", { gang = entry.id })
						end,
					}

					items[#items + 1] = {
						label = "Déclarer la guerre",
						icon = "error",
						variant = "danger",
						onClick = function()
							MRP.Confirm("Déclarer la guerre",
								("La guerre contre %s commence immédiatement : ils " ..
									"n'ont pas leur mot à dire. Elle durera %s, et " ..
									"le perdant laissera %d %% de son coffre au " ..
									"vainqueur.")
									:format(entry.name,
										MRP.FormatDuration(MRP_Gang.WarDuration()),
										math.floor(MRP_Gang.WarLoot() * 100)),
								function() MRP_Gang.Send("war", { gang = entry.id }) end,
								{ variant = "danger", confirmLabel = "Déclarer" })
						end,
					}
				else
					items[#items + 1] = {
						label = relation == "war" and "Déjà en guerre" or "Déjà alliés",
						enabled = false,
					}
				end

				MRP.Menu(items)
			end
		end
	end

	if others == 0 then
		placeholder(body, "search", "Personne avec qui traiter",
			"Seules les organisations déclarées publiquement apparaissent ici")
	end
end

