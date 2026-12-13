-- oink.industries
-- lua source: addons/mrp_gang/lua/mrp_gang/cl_outfit.lua




















local Pages = MRP_Gang.Pages

local VARIANTS = { m = "hommes", f = "femmes" }

 
 
 

local function outfitState()
	local state = MRP_Gang.State

	return state and state.outfit or nil
end

 
 
 
function MRP_Gang.OutfitForMe()
	local o = outfitState()

	if not o or not o.enabled or MRP_Gang.Asleep() then return nil end

	local sex = o.mine and o.mine.sex
	local v = sex and o[sex]

	return v and v.data or nil
end

 
 
 
 
function MRP_Gang.LiveryForMe()
	local o = outfitState()

	if not o or not o.enabled or MRP_Gang.Asleep() then return nil end

	local liv = o.livery

	if not (liv and liv.enabled and istable(liv.lines)) then return nil end

	local out, n = {}, 0

	for _, l in ipairs(liv.lines) do
		if not l.free and isstring(l.id) and isstring(l.code) then
			out[l.id] = l.code
			n = n + 1
		end
	end

	return n > 0 and out or nil
end

local function imposes(data, kind, id)
	local libre = data.libre or {}

	if kind == "vet" then
		for _, slot in ipairs(MRP_Char and MRP_Char.Slots or {}) do
			if data[slot] == id and not libre[slot] then return true end
		end

		return false
	end

	for slot, e in pairs(data.acc or {}) do
		if e.id == id and not libre[slot] then return true end
	end

	return false
end

 
 
 
 
function MRP_Gang.OutfitCover(lines)
	local o, data = outfitState(), MRP_Gang.OutfitForMe()

	if not data or not o.pays or not istable(lines) then return 0 end

	local eligible = 0

	for _, line in ipairs(lines) do
		if line.cur == "money" and imposes(data, line.kind, line.id) then
			eligible = eligible + math.max(0, tonumber(line.price) or 0)
		end
	end

	return math.max(0, math.min(eligible, o.mine and o.mine.left or 0, MRP_Gang.State.vault or 0))
end

local function acc() return MRP_Accessories end












local SLOT_ICON = { haut = "clothes_top", dessous = "layers", bas = "clothes_bottom" }
local ACC_ICON = {
	head = "hat", eyes = "eye", face = "smiley", neck = "star",
	wrist_l = "star", wrist_r = "star", torso = "shield", back = "bag",
}

local function slotsOf(data)
	local out = {}
	local libre = (data and data.libre) or {}

	for _, slot in ipairs(MRP_Char and MRP_Char.Slots or { "haut", "dessous", "bas" }) do
		local id = data and data[slot]
		local it = id and MRP_Char and MRP_Char.Item(id)

		local top = out[1]

		if slot == "dessous" then
			if top and top.slot == "haut" and top.name and it then top.under = it.name end
		else
			out[#out + 1] = {
				slot = slot, kind = "vet", icon = SLOT_ICON[slot] or "user", id = id,
				where = MRP_Char and MRP_Char.SlotLabel and MRP_Char.SlotLabel[slot] or slot,
				name = id and (it and it.name or ("Article " .. id)) or nil,
				free = libre[slot] == true,
			}
		end
	end

	local A = acc()

	for _, slot in ipairs(A and A.Slots or {}) do
		local e = data and (data.acc or {})[slot]

		if e then
			local item = A.Get(e.id)

			out[#out + 1] = {
				slot = slot, kind = "acc", icon = ACC_ICON[slot] or "sparkle", id = e.id,
				where = A.SlotNames and A.SlotNames[slot] or slot,
				name = item and item.name or e.id,
				free = libre[slot] == true,
			}
		end
	end

	return out
end

 
 
 

local function wear() MRP_Gang.Send("outfit_wear", {}) end
local function restore() MRP_Gang.Send("outfit_restore", {}) end

local function button(row, text, icon, variant, fn)
	local b = row:Add("MRPButton")
	b:SetLabel(text)
	b:SetIcon(icon)
	if variant then b:SetVariant(variant) end
	b:SizeToLabel()
	b.DoClick = fn

	return b
end

 
 
 
 
 
 
 
 

 
local Draw = MRP.Draw

local function dashed(x, y, w, h, r, col) Draw.Dashed(x, y, w, h, r, col) end
local function pill(text, tone, right, cy) return Draw.Pill(text, tone, right, cy) end
local function iconTile(icon, x, y, s, empty) Draw.IconTile(icon, x, y, s, empty) end

 
local function card(parent, variant)
	local c = parent:Add("MRPCard")
	if variant then c:SetVariant(variant) end

	return c, c:Body()
end

 
local function heading(body, icon, title, sub, tag, tone)
	local head = body:Add("Panel")
	head:SetTall(MRP.S(sub and 48 or 40))
	head:SetMouseInputEnabled(false)

	head.Paint = function(_, w, h) Draw.CardHeading(w, h, icon, title, sub, tag, tone) end

	return head
end

 
local function note(body, text, color)
	local l = body:Add("MRPLabel")
	l:SetRole("Small")
	l:SetWrap(true)
	l:SetAutoHeight(true)
	l:SetColor(color or MRP.Color.TextMuted)
	l:SetText(text)

	return l
end

 
 
 
 
 
 
 
local function slotTile(parent, p, state, empty, click, tip)
	local t = parent:Add("DButton")
	t:SetText("")
	t:SetTall(MRP.S(60))

	if click then
		t.DoClick = click
		if tip then t:MRPTooltip(tip, "top") end
	else
		t:SetCursor("arrow")
	end

	t.Paint = function(self, w, h)
		local r = MRP.S(MRP.Radius.MD)
		local pad = MRP.S(MRP.Space.SM)
		local s = MRP.S(38)
		local filled = p.name ~= nil

		if filled then
			local hover = click and self:IsHovered()

			MRP.Draw.RoundedBox(0, 0, w, h, r, hover and MRP.Color.ControlBgHover or MRP.Color.Elevated)
			MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.BorderSoft)
		else
			dashed(0, 0, w, h, r, MRP.Color.Border)
		end

		 
		if p.swatch then
			MRP.Draw.RoundedBox(pad, (h - s) / 2, s, s, MRP.S(MRP.Radius.SM), p.swatch)
			MRP.Draw.Outline(pad, (h - s) / 2, s, s, MRP.S(MRP.Radius.SM), MRP.S(MRP.Stroke.Hair), MRP.Color.Border)
		else
			iconTile(p.icon, pad, (h - s) / 2, s, not filled)
		end

		local x = pad + s + pad
		local right = w - pad

		if state then right = right - pill(state[1], state[2], right, h / 2) - pad end

		local room = right - x

		MRP.Draw.Text(MRP.Upper(p.where), MRP.Font.Micro, x, h / 2 - MRP.S(10),
			MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if filled then
			local name = MRP.Truncate(p.name, MRP.Font.BodyStrong, room)

			MRP.Draw.Text(name, MRP.Font.BodyStrong, x, h / 2 + MRP.S(11), MRP.Color.Text,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			 
			if p.under then
				surface.SetFont(MRP.Font.BodyStrong)

				local nx = x + surface.GetTextSize(name) + MRP.S(MRP.Space.XS)
				local left = right - nx

				if left > MRP.S(60) then
					MRP.Draw.Text(MRP.Truncate("(" .. p.under .. " dessous)", MRP.Font.Small, left), MRP.Font.Small,
						nx, h / 2 + MRP.S(11), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
			end
		else
			MRP.Draw.Text(MRP.Truncate(empty or "À définir", MRP.Font.Small, room), MRP.Font.Small,
				x, h / 2 + MRP.S(11), MRP.Color.TextDisabled, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	return t
end

 
 
 
local function figure(parent, data, mine)
	local worn = MRP_Char and MRP_Char.Worn
	local live = mine and data and worn and worn.has and worn.face and vgui.GetControlTable("MRPCharPreview")

	local box = vgui.Create("Panel", parent)
	box:SetMouseInputEnabled(live and true or false)

	box.Paint = function(_, w, h)
		local r = MRP.S(MRP.Radius.MD)

		if live then
			MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Sunken)

			return
		end

		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Sunken)

		local s = math.floor(math.min(w, h) * 0.34)

		MRP.Icon("user", (w - s) / 2, h / 2 - s / 2 - MRP.S(14), s, data and MRP.Color.TextMuted or MRP.Color.TextDisabled)
		MRP.Draw.Text(data and "Aperçu sur un personnage de ce sexe" or "Silhouette à définir",
			MRP.Font.Micro, w / 2, h / 2 + s / 2, MRP.Color.TextDisabled, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end

	if live then
		local look = table.Copy(worn.outfit or {})

		for _, slot in ipairs(MRP_Char.Slots) do
			if data[slot] and not (data.libre or {})[slot] then look[slot] = data[slot] end
		end

		local model = vgui.Create("MRPCharPreview", box)
		model:Dock(FILL)
		model:SetCharacter(worn.face, look, worn.tints)
		model:SetFraming("corps")
	end

	return box
end

 
 
 
local function variantCard(grid, o, variant, ctx)
	local v = o[variant]
	local data = v and v.data
	local mine = variant == ctx.sex
	local have = mine and ctx.have or nil
	local manage = ctx.manage

	local c, body = card(grid)

	local tag, tone

	if mine then
		tag, tone = "Votre tenue", "brand"
	elseif data then
		tag, tone = "Définie", "success"
	else
		tag, tone = "À définir", "neutral"
	end

	local sub = data and (v.by and v.by ~= "" and ("Posée par %s"):format(v.by) or "Tenue posée")
		or "Un gradé la pose en portant la tenue"

	heading(body, "user", ("Tenue des %s"):format(VARIANTS[variant]), sub, tag, tone)

	 
	local split = body:Add("Panel")
	local left = figure(split, data, mine)
	local right = vgui.Create("MRPColumn", split)
	right:SetGap(MRP.Space.XS)

	for _, p in ipairs(slotsOf(data)) do
		local state, click, tip

		if p.name then
			if p.free then
				state = { "Au choix", "neutral" }
			elseif have and have[p.slot] == true then
				state = { "Possédée", "success" }
			elseif have then
				state = { "Manquante", "warning" }
			else
				state = { "Imposée", "neutral" }
			end

			if manage then
				tip = p.free and "Rendre cette pièce imposée" or "Laisser cette pièce au choix de chacun"
				click = function()
					MRP_Gang.Send("outfit_free", { sex = variant, slot = p.slot, free = not p.free })
				end
			end
		end

		slotTile(right, p, state, data and "Libre : chacun garde la sienne" or "À définir", click, tip)
	end

	 
	local hasAcc = false

	for _, p in ipairs(slotsOf(data)) do if p.kind == "acc" then hasAcc = true break end end

	if not hasAcc then
		slotTile(right, { icon = "hat", where = "Accessoires" }, nil,
			data and "Aucun accessoire imposé" or "À définir")
	end

	split.PerformLayout = function(self, w)
		local gap = MRP.S(MRP.Space.SM)
		local lw = math.Clamp(math.floor(w * 0.34), MRP.S(120), MRP.S(220))

		right:SetPos(lw + gap, 0)
		right:SetWide(w - lw - gap)

		local h = math.max(right:GetTall(), MRP.S(240))

		left:SetPos(0, 0)
		left:SetSize(lw, h)

		if self:GetTall() ~= h then
			self:SetTall(h)
			body:InvalidateLayout()
		end
	end

	 
	if manage and (mine or data) then
		local row = body:Add("MRPRow")
		row:SetGap(MRP.Space.XS)
		row:SetAlign("right")

		if data then
			button(row, "Effacer", "trash", "ghost", function()
				MRP.Confirm("Effacer la tenue",
					("La tenue des %s sera effacée. Ceux qui la portent la gardent sur eux."):format(VARIANTS[variant]),
					function() MRP_Gang.Send("outfit_clear", { sex = variant }) end,
					{ confirmLabel = "Effacer", variant = "danger" })
			end)
		end

		if mine then
			local take = button(row, data and "Remplacer par ma tenue" or "Prendre ma tenue actuelle", "user",
				data and "outline" or "secondary", function()
					if data then
						MRP.Confirm("Remplacer la tenue",
							("La tenue des %s sera remplacée par ce que vous portez."):format(VARIANTS[variant]),
							function() MRP_Gang.Send("outfit_take", {}) end, { confirmLabel = "Remplacer" })
					else
						MRP_Gang.Send("outfit_take", {})
					end
				end)
			take:SetEnabled(not ctx.asleep)
			take:MRPTooltip("Enregistre ce que vous portez, accessoires compris, comme tenue de votre sexe.", "top")
		end
	end

	return c
end

 
 
 

function Pages.outfit(parent, state)
	local scroll = vgui.Create("MRPScrollPanel", parent)
	scroll:Dock(FILL)

	local column = vgui.Create("MRPColumn", scroll)
	column:Dock(TOP)
	column:SetGap(MRP.Space.SM)

	local o = state.outfit

	if not o or not o.enabled then
		local empty = column:Add("MRPEmptyState")
		empty:SetIcon("palette")
		empty:SetTitle("Pas de couleurs d'organisation")
		empty:SetDescription(o and isstring(o.locked) and o.locked or "Les couleurs d'organisation sont désactivées sur ce serveur.")

		return
	end

	 
	local tenueOn = o.tenue ~= false

	local mine = o.mine or {}
	local sex = mine.sex
	local ctx = {
		sex = sex, have = mine.have or {}, manage = MRP_Gang.Can("OUTFIT"), asleep = MRP_Gang.Asleep(),
	}
	local myData = sex and o[sex] and o[sex].data

	 
	local imposed, owned = 0, 0

	if myData then
		for _, p in ipairs(slotsOf(myData)) do
			if p.name and not p.free then
				imposed = imposed + 1
				if ctx.have[p.slot] == true then owned = owned + 1 end
			end
		end
	end

	local missing = imposed - owned

	 
	if tenueOn then
		local hero = column:Add("MRPPanel")
		hero:SetVariant("elevated")
		hero:SetTall(MRP.S(92))

		local sub, tag, tone

		if ctx.asleep then
			sub, tag, tone = "Votre métier impose sa tenue : celle de l'organisation attend la fin du service.",
				"En service", "warning"
		elseif not sex then
			sub, tag, tone = "Choisissez d'abord un personnage.", "Sans personnage", "neutral"
		elseif not myData then
			sub, tag, tone = ("Pas encore de tenue pour les %s."):format(VARIANTS[sex]), "À définir", "neutral"
		elseif missing > 0 then
			sub = ("%d pièce%s imposée%s, %d possédée%s."):format(imposed, imposed > 1 and "s" or "",
				imposed > 1 and "s" or "", owned, owned > 1 and "s" or "")
			tag, tone = ("%d manquante%s"):format(missing, missing > 1 and "s" or ""), "warning"
		else
			sub = ("Vous avez les %d pièce%s de la tenue."):format(imposed, imposed > 1 and "s" or "")
			tag, tone = "Complète", "success"
		end

		local actions = vgui.Create("MRPRow", hero)
		actions:SetGap(MRP.Space.XS)
		actions:SetAlign("right")

		local put = button(actions, "Mettre la tenue", "user", nil, wear)
		put:SetEnabled(myData ~= nil and not ctx.asleep)

		local back = button(actions, "Reprendre ma tenue", "refresh", "outline", restore)
		back:SetEnabled(mine.backup == true and not ctx.asleep)

		hero.PerformLayout = function(_, w, h)
			local pad = MRP.S(MRP.Space.MD)
			local aw = put:GetWide() + back:GetWide() + MRP.S(MRP.Space.XS)

			actions:SetSize(aw, h - pad * 2)
			actions:SetPos(w - pad - aw, pad)
		end

		hero.PaintOver = function(_, w, h)
			local pad = MRP.S(MRP.Space.MD)
			local s = MRP.S(56)

			iconTile("clothes_top", pad, (h - s) / 2, s, myData == nil)

			local x = pad + s + MRP.S(MRP.Space.MD)
			local right = w - pad - actions:GetWide() - MRP.S(MRP.Space.LG)

			MRP.Draw.Text("Tenue de l'organisation", MRP.Font.H3, x, h / 2 - MRP.S(14),
				MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			surface.SetFont(MRP.Font.H3)

			local tw = surface.GetTextSize("Tenue de l'organisation")

			 
			surface.SetFont(MRP.Font.Micro)

			local pw = surface.GetTextSize(tag) + MRP.S(18)

			pill(tag, tone, x + tw + MRP.S(MRP.Space.SM) + pw, h / 2 - MRP.S(14))

			MRP.Draw.Text(MRP.Truncate(sub, MRP.Font.Small, right - x), MRP.Font.Small, x, h / 2 + MRP.S(14),
				MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	 
	if tenueOn then
		local grid = column:Add("MRPGrid")
		grid:SetColumns(2)
		grid:SetGap(MRP.Space.SM)

		local order = sex == "f" and { "f", "m" } or { "m", "f" }

		for _, variant in ipairs(order) do variantCard(grid, o, variant, ctx) end
	end

	 
	MRP_Gang.LiveryCards(column, o.livery, ctx)

	 
	local extras = column:Add("MRPGrid")
	extras:SetGap(MRP.Space.SM)

	if tenueOn and myData then
		local _, body = card(extras)

		if missing > 0 then
			heading(body, "bag", ("Il vous manque %d pièce%s"):format(missing, missing > 1 and "s" or ""),
				"Chez un vendeur de vêtements", "À acheter", "warning")
			note(body, "Le bouton « Tenue de mon organisation », en haut de la boutique, met d'un clic les pièces " ..
				"manquantes dans votre panier.")
		else
			heading(body, "check", "Rien ne vous manque", "Toutes les pièces imposées sont à vous", "Complète", "success")
			note(body, "« Mettre la tenue » enfile les pièces de l'organisation ; « Reprendre ma tenue » rend la vôtre.")
		end
	end

	if tenueOn and ctx.manage then
		local _, body = card(extras)
		local wait = math.max(0, (o.callIn or 0) - math.floor(RealTime() - (o.at or RealTime())))

		heading(body, "bell", "Appel en tenue", "Tous les membres connectés", wait > 0 and ("%d s"):format(wait) or nil,
			"neutral")
		note(body, "Chaque membre reçoit une invitation à se mettre en tenue, qu'il accepte d'un clic.")

		local row = body:Add("MRPRow")
		row:SetAlign("right")

		local call = button(row, "Lancer l'appel", "bell", "secondary", function() MRP_Gang.Send("outfit_call", {}) end)
		call:SetEnabled((o.m or o.f) ~= nil and wait <= 0 and not ctx.asleep)

		if not (o.m or o.f) then call:MRPTooltip("Posez d'abord une tenue.", "top") end
	end

	local leader = MRP_Gang.IsLeader()
	local capMax = o.capMax or 0

	if leader or (o.pays and capMax > 0) then
		local _, body = card(extras)
		local cap = math.min(o.cap or 0, capMax)

		if capMax <= 0 then
			heading(body, "wallet", "Le coffre paie les couleurs", "Désactivé par le serveur", "Fermé", "neutral")
			note(body, "Chacun paie sa tenue et sa peinture : le serveur ne permet pas au coffre de les payer.")
		elseif leader then
			heading(body, "wallet", "Le coffre paie les couleurs",
				("Plafond : %s par membre et par semaine"):format(MRP.Money(cap)),
				o.pays and "Actif" or "Inactif", o.pays and "success" or "neutral")

			 
			local line = body:Add("MRPRow")
			line:SetAlign("left")

			local toggle = line:Add("MRPToggle")
			toggle:SetLabel("Le coffre paie la tenue et la peinture")
			surface.SetFont(MRP.Font.Body)
			toggle:SetWide(surface.GetTextSize("Le coffre paie la tenue et la peinture") + MRP.S(MRP.Space.MD + 40 + 4))
			toggle:SetChecked(o.pays == true, true)
			toggle.OnChange = function(_, on)
				MRP_Gang.Send("outfit_policy", { pays = on, cap = o.cap or 0 })
			end

			note(body, ("Les pièces imposées de la tenue et les couches imposées de la peinture, en dollars : au plus " ..
				"%s par membre et par semaine, tenue et voitures comprises. La main-d'œuvre et le Gold restent à la " ..
				"charge du membre."):format(MRP.Money(capMax)))

			local row = body:Add("MRPRow")
			row:SetAlign("right")

			button(row, "Changer le plafond", "money", "outline", function()
				MRP.Prompt("Plafond des couleurs", "Montant par membre et par semaine", function(value)
					local amount = math.Clamp(math.floor(tonumber(value) or 0), 0, capMax)

					MRP_Gang.Send("outfit_policy", { pays = o.pays == true, cap = amount })
				end, {
					numeric = true, min = 0, max = capMax, confirmLabel = "Enregistrer",
					subtitle = ("Au plus %s, réglage du serveur."):format(MRP.Money(capMax)),
				})
			end)
		else
			heading(body, "wallet", "Le coffre paie vos couleurs",
				("Il vous reste %s cette semaine"):format(MRP.Money(mine.left or 0)), "Actif", "success")
			note(body, ("Les pièces de la tenue et les couches de peinture imposées, en dollars, sont prises sur le " ..
				"coffre, jusqu'à %s par semaine. La main-d'œuvre et le Gold restent à votre charge."):format(MRP.Money(cap)))
		end
	end

	 
	local n = #extras:GetChildren()

	if n == 0 then extras:Remove() else extras:SetColumns(n) end
end

 
MRP_Gang.OnChange("mrp_gang.Outfit", function()
	local o = outfitState()

	if o and not o.at then o.at = RealTime() end
end)

 
 
 

net.Receive("mrp_gang.OutfitCall", function()
	local from = MRP.Net.ReadString(64)
	local gang = MRP.Net.ReadString(MRP_Gang.Limits.NameMax)
	local ttl = net.ReadUInt(8)
	local until_ = RealTime() + ttl

	if MRP.Play then MRP.Play("Notify") end

	MRP.Confirm("Appel en tenue", ("%s demande aux membres de « %s » de se mettre en tenue."):format(from, gang),
		function()
			if RealTime() > until_ then return MRP.Notify("L'appel en tenue a expiré.", "info") end

			wear()
		end, { confirmLabel = "Mettre la tenue", cancelLabel = "Plus tard" })
end)

 
 
 

local function provide()
	if not (MRP_Context and MRP_Context.Provide) then return end

	MRP_Context.Provide("mrp_gang.outfit", {
		label = "Tenue d'organisation", icon = "user", order = 40,
		canSee = function(ply)
			local worn = MRP_Char and MRP_Char.Worn

			return IsValid(ply) and ply:Alive() and MRP_Gang.OutfitForMe() ~= nil
				and not (worn and worn.civil == false)
		end,
		run = wear,
		pills = function()
			local o = outfitState()

			return {
				{ label = "Mettre la tenue de l'organisation", icon = "user", run = wear },
				{ label = "Reprendre ma tenue", icon = "refresh", run = restore,
					disabled = not (o and o.mine and o.mine.backup) },
			}
		end,
	})
end

provide()
hook.Add("Initialize", "mrp_gang.OutfitContext", function() timer.Simple(0, provide) end)

 
 
 
 
 
 
 

 
 
 
local swatchMemo = {}

local function swatchOf(id, code)
	local key = id .. ":" .. code

	if swatchMemo[key] ~= nil then return swatchMemo[key] or nil end

	local T = MRP_Tuning
	local spec = T and T.ParsePaint and T.ParsePaint(id, code)
	local hex = istable(spec) and (spec.a or spec.hex) or nil
	local rgb = hex and T.HexRGB and T.HexRGB(hex)
	local col = rgb and Color(rgb[1], rgb[2], rgb[3]) or false

	swatchMemo[key] = col

	return col or nil
end

local LIVERY_ICON = { glass = "eye", pattern = "layers", neon = "sparkle", headlight = "sun", smoke = "sparkle" }

local function takeFrom(cars, replacing)
	local choices = {}

	for _, car in ipairs(cars or {}) do
		choices[#choices + 1] = { label = car.name, data = car.id, icon = "palette" }
	end

	if #choices == 0 then
		return MRP.Notify("Vous n'avez aucune voiture personnelle à prendre pour modèle.", "info")
	end

	MRP.Choose(replacing and "Remplacer les couleurs" or "Prendre les couleurs d'une voiture", choices,
		function(_, _, id) MRP_Gang.Send("livery_take", { vehicle = id }) end, {
			subtitle = "La carrosserie posée sur cette voiture (peinture, motif, vitres, lumières, stickers) " ..
				"devient celle de l'organisation. La livrée d'usine ne se partage pas.",
			confirmLabel = replacing and "Remplacer" or "Prendre",
		})
end

function MRP_Gang.LiveryCards(column, liv, ctx)
	if not (liv and liv.enabled) then return end

	local lines = istable(liv.lines) and liv.lines or {}
	local has = #lines > 0
	local manage = ctx.manage and not ctx.asleep
	local imposed = 0

	for _, l in ipairs(lines) do if not l.free then imposed = imposed + 1 end end

	 
	do
		local _, body = card(column)

		local sub = has and (isstring(liv.by) and liv.by ~= "" and ("Posées par %s"):format(liv.by) or "Couleurs posées")
			or "Un gradé les reprend sur une de ses voitures"
		local tag = has and ("%d imposée%s"):format(imposed, imposed > 1 and "s" or "") or "À définir"

		heading(body, "palette", "Couleurs des véhicules", sub, tag, has and "success" or "neutral")

		local grid = body:Add("MRPGrid")
		grid:SetColumns(2)
		grid:SetGap(MRP.Space.XS)

		if has then
			for _, l in ipairs(lines) do
				local click, tip

				if manage then
					tip = l.free and "Rendre cette couche imposée" or "Laisser cette couche au choix de chacun"
					click = function() MRP_Gang.Send("livery_free", { layer = l.id, free = not l.free }) end
				end

				local p = {
					where = l.layer or l.id, name = l.name or l.code,
					icon = l.sticker and "image" or LIVERY_ICON[l.id] or "palette",
					swatch = swatchOf(l.id, l.code),
				}

				slotTile(grid, p, l.free and { "Au choix", "neutral" } or { "Imposée", "neutral" }, nil, click, tip)
			end
		else
			 
			for _, e in ipairs({
				{ "palette", "Couleur principale" }, { "layers", "Motif" }, { "image", "Stickers" }, { "sparkle", "Néons" },
			}) do
				slotTile(grid, { icon = e[1], where = e[2] }, nil, "À définir")
			end
		end

		if manage then
			local row = body:Add("MRPRow")
			row:SetGap(MRP.Space.XS)
			row:SetAlign("right")

			if has then
				button(row, "Effacer", "trash", "ghost", function()
					MRP.Confirm("Effacer les couleurs des véhicules",
						"Les couleurs des véhicules seront effacées. Les voitures déjà peintes le restent.",
						function() MRP_Gang.Send("livery_clear", {}) end,
						{ confirmLabel = "Effacer", variant = "danger" })
				end)
			end

			local take = button(row, has and "Remplacer d'après une voiture" or "Prendre les couleurs d'une voiture",
				"palette", has and "outline" or "secondary", function() takeFrom(liv.cars, has) end)
			take:MRPTooltip("Reprend ce qui est posé sur une de vos voitures à la cabine de peinture.", "top")
		end
	end

	 
	if has and imposed > 0 then
		local _, body = card(column)
		local cars = istable(liv.cars) and liv.cars or {}
		local ready = 0

		for _, car in ipairs(cars) do if (car.missing or 0) == 0 then ready = ready + 1 end end

		heading(body, "palette", "Mes voitures", "À la cabine de peinture d'un atelier",
			#cars > 0 and ("%d / %d aux couleurs"):format(ready, #cars) or "Aucune voiture",
			#cars > 0 and ready == #cars and "success" or "neutral")

		if #cars > 0 then
			local grid = body:Add("MRPGrid")
			grid:SetColumns(2)
			grid:SetGap(MRP.Space.XS)

			for _, car in ipairs(cars) do
				local n = car.missing or 0

				slotTile(grid, { icon = "palette", where = "Voiture", name = car.name },
					n == 0 and { "Aux couleurs", "success" }
						or { ("%d à poser"):format(n), "warning" })
			end
		end

		note(body, "Dans la cabine de peinture, le bouton « Couleurs de l'orga » met les couches imposées au projet : " ..
			"vous voyez le résultat et le prix avant de valider. Une teinte déjà débloquée ne coûte que la pose ; " ..
			"ce que le modèle ne porte pas (seconde zone, jantes d'un bloc) est laissé de côté.")
	end
end

