-- oink.industries
-- lua source: addons/mrp_stats/lua/mrp_stats/cl_stats.lua









local Stats = MRP_Stats
local S = MRP.S
local Fmt = Stats.Fmt

local UI = Stats.UI or {}
Stats.UI = UI

local PERIODS = {
	{ 7, "7 derniers jours" }, { 30, "30 derniers jours" }, { 90, "90 derniers jours" },
	{ 365, "12 derniers mois" }, { 0, "Depuis le début du suivi" },
}

local LANGS = {
	fr = "Français", en = "Anglais", de = "Allemand", es = "Espagnol", ["es-es"] = "Espagnol",
	it = "Italien", pt = "Portugais", ["pt-br"] = "Portugais (Brésil)", ["pt-pt"] = "Portugais",
	nl = "Néerlandais", pl = "Polonais", ru = "Russe", uk = "Ukrainien", tr = "Turc",
	ar = "Arabe", ["zh-cn"] = "Chinois", ["zh-tw"] = "Chinois", ja = "Japonais", ko = "Coréen",
	sv = "Suédois", da = "Danois", fi = "Finnois", no = "Norvégien", cs = "Tchèque", ro = "Roumain",
	hu = "Hongrois", el = "Grec", ["?"] = "Inconnue",
}

local function pct(x) return x and (Fmt(x * 100, 1) .. " %") or "-" end
local function hours(h) return Fmt(h, 1) .. " h" end
local function shortDay(d) return d and (d:sub(9, 10) .. "/" .. d:sub(6, 7)) or "" end

local function send(tbl)
	net.Start(Stats.NET_REQ)
		MRP.Net.WriteTable(tbl)
	net.SendToServer()
end

function UI.Request()
	UI.Loading = true
	send({ a = "report", p = UI.Period or 30 })
	if IsValid(UI.Refresh) then UI.Refresh:SetLoading(true) end
end

 
 
 

local function grid(parent, cols)
	local g = parent:Add("MRPGrid")
	g:Dock(TOP)
	g:SetMinColumn(cols or 230)
	g:SetGap(MRP.Space.SM)
	return g
end

 
 
 
local SERIES = Stats.Series

local function tile(g, label, value, hint, tone)
	local t = g:Add("MRPStatsTile")
	t:SetLabel(label)
	t:SetValue(value)
	t:SetHint(hint)
	t:SetTone(tone)
	return t
end

local function bars(parent, title, points, fmt, col)
	local b = parent:Add("MRPStatsBars")
	b:Dock(TOP)
	b:SetData(title, points, fmt, col)
	return b
end

local function hbars(parent, title, rows, col)
	local b = parent:Add("MRPStatsHBars")
	b:Dock(TOP)
	b:SetData(title, rows, col)
	return b
end

local function note(parent, text)
	local l = MRP.UI.Note(parent, text)
	l:Dock(TOP)

	return l
end

local function daySeries(rep, field, dec)
	local pts = {}
	for _, d in ipairs(rep.days) do
		pts[#pts + 1] = { label = shortDay(d.d), tip = shortDay(d.d), value = d[field] or 0 }
	end
	return pts, function(v) return Fmt(v, dec) end
end

 
 
 

local Tabs = {}

function Tabs.audience(p, rep)
	local k = rep.kpi
	local g = grid(p)

	local peakHint
	if k.peakAt then
		peakHint = ("le %s à %d h"):format(shortDay(Stats.Day(k.peakAt)), Stats.HourOfDay(k.peakAt))
	end

	tile(g, "Joueurs uniques", Fmt(k.uniques), ("dont %s nouveaux"):format(Fmt(k.new)))
	tile(g, "Pic simultané", Fmt(k.peak) .. " / " .. rep.server.slots, peakHint)
	tile(g, "Moyenne connectés", Fmt(k.avg, 1), "sur toute la période, heures creuses comprises")
	tile(g, "Heures jouées", Fmt(k.hours, 0) .. " h", k.uniques > 0 and ("%s h par joueur"):format(Fmt(k.hours / k.uniques, 1)) or nil)
	tile(g, "Actifs par jour", Fmt(k.dau, 1), "moyenne des joueurs uniques quotidiens")
	tile(g, "Actifs sur 7 jours", Fmt(k.wau), "joueurs venus au moins une fois")
	tile(g, "Actifs sur 30 jours", Fmt(k.mau), "joueurs venus au moins une fois")
	tile(g, "Sessions", Fmt(k.sessions), k.sessions > 0 and ("%s en moyenne"):format(MRP.FormatDuration(k.sessionAvg)) or nil)

	local pts, fmt = daySeries(rep, "u")
	bars(p, "Joueurs uniques par jour", pts, fmt)

	pts, fmt = daySeries(rep, "pk")
	bars(p, "Pic de joueurs simultanés par jour", pts, fmt, SERIES.Alt)

	local prof = {}
	for h = 0, 23 do
		prof[#prof + 1] = { label = ("%dh"):format(h), tip = ("%d h - %d h"):format(h, (h + 1) % 24), value = rep.profile[h] or rep.profile[tostring(h)] or 0 }
	end
	bars(p, "Affluence selon l'heure (Paris, joueurs connectés en moyenne)", prof, function(v) return Fmt(v, 1) end, SERIES.Third)

	local txt = ("Suivi depuis le %s. %s joueurs connus au total."):format(shortDay(Stats.Day(rep.since)) .. "/" .. Stats.Day(rep.since):sub(1, 4), Fmt(k.known))
	if rep.baseline then
		txt = txt .. (" Avant le suivi : %s joueurs déjà venus et %s h de jeu (source %s), non détaillés par jour.")
			:format(Fmt(rep.baseline.players), Fmt(rep.baseline.hours), rep.baseline.src or "?")
	end
	note(p, txt)
end

function Tabs.loyalty(p, rep)
	local k = rep.kpi
	local g = grid(p)

	for _, n in ipairs({ 1, 7, 30 }) do
		local r = k.retention[n] or k.retention[tostring(n)] or {}
		tile(g, ("Rétention J%d"):format(n), pct(r.rate),
			(r.cohort or 0) > 0 and ("%s revenus sur %s nouveaux"):format(Fmt(r.back), Fmt(r.cohort)) or "pas encore assez de recul")
	end

	tile(g, "Joueurs revenus", Fmt(k.returning), "déjà venus avant la période")
	tile(g, "Session moyenne", k.sessions > 0 and MRP.FormatDuration(k.sessionAvg) or "-", "sessions d'une minute et plus")
	tile(g, "Plus longue session", k.sessionMax > 0 and MRP.FormatDuration(k.sessionMax) or "-", nil)

	local b = rep.sessionBuckets or {}
	local labels = { "Moins de 15 min", "15 min à 1 h", "1 h à 2 h", "2 h à 4 h", "Plus de 4 h" }
	local rows = {}
	for i, l in ipairs(labels) do rows[#rows + 1] = { label = l, value = b[i] or 0 } end
	hbars(p, "Durée des sessions", rows)

	local langs = {}
	for _, l in ipairs(rep.langs or {}) do
		langs[#langs + 1] = { label = LANGS[l.k] or l.k, value = l.n }
	end
	hbars(p, "Langue du jeu des joueurs actifs", langs, SERIES.Alt)

	local pts, fmt = daySeries(rep, "n")
	bars(p, "Nouveaux joueurs par jour", pts, fmt, SERIES.Third)

	note(p, "La rétention compte les nouveaux joueurs de la période revenus au moins N jours après leur première visite. Les joueurs trop récents pour avoir eu ce recul ne sont pas comptés.")
end

function Tabs.jobs(p, rep)
	local rows = {}
	for _, j in ipairs(rep.jobs or {}) do
		rows[#rows + 1] = { label = j.k, value = j.h, text = ("%s, %s prise%s"):format(hours(j.h), Fmt(j.j), j.j > 1 and "s" or "") }
	end
	hbars(p, "Temps passé par métier", rows)
	note(p, "Temps cumulé de tous les joueurs dans chaque métier, et nombre de fois où le métier a été pris.")
end

function Tabs.activity(p, rep)
	local keys = {}
	for key in pairs(rep.counts or {}) do
		if key:sub(1, 4) ~= "eco." and key:sub(1, 5) ~= "perf." then keys[#keys + 1] = key end
	end
	table.sort(keys, function(a, b) return (rep.counts[a] or 0) > (rep.counts[b] or 0) end)

	if #keys == 0 then
		local e = p:Add("MRPEmptyState")
		e:Dock(TOP)
		e:SetIcon("message")
		e:SetTitle("Aucune activité mesurée")
		e:SetDescription("Le module Activité RP est peut-être éteint, ou rien ne s'est encore passé sur cette période.")
		return
	end

	local nDays = math.max(1, #rep.days)
	local g = grid(p)

	for _, key in ipairs(keys) do
		local v = rep.counts[key]
		tile(g, Stats.CountLabels[key] or key, Fmt(v), ("%s par jour"):format(Fmt(v / nDays, 1)))
	end

	note(p, "Les autres addons peuvent ajouter leurs compteurs (MRP_Stats.Count) : ils apparaissent ici sous leur clé tant qu'aucun libellé n'est déclaré.")
end

function Tabs.economy(p, rep)
	local eco = rep.eco or {}
	local last = eco[#eco]
	local c = rep.counts or {}

	if not last then
		local e = p:Add("MRPEmptyState")
		e:Dock(TOP)
		e:SetIcon("money")
		e:SetTitle("Pas encore de photo économique")
		e:SetDescription("Le module Économie prend une photo par jour. Elle apparaît ici dès la première.")
		return
	end

	local g = grid(p)
	tile(g, "Argent en circulation", MRP.Money(last.w + last.b), "portefeuilles et banque", MRP.Color.Money)
	tile(g, "Portefeuilles", MRP.Money(last.w), ("%s joueurs"):format(Fmt(last.n)), MRP.Color.Money)
	tile(g, "Banque", MRP.Money(last.b), ("%s comptes"):format(Fmt(last.bn)), MRP.Color.Money)
	tile(g, "Portefeuille médian", MRP.Money(last.m), "la moitié des joueurs a moins")
	tile(g, "Part des 10 % plus riches", pct(last.top), "dans le total des portefeuilles")
	tile(g, "Salaires versés", MRP.Money(c["eco.salary"] or 0), "sur la période")
	tile(g, "Argent reçu", MRP.Money(c["eco.gain"] or 0), "entrées des portefeuilles", MRP.Color.Success)
	tile(g, "Argent dépensé", MRP.Money(c["eco.spend"] or 0), "sorties des portefeuilles", MRP.Color.Danger)

	local pts = {}
	for _, e in ipairs(eco) do
		pts[#pts + 1] = { label = shortDay(e.d), tip = shortDay(e.d), value = e.w + e.b }
	end
	bars(p, "Argent en circulation par jour", pts, function(v) return MRP.Compact and MRP.Compact(v) or Fmt(v) end, SERIES.Money)

	note(p, ("Photo du %s. Les flux comptent chaque mouvement de portefeuille : un virement entre deux joueurs apparaît en entrée et en sortie."):format(shortDay(last.d)))
end

function Tabs.perf(p, rep)
	local pf = rep.perf or {}
	local g = grid(p)

	tile(g, "Tickrate moyen", pf.tickrate and (Fmt(pf.tickrate, 1) .. " / " .. pf.target) or "-", "ticks par seconde réellement tenus")
	tile(g, "Pire ralentissement", pf.worstMs and (Fmt(pf.worstMs) .. " ms") or "-", "le tick le plus long mesuré")
	tile(g, "Ralentissements", Fmt(pf.spikes), "ticks plus de 4 fois trop longs")
	tile(g, "Mémoire Lua", pf.memMB and (Fmt(pf.memMB, 1) .. " Mo") or "-", "le plus haut relevé")
	tile(g, "Redémarrages", Fmt(pf.restarts), "sur la période")
	tile(g, "Heures mesurées", Fmt(pf.hours), "heures avec au moins un joueur")

	local tr, sp = {}, {}
	for _, d in ipairs(pf.days or {}) do
		tr[#tr + 1] = { label = shortDay(d.d), tip = shortDay(d.d), value = d.tr or 0 }
		sp[#sp + 1] = { label = shortDay(d.d), tip = shortDay(d.d), value = d.sp or 0 }
	end
	bars(p, "Tickrate moyen par jour", tr, function(v) return Fmt(v, 1) end)
	bars(p, "Ralentissements par jour", sp, function(v) return Fmt(v) end, SERIES.Warn)

	note(p, "Mesuré seulement quand des joueurs sont connectés : un serveur vide hiberne et ne tourne pas.")
end

function Tabs.modules(p, rep)
	note(p, ("Chaque module s'éteint séparément : éteint, il ne laisse ni hook ni minuteur. Un module qui dépasse %d ms de calcul par minute trois minutes de suite s'éteint tout seul.")
		:format(rep.budget or 25))

	for _, m in ipairs(rep.modules or {}) do
		local def = Stats.ModuleById[m.id]
		if def then
			local card = p:Add("MRPPanel")
			card:Dock(TOP)
			card:SetPadding(MRP.Space.MD)

			local tog = card:Add("MRPToggle")
			tog:Dock(TOP)
			tog:SetLabel(def.label)
			tog:SetDescription(def.desc)
			tog:SetChecked(m.on, true)
			tog.OnChange = function(_, checked)
				MRP.Settings.Push(Stats.ID, "mod_" .. m.id, checked)
				timer.Create("MRP_Stats.Reload", 0.6, 1, function() if IsValid(UI.Frame) then UI.Request() end end)
			end

			local meta = card:Add("MRPLabel")
			meta:Dock(TOP)
			meta:SetRole("Small")
			meta:SetColor(MRP.Color.TextMuted)
			meta:SetWrap(true)
			meta:SetAutoHeight(true)

			local txt = ("Coût prévu : %s  Coût mesuré : %s ms par minute."):format(def.cost, m.on and Fmt(m.ms, 2) or "0")
			if m.auto then
				txt = txt .. (" Éteint automatiquement le %s (%s ms par minute)."):format(
					os.date("%d/%m à %H:%M", m.auto.at or 0), Fmt(m.auto.ms or 0, 1))
				meta:SetColor(MRP.Color.Warning)
			end
			meta:SetText(txt)

			card.PerformLayout = function(self, w, h)
				local need = S(MRP.Space.MD) * 2 + tog:GetTall() + meta:GetTall() + S(MRP.Space.XS)
				if math.abs(h - need) > 1 then self:SetTall(need) end
			end
			card:SetTall(S(120))
		end
	end
end

local TAB_LIST = {
	{ "audience", "Audience", "users" },
	{ "loyalty", "Fidélité", "heart" },
	{ "jobs", "Métiers", "license" },
	{ "activity", "Activité RP", "message" },
	{ "economy", "Économie", "money" },
	{ "perf", "Performance", "gauge" },
	{ "modules", "Modules", "settings" },
}

 
 
 

function UI.Build()
	local scroll = UI.Scroll
	if not IsValid(scroll) then return end

	scroll:GetCanvas():Clear()

	local rep = UI.Report
	if not rep then
		local e = scroll:Add("MRPEmptyState")
		e:Dock(TOP)
		e:SetIcon("gauge")
		e:SetTitle("Chargement des statistiques")
		return
	end

	local tab = IsValid(UI.Tabs) and UI.Tabs:GetActiveTab() or "audience"
	local fn = Tabs[tab] or Tabs.audience

	local ok, err = pcall(fn, scroll, rep)
	if not ok then
		ErrorNoHalt("[mrp_stats] onglet " .. tostring(tab) .. " : " .. tostring(err) .. "\n")
	end
end

function UI.Open()
	if IsValid(UI.Frame) then UI.Frame:Close() end

	UI.Period = UI.Period or 30
	UI.Report = nil

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Statistiques")
	f:SetSubtitle("Audience et activité du serveur, exportables pour les partenaires")
	f:SetResponsiveSize(0.72, 0.84, 980, 640, 1560, 1000)
	f:Open()
	UI.Frame = f

	local bar = vgui.Create("MRPRow", f.Body)
	bar:Dock(TOP)
	bar:SetGap(MRP.Space.XS)
	bar:DockMargin(0, 0, 0, S(MRP.Space.SM))

	local period = bar:Add("MRPComboBox")
	period:SetWide(S(280))
	for _, pr in ipairs(PERIODS) do period:AddChoice(pr[2], pr[1], pr[1] == UI.Period) end
	period.OnSelect = function(_, _, data)
		UI.Period = tonumber(data) or 30
		UI.Request()
	end

	local refresh = bar:Add("MRPButton")
	refresh:SetLabel("Actualiser")
	refresh:SetIcon("refresh")
	refresh:SetVariant("ghost")
	refresh:SizeToLabel()
	refresh.DoClick = function() UI.Request() end
	UI.Refresh = refresh

	local export = bar:Add("MRPButton")
	export:SetLabel("Exporter en CSV")
	export:SetIcon("external")
	export:SizeToLabel()
	export.DoClick = function()
		export:SetLoading(true)
		send({ a = "export", p = UI.Period })
	end
	UI.Export = export

	local tabs = vgui.Create("MRPTabs", f.Body)
	tabs:Dock(TOP)
	for _, t in ipairs(TAB_LIST) do tabs:AddTab(t[1], t[2], t[3]) end
	tabs:SetMemory("mrp_stats.tab")
	tabs.OnTabChanged = function() UI.Build() end
	UI.Tabs = tabs

	local scroll = vgui.Create("MRPScrollPanel", f.Body)
	scroll:Dock(FILL)
	scroll:DockMargin(0, S(MRP.Space.SM), 0, 0)
	scroll:SetItemSpacing(MRP.Space.SM)
	UI.Scroll = scroll

	UI.Build()
	UI.Request()
end

concommand.Add("mrp_stats", function() UI.Open() end)

 
 
 

net.Receive(Stats.NET_DATA, function()
	local msg = MRP.Net.ReadTable(65000)
	if not istable(msg) then return end

	if msg.a == "report" and istable(msg.rep) then
		UI.Loading = false
		UI.Report = msg.rep
		if IsValid(UI.Refresh) then UI.Refresh:SetLoading(false) end
		UI.Build()
	elseif msg.a == "export" then
		if IsValid(UI.Export) then UI.Export:SetLoading(false) end

		if isstring(msg.clip) and msg.clip ~= "" then SetClipboardText(msg.clip) end

		MRP.Notify(("Export écrit dans %s. Résumé et détail par jour copiés : collez-les dans un tableur."):format(tostring(msg.dir)), "success", 8)
	end
end)

