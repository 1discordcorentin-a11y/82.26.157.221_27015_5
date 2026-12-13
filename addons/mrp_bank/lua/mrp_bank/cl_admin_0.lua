-- oink.industries
-- lua source: addons/mrp_bank/lua/mrp_bank/cl_admin.lua








local NET = MRP_Bank.NET

local Admin = {}
MRP_Bank.AdminUI = Admin

local STATUS = { [0] = "En service", [1] = "Vide", [2] = "Hors service", [3] = "Piratage", [4] = "Fermé" }
local STATUS_COLOR = function(s)
	return s == 0 and MRP.Color.Success or s == 1 and MRP.Color.Warning or MRP.Color.Danger
end

local KIND = { personal = "Courant", savings = "Livret", joint = "Commun", system = "Système" }

local function clear(scroll)
	scroll:GetCanvas():Clear()
end

 
 
 

local function buildAccounts(body)
	local left = vgui.Create("Panel", body)
	left:Dock(LEFT)
	left:SetWide(MRP.S(380))
	left:DockMargin(0, 0, MRP.S(MRP.Space.MD), 0)

	local search = vgui.Create("MRPTextEntry", left)
	search:Dock(TOP)
	search:SetPlaceholder("Nom ou numéro de compte")
	search:SetIcon("search")

	local list = vgui.Create("MRPScrollPanel", left)
	list:Dock(FILL)
	list:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	list:SetItemSpacing(MRP.Space.XXS)

	local detail = vgui.Create("MRPScrollPanel", body)
	detail:Dock(FILL)
	detail:SetItemSpacing(MRP.Space.XS)

	Admin.List, Admin.Detail = list, detail

	local function run()
		MRP_Bank.Send({ a = "admin_search", q = search:GetValue() })
	end

	search.OnEnter = run

	 
	search.OnChange = function()
		timer.Create("MRP_Bank.AdminSearch", 0.4, 1, function()
			if IsValid(search) then run() end
		end)
	end

	run()
end

function Admin.ShowSearch(rows)
	local list = Admin.List
	if not IsValid(list) then return end

	clear(list)

	for _, acc in ipairs(rows) do
		local item = list:Add("MRPListItem")
		item:Dock(TOP)
		item:SetLabel(("%s  %s"):format(acc.name ~= "" and acc.name or acc.owner, MRP_Bank.FormatNumber(acc.number)))
		item:SetMeta(KIND[acc.kind] .. " " .. MRP.Money(acc.balance))
		item:SetIcon(acc.frozen and "lock" or acc.kind == "joint" and "users" or "bank")

		if acc.frozen then item:SetMetaColor(MRP.Color.Danger) end

		item.DoClick = function()
			Admin.Current = acc.id
			MRP_Bank.Send({ a = "admin_account", id = acc.id })
		end
	end

	if #rows == 0 then
		local empty = list:Add("MRPEmptyState")
		empty:Dock(TOP)
		empty:SetTall(MRP.S(200))
	end
end

function Admin.ShowAccount(acc)
	local d = Admin.Detail
	if not IsValid(d) then return end

	clear(d)

	local head = d:Add("MRPLabel")
	head:Dock(TOP)
	head:SetRole("H2")
	head:SetText(acc.name ~= "" and acc.name or acc.owner)

	local sub = d:Add("MRPLabel")
	sub:Dock(TOP)
	sub:SetRole("Body")
	sub:SetColor(MRP.Color.TextSoft)
	sub:SetText(("%s  %s  %s%s"):format(KIND[acc.kind] or acc.kind, MRP_Bank.FormatNumber(acc.number),
		acc.online and "chargé" or "hors ligne", acc.members and ("  Membres : " .. table.concat(acc.members, ", ")) or ""))

	local bal = d:Add("MRPLabel")
	bal:Dock(TOP)
	bal:SetRole("MoneyMedium")
	bal:SetText(MRP.Money(acc.balance) .. (acc.frozen and "  (gelé)" or ""))

	 
	local row = d:Add("MRPRow")
	row:Dock(TOP)
	row:SetGap(MRP.Space.XS)

	local delta = row:Add("MRPTextEntry")
	delta:SetWide(MRP.S(170))
	delta:SetPlaceholder("+ ou - montant")
	delta:SetIcon("money")

	local reason = row:Add("MRPTextEntry")
	reason:SetWide(MRP.S(320))
	reason:SetPlaceholder("Raison (obligatoire)")

	local apply = row:Add("MRPButton")
	apply:SetLabel("Corriger")
	apply:SizeToLabel()
	apply.DoClick = function()
		local n = tonumber((delta:GetValue():gsub("%s", "")))

		if not n or n == 0 then return MRP.Notify("Montant invalide.", "warning") end

		MRP.Confirm("Corriger le solde", ("%s sur %s : %s"):format(MRP.Money(n), MRP_Bank.FormatNumber(acc.number), reason:GetValue()), function()
			MRP_Bank.Send({ a = "admin_adjust", id = acc.id, delta = n, reason = reason:GetValue() })
		end)
	end

	local freeze = row:Add("MRPButton")
	freeze:SetLabel(acc.frozen and "Dégeler" or "Geler")
	freeze:SetVariant(acc.frozen and "success" or "danger")
	freeze:SizeToLabel()
	freeze.DoClick = function()
		MRP_Bank.Send({ a = "admin_freeze", id = acc.id, frozen = not acc.frozen })
	end

	if acc.kind == "personal" or acc.kind == "savings" then
		local unlock = row:Add("MRPButton")
		unlock:SetLabel("Débloquer la carte")
		unlock:SetVariant("ghost")
		unlock:SetIcon("unlock")
		unlock:SizeToLabel()
		unlock.DoClick = function()
			MRP_Bank.Send({ a = "admin_unlock", id = acc.id })
		end
	end

	 
	local title = d:Add("MRPSectionTitle")
	title:Dock(TOP)
	title:SetText(("Journal, page %d / %d"):format(acc.page, acc.pages))

	for _, r in ipairs(acc.rows or {}) do
		local item = d:Add("MRPListItem")
		item:Dock(TOP)

		local other = r.other:match("|(.*)$") or r.other
		local detail = table.concat({ other, r.memo, r.who ~= "" and ("par " .. r.who) or nil }, "  ")

		item:SetLabel(("%s  %s  %s"):format(os.date("%d/%m %H:%M", r.at), MRP_Bank.TxLabel[r.kind] or r.kind, detail))
		item:SetMeta((r.amount > 0 and "+" or "") .. MRP.Money(r.amount) .. "  =  " .. MRP.Money(r.balance))
		item:SetMetaColor(r.amount > 0 and MRP.Color.Success or nil)
		item:SetRole("Small")
	end

	local nav = d:Add("MRPRow")
	nav:Dock(TOP)
	nav:SetGap(MRP.Space.XS)

	if acc.page > 1 then
		local prev = nav:Add("MRPButton")
		prev:SetLabel("Précédente")
		prev:SetVariant("ghost")
		prev:SizeToLabel()
		prev.DoClick = function() MRP_Bank.Send({ a = "admin_account", id = acc.id, page = acc.page - 1 }) end
	end

	if acc.page < acc.pages then
		local nxt = nav:Add("MRPButton")
		nxt:SetLabel("Suivante")
		nxt:SetVariant("ghost")
		nxt:SizeToLabel()
		nxt.DoClick = function() MRP_Bank.Send({ a = "admin_account", id = acc.id, page = acc.page + 1 }) end
	end
end

 
 
 

local function buildAtms(body)
	local list = vgui.Create("MRPScrollPanel", body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XXS)

	Admin.Atms = list

	local hint = vgui.Create("MRPLabel", body)
	hint:Dock(BOTTOM)
	hint:SetRole("Caption")
	hint:SetColor(MRP.Color.TextMuted)
	hint:SetWrap(true)
	hint:SetText("Poser : visez le sol et tapez mrp_bank_atm_place en console. Retirer : visez la machine, mrp_bank_atm_remove.")

	MRP_Bank.Send({ a = "admin_atms" })
end

function Admin.ShowAtms(rows)
	local list = Admin.Atms
	if not IsValid(list) then return end

	clear(list)

	for _, atm in ipairs(rows) do
		local item = list:Add("MRPListItem")
		item:Dock(TOP)
		item:SetLabel(("#%d  %s%s"):format(atm.ent, atm.pos, atm.user and ("  utilisé par " .. atm.user) or ""))
		item:SetMeta(STATUS[atm.status] .. (atm.wants and "  - attend une cassette" or ""))
		item:SetMetaColor(STATUS_COLOR(atm.status))
		item:SetIcon("bank")

		item.DoClick = function()
			MRP.Menu({
				{ label = "Remettre en service", icon = "refresh", onClick = function() MRP_Bank.Send({ a = "admin_atm", ent = atm.ent, do_ = "refill" }) end },
				{ label = atm.status == 4 and "Rouvrir" or "Fermer", icon = atm.status == 4 and "unlock" or "lock",
					onClick = function() MRP_Bank.Send({ a = "admin_atm", ent = atm.ent, do_ = atm.status == 4 and "unlock" or "lock" }) end },
				{ label = "S'y rendre", icon = "arrowright", onClick = function() MRP_Bank.Send({ a = "admin_atm", ent = atm.ent, do_ = "goto" }) end },
			})
		end
	end
end

 
 
 
 
 
 
 

local function goldText(ug)
	return MRP_Gold and MRP_Gold.Format and MRP_Gold.Format(ug) or tostring(ug)
end

 
local function parseGold(raw)
	raw = string.gsub(string.lower(tostring(raw or "")), "[%sg]", "")
	raw = string.gsub(raw, ",", ".")

	local n = tonumber(raw)
	if not n or n ~= n or n <= 0 then return nil end

	return math.floor(n * (MRP_Gold and MRP_Gold.UG or 1000000) + 0.5)
end

local function goldInput(ug)
	return (string.format("%.4f", (ug or 0) / (MRP_Gold and MRP_Gold.UG or 1000000)):gsub("0+$", ""):gsub("%.$", ""):gsub("%.", ","))
end

 
local function packForm(d, p)
	local title = d:Add("MRPSectionTitle")
	title:Dock(TOP)
	title:SetText(p and ("Modifier : " .. p.name) or "Nouveau pack")

	local row = d:Add("MRPRow")
	row:Dock(TOP)
	row:SetGap(MRP.Space.XS)

	local name = row:Add("MRPTextEntry")
	name:SetWide(MRP.S(240))
	name:SetPlaceholder("Nom (Valise…)")
	if p then name:SetValue(p.name) end

	local cash = row:Add("MRPTextEntry")
	cash:SetWide(MRP.S(200))
	cash:SetPlaceholder("Argent versé")
	cash:SetIcon("money")
	cash:SetSuffix(" $")
	if p then cash:SetValue(tostring(p.cash)) end

	local gold = row:Add("MRPTextEntry")
	gold:SetWide(MRP.S(150))
	gold:SetPlaceholder("Prix")
	gold:SetSuffix(" G")
	if p then gold:SetValue(goldInput(p.ug)) end

	local save = row:Add("MRPButton")
	save:SetLabel(p and "Enregistrer" or "Ajouter")
	save:SetVariant("primary")
	save:SizeToLabel()
	save.DoClick = function()
		local n = tonumber((cash:GetValue():gsub("[%s%$]", "")))
		local ug = parseGold(gold:GetValue())

		if string.Trim(name:GetValue()) == "" then return MRP.Notify("Donnez un nom au pack.", "warning") end
		if not n or n < 1 then return MRP.Notify("Argent versé invalide.", "warning") end
		if not ug then return MRP.Notify("Prix en Gold invalide.", "warning") end

		MRP_Bank.Send({ a = "gold_save", id = p and p.id or nil, name = name:GetValue(), cash = math.floor(n), ug = ug })
	end

	if p then
		local remove = row:Add("MRPButton")
		remove:SetLabel("Retirer")
		remove:SetVariant("danger")
		remove:SizeToLabel()
		remove.DoClick = function()
			MRP.Confirm("Retirer " .. p.name .. " ?",
				"Le pack disparaît de la boutique et des lots qui le contiennent. Ceux qui l'ont acheté gardent leur argent ; " ..
				"un remboursement par le staff le reprend toujours.",
				function() MRP_Bank.Send({ a = "gold_remove", id = p.id }) end,
				{ confirmLabel = "Retirer", variant = "danger" })
		end
	end
end

local function buildPacks(body)
	local left = vgui.Create("Panel", body)
	left:Dock(LEFT)
	left:SetWide(MRP.S(380))
	left:DockMargin(0, 0, MRP.S(MRP.Space.MD), 0)

	local add = vgui.Create("MRPButton", left)
	add:Dock(TOP)
	add:SetLabel("Nouveau pack")
	add:SetIcon("plus")
	add.DoClick = function()
		if not IsValid(Admin.PackDetail) then return end
		clear(Admin.PackDetail)
		packForm(Admin.PackDetail, nil)
	end

	local list = vgui.Create("MRPScrollPanel", left)
	list:Dock(FILL)
	list:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	list:SetItemSpacing(MRP.Space.XXS)

	local detail = vgui.Create("MRPScrollPanel", body)
	detail:Dock(FILL)
	detail:SetItemSpacing(MRP.Space.XS)

	Admin.PackList, Admin.PackDetail = list, detail

	MRP_Bank.Send({ a = "gold_list" })
end

function Admin.ShowPacks(data)
	local list, d = Admin.PackList, Admin.PackDetail
	if not IsValid(list) or not IsValid(d) then return end

	clear(list)
	clear(d)

	for _, p in ipairs(data.list or {}) do
		local item = list:Add("MRPListItem")
		item:Dock(TOP)
		item:SetLabel(p.name)
		item:SetMeta(("%s pour %s"):format(MRP.Money(p.cash), goldText(p.ug)))
		item:SetIcon("money")
		item.DoClick = function()
			clear(d)
			packForm(d, p)
		end
	end

	if #(data.list or {}) == 0 then
		local empty = list:Add("MRPEmptyState")
		empty:Dock(TOP)
		empty:SetTall(MRP.S(200))
	end

	local hint = d:Add("MRPLabel")
	hint:Dock(TOP)
	hint:SetRole("Body")
	hint:SetColor(MRP.Color.TextSoft)
	hint:SetWrap(true)
	hint:SetAutoHeight(true)
	hint:SetText((data.on and "" or "Les packs sont retirés de la vente (mrp_config, Banque). ") ..
		"Choisissez un pack pour le modifier ou le retirer, ou ajoutez-en un. L'argent arrive sur le compte en banque " ..
		"du personnage joué. Le prix est le prix de base : promotion, retrait temporaire et mise à la une se font " ..
		"dans la boutique en mode admin.")
end

 
 
 

function Admin.Open(tab)
	if IsValid(Admin.Frame) then Admin.Frame:Close() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Banque")
	f:SetSubtitle("Administration des comptes et des distributeurs")
	f:SetResponsiveSize(0.7, 0.78, 900, 600, 1400, 950)
	f:Open()

	Admin.Frame = f

	local tabs = vgui.Create("MRPTabs", f.Body)
	tabs:Dock(TOP)
	tabs:AddTab("accounts", "Comptes", "bank")
	tabs:AddTab("atms", "Distributeurs", "money")
	tabs:AddTab("packs", "Packs d'argent", "money")

	local body = vgui.Create("Panel", f.Body)
	body:Dock(FILL)
	body:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)

	function tabs:OnTabChanged(id)
		body:Clear()

		if id == "atms" then buildAtms(body) elseif id == "packs" then buildPacks(body) else buildAccounts(body) end
	end

	tabs:SetMemory("mrp_bank.admin")
	if isstring(tab) then tabs:SetActiveTab(tab, true) end
	tabs:OnTabChanged(tabs:GetActiveTab())
end

concommand.Add("mrp_bank_admin", function() Admin.Open() end)
concommand.Add("mrp_bank_packs", function() Admin.Open("packs") end)

 
 
 
 
 
 
 

local function staffSend(action, write)
	net.Start(NET.Staff)
		MRP.Net.WriteString(action, 12)
		if write then write() end
	net.SendToServer()
end

 
function Admin.PlaceAtm()
	local models = table.GetKeys(MRP_Bank.Models)
	table.sort(models)

	if #models <= 1 then
		return staffSend("atm", function() MRP.Net.WriteString(models[1] or "", 160) end)
	end

	local choices = {}
	for _, path in ipairs(models) do
		choices[#choices + 1] = { label = string.GetFileFromFilename(path), data = path }
	end

	MRP.Choose("Modèle du distributeur", choices, function(_, _, path)
		staffSend("atm", function() MRP.Net.WriteString(path, 160) end)
	end, { subtitle = "Il sera posé là où vous visiez." })
end

function Admin.PlaceCounter()
	staffSend("counter")
end

function Admin.CounterModel()
	MRP.Prompt("Modèle du guichet", "Chemin d'un modèle de joueur présent sur le serveur.", function(value)
		staffSend("ctrmodel", function() MRP.Net.WriteString(value or "", 160) end)
	end, { placeholder = MRP_Bank.CounterModel, subtitle = "Pour le guichet que vous visiez." })
end

function Admin.RemoveAimed()
	MRP.Confirm("Retirer la machine visée ?",
		"Le distributeur ou le guichet visé disparaît de la carte et de la base. " ..
		"Une session en cours dessus est fermée ; les comptes ne sont pas touchés.",
		function() staffSend("remove") end,
		{ confirmLabel = "Retirer", variant = "danger" })
end

function Admin.Reload()
	MRP.Confirm("Reposer les distributeurs ?",
		"Toutes les machines et tous les guichets de la carte sont retirés puis reposés " ..
		"depuis la base. Les sessions en cours sont interrompues, et le stock de billets " ..
		"de chaque machine revient à son niveau de repos.",
		function() staffSend("reload") end,
		{ confirmLabel = "Reposer" })
end

 
function Admin.MissionStart()
	local choices = {}

	for _, t in ipairs(MRP_Bank.MissionTypes or {}) do
		choices[#choices + 1] = { label = t.title, data = t.key }
	end

	MRP.Choose("Lancer une mission", choices, function(_, _, key)
		staffSend("mstart", function() MRP.Net.WriteString(key or "", 40) end)
	end, { subtitle = "Il faut un dépôt Brinks et les coffres du site en place." })
end

function Admin.MissionStop()
	MRP.Confirm("Clore les missions ?",
		"Toutes les missions en cours sont annulées ; leurs sacs encore dehors rentrent au dépôt. " ..
		"Les primes déjà versées restent acquises.",
		function() staffSend("mstop") end,
		{ confirmLabel = "Clore" })
end

net.Receive(NET.Admin, function()
	local msg = MRP.Net.ReadTable(65000)
	if not istable(msg) then return end

	if msg.what == "search" then Admin.ShowSearch(msg.data or {})
	elseif msg.what == "account" then Admin.ShowAccount(msg.data)
	elseif msg.what == "atms" then Admin.ShowAtms(msg.data or {})
	elseif msg.what == "packs" then Admin.ShowPacks(msg.data or {})
	elseif msg.what == "ok" then MRP.Notify(tostring(msg.data), "success")
	elseif msg.what == "error" then MRP.Notify(tostring(msg.data), "danger")
	end
end)

