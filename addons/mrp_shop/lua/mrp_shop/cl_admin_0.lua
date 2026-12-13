-- oink.industries
-- lua source: addons/mrp_shop/lua/mrp_shop/cl_admin.lua


















local Shop = MRP_Shop
local S = MRP.S

local OP = { RESET_ALL = 0, SET = 1, RESET = 2, PROMO = 3, PROMO_END = 4, OFF = 5, STAR = 6, HIDE = 7 }

Shop.AdminMode = Shop.AdminMode or false

function Shop.IsAdmin()
	return Shop.Data ~= nil and Shop.Data.admin == true
end

local function gold(ug) return MRP_Gold.Format(ug) end

 
 
 

local function send(key, op, write)
	net.Start("mrp_shop.PriceSet")
		MRP.Net.WriteString(key, 96)
		net.WriteUInt(op, 3)
		if write then write() end
	net.SendToServer()
end

 
local function parseGold(raw)
	raw = string.gsub(string.lower(tostring(raw or "")), "[%sg]", "")
	raw = string.gsub(raw, ",", ".")

	local n = tonumber(raw)
	if not n or n ~= n then return nil end

	return Shop.RoundPrice(n * 1000000)
end

local function goldInput(ug)
	return (string.format("%.4f", (ug or 0) / 1000000):gsub("0+$", ""):gsub("%.$", ""):gsub("%.", ","))
end

 
 
 

 
 
 
function Shop.AdminState(it)
	local e = Shop.PriceEntry(it.k) or {}
	local base = it.b
	local regular = e.p or base
	local ultra = Shop.RegularPrice(Shop.UltraKey, (Shop.ItemByKey(Shop.UltraKey) or {}).b)
	local cap, share = Shop.CapFor(it.s, ultra)

	return {
		base = base,
		regular = regular,
		current = it.p,
		entry = e,
		promo = Shop.PromoActive(e),
		cap = cap,
		share = share,
		editable = base ~= nil,
	}
end

 
function Shop.AdminBadges(it, out)
	if not Shop.AdminMode then return end

	local layout = Shop.Layout()
	local e = Shop.PriceEntry(it.k)

	if it.r then out[#out + 1] = { "Retiré", MRP.Color.Danger, MRP.Color.DangerSoft } end
	if Shop.Flags(layout, it.k).hide then out[#out + 1] = { "Masqué", MRP.Color.Warning, MRP.Color.WarningSoft } end
	if Shop.SectionOff(layout, it.s) then out[#out + 1] = { "Rayon fermé", MRP.Color.Warning, MRP.Color.WarningSoft } end
	if e and e.p then out[#out + 1] = { "Prix modifié", MRP.Color.Text, MRP.Color.PrimarySoft } end
	if it.b == nil and it.s ~= "packs" then out[#out + 1] = { "Prix de l'addon", MRP.Color.TextMuted, MRP.Color.ControlBg } end
end

 
 
 

local function askPrice(it, st)
	local floor = Shop.FloorFor(st.base)
	local sub = ("Le prix que vous voulez, jusqu'à %s. Il vaut partout : boutique, PNJ, roue."):format(gold(Shop.PriceMax))

	MRP.Prompt(("Prix de « %s »"):format(it.n or it.k), ("Prix en Gold (origine : %s)"):format(gold(st.base)),
		function(raw)
			local ug = parseGold(raw)

			if not ug or ug < floor or ug > Shop.PriceMax then
				MRP.Play("Warning")
				return MRP.Notify(("Prix entre %s et %s."):format(gold(floor), gold(Shop.PriceMax)), "danger")
			end

			if st.cap and ug > st.cap then
				MRP.Play("Warning")
				return MRP.Notify(("%s dépasse le plafond de ce rayon (%s) : refusé."):format(gold(ug), gold(st.cap)), "danger")
			end

			send(it.k, OP.SET, function() net.WriteUInt(ug, 32) end)
		end, { default = goldInput(st.regular), suffix = " G", subtitle = sub, confirmLabel = "Enregistrer" })
end

local DURATIONS = {
	{ "24 heures", 24 }, { "3 jours", 72 }, { "7 jours", 168 }, { "14 jours", 336 }, { "30 jours", 720 },
}

local function askPromo(it, st)
	MRP.Prompt(("Promo sur « %s »"):format(it.n or it.k), ("Prix promo en Gold (prix normal : %s)"):format(gold(st.regular)),
		function(raw)
			local ug = parseGold(raw)

			local floor = Shop.FloorFor(st.base)

			if not ug or ug < floor or ug >= st.regular then
				return MRP.Notify(("Le prix promo doit être entre %s et moins de %s.")
					:format(gold(floor), gold(st.regular)), "warning")
			end

			local choices = {}
			for _, d in ipairs(DURATIONS) do choices[#choices + 1] = { label = d[1], data = d[2] } end

			MRP.Choose(("Durée de la promo à %s"):format(gold(ug)), choices, function(_, _, hours)
				send(it.k, OP.PROMO, function()
					net.WriteUInt(ug, 32)
					net.WriteUInt(hours, 16)
				end)
			end, { subtitle = "Le prix normal revient tout seul à la fin." })
		end, { default = goldInput(math.floor(st.regular * 0.8)), suffix = " G", confirmLabel = "Choisir la durée" })
end

 
 
 

local function line(foot, text, color, role)
	local l = vgui.Create("MRPLabel", foot)
	l:Dock(TOP)
	l:SetRole(role or "Body")
	l:SetColor(color or MRP.Color.TextSoft)
	l:SetWrap(true)
	l:SetAutoHeight(true)
	l:SetText(text)
	l:DockMargin(0, 0, 0, S(MRP.Space.XS))

	return l
end

local function button(row, label, icon, variant, fn)
	local b = row:Add("MRPButton")
	b:SetVariant(variant or "secondary")
	b:SetIcon(icon)
	b:SetLabel(label)
	b:SizeToLabel(MRP.Space.MD)
	b.DoClick = fn

	return b
end

 
local function row(foot)
	local r = vgui.Create("MRPShopFlow", foot)
	r:Dock(TOP)
	r:DockMargin(0, S(MRP.Space.XS), 0, 0)

	return r
end

function Shop.AdminFoot(screen, foot, it)
	local st = Shop.AdminState(it)
	local layout = Shop.Layout()
	local flags = Shop.Flags(layout, it.k)

	line(foot, "MODE ADMIN", MRP.Color.Accent, "Label")

	 
	if it.s == "packs" and Shop.AdminPackFoot and Shop.AdminPackFoot(screen, foot, it, row, button) then
		st.editable = false
		st.isPack = true
	end

	if st.isPack then
		 
	elseif st.editable then
		local parts = { ("Prix d'origine : %s"):format(gold(st.base)) }

		if st.entry.p then parts[#parts + 1] = ("prix réglé : %s"):format(gold(st.entry.p)) end

		if st.promo then
			parts[#parts + 1] = ("promo : %s jusqu'au %s"):format(gold(st.entry.pp), os.date("%d/%m à %H:%M", st.entry.pe))
		end

		line(foot, table.concat(parts, " - "), MRP.Color.Text, "BodyStrong")

		if st.cap then
			line(foot, ("Plafond du rayon : %s (%d %% de l'Ultra)."):format(gold(st.cap), math.floor(st.share * 100 + 0.5)),
				MRP.Color.TextMuted, "Small")

			if st.regular and st.regular > st.cap then
				line(foot, ("Attention : le prix actuel (%s) dépasse ce plafond. Baissez-le."):format(gold(st.regular)),
					MRP.Color.Warning, "BodyStrong")
			end
		end
	else
		line(foot, "Son prix se calcule dans son addon (options, pièces, lot…) : il ne se règle pas ici. "
			.. "La mise à la une et le masquage, oui.", MRP.Color.TextMuted, "Small")
	end

	if it.r then line(foot, "Retiré de la vente : personne ne peut l'acheter en Gold, nulle part.", MRP.Color.Danger, "BodyStrong") end

	 
	if st.editable then
		local r1 = row(foot)

		button(r1, "Changer le prix", "edit", "primary", function() askPrice(it, st) end)

		if st.entry.p then
			button(r1, "Prix d'origine", "refresh", "secondary", function()
				MRP.Confirm("Prix d'origine", ("Remettre « %s » à %s, son prix d'origine ?"):format(it.n, gold(st.base)),
					function() send(it.k, OP.RESET) end, { confirmLabel = "Remettre" })
			end)
		end

		if st.promo then
			button(r1, "Arrêter la promo", "close", "secondary", function() send(it.k, OP.PROMO_END) end)
		else
			button(r1, "Promo…", "sparkle", "secondary", function() askPromo(it, st) end)
		end
	end

	 
	local r2 = row(foot)

	if st.editable and it.s ~= "vip" then
		if it.r then
			button(r2, "Remettre en vente", "check", "secondary", function()
				send(it.k, OP.OFF, function() net.WriteBool(false) end)
			end)
		else
			button(r2, "Retirer de la vente", "trash", "danger", function()
				MRP.Confirm("Retirer de la vente", ("« %s » ne pourra plus s'acheter en Gold, ni ici ni ailleurs. "
					.. "Ceux qui l'ont le gardent."):format(it.n), function()
					send(it.k, OP.OFF, function() net.WriteBool(true) end)
				end, { confirmLabel = "Retirer", variant = "danger" })
			end)
		end
	end

	button(r2, flags.star and "À la une" or "Mettre à la une", flags.star and "check" or "star",
		flags.star and "secondary" or "ghost", function()
		send(it.k, OP.STAR, function() net.WriteBool(not flags.star) end)
	end)

	button(r2, flags.hide and "Masqué" or "Masquer", flags.hide and "check" or "eye",
		flags.hide and "secondary" or "ghost", function()
		send(it.k, OP.HIDE, function() net.WriteBool(not flags.hide) end)
	end)

	button(r2, "Journal", "clock", "ghost", function() Shop.OpenPriceLog(it.k, it.n) end)

	 
	if it.s ~= "packs" and Shop.PackEd and Shop.PackEd.EditItem then
		local r3 = row(foot)
		local b = button(r3, "Texte, image, rang…", "edit", "secondary", function() Shop.PackEd.EditItem(screen, it) end)
		button(r3, "Ajouter à un rayon à moi…", "plus", "ghost", function() Shop.PackEd.AddToShelf(it) end)
	end
end

 
 
 

local ACTIONS = {
	prix = "Prix changé", origine = "Prix d'origine", promo = "Promo posée", promo_fin = "Promo terminée",
	retrait = "Retiré de la vente", remise = "Remis en vente", une = "Mis à la une", une_non = "Retiré de la une",
	masque = "Masqué", masque_non = "Démasqué", tout_origine = "Tout remis aux prix d'origine",
}

local logFrame

function Shop.OpenPriceLog(key, name)
	if IsValid(logFrame) then logFrame:Close() end

	key = key or ""

	logFrame = vgui.Create("MRPFrame")
	logFrame:SetTitle(key ~= "" and ("Journal : " .. (name or key)) or "Journal des prix")
	logFrame:SetSubtitle("Qui a changé quoi dans la boutique admin, du plus récent au plus ancien")
	logFrame:SetIcon("clock")
	logFrame:SetResponsiveSize(0.5, 0.7, 820, 560, 1200, 900)
	logFrame:Open()
	logFrame.m_key = key

	 
	if key == "" then
		local bar = vgui.Create("MRPRow", logFrame.Body)
		bar:Dock(TOP)
		bar:SetTall(S(48))
		bar:SetAlign("left")
		bar:DockMargin(0, 0, 0, S(MRP.Space.SM))

		local all = bar:Add("MRPButton")
		all:SetVariant("danger")
		all:SetIcon("refresh")
		all:SetLabel("Tout remettre aux prix d'origine")
		all:SizeToLabel(MRP.Space.MD)
		all.DoClick = function()
			MRP.Confirm("Tout remettre aux prix d'origine",
				"Tous les prix réglés, les promos et les retraits de la vente sont oubliés : chaque article revient "
					.. "au prix de son addon. La mise à la une et le masquage ne changent pas.",
				function()
					send("*", OP.RESET_ALL)
					timer.Simple(0.5, function() if IsValid(logFrame) then Shop.OpenPriceLog() end end)
				end, { confirmLabel = "Tout remettre", variant = "danger" })
		end
	end

	local list = vgui.Create("MRPScrollPanel", logFrame.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XXS)
	logFrame.List = list

	local wait = list:Add("MRPLabel")
	wait:SetRole("Body")
	wait:SetColor(MRP.Color.TextMuted)
	wait:SetText("Chargement…")
	wait:SetAutoHeight(true)

	net.Start("mrp_shop.PriceLogAsk")
		MRP.Net.WriteString(key, 96)
	net.SendToServer()
end

local function amount(r)
	if r.a == "prix" or r.a == "origine" then
		return ("%s → %s"):format(r.b and gold(r.b) or "-", r.f and gold(r.f) or "-")
	elseif r.a == "promo" then
		return ("%s au lieu de %s, jusqu'au %s"):format(r.f and gold(r.f) or "-", r.b and gold(r.b) or "-",
			r.u and os.date("%d/%m %H:%M", r.u) or "-")
	elseif r.a == "promo_fin" then
		return r.b and ("était à %s"):format(gold(r.b)) or ""
	end

	return ""
end

net.Receive("mrp_shop.PriceLog", function()
	local key = MRP.Net.ReadString(96)
	local rows = MRP.Net.ReadTable(64000) or {}

	if not (IsValid(logFrame) and logFrame.m_key == key) then return end

	local list = logFrame.List
	list:Clear()

	if #rows == 0 then
		local slot = list:Add("MRPPlaceholder")
		slot:SetIcon("gold")
		slot:SetTitle("Journal vide")
		slot:SetText("Les changements de prix et les promos s'afficheront ici")
		return
	end

	for _, r in ipairs(rows) do
		local p = list:Add("Panel")
		p:SetTall(S(58))
		p:SetMouseInputEnabled(false)

		local what = ACTIONS[r.a] or tostring(r.a)
		local item = key == "" and (r.l ~= "" and r.l or r.k) or nil
		local top = item and (what .. " - " .. item) or what
		local bottom = ("%s - %s"):format(os.date("%d/%m/%Y %H:%M", r.t or 0), r.n or r.s or "?")

		p.Paint = function(_, w, h)
			local pad = S(MRP.Space.MD)

			MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.MD), MRP.Color.ControlBg)
			MRP.Draw.Text(MRP.Truncate(top, MRP.Font.BodyStrong, w * 0.55), MRP.Font.BodyStrong, pad, S(10), MRP.Color.Text)
			MRP.Draw.Text(bottom, MRP.Font.Small, pad, h - S(10), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			MRP.Draw.Text(MRP.Truncate(amount(r), MRP.Font.Body, w * 0.42), MRP.Font.Body, w - pad, h / 2, MRP.Color.TextSoft,
				TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end
end)

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

local P = Shop.PackEd or {}
Shop.PackEd = P

local POP = {
	SAVE = 1, PUBLISH = 2, SCHEDULE = 3, UNSCHEDULE = 4, DISCARD = 5,
	RESTORE = 6, RESET_PACK = 7, RESET_ALL = 8, PREVIEW = 9, DRAFT_VIEW = 10,
}

local SORTS = { cheap = "les moins chers", dear = "les plus chers" }
local AUDIENCES = { { "all", "Tous les joueurs" }, { "ultra", "Réservé à l'Ultra" }, { "new", "Nouveaux joueurs" } }

function Shop.PackAsk()
	net.Start("mrp_shop.PackAsk")
	net.SendToServer()
end

local function opSend(op, write)
	net.Start("mrp_shop.PackOp")
		net.WriteUInt(op, 4)
		if write then write() end
	net.SendToServer()
end

 
function P.Doc()
	local st = P.State or {}
	return table.Copy(st.draft or st.live or { v = 1, themes = Shop.DefaultPackThemes, packs = {} })
end

local function refreshScreen()
	local screen = Shop.Screen
	if not IsValid(screen) then return end

	if screen.m_view == "grid" and Shop.AdminMode then screen:FillGrid() end
end

net.Receive("mrp_shop.PackState", function()
	P.State = MRP.Net.ReadTable(400000) or P.State
	refreshScreen()
	if P.OnState then P.OnState() end
end)

net.Receive("mrp_shop.PackResult", function()
	local r = MRP.Net.ReadTable(400000) or {}

	if r.op == POP.PREVIEW and P.OnPreview then P.OnPreview(r) end

	 
	if istable(r.why) and #r.why > 0 then
		MRP.Notify("Corrigé à l'enregistrement : " .. table.concat(r.why, " ; "), "warning", 8)
	end

	 
	local again = P.Pending
	if r.need and again and again.op == r.op then
		P.Pending = nil

		MRP.Confirm("Garde-fous dépassés",
			"- " .. table.concat(r.warn or {}, "\n- ") .. "\n\nLe geste sera journalisé et signalé sur Discord.",
			function() again.send(true) end,
			{ confirmLabel = again.op == POP.SCHEDULE and "Programmer quand même" or "Publier quand même", variant = "danger" })
	end
end)

 
local function readGold(raw) return parseGold(raw) end

 
local function parseDate(raw)
	raw = string.Trim(tostring(raw or ""))
	if raw == "" then return 0 end

	local d, m, y, rest = raw:match("^(%d+)/(%d+)/?(%d*)%s*(.*)$")
	if not d then return nil end

	local h, mi = rest:match("^(%d+)[h:]?(%d*)")
	local now = os.date("*t")

	y = tonumber(y) or now.year
	if y < 100 then y = 2000 + y end

	local t = os.time({ year = y, month = tonumber(m), day = tonumber(d), hour = tonumber(h) or 0, min = tonumber(mi) or 0, sec = 0 })

	return t
end

local function showDate(t)
	return (t and t > 0) and os.date("%d/%m/%Y %H:%M", t) or ""
end

local function sectionLabel(id)
	local sec = Shop.SectionById[id]
	return sec and sec.label or tostring(id)
end

local function weaponName(class)
	local w = weapons.GetStored(class)
	if w and isstring(w.PrintName) and w.PrintName ~= "" and string.sub(w.PrintName, 1, 1) ~= "#" then return w.PrintName end
	return class
end

 
function P.PartText(p)
	if p.t == "item" then
		local it = Shop.ItemByKey(p.k)
		local s = string.match(p.k, "^([%w_]+):")
		return it and it.n or p.k, sectionLabel(s) .. (it and "" or " (absent de la boutique)")
	end

	if p.t == "voucher" then
		return ("%d bon%s « article à 0,5 G au choix »"):format(p.n, p.n > 1 and "s" or ""), "Bons de la boutique"
	end

	local bits = {}
	if p.n and p.n > 0 then bits[#bits + 1] = ("les %d %s"):format(p.n, SORTS[p.sort] or "") else bits[#bits + 1] = "tous" end

	local fams = P.State and P.State.families and P.State.families[p.s]
	if p.fam then bits[#bits + 1] = "famille " .. (fams and fams[p.fam] or p.fam) end
	if p.cls then bits[#bits + 1] = "modèle " .. weaponName(p.cls) end
	if p.min or p.max then
		bits[#bits + 1] = ("de %s à %s"):format(p.min and gold(p.min) or "0 G", p.max and gold(p.max) or "plus")
	end
	if p.days then bits[#bits + 1] = ("entrés en vente depuis moins de %d j"):format(p.days) end

	return "Règle : " .. sectionLabel(p.s), table.concat(bits, ", ")
end

 
local function freeId(doc, name)
	local base = string.lower(MRP.Fold and MRP.Fold(name) or name):gsub("[^%w]+", "_"):gsub("^_+", ""):gsub("_+$", ""):sub(1, 24)
	if base == "" then base = "lot" end

	local taken = {}
	for _, pk in ipairs(doc.packs) do taken[pk.id] = true end

	local id, n = base, 1
	while taken[id] or Shop.PackReserved[id] do
		n = n + 1
		id = base .. "_" .. n
	end

	return id
end

 
function P.SavePack(pk, remove)
	local doc = P.Doc()
	local out, put = {}, false

	if pk._new then
		pk.id = freeId(doc, pk.name or "lot")
		pk._new = nil
	end

	for _, cur in ipairs(doc.packs) do
		if cur.id == pk.id then
			if not remove then out[#out + 1] = pk end
			put = true
		else
			out[#out + 1] = cur
		end
	end

	if not put and not remove then out[#out + 1] = pk end

	doc.packs = out

	opSend(POP.SAVE, function() MRP.Net.WriteTable(doc) end)
end

 

local function askNote(title, button, fn)
	MRP.Prompt(title, "Une note pour le journal", function(note) fn(MRP.Cut(note or "", 120)) end,
		{ default = "Mise à jour des lots", confirmLabel = button })
end

function P.Publish()
	askNote("Publier les lots", "Publier", function(note)
		local function send(confirm)
			P.Pending = { op = POP.PUBLISH, send = send }
			opSend(POP.PUBLISH, function()
				net.WriteBool(confirm == true)
				MRP.Net.WriteString(note, 120)
			end)
		end

		send(false)
	end)
end

function P.Schedule()
	MRP.Prompt("Programmer la publication", "Date et heure (JJ/MM/AAAA HH:MM, heure de votre PC)", function(raw)
		local at = parseDate(raw)
		if not at or at <= os.time() then return MRP.Notify("Date illisible ou passée.", "warning") end

		askNote("Publication du " .. showDate(at), "Programmer", function(note)
			local function send(confirm)
				P.Pending = { op = POP.SCHEDULE, send = send }
				opSend(POP.SCHEDULE, function()
					net.WriteUInt(at, 32)
					net.WriteBool(confirm == true)
					MRP.Net.WriteString(note, 120)
				end)
			end

			send(false)
		end)
	end, { default = os.date("%d/%m/%Y 18:00", os.time() + 86400), confirmLabel = "Suivant" })
end

 
function P.OpenVersions()
	local st = P.State or {}
	local f = vgui.Create("MRPFrame")
	f:SetTitle("Versions des lots")
	f:SetSubtitle("Chaque publication est gardée : reprenez-en une en brouillon, vérifiez-la, puis publiez")
	f:SetIcon("clock")
	f:SetResponsiveSize(0.42, 0.62, 720, 520, 1000, 860)
	f:Open()

	local list = vgui.Create("MRPScrollPanel", f.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XS)

	if #(st.versions or {}) == 0 then
		local slot = list:Add("MRPPlaceholder")
		slot:SetIcon("clock")
		slot:SetTitle("Aucune version")
		slot:SetText("Les publications des lots s'afficheront ici")
		return
	end

	for _, v in ipairs(st.versions) do
		local r = list:Add("Panel")
		r:SetTall(S(64))

		local b = vgui.Create("MRPButton", r)
		b:Dock(RIGHT)
		b:DockMargin(0, S(12), S(MRP.Space.SM), S(12))
		b:SetVariant("secondary")
		b:SetButtonSize("sm")
		b:SetIcon("refresh")
		b:SetLabel("Reprendre en brouillon")
		b:SizeToLabel(MRP.Space.MD)
		b.DoClick = function()
			MRP.Confirm("Reprendre cette version",
				"Elle remplace le brouillon en cours. Les lots publiés ne changent pas tant que vous ne publiez pas.",
				function()
					opSend(POP.RESTORE, function() net.WriteUInt(v.id or 0, 32) end)
					f:Close()
				end, { confirmLabel = "Reprendre" })
		end

		r.Paint = function(_, w, h)
			local pad = S(MRP.Space.MD)
			Shop.UI.surfaceBox(w, h, nil, nil, MRP.Radius.LG)
			MRP.Draw.Text(MRP.Truncate(v.m ~= "" and v.m or "Publication", MRP.Font.BodyStrong, w * 0.6), MRP.Font.BodyStrong,
				pad, h / 2 - S(10), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			MRP.Draw.Text(("%s, par %s"):format(showDate(v.t), v.n or "?"), MRP.Font.Small, pad, h / 2 + S(12),
				MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end
end

 

local function flowButton(flow, label, icon, variant, fn)
	local b = flow:Add("MRPButton")
	b:SetVariant(variant or "secondary")
	b:SetButtonSize("sm")
	b:SetIcon(icon)
	b:SetLabel(label)
	b:SizeToLabel(MRP.Space.MD)
	b.DoClick = function()
		MRP.Play("Click")
		fn()
	end
	return b
end

 
function P.ChooseLot(screen)
	local doc = P.Doc()
	local choices = {}

	for _, pk in ipairs(doc.packs) do
		local state = pk.on == false and " (désactivé)" or ""
		choices[#choices + 1] = { label = pk.name .. state, data = pk.id, icon = pk.on == false and "eye" or "sparkle" }
	end

	if #choices == 0 then return MRP.Notify("Aucun lot pour l'instant.", "info") end

	MRP.Choose("Modifier un lot", choices, function(_, _, id)
		for _, pk in ipairs(doc.packs) do
			if pk.id == id then return P.Edit(screen, pk) end
		end
	end, { subtitle = ("%d lots, %s"):format(#doc.packs, (P.State and P.State.draft) and "dans le brouillon" or "publiés") })
end

function Shop.AdminPackBar(screen, list)
	if not (Shop.IsAdmin and Shop.IsAdmin()) then return end

	if not P.State then
		if not P.Asked or RealTime() - P.Asked > 3 then
			P.Asked = RealTime()
			Shop.PackAsk()
		end
	end

	local st = P.State or {}
	local d = st.draftInfo

	local bar = list:Add("Panel")
	bar:DockMargin(0, 0, 0, S(MRP.Space.LG))
	bar:DockPadding(S(MRP.Space.LG), S(MRP.Space.MD), S(MRP.Space.LG), S(MRP.Space.MD))
	bar.Paint = function(_, w, h) Shop.UI.surfaceBox(w, h, MRP.Color.Primary) end

	local head = vgui.Create("Panel", bar)
	head:Dock(TOP)
	head:SetTall(S(48))
	head:SetMouseInputEnabled(false)
	head.Paint = function(_, w, h)
		local live = st.live and #st.live.packs or 0
		local title = st.draft and "Brouillon de la vitrine en cours" or "Vitrine et lots publiés"
		local sub

		if not P.State then
			sub = "Chargement…"
		elseif st.draft then
			sub = ("%d lots dans le brouillon, %d publiés. Par %s, le %s."):format(#st.draft.packs, live, d and d.n or "?", showDate(d and d.t))
			if d and d.pub then sub = sub .. (" Publication programmée le %s."):format(showDate(d.pub)) end
		else
			sub = ("%d lots en ligne. Tout changement passe par un brouillon, puis « Publier »."):format(live)
		end

		MRP.Draw.Text(title, MRP.Font.H3, 0, S(2), MRP.Color.Text)
		MRP.Draw.Text(MRP.Truncate(sub, MRP.Font.Small, w), MRP.Font.Small, 0, S(28), MRP.Color.TextMuted)
	end

	local flow = vgui.Create("MRPShopFlow", bar)
	flow:Dock(TOP)
	flow:DockMargin(0, S(MRP.Space.SM), 0, 0)

	flowButton(flow, "Nouveau lot", "plus", "primary", function() P.Edit(screen, nil) end)
	flowButton(flow, "Modifier un lot…", "edit", "secondary", function() P.ChooseLot(screen) end)
	flowButton(flow, "Rayons à moi…", "layers", "secondary", function() P.ChooseShelf(screen) end)
	flowButton(flow, "Bannières…", "image", "secondary", function() P.ChooseBanner(screen) end)

	if st.draft then
		flowButton(flow, st.view and "Voir les lots publiés" or "Voir le brouillon", "eye", "secondary", function()
			opSend(POP.DRAFT_VIEW, function() net.WriteBool(not st.view) end)
		end)
		flowButton(flow, "Publier…", "check", "secondary", P.Publish)

		if d and d.pub then
			flowButton(flow, "Déprogrammer", "close", "ghost", function() opSend(POP.UNSCHEDULE) end)
		else
			flowButton(flow, "Programmer…", "calendar", "ghost", P.Schedule)
		end

		flowButton(flow, "Abandonner le brouillon", "trash", "ghost", function()
			MRP.Confirm("Abandonner le brouillon", "Le brouillon est effacé ; les lots publiés restent tels quels.",
				function() opSend(POP.DISCARD) end, { confirmLabel = "Abandonner", variant = "danger" })
		end)
	end

	flowButton(flow, "Versions…", "clock", "ghost", P.OpenVersions)
	flowButton(flow, "Tout remettre à l'original", "refresh", "ghost", function()
		MRP.Confirm("Lots d'origine", "Le brouillon reçoit les lots d'origine ; ceux créés dans l'éditeur en sont retirés. "
			.. "Rien ne change en ligne avant « Publier ».", function() opSend(POP.RESET_ALL) end,
			{ confirmLabel = "Mettre dans le brouillon" })
	end)

	bar.PerformLayout = function(b)
		local _, top, _, bottom = b:GetDockPadding()
		local tall = top + head:GetTall() + S(MRP.Space.SM) + flow:GetTall() + bottom
		if b:GetTall() ~= tall then b:SetTall(tall) end
	end
	flow.OnSizeChanged = function() bar:InvalidateLayout() end
end

 
function Shop.AdminPackFoot(screen, foot, it, row, button)
	if not (Shop.IsAdmin and Shop.IsAdmin()) or it.k == "packs:premium_launch" then return false end

	if not P.State then Shop.PackAsk() end

	local doc = P.Doc()
	local pk
	for _, cur in ipairs(doc.packs) do if cur.id == it.k:sub(7) then pk = cur end end

	line(foot, "Un lot se règle dans son éditeur : contenu, remise, dates, public. Les changements vont dans le brouillon.",
		MRP.Color.TextMuted, "Small")

	 
	local stt = P.State and P.State.stats and P.State.stats[it.k:sub(7)]
	if stt then
		local conv = stt.v > 0 and ("%d %%"):format(math.floor(stt.n / stt.v * 100 + 0.5)) or "-"
		line(foot, ("Vendu %d fois, %s encaissés, fiche ouverte %d fois (conversion %s)."):format(stt.n, gold(stt.g), stt.v, conv),
			MRP.Color.Text, "BodyStrong")
	end

	local r = row(foot)

	if pk then
		local b = button(r, "Modifier ce lot", "edit", "primary", function() P.Edit(screen, pk) end)
		b.m_full = true

		button(r, pk.on == false and "Remettre en vente" or "Désactiver", pk.on == false and "check" or "eye", "secondary", function()
			pk.on = pk.on == false
			P.SavePack(pk)
		end)

		button(r, "Supprimer", "trash", "ghost", function()
			MRP.Confirm("Supprimer le lot", ("« %s » sort du brouillon. Rien ne change en ligne avant « Publier »."):format(pk.name),
				function() P.SavePack(pk, true) end, { confirmLabel = "Supprimer", variant = "danger" })
		end)
	end

	button(r, "Remettre l'original", "refresh", "ghost", function()
		opSend(POP.RESET_PACK, function() MRP.Net.WriteString(it.k:sub(7), 32) end)
	end)

	return true
end

 
function Shop.AdminMenu(screen, items)
	items[#items + 1] = { label = "Lots : nouveau lot", icon = "plus", onClick = function() P.Edit(screen, nil) end }
	items[#items + 1] = { label = "Lots : versions", icon = "clock", onClick = function()
		if not P.State then Shop.PackAsk() end
		timer.Simple(P.State and 0 or 0.4, P.OpenVersions)
	end }
end

 

function Shop.PickTarget(it)
	local ed = P.Editing
	if not (ed and ed.picking and it) then return false end

	 
	if ed.toggle then return ed.toggle(it) end

	if it.s == "packs" then
		MRP.Play("Warning")
		MRP.Notify("Un lot ne se met pas dans un lot.", "warning")
		return true
	end

	local parts = ed.pk.parts
	for i, p in ipairs(parts) do
		if p.t == "item" and p.k == it.k then
			table.remove(parts, i)
			ed.changed()
			return true
		end
	end

	if #parts >= Shop.PackMax.parts then
		MRP.Notify(("Pas plus de %d éléments dans un lot."):format(Shop.PackMax.parts), "warning")
		return true
	end

	parts[#parts + 1] = { t = "item", k = it.k }
	MRP.Play("Select")
	ed.changed()

	return true
end

function Shop.PickHas(it)
	local ed = P.Editing
	if not (ed and ed.picking and it) then return false end
	if ed.has then return ed.has(it) end

	for _, p in ipairs(ed.pk.parts) do
		if p.t == "item" and p.k == it.k then return true end
	end

	return false
end

function Shop.PickStop()
	local ed = P.Editing
	if not (ed and ed.picking) then return false end

	ed.picking = false
	if ed.rebuild then ed.rebuild() end

	return true
end

 

local function addRule(ed)
	local secs = {}
	for _, sec in ipairs(Shop.Sections) do
		if sec.id ~= "packs" then
			secs[#secs + 1] = { label = sec.label, data = sec.id }
		end
	end

	MRP.Choose("Règle : quel rayon ?", secs, function(_, _, sid)
		local rule = { t = "rule", s = sid, n = 0 }

		local function finish()
			if #ed.pk.parts >= Shop.PackMax.parts then
				return MRP.Notify(("Pas plus de %d éléments dans un lot."):format(Shop.PackMax.parts), "warning")
			end

			ed.pk.parts[#ed.pk.parts + 1] = rule
			ed.changed()
		end

		local function filters()
			local choices = {
				{ label = "Aucun autre filtre", data = "none", icon = "check" },
				{ label = "Une tranche de prix", data = "price", icon = "gold" },
				{ label = "Les nouveautés seulement", data = "days", icon = "sparkle" },
			}

			local fams = P.State and P.State.families and P.State.families[sid]
			if fams then choices[#choices + 1] = { label = "Une famille", data = "fam", icon = "layers" } end
			if sid == "weapons" or sid == "skins" then choices[#choices + 1] = { label = "Un modèle d'arme", data = "cls", icon = "weapon" } end

			MRP.Choose("Règle : un filtre ?", choices, function(_, _, kind)
				if kind == "none" then return finish() end

				if kind == "price" then
					return MRP.Prompt("Tranche de prix", "De … à … en Gold (ex. « 0,3 à 1 »)", function(raw)
						local a, b = tostring(raw):match("^%s*([%d,%.]+)%s*[àa%-]+%s*([%d,%.]+)")
						rule.min, rule.max = readGold(a), readGold(b)
						finish()
					end, { default = "0,3 à 1", confirmLabel = "Ajouter" })
				end

				if kind == "days" then
					return MRP.Prompt("Nouveautés", "Entrés en vente depuis moins de … jours", function(raw)
						rule.days = math.Clamp(math.floor(tonumber(raw) or 14), 1, 365)
						finish()
					end, { default = "14", suffix = " j", confirmLabel = "Ajouter" })
				end

				if kind == "fam" then
					local list = {}
					for id, label in SortedPairsByValue(fams) do list[#list + 1] = { label = label, data = id } end
					return MRP.Choose("Quelle famille ?", list, function(_, _, fam) rule.fam = fam finish() end)
				end

				if kind == "cls" then
					local seen, list = {}, {}
					for _, it in ipairs(Shop.Data and Shop.Data.items or {}) do
						local cls = it.s == sid and it.x and it.x.class
						if cls and not seen[cls] then
							seen[cls] = true
							list[#list + 1] = { label = weaponName(cls), data = cls }
						end
					end
					table.SortByMember(list, "label", true)
					if #list == 0 then return finish() end
					return MRP.Choose("Quel modèle ?", list, function(_, _, cls) rule.cls = cls finish() end)
				end
			end)
		end

		MRP.Choose("Règle : combien d'articles ?", {
			{ label = "Tous ceux du rayon (qui passent les filtres)", data = 0 },
			{ label = "Les N moins chers", data = "cheap" },
			{ label = "Les N plus chers", data = "dear" },
		}, function(_, _, how)
			if how == 0 then return filters() end

			MRP.Prompt("Combien ?", "Nombre d'articles", function(raw)
				rule.n = math.Clamp(math.floor(tonumber(raw) or 1), 1, 50)
				rule.sort = how
				filters()
			end, { default = "3", confirmLabel = "Suivant" })
		end)
	end)
end

 

local function fieldLabel(scroll, text)
	local l = scroll:Add("MRPLabel")
	l:SetRole("Label")
	l:SetColor(MRP.Color.TextMuted)
	l:SetText(MRP.Upper(text))
	l:SetAutoHeight(true)
	l:DockMargin(0, S(MRP.Space.MD), 0, S(MRP.Space.XXS))
	return l
end

local function entry(scroll, value, placeholder, onChange)
	local e = scroll:Add("MRPTextEntry")
	e:SetTall(S(42))
	e:SetPlaceholder(placeholder or "")
	e:SetValue(value or "")
	e.OnChange = function(self) onChange(self:GetValue()) end
	return e
end

 
function P.Edit(screen, source)
	if not IsValid(screen) then return end
	if not P.State then Shop.PackAsk() end

	local doc = P.Doc()
	local pk = source and table.Copy(source) or {
		_new = true, id = "", name = "Nouveau lot", tag = "", pitch = "", on = false,
		theme = doc.themes[1] and doc.themes[1].id, price = { mode = "pct", off = 0.2 }, parts = {}, aud = "all",
	}

	pk.parts = pk.parts or {}
	pk.price = pk.price or { mode = "pct", off = 0.2 }

	local root = screen:OpenDetail(true)
	screen.m_detailKey, screen.m_perk = nil, nil
	screen.m_editorOpen = true

	local ed = { pk = pk, picking = false }
	P.Editing = ed

	Shop.UI.detailTop(screen, root, function()
		return (pk._new and "Nouveau lot" or ("Lot « " .. pk.id .. " »")) .. ", brouillon"
	end)

	local foot = vgui.Create("MRPShopFlow", root)
	foot:Dock(BOTTOM)
	foot:DockMargin(0, S(MRP.Space.MD), 0, 0)

	local scroll = vgui.Create("MRPScrollPanel", root)
	scroll:Dock(FILL)
	scroll:SetItemSpacing(MRP.Space.XS)

	 
	local preview = { wait = true }
	local function askPreview()
		timer.Create("mrp_shop.packpreview", 0.6, 1, function()
			if P.Editing ~= ed then return end
			opSend(POP.PREVIEW, function()
				local send = table.Copy(pk)
				send._new = nil
				if send.id == "" then send.id = "apercu" end
				MRP.Net.WriteTable(send)
			end)
		end)
	end

	P.OnPreview = function(r)
		if P.Editing ~= ed then return end
		preview = r.ok and r.preview or { err = r.m }
		preview.warn, preview.notes = r.warn, r.notes
	end

	local partsBox

	local function rebuildParts()
		if not IsValid(partsBox) then return end
		partsBox:Clear()

		if #pk.parts == 0 then
			local slot = partsBox:Add("MRPPlaceholder")
			slot:Dock(TOP)
			slot:SetIcon("box")
			slot:SetTitle("Lot vide")
			slot:SetText("Choisissez des articles dans la liste, ou ajoutez une règle")
		end

		for i, p in ipairs(pk.parts) do
			local title, sub = P.PartText(p)
			local r = Shop.UI.listRow(partsBox, { n = title, s = sub }, function() return false end, nil)
			r:SetMouseInputEnabled(true)    
			r:Dock(TOP)
			r:DockMargin(0, 0, 0, S(MRP.Space.XS))

			local del = vgui.Create("MRPIconButton", r)
			del:SetIcon("trash")
			del:SetSize(S(36), S(36))
			del.PerformLayout = function(b) b:SetPos(r:GetWide() - S(44), (r:GetTall() - S(36)) / 2) end
			del.DoClick = function()
				table.remove(pk.parts, i)
				ed.changed()
			end
		end

		partsBox:InvalidateLayout(true)
		partsBox:SizeToChildren(false, true)
	end

	function ed.changed()
		rebuildParts()
		askPreview()
	end

	 
	fieldLabel(scroll, "Nom du lot")
	entry(scroll, pk.name, "Pack Hypercar", function(v) pk.name = v askPreview() end)

	fieldLabel(scroll, "Pastille")
	entry(scroll, pk.tag, "Meilleure affaire, Nouveau départ…", function(v) pk.tag = v end)

	fieldLabel(scroll, "Accroche")
	local pitch = entry(scroll, pk.pitch, "Une phrase qui donne envie", function(v) pk.pitch = v end)
	pitch:SetMultiline(true)
	pitch:SetTall(S(96))

	fieldLabel(scroll, "Thème (titre de groupe dans la Promotion)")
	local theme = scroll:Add("MRPComboBox")
	theme:SetTall(S(42))
	for _, t in ipairs(doc.themes) do theme:AddChoice(t.label, t.id, t.id == pk.theme) end
	theme.OnSelect = function(_, _, id) pk.theme = id end

	local on = scroll:Add("MRPToggle")
	on:SetLabel("En vente")
	on:SetDescription("Désactivé, le lot reste dans le brouillon sans être proposé")
	on:SetChecked(pk.on ~= false, true)
	on.OnChange = function(_, v) pk.on = v end
	on:DockMargin(0, S(MRP.Space.MD), 0, 0)

	 
	fieldLabel(scroll, "Prix")
	local mode = scroll:Add("MRPComboBox")
	mode:SetTall(S(42))
	mode:AddChoice("Une remise sur le détail", "pct", pk.price.mode ~= "fixed")
	mode:AddChoice("Un prix fixe en Gold", "fixed", pk.price.mode == "fixed")

	local off = scroll:Add("MRPSlider")
	off:SetLabel("Remise")
	off:SetMin(0)
	off:SetMax(95)
	off:SetDecimals(0)
	off:SetSuffix(" %")
	off:SetValue(math.floor((pk.price.off or 0.2) * 100 + 0.5), true)
	off.OnValueCommitted = function(_, v)
		pk.price = { mode = "pct", off = math.Clamp(v, 0, 95) / 100 }
		askPreview()
	end

	local fixed = scroll:Add("MRPTextEntry")
	fixed:SetTall(S(42))
	fixed:SetPlaceholder("Prix du lot entier, en Gold")
	fixed:SetSuffix(" G")
	fixed:SetValue(pk.price.mode == "fixed" and goldInput(pk.price.g) or "")
	fixed.OnChange = function(self)
		local g = readGold(self:GetValue())
		if g and g > 0 then
			pk.price = { mode = "fixed", g = g }
			askPreview()
		end
	end

	local function priceMode(m)
		off:SetVisible(m ~= "fixed")
		fixed:SetVisible(m == "fixed")
		scroll:InvalidateLayout()
	end
	priceMode(pk.price.mode)
	mode.OnSelect = function(_, _, m)
		if m == "fixed" then
			local g = readGold(fixed:GetValue())
			if g and g > 0 then pk.price = { mode = "fixed", g = g } end
		else
			pk.price = { mode = "pct", off = off:GetValue() / 100 }
		end
		priceMode(m)
		askPreview()
	end

	 
	fieldLabel(scroll, ("Contenu (%d au plus)"):format(Shop.PackMax.parts))

	local tools = scroll:Add("MRPShopFlow")
	local pickB = tools:Add("MRPButton")
	pickB:SetButtonSize("sm")

	function ed.rebuild()
		if not IsValid(pickB) then return end
		pickB:SetVariant(ed.picking and "primary" or "secondary")
		pickB:SetIcon(ed.picking and "check" or "plus")
		pickB:SetLabel(ed.picking and "Terminé : fin du choix" or "Choisir des articles dans la liste")
		pickB:SizeToLabel(MRP.Space.MD)
		tools:InvalidateLayout()
	end
	ed.rebuild()

	pickB.DoClick = function()
		ed.picking = not ed.picking
		ed.rebuild()
		if ed.picking then
			MRP.Notify("Cliquez les cartes à gauche (tous les rayons) : elles entrent dans le lot, ou en sortent. Échap pour finir.", "info", 7)
		end
	end

	local ruleB = tools:Add("MRPButton")
	ruleB:SetVariant("secondary")
	ruleB:SetButtonSize("sm")
	ruleB:SetIcon("filter")
	ruleB:SetLabel("Ajouter une règle")
	ruleB:SizeToLabel(MRP.Space.MD)
	ruleB.DoClick = function() addRule(ed) end

	local bonB = tools:Add("MRPButton")
	bonB:SetVariant("secondary")
	bonB:SetButtonSize("sm")
	bonB:SetIcon("star")
	bonB:SetLabel("Ajouter des bons")
	bonB:SizeToLabel(MRP.Space.MD)
	bonB.DoClick = function()
		MRP.Prompt("Bons « article à 0,5 G au choix »", "Combien de bons ?", function(raw)
			pk.parts[#pk.parts + 1] = { t = "voucher", kind = "half", n = math.Clamp(math.floor(tonumber(raw) or 1), 1, 20) }
			ed.changed()
		end, { default = "5", confirmLabel = "Ajouter" })
	end

	partsBox = scroll:Add("Panel")
	partsBox:DockMargin(0, S(MRP.Space.SM), 0, 0)
	partsBox.PerformLayout = function(b)
		local h = 0
		for _, c in ipairs(b:GetChildren()) do
			local _, t, _, bo = c:GetDockMargin()
			h = h + c:GetTall() + t + bo
		end
		if b:GetTall() ~= h then b:SetTall(h) scroll:InvalidateLayout() end
	end
	rebuildParts()

	 
	fieldLabel(scroll, "Dates (JJ/MM/AAAA HH:MM, vide : sans)")
	local dates = scroll:Add("Panel")
	dates:SetTall(S(42))
	local startE = vgui.Create("MRPTextEntry", dates)
	startE:Dock(LEFT)
	startE:SetPlaceholder("Ouverture")
	startE:SetValue(showDate(pk.start))
	local stopE = vgui.Create("MRPTextEntry", dates)
	stopE:Dock(FILL)
	stopE:DockMargin(S(MRP.Space.SM), 0, 0, 0)
	stopE:SetPlaceholder("Fin")
	stopE:SetValue(showDate(pk.stop))
	dates.PerformLayout = function(dp, w) startE:SetWide(math.floor((w - S(MRP.Space.SM)) / 2)) end
	startE.OnChange = function(self) local t = parseDate(self:GetValue()) if t then pk.start = t > 0 and t or nil end end
	stopE.OnChange = function(self) local t = parseDate(self:GetValue()) if t then pk.stop = t > 0 and t or nil end end

	local once = scroll:Add("MRPToggle")
	once:SetLabel("Une fois par compte")
	once:SetDescription("Chaque compte Steam ne l'achète qu'une fois")
	once:SetChecked(pk.once == true, true)
	once.OnChange = function(_, v) pk.once = v or nil end
	once:DockMargin(0, S(MRP.Space.SM), 0, 0)

	fieldLabel(scroll, "Stock (vide : sans limite)")
	local sold = P.State and P.State.sold and P.State.sold[pk.id] or 0
	entry(scroll, pk.stock and tostring(pk.stock) or "", ("Déjà vendus : %d"):format(sold), function(v)
		local n = math.floor(tonumber(v) or 0)
		pk.stock = n > 0 and n or nil
	end)

	fieldLabel(scroll, "Public")
	local aud = scroll:Add("MRPComboBox")
	aud:SetTall(S(42))
	for _, a in ipairs(AUDIENCES) do aud:AddChoice(a[2], a[1], (pk.aud or "all") == a[1]) end

	local hours = scroll:Add("MRPTextEntry")
	hours:SetTall(S(42))
	hours:SetPlaceholder("Moins de … heures de jeu")
	hours:SetSuffix(" h de jeu au plus")
	hours:SetValue(pk.hours and tostring(pk.hours) or "20")
	hours:SetVisible(pk.aud == "new")
	hours.OnChange = function(self) pk.hours = math.Clamp(math.floor(tonumber(self:GetValue()) or 20), 1, 10000) end
	aud.OnSelect = function(_, _, a)
		pk.aud = a
		if a == "new" then pk.hours = pk.hours or 20 end
		hours:SetVisible(a == "new")
		scroll:InvalidateLayout()
	end

	 
	fieldLabel(scroll, "Aperçu, pour vous")
	local pv = scroll:Add("Panel")
	pv:SetTall(S(120))
	pv.Paint = function(self, w, h)
		local pad = S(MRP.Space.MD)
		local lines = {}

		if preview.wait then
			lines[1] = { "Calcul en cours…", MRP.Color.TextMuted }
		elseif preview.err then
			lines[1] = { preview.err, MRP.Color.Danger }
		else
			lines[#lines + 1] = { ("%d article(s) trouvés, %d à payer pour vous."):format(preview.count or 0, preview.missing or 0), MRP.Color.Text }
			lines[#lines + 1] = { ("Vous paieriez %s. Prix normal %s pour %s au détail (remise %d %%)."):format(
				gold(preview.price or 0), gold(preview.regular or 0), gold(preview.detail or 0),
				math.floor((preview.off or 0) * 100 + 0.5)), MRP.Color.TextSoft }
			for _, wtxt in ipairs(preview.warn or {}) do lines[#lines + 1] = { "Garde-fou : " .. wtxt, MRP.Color.Warning } end
			for _, ntxt in ipairs(preview.notes or {}) do lines[#lines + 1] = { ntxt, MRP.Color.TextMuted } end
		end

		local wrapped, tall = {}, pad * 2
		for _, l in ipairs(lines) do
			for _, t in ipairs(MRP.WrapText(l[1], MRP.Font.Small, w - pad * 2)) do
				wrapped[#wrapped + 1] = { t, l[2] }
				tall = tall + MRP.LineHeight("Small")
			end
		end

		if math.abs(h - tall) > 1 then self:SetTall(tall) scroll:InvalidateLayout() end

		Shop.UI.surfaceBox(w, h, preview.warn and #preview.warn > 0 and MRP.Color.Warning or MRP.Color.Success, nil, MRP.Radius.LG)

		local y = pad
		for _, l in ipairs(wrapped) do
			MRP.Draw.Text(l[1], MRP.Font.Small, pad + S(MRP.Space.XS), y, l[2])
			y = y + MRP.LineHeight("Small")
		end
	end

	 
	local save = foot:Add("MRPButton")
	save:SetButtonSize("lg")
	save:SetIcon("check")
	save:SetLabel(pk._new and "Ajouter au brouillon" or "Enregistrer dans le brouillon")
	save:SizeToLabel(MRP.Space.XL)
	save.m_full = true
	save.DoClick = function()
		if string.Trim(pk.name or "") == "" then return MRP.Notify("Le lot a besoin d'un nom.", "warning") end
		if #pk.parts == 0 then return MRP.Notify("Le lot est vide.", "warning") end

		P.SavePack(pk)
		P.Editing = nil
		screen:CloseDetail()
	end

	local cancel = foot:Add("MRPButton")
	cancel:SetVariant("ghost")
	cancel:SetIcon("close")
	cancel:SetLabel("Annuler")
	cancel:SizeToLabel(MRP.Space.MD)
	cancel.DoClick = function()
		P.Editing = nil
		screen:CloseDetail()
	end

	askPreview()
end

 
 
 
 
 
 

 
function P.SaveDoc(fn)
	local doc = P.Doc()
	doc.items = doc.items or {}
	doc.shelves = doc.shelves or {}
	doc.banners = doc.banners or {}

	fn(doc)

	opSend(POP.SAVE, function() MRP.Net.WriteTable(doc) end)
end

 
 
local function openEditor(screen, crumb)
	if not P.State then Shop.PackAsk() end

	local root = screen:OpenDetail(true)
	screen.m_detailKey, screen.m_perk = nil, nil
	screen.m_editorOpen = true

	local ed = { picking = false }
	P.Editing = ed

	Shop.UI.detailTop(screen, root, crumb)

	local foot = vgui.Create("MRPShopFlow", root)
	foot:Dock(BOTTOM)
	foot:DockMargin(0, S(MRP.Space.MD), 0, 0)

	local scroll = vgui.Create("MRPScrollPanel", root)
	scroll:Dock(FILL)
	scroll:SetItemSpacing(MRP.Space.XS)

	local function close()
		P.Editing = nil
		screen:CloseDetail()
	end

	ed.close = close

	return root, scroll, foot, ed
end

local function footButtons(foot, saveLabel, onSave, onDelete, deleteText)
	local save = foot:Add("MRPButton")
	save:SetButtonSize("lg")
	save:SetIcon("check")
	save:SetLabel(saveLabel)
	save:SizeToLabel(MRP.Space.XL)
	save.m_full = true
	save.DoClick = onSave

	if onDelete then
		local del = foot:Add("MRPButton")
		del:SetVariant("ghost")
		del:SetIcon("trash")
		del:SetLabel(deleteText or "Supprimer")
		del:SizeToLabel(MRP.Space.MD)
		del.DoClick = onDelete
	end
end

 
local function imagePreview(scroll, getSrc, emptyText)
	local box = scroll:Add("Panel")
	box:SetTall(S(150))
	box:DockMargin(0, S(MRP.Space.XS), 0, 0)

	local shown, view = nil, nil

	box.Think = function()
		local src = Shop.CleanImage(getSrc() or "")
		if src == shown then return end
		shown = src

		if IsValid(view) then view:Remove() end
		if src then
			view = Shop.MakeVisual(box, { l = { "photo", src }, s = "packs" }, true)
			view:Dock(FILL)
		end
	end

	box.Paint = function(_, w, h)
		MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.LG), MRP.Color.Sunken)
		if not shown then
			local raw = getSrc() or ""
			MRP.Draw.Text(raw == "" and (emptyText or "Pas d'image : le visuel de l'addon reste") or "Adresse refusée : https d'un hôte autorisé, ou fichier .png/.jpg du contenu",
				MRP.Font.Small, w / 2, h / 2, raw == "" and MRP.Color.TextMuted or MRP.Color.Warning, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end

	return box
end

local function hostsText()
	return "Hôtes autorisés : " .. table.concat(Shop.ImageHosts, ", ") .. ". Ou un fichier du contenu (materials/…png)."
end

 

function P.EditItem(screen, it)
	if not IsValid(screen) or not it then return end

	local doc = P.Doc()
	local cur = table.Copy((doc.items or {})[it.k] or {})

	local root, scroll, foot, ed = openEditor(screen, "Vitrine : " .. (it.n or it.k))

	local help = scroll:Add("MRPLabel")
	help:SetRole("Small")
	help:SetColor(MRP.Color.TextMuted)
	help:SetWrap(true)
	help:SetAutoHeight(true)
	help:SetText("Ce que la boutique montre de cet article. Vide : le texte de l'addon. Le PNJ et les menus de l'addon gardent le leur.")

	fieldLabel(scroll, "Nom")
	entry(scroll, cur.n, it.n, function(v) cur.n = v end)

	fieldLabel(scroll, "Sous-titre")
	entry(scroll, cur.u, it.u or "", function(v) cur.u = v end)

	fieldLabel(scroll, "Description")
	local d = entry(scroll, cur.d, it.d or "", function(v) cur.d = v end)
	d:SetMultiline(true)
	d:SetTall(S(120))

	fieldLabel(scroll, "Pastille (sur la carte)")
	entry(scroll, cur.tag, "Nouveau, Populaire, Édition limitée…", function(v) cur.tag = v end)

	fieldLabel(scroll, "Rang dans son rayon (1 : en tête ; vide : ordre de l'addon)")
	entry(scroll, cur.ord and tostring(cur.ord) or "", "", function(v)
		local n = math.floor(tonumber(v) or 0)
		cur.ord = (n >= 1 and n <= 999) and n or nil
	end)

	fieldLabel(scroll, "Image de la carte")
	entry(scroll, cur.img, "https://modernlyrp.fr/…png", function(v) cur.img = v end)
	local hosts = scroll:Add("MRPLabel")
	hosts:SetRole("Small")
	hosts:SetColor(MRP.Color.TextMuted)
	hosts:SetWrap(true)
	hosts:SetAutoHeight(true)
	hosts:SetText(hostsText())
	imagePreview(scroll, function() return cur.img end)

	footButtons(foot, "Enregistrer dans le brouillon", function()
		P.SaveDoc(function(dd)
			local clean = {}
			for k, v in pairs(cur) do if v ~= "" and v ~= nil then clean[k] = v end end
			dd.items[it.k] = next(clean) and clean or nil
		end)
		ed.close()
	end, (doc.items or {})[it.k] and function()
		P.SaveDoc(function(dd) dd.items[it.k] = nil end)
		ed.close()
	end, "Revenir à l'addon")
end

 

local function catChoices()
	local out = {}
	for _, c in ipairs(Shop.Layout().cats) do out[#out + 1] = { c.label, c.id } end
	return out
end

function P.AddToShelf(it)
	local doc = P.Doc()
	local choices = {}
	for _, sh in ipairs(doc.shelves or {}) do choices[#choices + 1] = { label = sh.label, data = sh.id } end

	if #choices == 0 then return MRP.Notify("Aucun rayon à vous : créez-en un depuis la barre « Rayons à moi ».", "info") end

	MRP.Choose("Ajouter « " .. (it.n or it.k) .. " » à…", choices, function(_, _, id)
		P.SaveDoc(function(dd)
			for _, sh in ipairs(dd.shelves) do
				if sh.id == id then
					for _, k in ipairs(sh.keys) do if k == it.k then return end end
					sh.keys[#sh.keys + 1] = it.k
				end
			end
		end)
	end)
end

function P.ChooseShelf(screen)
	local doc = P.Doc()
	local choices = { { label = "Nouveau rayon", data = false, icon = "plus" } }
	for _, sh in ipairs(doc.shelves or {}) do
		choices[#choices + 1] = { label = sh.label .. (sh.on == false and " (masqué)" or ""), data = sh.id, icon = sh.icon }
	end

	MRP.Choose("Rayons à moi", choices, function(_, _, id)
		if not id then return P.EditShelf(screen, nil) end
		for _, sh in ipairs(doc.shelves) do if sh.id == id then return P.EditShelf(screen, sh) end end
	end, { subtitle = "Des articles de plusieurs addons, réunis dans une catégorie, en tête de celle-ci" })
end

function P.EditShelf(screen, source)
	local doc = P.Doc()
	local sh = source and table.Copy(source) or { id = "", label = "Sélection", icon = "star", cat = "promo", keys = {}, on = true }

	local root, scroll, foot, ed = openEditor(screen, source and ("Rayon « " .. sh.label .. " »") or "Nouveau rayon")

	fieldLabel(scroll, "Nom du rayon")
	entry(scroll, sh.label, "Sélection de Noël", function(v) sh.label = v end)

	fieldLabel(scroll, "Catégorie")
	local cat = scroll:Add("MRPComboBox")
	cat:SetTall(S(42))
	for _, c in ipairs(catChoices()) do cat:AddChoice(c[1], c[2], c[2] == sh.cat) end
	cat.OnSelect = function(_, _, id) sh.cat = id end

	fieldLabel(scroll, "Icône")
	local icon = scroll:Add("MRPComboBox")
	icon:SetTall(S(42))
	for _, n in ipairs(Shop.CatIcons) do icon:AddChoice(n, n, n == sh.icon) end
	icon.OnSelect = function(_, _, n) sh.icon = n end

	local on = scroll:Add("MRPToggle")
	on:SetLabel("Visible")
	on:SetChecked(sh.on ~= false, true)
	on.OnChange = function(_, v) sh.on = v end
	on:DockMargin(0, S(MRP.Space.MD), 0, 0)

	fieldLabel(scroll, ("Articles (%d au plus)"):format(Shop.VitrineMax.shelfKeys))

	local pick = scroll:Add("MRPButton")
	pick:SetButtonSize("sm")
	pick:SetTall(S(38))

	local list = scroll:Add("Panel")
	list.PerformLayout = function(b)
		local h = 0
		for _, c in ipairs(b:GetChildren()) do local _, t, _, bo = c:GetDockMargin() h = h + c:GetTall() + t + bo end
		if b:GetTall() ~= h then b:SetTall(h) scroll:InvalidateLayout() end
	end

	local function rebuild()
		pick:SetVariant(ed.picking and "primary" or "secondary")
		pick:SetIcon(ed.picking and "check" or "plus")
		pick:SetLabel(ed.picking and "Terminé : fin du choix" or "Choisir des articles dans la liste")

		list:Clear()
		for i, k in ipairs(sh.keys) do
			local it = Shop.ItemByKey(k)
			local r = Shop.UI.listRow(list, { n = it and it.n or k, s = (Shop.SectionById[k:match("^([%w_]+):")] or {}).label },
				function() return false end, nil)
			r:SetMouseInputEnabled(true)
			r:Dock(TOP)
			r:DockMargin(0, 0, 0, S(MRP.Space.XS))

			local del = vgui.Create("MRPIconButton", r)
			del:SetIcon("trash")
			del:SetSize(S(36), S(36))
			del.PerformLayout = function(b) b:SetPos(r:GetWide() - S(44), (r:GetTall() - S(36)) / 2) end
			del.DoClick = function() table.remove(sh.keys, i) rebuild() end
		end
		list:InvalidateLayout()
	end

	ed.rebuild = rebuild
	ed.toggle = function(it)
		if it.s == "packs" then MRP.Notify("Les lots restent dans la Promotion.", "warning") return true end

		for i, k in ipairs(sh.keys) do
			if k == it.k then table.remove(sh.keys, i) rebuild() return true end
		end

		if #sh.keys >= Shop.VitrineMax.shelfKeys then return true end
		sh.keys[#sh.keys + 1] = it.k
		MRP.Play("Select")
		rebuild()
		return true
	end
	ed.has = function(it) for _, k in ipairs(sh.keys) do if k == it.k then return true end end return false end

	pick.DoClick = function()
		ed.picking = not ed.picking
		rebuild()
	end
	rebuild()

	footButtons(foot, "Enregistrer dans le brouillon", function()
		if #sh.keys == 0 then return MRP.Notify("Le rayon est vide.", "warning") end

		P.SaveDoc(function(dd)
			if sh.id == "" then
				local base = string.lower(MRP.Fold and MRP.Fold(sh.label) or sh.label):gsub("[^%w]+", "_"):sub(1, 24)
				local id, n, taken = base ~= "" and base or "rayon", 1, {}
				for _, x in ipairs(dd.shelves) do taken[x.id] = true end
				while taken[id] do n = n + 1 id = base .. "_" .. n end
				sh.id = id
				dd.shelves[#dd.shelves + 1] = sh
			else
				for i, x in ipairs(dd.shelves) do if x.id == sh.id then dd.shelves[i] = sh end end
			end
		end)
		ed.close()
	end, source and function()
		P.SaveDoc(function(dd)
			for i = #dd.shelves, 1, -1 do if dd.shelves[i].id == sh.id then table.remove(dd.shelves, i) end end
		end)
		ed.close()
	end)
end

 

function P.ChooseBanner(screen)
	local doc = P.Doc()
	local choices = { { label = "Nouvelle bannière", data = false, icon = "plus" } }
	for _, b in ipairs(doc.banners or {}) do
		choices[#choices + 1] = { label = b.title .. (b.on == false and " (masquée)" or ""), data = b.id, icon = "image" }
	end

	MRP.Choose("Bannières de la Promotion", choices, function(_, _, id)
		if not id then return P.EditBanner(screen, nil) end
		for _, b in ipairs(doc.banners) do if b.id == id then return P.EditBanner(screen, b) end end
	end, { subtitle = "Elles passent en tête du bandeau d'accueil, avant les annonces automatiques" })
end

local function linkText(link)
	if not link then return "Aucun lien" end
	if link.t == "ultra" then return "La page de l'Ultra" end
	if link.t == "cat" then
		for _, c in ipairs(Shop.Layout().cats) do if c.id == link.v then return "Catégorie : " .. c.label end end
		return "Catégorie : " .. tostring(link.v)
	end
	local it = Shop.ItemByKey(link.v or "")
	return "Article : " .. (it and it.n or tostring(link.v))
end

function P.EditBanner(screen, source)
	local b = source and table.Copy(source) or { id = "", title = "", kicker = "À la une", text = "", on = true }

	local root, scroll, foot, ed = openEditor(screen, source and ("Bannière « " .. b.title .. " »") or "Nouvelle bannière")

	fieldLabel(scroll, "Surtitre")
	entry(scroll, b.kicker, "À la une, Nouveau, Événement…", function(v) b.kicker = v end)

	fieldLabel(scroll, "Titre")
	entry(scroll, b.title, "Les soldes d'hiver", function(v) b.title = v end)

	fieldLabel(scroll, "Texte")
	local t = entry(scroll, b.text, "Une ou deux phrases", function(v) b.text = v end)
	t:SetMultiline(true)
	t:SetTall(S(96))

	fieldLabel(scroll, "Image")
	entry(scroll, b.img, "https://modernlyrp.fr/…png", function(v) b.img = v end)
	local hosts = scroll:Add("MRPLabel")
	hosts:SetRole("Small")
	hosts:SetColor(MRP.Color.TextMuted)
	hosts:SetWrap(true)
	hosts:SetAutoHeight(true)
	hosts:SetText(hostsText() .. " Sans image : le visuel de l'article lié.")
	imagePreview(scroll, function() return b.img end, "Pas d'image : le visuel de l'article lié")

	fieldLabel(scroll, "Au clic")
	local linkL = scroll:Add("MRPLabel")
	linkL:SetRole("BodyStrong")
	linkL:SetAutoHeight(true)
	linkL:SetText(linkText(b.link))

	local links = scroll:Add("MRPShopFlow")
	local function lb(label, icon, fn)
		local x = links:Add("MRPButton")
		x:SetVariant("secondary")
		x:SetButtonSize("sm")
		x:SetIcon(icon)
		x:SetLabel(label)
		x:SizeToLabel(MRP.Space.MD)
		x.DoClick = fn
		return x
	end

	local function setLink(l)
		b.link = l
		linkL:SetText(linkText(l))
	end

	ed.toggle = function(it)
		setLink({ t = "item", v = it.k })
		ed.picking = false
		MRP.Play("Select")
		return true
	end
	ed.has = function(it) return b.link and b.link.t == "item" and b.link.v == it.k end

	lb("Un article ou un lot (cliquez sa carte)", "eye", function()
		ed.picking = true
		MRP.Notify("Cliquez la carte de l'article ou du lot, à gauche.", "info", 6)
	end)
	lb("Une catégorie", "layers", function()
		local ch = {}
		for _, c in ipairs(catChoices()) do ch[#ch + 1] = { label = c[1], data = c[2] } end
		MRP.Choose("Catégorie", ch, function(_, _, id) setLink({ t = "cat", v = id }) end)
	end)
	lb("L'Ultra", "vip", function() setLink({ t = "ultra" }) end)
	lb("Aucun", "close", function() setLink(nil) end)

	fieldLabel(scroll, "Dates (JJ/MM/AAAA HH:MM, vide : sans)")
	local dates = scroll:Add("Panel")
	dates:SetTall(S(42))
	local startE = vgui.Create("MRPTextEntry", dates)
	startE:Dock(LEFT)
	startE:SetPlaceholder("Début")
	startE:SetValue(showDate(b.start))
	local stopE = vgui.Create("MRPTextEntry", dates)
	stopE:Dock(FILL)
	stopE:DockMargin(S(MRP.Space.SM), 0, 0, 0)
	stopE:SetPlaceholder("Fin")
	stopE:SetValue(showDate(b.stop))
	dates.PerformLayout = function(_, w) startE:SetWide(math.floor((w - S(MRP.Space.SM)) / 2)) end
	startE.OnChange = function(self) local x = parseDate(self:GetValue()) if x then b.start = x > 0 and x or nil end end
	stopE.OnChange = function(self) local x = parseDate(self:GetValue()) if x then b.stop = x > 0 and x or nil end end

	local on = scroll:Add("MRPToggle")
	on:SetLabel("Visible")
	on:SetChecked(b.on ~= false, true)
	on.OnChange = function(_, v) b.on = v end
	on:DockMargin(0, S(MRP.Space.MD), 0, 0)

	footButtons(foot, "Enregistrer dans le brouillon", function()
		if string.Trim(b.title or "") == "" then return MRP.Notify("La bannière a besoin d'un titre.", "warning") end
		if b.img == "" then b.img = nil end

		P.SaveDoc(function(dd)
			if b.id == "" then
				local base = string.lower(MRP.Fold and MRP.Fold(b.title) or b.title):gsub("[^%w]+", "_"):sub(1, 24)
				local id, n, taken = base ~= "" and base or "banniere", 1, {}
				for _, x in ipairs(dd.banners) do taken[x.id] = true end
				while taken[id] do n = n + 1 id = base .. "_" .. n end
				b.id = id
				dd.banners[#dd.banners + 1] = b
			else
				for i, x in ipairs(dd.banners) do if x.id == b.id then dd.banners[i] = b end end
			end
		end)
		ed.close()
	end, source and function()
		P.SaveDoc(function(dd)
			for i = #dd.banners, 1, -1 do if dd.banners[i].id == b.id then table.remove(dd.banners, i) end end
		end)
		ed.close()
	end)
end

