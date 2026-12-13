-- oink.industries
-- lua source: addons/mrp_gunshop/lua/mrp_gunshop/cl_editor.lua






















MRP_GunShop = MRP_GunShop or {}

local CFG = MRP_GunShop.Config

 
 
 

 
 
 
 
 
 
local function installed()
	local out = {}

	for _, w in ipairs(weapons.GetList()) do
		local class = w.ClassName or ""

		local isTFA = isstring(w.Base) and string.find(w.Base, "tfa", 1, true)
		local isBase = string.find(class, "_base", 1, true)

		if isTFA and not isBase and isstring(w.WorldModel) and w.WorldModel ~= "" then
			out[#out + 1] = {
				class = class,
				name = (w.PrintName and w.PrintName ~= "" and w.PrintName) or class,
			}
		end
	end

	table.sort(out, function(a, b) return a.name < b.name end)

	return out
end

 
 
 
 
 
 
local function jobNames()
	local out = {}

	for _, job in pairs(RPExtraTeams or {}) do
		if isstring(job.name) and job.name ~= "" then
			out[#out + 1] = { key = string.lower(job.name), name = job.name }
		end
	end

	table.sort(out, function(a, b) return a.name < b.name end)

	return out
end

 
local function draftFrom(catalog)
	local draft = {
		weapons = {}, shops = {},

		 
		 
		attdefs = table.Copy((catalog or {}).attdefs or {}),
		families = table.Copy((catalog or {}).families or {}),
	}

	for _, weapon in ipairs((catalog or {}).weapons or {}) do
		draft.weapons[#draft.weapons + 1] = table.Copy(weapon)
	end

	 
	 
	for _, shop in ipairs(MRP_GunShop.ShopList()) do
		draft.shops[#draft.shops + 1] = table.Copy(shop)
	end

	return draft
end

 
local function slug(label)
	local key = string.lower(string.Trim(tostring(label or "")))

	key = string.gsub(key, "[^a-z0-9]+", "_")
	key = string.gsub(key, "^_+", "")
	key = string.gsub(key, "_+$", "")

	return string.sub(key, 1, 32)
end

 
local function lineName(weapon)
	return MRP_GunShop.DisplayName(weapon)
end






local UG = 1000000

 
local function priceValue(perma, value)
	if not perma then return tostring(value or 0) end

	value = tonumber(value) or 0

	if value <= 0 then return "0" end

	local text = MRP_Gold and MRP_Gold.Format and MRP_Gold.Format(value)
		or ("%.4f"):format(value / UG)

	return (string.gsub(text, "%s*G$", ""))
end

 
local function readPrice(perma, entry)
	local raw = IsValid(entry) and entry:GetValue() or ""

	if not perma then
		return math.Clamp(math.floor(tonumber(raw) or 0), 0, CFG.MaxPrice)
	end

	local text = string.gsub(raw, "%s", "")

	if text == "" or tonumber((string.gsub(text, ",", "."))) == 0 then return 0 end

	local ug = MRP_Gold and MRP_Gold.Parse and MRP_Gold.Parse(text)
		or math.floor((tonumber((string.gsub(text, ",", "."))) or 0) * UG)

	return math.Clamp(ug or 0, 0, CFG.MaxGold)
end

 
 
local DEFAULTS = {
	classic = { weapon = 2500 },
	perma = { weapon = 2 * UG },
}

 
 
 

local ROW = {}

function ROW:Init()
	self:SetTall(MRP.S(64))

	self.Buttons = {}

	for _, def in ipairs({
		{ key = "up", icon = "arrowup", tip = "Monter" },
		{ key = "down", icon = "arrowdown", tip = "Descendre" },
		{ key = "remove", icon = "trash", tip = "Retirer du catalogue" },
	}) do
		local button = vgui.Create("MRPIconButton", self)
		button:SetIcon(def.icon)
		button:MRPTooltip(def.tip)
		button.DoClick = function() self:OnAction(def.key) end

		self.Buttons[#self.Buttons + 1] = button
	end
end

function ROW:Setup(weapon, active)
	self.m_weapon = weapon
	self.m_active = active

	return self
end

 
function ROW:OnAction(key) end

 
function ROW:OnSelect() end

function ROW:OnMousePressed(code)
	if code == MOUSE_LEFT then self:OnSelect() end
end

function ROW:PerformLayout(w, h)
	local pad = MRP.S(MRP.Space.XS)
	local size = MRP.S(28)
	local x = w - pad

	for index = #self.Buttons, 1, -1 do
		x = x - size

		self.Buttons[index]:SetSize(size, size)
		self.Buttons[index]:SetPos(x, (h - size) / 2)

		x = x - MRP.S(MRP.Space.XXS)
	end

	self.m_right = x
end

function ROW:Paint(w, h)
	MRP.PaintSurface(self, 0, 0, w, h, self.m_active and "raised" or "elevated",
		MRP.S(MRP.Radius.MD))

	local weapon = self.m_weapon

	if not weapon then return end

	local pad = MRP.S(MRP.Space.SM)
	local width = (self.m_right or w) - pad * 2

	local tone = weapon.enabled and MRP.Color.Text or MRP.Color.TextDisabled

	MRP.Draw.Text(MRP.Truncate(lineName(weapon), MRP.Font.BodyStrong, width),
		MRP.Font.BodyStrong, pad, MRP.S(MRP.Space.XS), tone)

	local detail = MRP_GunShop.PriceText(weapon, weapon.price)

	if weapon.perma then detail = (weapon.org and "Organisation   " or "À vie   ") .. detail end

	if MRP_GunShop.LineLevel(weapon) > 0 then
		detail = detail .. ("   niveau %d"):format(MRP_GunShop.LineLevel(weapon))
	end

	if MRP_GunShop.IsArmor(weapon) then
		detail = ("Armure +%d   %s"):format(weapon.armor or 0, detail)
	end

	if #weapon.atts > 0 then
		detail = detail .. ("   %d accessoire(s)"):format(#weapon.atts)
	end

	if not weapon.enabled then detail = detail .. "   hors rayon" end

	 
	local goldCol = MRP.Color.Rarity and MRP.Color.Rarity[5] or MRP.Color.Warning

	MRP.Draw.Text(MRP.Truncate(detail, MRP.Font.Small, width), MRP.Font.Small,
		pad, MRP.S(MRP.Space.XS) + MRP.LineHeight("BodyStrong"),
		weapon.perma and goldCol or MRP.Color.TextMuted)
end

vgui.Register("MRPGunShopRow", ROW, "MRPPanel")

 
 
 

function MRP_GunShop.OpenEditor()
	if IsValid(MRP_GunShop.Editor) then MRP_GunShop.Editor:Remove() end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Catalogue de l'armurier")
	frame:SetSubtitle("Ce qui se vend, à quel prix, et pour qui")
	frame:SetShowLogo(true)
	frame:SetResponsiveSize(0.78, 0.88, 1020, 640, 1680, 1060)
	frame:Open()

	MRP_GunShop.Editor = frame

	local draft = draftFrom(MRP_GunShop.Catalog)

	 
	 
	 
	local shopKey = "default"

	local selected = nil

	for index, weapon in ipairs(draft.weapons) do
		if weapon.shop == shopKey then
			selected = index

			break
		end
	end

	 
	 
	local F = {}

	local refreshList, showWeapon, collect

	 
	local left = vgui.Create("MRPPanel", frame.Body)
	left:Dock(LEFT)
	left:SetWide(MRP.S(300))
	left:SetVariant("sunken")
	left:SetPadding(MRP.Space.XS)

	 
	local shopPick = vgui.Create("MRPComboBox", left)
	shopPick:Dock(TOP)
	shopPick:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))
	shopPick:SetPlaceholder("Armurerie…")

	 
	 
	local panelMode = vgui.Create("MRPToggle", left)
	panelMode:Dock(TOP)
	panelMode:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))
	panelMode:SetLabel("Boutique en panneau")
	panelMode:SetDescription("Sans vitrines : la liste, l'aperçu et les accessoires dans une fenêtre.")

	local newShop = vgui.Create("MRPButton", left)
	newShop:Dock(BOTTOM)
	newShop:DockMargin(0, MRP.S(MRP.Space.XXS), 0, 0)
	newShop:SetVariant("ghost")
	newShop:SetIcon("plus")
	newShop:SetLabel("Nouvelle armurerie")
	newShop:SetButtonSize("sm")

	local addWeapon = vgui.Create("MRPButton", left)
	addWeapon:Dock(BOTTOM)
	addWeapon:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
	addWeapon:SetVariant("secondary")
	addWeapon:SetIcon("plus")
	addWeapon:SetLabel("Ajouter une arme")

	 
	 
	local addArmor = vgui.Create("MRPButton", left)
	addArmor:Dock(BOTTOM)
	addArmor:DockMargin(0, MRP.S(MRP.Space.XXS), 0, 0)
	addArmor:SetVariant("ghost")
	addArmor:SetIcon("shield")
	addArmor:SetLabel("Ajouter une armure")
	addArmor:MRPTooltip("Un gilet vendu comme une arme : vitrine, fiche, panier et "
		.. "conditions. À l'achat, le joueur reçoit ses points d'armure, sans "
		.. "dépasser le plafond de mrp_config.")

	local seedAll = vgui.Create("MRPButton", left)
	seedAll:Dock(BOTTOM)
	seedAll:DockMargin(0, MRP.S(MRP.Space.XXS), 0, 0)
	seedAll:SetVariant("ghost")
	seedAll:SetIcon("weapon")
	seedAll:SetLabel("Ajouter les armes non vendues")
	seedAll:MRPTooltip("Toutes les armes TFA que personne ne vend (ni une armurerie, "
		.. "ni la police ; sans armes blanches ni boucliers), dans cette armurerie : "
		.. "désactivées, prix à remplir. Rien n'est écrit avant « Enregistrer ».")
	seedAll.DoClick = function()
		net.Start("mrp_gunshop.Unsold")
		net.SendToServer()
	end

	 
	local attsView = vgui.Create("MRPButton", left)
	attsView:Dock(BOTTOM)
	attsView:DockMargin(0, MRP.S(MRP.Space.XXS), 0, 0)
	attsView:SetVariant("ghost")
	attsView:SetIcon("layers")
	attsView:SetLabel("Accessoires de toutes les armes")
	attsView:MRPTooltip("Le nom et la famille de chaque accessoire, valables sur "
		.. "toutes les armes, et la part du prix de l'arme que coûte chaque famille.")

	local list = vgui.Create("MRPScrollPanel", left)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XXS)

	 
	local right = vgui.Create("Panel", frame.Body)
	right:Dock(FILL)
	right:DockMargin(MRP.S(MRP.Space.MD), 0, 0, 0)
	right.Paint = function() end

	local empty = vgui.Create("MRPEmptyState", right)
	empty:Dock(FILL)
	empty:SetTitle("Catalogue vide")
	empty:SetDescription("« Ajouter les armes non vendues » remplit le rayon en "
		.. "une fois. Les prix se corrigent ensuite, arme par arme.")
	empty:SetIcon("shield")

	local detail = vgui.Create("MRPScrollPanel", right)
	detail:Dock(FILL)
	detail:SetItemSpacing(MRP.Space.XS)
	detail:SetVisible(false)

	 

	 
	local function title(text)
		local label = detail:Add("MRPSectionTitle")
		label:SetText(text)
		label:SetTall(MRP.S(22))

		return label
	end

	local function field(label, value, placeholder, numeric, suffix)
		title(label)

		local entry = detail:Add("MRPTextEntry")
		entry:SetPlaceholder(placeholder or "")
		entry:SetValue(value ~= nil and tostring(value) or "")

		if numeric then entry:SetNumeric(true) end
		if suffix then entry:SetSuffix(suffix) end

		return entry
	end

	









	local function help(text)
		local label = detail:Add("MRPLabel")
		label:SetRole("Small")
		label:SetColor(MRP.Color.TextMuted)
		label:SetWrap(true)
		label:SetAutoHeight(true)
		label:SetText(text)

		return label
	end

	 
	 
	 
	 
	local function conditions(weapon)
		title("Conditions")

		help("Toutes cumulatives. Celles du PNJ s'y ajoutent : un article "
			.. "ouvert à tous reste inaccessible si l'armurier est fermé.")

		local access = weapon.access or {}

		F.license = detail:Add("MRPToggle")
		F.license:SetLabel("Licence de port d'arme exigée")
		F.license:SetChecked(access.license == true, true)

		F.playtime = field("Ancienneté demandée", access.playtime or 0, "0", true, " h")
		F.openFrom = field("Ouvre à", access.openFrom, "aucune heure", true, " h")
		F.openTo = field("Ferme à", access.openTo, "aucune heure", true, " h")

		local chosen = {}

		for _, name in ipairs(access.jobs or {}) do chosen[name] = true end

		local jobsBox = detail:Add("MRPCategory")
		jobsBox:SetTitle("Réservée à certains métiers")
		jobsBox:SetCount(table.Count(chosen))
		jobsBox:SetExpanded(table.Count(chosen) > 0, true)

		 
		 
		local jobsStack = jobsBox:Add("MRPColumn")
		jobsStack:SetGap(MRP.Space.XXS)

		for _, job in ipairs(jobNames()) do
			local check = jobsStack:Add("MRPCheckBox")
			check:SetLabel(job.name)
			check:SetChecked(chosen[job.key] == true, true)
			check.OnChange = function(_, state)
				chosen[job.key] = state or nil

				jobsBox:SetCount(table.Count(chosen))
			end
		end

		F.jobs = chosen
	end

	 
	 
	 
	 
	 
	 
	function showWeapon(index)
		local weapon = draft.weapons[index]

		selected = weapon and index or nil

		empty:SetVisible(weapon == nil)
		detail:SetVisible(weapon ~= nil)

		detail:GetCanvas():Clear()

		F = { atts = {}, jobs = {} }

		if not weapon then return end

		




		if MRP_GunShop.IsArmor(weapon) then
			F.name = field("Nom affiché", weapon.name, MRP_GunShop.ArmorName)

			help("Laissé vide : « " .. MRP_GunShop.ArmorName .. " ».")

			F.model = field("Modèle de vitrine", weapon.model, MRP_GunShop.ArmorModel)

			help("Le modèle posé sur la vitrine, de la forme « models/…/….mdl ». "
				.. "Vide ou introuvable sur le serveur : celui d'origine, le gilet tactique.")

			F.price = field("Prix", weapon.price, "0", true, " $")

			F.armor = field("Points d'armure", weapon.armor, "50", true)

			help(("Ajoutés à l'achat, sans dépasser le plafond (%d points, mrp_config "
				.. "→ Armurier). Un joueur déjà au plafond ne peut pas l'acheter.")
				:format(MRP_GunShop.ArmorCap()))

			F.enabled = detail:Add("MRPToggle")
			F.enabled:SetLabel("En rayon")
			F.enabled:SetDescription("Décoché, l'armure reste au catalogue mais "
				.. "disparaît de la boutique et des vitrines.")
			F.enabled:SetChecked(weapon.enabled ~= false, true)

			conditions(weapon)

			detail:InvalidateLayout(true)

			return
		end

		 
		F.name = field("Nom affiché", weapon.name, MRP.Weapon.Info(weapon.class)
			and MRP.Weapon.Info(weapon.class).name or weapon.class)

		help("Laissé vide, c'est le nom de l'arme qui s'affiche. La classe "
			.. "est « " .. weapon.class .. " ».")

		





		F.perma = detail:Add("MRPToggle")
		F.perma:SetLabel("Arme à vie, vendue en Gold")
		F.perma:SetDescription("L'arme devient permanente (mrp_permaweapons) : elle "
			.. "colle au joueur, et ses options s'achètent une fois, à vie. "
			.. "La même arme peut aussi exister en version classique, à une autre vitrine.")
		F.perma:SetChecked(weapon.perma == true, true)
		F.perma.OnChange = function(_, state)
			collect()

			if (weapon.perma == true) == (state == true) then return end

			local def = state and DEFAULTS.perma or DEFAULTS.classic

			weapon.perma = state == true
			weapon.price = def.weapon

			 
			for _, line in ipairs(weapon.atts or {}) do line.custom = false end

			showWeapon(index)
			refreshList()
		end

		local perma = weapon.perma == true
		local unit = perma and " G" or " $"

		if perma then
			F.price = field("Prix de l'arme", priceValue(true, weapon.price), "0", false, unit)

			help("En Gold, à quatre décimales : « 2,5 » pour 2,5 G. L'arme est "
				.. "achetée une fois et revient à chaque apparition.")

			F.level = field("Niveau requis", weapon.level or 0, "0", true)

			help(("0 : aucun. Refusée à l'achat sous ce niveau ; achetée en Gold, elle "
				.. "reste au vestiaire tant qu'il n'est pas atteint. Les packs Tebex n'y "
				.. "sont pas soumis. Repères : T2 niveau 15, T3 niveau 40, T4 niveau 75 "
				.. "(%d au plus)."):format(CFG.MaxLevel))

			F.org = detail:Add("MRPToggle")
			F.org:SetLabel("Arme d'organisation")
			F.org:SetDescription("Vendue aux seuls membres actifs d'une organisation, "
				.. "à leur nom. Portée tant qu'ils en sont membres (jamais sous l'uniforme), "
				.. "saisissable par la police (fouille, détecteur) et pendant un braquage "
				.. "jusqu'à la prochaine réapparition. Le Gold n'est jamais perdu. Ancienneté, "
				.. "taille de l'organisation et nombre porté : mrp_config, armes permanentes. "
				.. "Repère de prix : 60 % de l'arme à vie du même palier.")
			F.org:SetChecked(weapon.org == true, true)
		else
			F.price = field("Prix", weapon.price, "0", true, " $")
		end

		F.ammo = field(perma and "Cartouches par recharge" or "Munitions fournies",
			weapon.ammo, "0", true)

		help(perma
			and "Une arme à vie revient avec son chargeur à chaque apparition : "
				.. "ce nombre n'est que la taille d'une recharge, vendue en $."
			or "Le lot remis avec une arme neuve, et la taille d'une recharge.")

		F.ammoPrice = field("Prix d'une recharge", weapon.ammoPrice, "0", true, " $")

		help("0 : l'armurier ne vend pas de munitions pour cette arme. Sinon, "
			.. "le joueur en reprend autant qu'il veut sans racheter l'arme.")

		F.enabled = detail:Add("MRPToggle")
		F.enabled:SetLabel("En rayon")
		F.enabled:SetDescription("Décoché, l'arme reste au catalogue mais "
			.. "disparaît de la boutique et des vitrines.")
		F.enabled:SetChecked(weapon.enabled ~= false, true)

		conditions(weapon)

		 
		title("Accessoires proposés")

		local slots = MRP.Weapon.Slots(weapon.class)

		if #slots == 0 then
			help("Cette arme ne déclare aucun accessoire.")
		else
			help((perma
				and ("Cochez les skins et accessoires proposés, prix en Gold. Une "
					.. "option achetée l'est à vie, et se monte ou se démonte à "
					.. "l'armurier. Prix 0 : offerte avec l'arme, à tous ses détenteurs. ")
				or "Cochez ce que l'armurier propose. ")
				.. "Prix laissé vide : celui de la famille de la pièce, en part du "
				.. "prix de l'arme (le montant grisé). Un prix saisi est une exception, "
				.. "que la règle ne touche plus. Le nom vaut pour toutes les armes.")

			local reset = detail:Add("MRPButton")
			reset:SetVariant("ghost")
			reset:SetIcon("refresh")
			reset:SetLabel("Remettre les prix de cette arme sur la règle")
			reset:SetTall(MRP.S(42))
			reset:SetButtonSize("sm")
			reset.DoClick = function()
				collect()

				local touched = 0

				for _, line in ipairs(weapon.atts or {}) do
					if line.custom then
						line.custom = false
						touched = touched + 1
					end
				end

				if touched == 0 then
					return MRP.Notify("Tous les prix de cette arme suivent déjà la règle.", "info")
				end

				showWeapon(index)

				MRP.Notify(("%d prix remis sur la règle. Pensez à enregistrer."):format(touched),
					"success")
			end
		end

		 
		local known = {}

		for _, line in ipairs(weapon.atts or {}) do known[line.att] = line end

		for _, slot in ipairs(slots) do
			local group = detail:Add("MRPLabel")
			group:SetRole("Caption")
			group:SetColor(MRP.Color.TextMuted)
			group:SetText(string.upper(MRP.Weapon.SlotLabel(weapon.class, slot)))
			group:SetTall(MRP.S(20))

			for _, id in ipairs(slot.atts) do
				local info = MRP.Weapon.AttInfo(id)
				local line = known[id]

				local row = detail:Add("MRPPanel")
				row:SetTall(MRP.S(44))
				row:SetVariant("elevated")
				row:SetRadius(MRP.Radius.SM)
				row:SetPadding(MRP.Space.XXS)

				 
				 
				local price = vgui.Create("MRPTextEntry", row)
				price:Dock(RIGHT)
				price:SetWide(MRP.S(120))
				price:SetNumeric(not perma)
				price:SetSuffix(unit)
				price:SetValue(line and line.custom and priceValue(perma, line.price) or "")

				






				local base

				if perma then
					base = vgui.Create("MRPCheckBox", row)
					base:Dock(RIGHT)
					base:DockMargin(0, 0, MRP.S(MRP.Space.XS), 0)
					base:SetWide(MRP.S(118))
					base:SetLabel("d'origine")
					base:SetChecked(line ~= nil and line.base == true, true)
					base:MRPTooltip("Montée à la livraison, comprise dans le prix de l'arme")
				end

				 
				 
				 
				 
				local central = MRP_GunShop.CentralName(id, draft)

				local name = vgui.Create("MRPTextEntry", row)
				name:Dock(RIGHT)
				name:DockMargin(0, 0, MRP.S(MRP.Space.XXS), 0)
				name:SetWide(MRP.S(200))
				name:SetPlaceholder(info and info.name or id)
				name:SetValue(central)
				name:MRPTooltip("Ce nom vaut pour toutes les armes qui proposent cette pièce")

				 
				 
				local off = MRP_GunShop.AttOff(id, draft)

				local check = vgui.Create("MRPCheckBox", row)
				check:Dock(FILL)
				check:DockMargin(MRP.S(MRP.Space.XXS), 0, MRP.S(MRP.Space.XS), 0)
				check:SetLabel((info and info.name or id) .. (off and "  (hors vente partout)" or ""))
				check:SetChecked(line ~= nil and not off, true)

				if off then
					check:SetEnabled(false)
					check:SetAlpha(120)
				end

				if base then
					base.OnChange = function(_, state)
						if state then check:SetChecked(true) end
					end
				end

				F.atts[#F.atts + 1] = {
					att = id,
					check = check,
					base = base,
					name = name,
					central = central,
					price = price,
					access = line and line.access or nil,
				}
			end

			 
			 
			for _, id in ipairs(slot.missing) do
				local miss = detail:Add("MRPLabel")
				miss:SetRole("Small")
				miss:SetColor(MRP.Color.Warning)
				miss:SetText(id .. " : déclaré par l'arme, absent du serveur")
				miss:SetTall(MRP.S(18))
			end
		end

		 
		local function showRule()
			if not IsValid(F.price) then return end

			local probe = { price = readPrice(perma, F.price), perma = perma }

			for _, entry in ipairs(F.atts) do
				if IsValid(entry.price) then
					entry.price:SetPlaceholder(priceValue(perma,
						MRP_GunShop.RulePrice(probe, entry.att, draft)))
				end
			end
		end

		F.price.OnChange = showRule
		F.showRule = showRule

		showRule()

		detail:InvalidateLayout(true)
	end

	 
	 
	 
	 
	 
	 
	function collect()
		local weapon = selected and draft.weapons[selected]

		if not weapon or not IsValid(F.name) then return end

		local armor = MRP_GunShop.IsArmor(weapon)

		weapon.name = F.name:GetValue()
		weapon.price = readPrice(weapon.perma == true, F.price)

		 
		 
		weapon.level = (weapon.perma == true and IsValid(F.level))
			and math.Clamp(math.floor(tonumber(F.level:GetValue()) or 0), 0, CFG.MaxLevel) or 0

		 
		weapon.org = weapon.perma == true and IsValid(F.org) and F.org:GetChecked() == true or false

		if armor then
			 
			 
			weapon.model = MRP_GunShop.CleanModel(F.model:GetValue()) or MRP_GunShop.ArmorModel
			weapon.armor = math.Clamp(math.floor(tonumber(F.armor:GetValue()) or 0), 1, CFG.MaxArmor)
		else
			weapon.ammo = math.Clamp(math.floor(tonumber(F.ammo:GetValue()) or 0), 0, CFG.MaxAmmo)
			weapon.ammoPrice = math.Clamp(
				math.floor(tonumber(F.ammoPrice:GetValue()) or 0), 0, CFG.MaxPrice)
		end

		weapon.enabled = F.enabled:GetChecked()

		local jobs = {}

		for name in pairs(F.jobs or {}) do jobs[#jobs + 1] = name end

		table.sort(jobs)

		weapon.access = {
			jobs = jobs,
			license = F.license:GetChecked(),
			playtime = tonumber(F.playtime:GetValue()) or 0,
			openFrom = tonumber(F.openFrom:GetValue()),
			openTo = tonumber(F.openTo:GetValue()),
		}

		local atts = {}
		local dropped = 0

		for _, entry in ipairs(F.atts or {}) do
			 
			 
			 
			local typed = MRP_GunShop.CleanName(entry.name:GetValue())

			if typed ~= entry.central then
				local def = draft.attdefs[entry.att] or {}

				def.name = typed
				draft.attdefs[entry.att] = def
				entry.central = typed
			end

			if entry.check:GetChecked() then
				if #atts < CFG.MaxAttsPerWeapon then
					local custom = string.Trim(entry.price:GetValue() or "") ~= ""

					atts[#atts + 1] = {
						att = entry.att,
						custom = custom,
						price = custom and readPrice(weapon.perma == true, entry.price)
							or MRP_GunShop.RulePrice(weapon, entry.att, draft),
						base = IsValid(entry.base) and entry.base:GetChecked() or nil,
						pos = #atts,
						access = entry.access,
					}
				else
					dropped = dropped + 1
				end
			end
		end

		 
		 
		 
		if dropped > 0 then
			MRP.Notify(("%d accessoire(s) coché(s) en trop : une arme en vend %d au plus.")
				:format(dropped, CFG.MaxAttsPerWeapon), "warning")
		end

		weapon.atts = atts
	end

	 
	 
	local function neighbour(index, step)
		local at = index + step

		while draft.weapons[at] do
			if draft.weapons[at].shop == draft.weapons[index].shop then return at end

			at = at + step
		end

		return nil
	end

	function refreshList()
		list:GetCanvas():Clear()

		local shown = 0

		for index, weapon in ipairs(draft.weapons) do
			 
			 
			if weapon.shop ~= shopKey then continue end

			shown = shown + 1

			local row = list:Add("MRPGunShopRow")
			row:Setup(weapon, index == selected)

			row.OnSelect = function()
				collect()
				showWeapon(index)
				refreshList()
			end

			row.OnAction = function(_, key)
				collect()

				if key == "remove" then
					MRP.Confirm("Retirer « " .. lineName(weapon) .. " »",
						"Elle disparaît du catalogue à l'enregistrement. Les "
						.. "vitrines qui la présentent resteront posées, vides.",
						function()
							table.remove(draft.weapons, index)

							showWeapon(math.min(index, #draft.weapons))
							refreshList()
						end)

					return
				end

				local target = neighbour(index, key == "up" and -1 or 1)

				if not target then return end

				draft.weapons[index], draft.weapons[target] =
					draft.weapons[target], draft.weapons[index]

				showWeapon(target)
				refreshList()
			end
		end

		if shown == 0 then
			local empty = list:Add("MRPLabel")
			empty:SetRole("Small")
			empty:SetColor(MRP.Color.TextMuted)
			empty:SetWrap(true)
			empty:SetAutoHeight(true)
			empty:SetText("Cette armurerie n'a rien en rayon. « Ajouter une arme » "
				.. "la remplit, et elle ne touche pas aux autres.")
		end

		list:InvalidateLayout(true)
	end

	 
	local function shopEntry()
		for _, shop in ipairs(draft.shops) do
			if shop.key == shopKey then return shop end
		end

		local shop = { key = shopKey, label = shopKey == "default" and "Armurerie" or shopKey }

		draft.shops[#draft.shops + 1] = shop

		return shop
	end

	panelMode.OnChange = function(_, checked)
		shopEntry().panel = checked == true

		MRP.Notify("Présentation changée. Enregistrez pour la garder.", "info")
	end

	 
	local function loadShop(key)
		shopKey = key or "default"

		panelMode:SetChecked(shopEntry().panel == true, true)

		local first = nil

		for index, weapon in ipairs(draft.weapons) do
			if weapon.shop == shopKey then
				first = index

				break
			end
		end

		showWeapon(first)
		refreshList()
	end

	 
	local function refreshShops()
		shopPick:Clear()

		for _, shop in ipairs(draft.shops) do
			shopPick:AddChoice(shop.label ~= "" and shop.label or shop.key, shop.key,
				shop.key == shopKey)
		end
	end

	 
	shopPick.OnSelect = function(_, _, key)
		if not key or key == shopKey then return end

		collect()
		loadShop(key)
	end

	newShop.DoClick = function()
		MRP.Prompt("Nouvelle armurerie", "Son nom, tel qu'il s'affichera",
			function(value)
				local label = MRP_GunShop.CleanName(value)
				local key = slug(label)

				if key == "" then
					return MRP.Notify("Ce nom ne donne pas d'identifiant.", "warning")
				end

				for _, shop in ipairs(draft.shops) do
					if shop.key == key then
						return MRP.Notify("Cette armurerie existe déjà.", "warning")
					end
				end

				collect()

				draft.shops[#draft.shops + 1] = { key = key, label = label }

				refreshShops()
				loadShop(key)

				MRP.Notify("Armurerie ajoutée. Enregistrez pour la garder.", "info")
			end)
	end

	 
	addArmor.DoClick = function()
		collect()

		 
		 
		draft.weapons[#draft.weapons + 1] = {
			id = 0,
			shop = shopKey,
			kind = "armor",
			class = MRP_GunShop.ArmorClass,
			name = "",
			model = MRP_GunShop.ArmorModel,
			armor = 50,
			perma = false,
			price = 8000,
			ammo = 0,
			ammoPrice = 0,
			pos = #draft.weapons + 1,
			enabled = true,
			access = { jobs = {}, playtime = 0, license = false },
			atts = {},
		}

		showWeapon(#draft.weapons)
		refreshList()
	end

	 
	addWeapon.DoClick = function()
		local pool = {}
		local present = {}

		 
		 
		 
		local presentPerma = {}

		for _, weapon in ipairs(draft.weapons) do
			if weapon.shop == shopKey then
				if weapon.perma then
					presentPerma[weapon.class] = true
				else
					present[weapon.class] = true
				end
			end
		end

		for _, weapon in ipairs(installed()) do
			if not present[weapon.class] or not presentPerma[weapon.class] then
				pool[#pool + 1] = weapon
			end
		end

		if #pool == 0 then
			return MRP.Notify("Toutes les armes installées sont déjà au catalogue.",
				"info")
		end

		local dialog = vgui.Create("MRPFrame")
		dialog:SetTitle("Ajouter une arme")
		dialog:SetSubtitle("Les armes installées qui ne sont pas encore au catalogue")
		dialog:SetResponsiveSize(0.34, 0.34, 420, 260, 640, 420)
		dialog:Open()

		local pick = vgui.Create("MRPComboBox", dialog.Body)
		pick:Dock(TOP)
		pick:SetPlaceholder("Choisir une arme…")

		for index, weapon in ipairs(pool) do
			pick:AddChoice(weapon.name, weapon.class, index == 1)
		end

		local asPerma = vgui.Create("MRPCheckBox", dialog.Body)
		asPerma:Dock(TOP)
		asPerma:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
		asPerma:SetLabel("Version à vie, vendue en Gold")

		local actions = vgui.Create("MRPRow", dialog.Body)
		actions:Dock(BOTTOM)
		actions:SetAlign("right")

		local cancel = actions:Add("MRPButton")
		cancel:SetVariant("ghost")
		cancel:SetLabel("Annuler")
		cancel:SizeToLabel()
		cancel.DoClick = function() dialog:Close() end

		local confirm = actions:Add("MRPButton")
		confirm:SetLabel("Ajouter")
		confirm:SetIcon("plus")
		confirm:SizeToLabel()
		confirm.DoClick = function()
			local _, class = pick:GetSelected()

			if not class then
				return MRP.Notify("Choisissez une arme.", "warning")
			end

			local perma = asPerma:GetChecked() == true

			if (perma and presentPerma[class]) or (not perma and present[class]) then
				return MRP.Notify(perma and "Cette arme est déjà vendue à vie ici."
					or "Cette arme est déjà vendue ici en version classique.", "warning")
			end

			collect()

			local def = perma and DEFAULTS.perma or DEFAULTS.classic

			 
			 
			 
			 
			local atts = {}

			for _, slot in ipairs(MRP.Weapon.Slots(class)) do
				for _, id in ipairs(slot.atts) do
					if #atts < CFG.MaxAttsPerWeapon and not MRP_GunShop.AttOff(id, draft) and not MRP_GunShop.AttGoldOnly(id) then
						atts[#atts + 1] = { att = id, custom = false, price = 0, pos = #atts }
					end
				end
			end

			draft.weapons[#draft.weapons + 1] = {
				id = 0,    
				shop = shopKey,
				class = class,
				name = "",
				perma = perma,
				price = def.weapon,
				ammo = 60,
				ammoPrice = 300,
				pos = #draft.weapons + 1,
				enabled = true,
				access = { jobs = {}, playtime = 0, license = false },
				atts = atts,
			}

			showWeapon(#draft.weapons)
			refreshList()

			dialog:Close()
		end
	end

	 
	local footer = vgui.Create("MRPRow", frame.Body)
	footer:Dock(BOTTOM)
	footer:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	footer:SetAlign("right")

	local vitrines = footer:Add("MRPButton")
	vitrines:SetVariant("secondary")
	vitrines:SetIcon("pin")
	vitrines:SetLabel("Poser des vitrines")
	vitrines:SizeToLabel()
	vitrines.DoClick = function()
		collect()
		frame:Close()

		MRP_GunShop.OpenPlacer()
	end

	local reset = footer:Add("MRPButton")
	reset:SetVariant("ghost")
	reset:SetIcon("refresh")
	reset:SetLabel("Annuler les modifications")
	reset:SizeToLabel()
	reset.DoClick = function()
		MRP.Confirm("Annuler les modifications",
			"Le brouillon sera remplacé par le catalogue enregistré.", function()
				draft = draftFrom(MRP_GunShop.Catalog)

				refreshShops()
				loadShop(shopKey)
			end)
	end

	local save = footer:Add("MRPButton")
	save:SetLabel("Enregistrer")
	save:SetIcon("check")
	save:SizeToLabel()
	save.DoClick = function()
		collect()

		





		for index, weapon in ipairs(draft.weapons) do weapon.pos = index end

		net.Start("mrp_gunshop.Save")

		if not MRP.Net.WriteTable(draft) then
			net.SendToServer()    

			return MRP.Notify("Catalogue trop volumineux : retirez des armes ou "
				.. "décochez des accessoires.", "danger")
		end

		net.SendToServer()
	end

	






	attsView.DoClick = function()
		collect()

		MRP_GunShop.OpenAttsView(draft, {
			 
			 
			onClose = function()
				if not IsValid(frame) then return end

				showWeapon(selected)
				refreshList()
			end,

			onSave = function()
				if not IsValid(frame) then return end

				showWeapon(selected)
				save.DoClick()
			end,
		})
	end

	MRP_GunShop.EditorAddUnsold = function(list)
		if not IsValid(frame) then return end

		collect()

		local present = {}

		for _, weapon in ipairs(draft.weapons) do present[weapon.class] = true end

		local added = 0

		for _, w in ipairs(istable(list) and list or {}) do
			if isstring(w.class) and not present[w.class] and MRP.Weapon.Exists(w.class) then
				present[w.class] = true

				local atts = {}

				for _, slot in ipairs(MRP.Weapon.Slots(w.class)) do
					for _, id in ipairs(slot.atts) do
						if #atts < CFG.MaxAttsPerWeapon and not MRP_GunShop.AttOff(id, draft) and not MRP_GunShop.AttGoldOnly(id) then
							atts[#atts + 1] = { att = id, custom = false, price = 0, pos = #atts }
						end
					end
				end

				draft.weapons[#draft.weapons + 1] = {
					id = 0,
					shop = shopKey,
					class = w.class,
					name = "",
					perma = false,
					price = 0,
					ammo = tonumber(w.ammo) or 0,
					ammoPrice = 0,
					pos = #draft.weapons + 1,
					enabled = false,
					access = { jobs = {}, playtime = 0, license = false },
					atts = atts,
				}

				added = added + 1
			end
		end

		if added == 0 then
			return MRP.Notify("Aucune arme à ajouter : tout ce qui est installé est déjà vendu.", "info")
		end

		loadShop(shopKey)

		MRP.Notify(("%d arme(s) ajoutée(s), désactivées et sans prix. Réglez-les, puis enregistrez.")
			:format(added), "success", 8)
	end

	 
	 
	 
	MRP.Sync.OnChange(MRP_GunShop.SyncKey, "editor", function()
		if not IsValid(frame) then return end

		 
		MRP_GunShop.PullCatalog()

		draft = draftFrom(MRP_GunShop.Catalog)

		refreshShops()
		loadShop(shopKey)
	end)

	frame.OnClose = function()
		MRP.Sync.StopListening(MRP_GunShop.SyncKey, "editor")

		MRP_GunShop.Editor = nil
		MRP_GunShop.EditorAddUnsold = nil
	end

	refreshShops()
	panelMode:SetChecked(shopEntry().panel == true, true)
	showWeapon(selected)
	refreshList()
end

 
 
 











 
local ATT_PAGE = 60

 
local function partText(part)
	return (string.gsub(("%.2f"):format((tonumber(part) or 0) * 100), "%.?0+$", ""))
end

 
local function example(key, draft)
	local probe = { attdefs = { _ = { family = key } }, families = draft.families }

	return "10 000 $ → " .. MRP.Money(MRP_GunShop.RulePrice({ price = 10000 }, "_", probe))
end

 
 
 
 
function MRP_GunShop.OpenAttsView(draft, hooks)
	hooks = hooks or {}

	if IsValid(MRP_GunShop.AttsView) then MRP_GunShop.AttsView:Remove() end

	draft.attdefs = draft.attdefs or {}
	draft.families = draft.families or {}

	




	local entries, byID = {}, {}

	local function entry(id)
		if byID[id] then return byID[id] end

		local info = MRP.Weapon.AttInfo(id)
		local item = { id = id, tfa = info and info.name or id, sold = 0 }

		byID[id] = item
		entries[#entries + 1] = item

		return item
	end

	local classes = {}

	for _, weapon in ipairs(draft.weapons or {}) do
		classes[weapon.class] = true

		for _, line in ipairs(weapon.atts or {}) do
			entry(line.att).sold = entry(line.att).sold + 1
		end
	end

	 
	local accepts = {}

	for class in pairs(classes) do
		accepts[class] = {}

		for _, slot in ipairs(MRP.Weapon.Slots(class)) do
			for _, id in ipairs(slot.atts) do
				entry(id)
				accepts[class][id] = true
			end
		end
	end

	for id in pairs(draft.attdefs) do
		if MRP.Weapon.Att(id) then entry(id) end
	end

	local function defOf(id)
		local def = draft.attdefs[id]

		if not def then
			def = {}
			draft.attdefs[id] = def
		end

		return def
	end

	






	local function setOff(item, off, addBack)
		local def = defOf(item.id)
		local count = 0

		def.off = off or nil

		for _, weapon in ipairs(draft.weapons or {}) do
			weapon.atts = weapon.atts or {}

			if off then
				for i = #weapon.atts, 1, -1 do
					if weapon.atts[i].att == item.id then table.remove(weapon.atts, i) end
				end
			else
				local has = false

				for _, line in ipairs(weapon.atts) do
					if line.att == item.id then has = true break end
				end

				if not has and addBack and (accepts[weapon.class] or {})[item.id]
					and #weapon.atts < CFG.MaxAttsPerWeapon then
					weapon.atts[#weapon.atts + 1] = {
						att = item.id, custom = false, price = 0, pos = #weapon.atts,
					}
					has = true
				end

				if has then count = count + 1 end
			end
		end

		item.sold = count
	end

	local function shownName(item)
		local name = MRP_GunShop.CentralName(item.id, draft)

		return name ~= "" and name or item.tfa
	end

	 
	table.sort(entries, function(a, b)
		if a.sold ~= b.sold then return a.sold > b.sold end

		return shownName(a) < shownName(b)
	end)

	 
	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Accessoires")
	frame:SetSubtitle("Un nom et une famille par accessoire, valables sur toutes les armes")
	frame:SetShowLogo(true)
	frame:SetResponsiveSize(0.7, 0.86, 960, 620, 1500, 1040)
	frame:Open()

	MRP_GunShop.AttsView = frame

	frame.OnClose = function()
		MRP_GunShop.AttsView = nil

		if hooks.onClose then hooks.onClose() end
	end

	local body = vgui.Create("MRPScrollPanel", frame.Body)
	body:Dock(FILL)
	body:SetItemSpacing(MRP.Space.XS)

	local function help(text)
		local label = body:Add("MRPLabel")
		label:SetRole("Small")
		label:SetColor(MRP.Color.TextMuted)
		label:SetWrap(true)
		label:SetAutoHeight(true)
		label:SetText(text)

		return label
	end

	help("Le prix d'une pièce est une part du prix de l'arme, fixée par famille, "
		.. "jamais sous le plancher : un silencieux coûte plus cher sur un fusil de "
		.. "sniper que sur un pistolet. Un prix saisi à la main sur une arme reste "
		.. "une exception, que ces réglages ne touchent pas. En Gold, la part "
		.. "s'applique sans plancher.")

	 
	local rules = body:Add("MRPCategory")
	rules:SetTitle("Prix par famille")
	rules:SetCount(#MRP_GunShop.Families)
	rules:SetExpanded(true, true)

	local rulesStack = rules:Add("MRPColumn")
	rulesStack:SetGap(MRP.Space.XXS)

	for _, family in ipairs(MRP_GunShop.Families) do
		local rule = MRP_GunShop.FamilyRule(family.key, draft)

		local row = rulesStack:Add("MRPPanel")
		row:SetTall(MRP.S(48))
		row:SetVariant("elevated")
		row:SetRadius(MRP.Radius.SM)
		row:SetPadding(MRP.Space.XXS)

		local sample = vgui.Create("MRPLabel", row)
		sample:Dock(RIGHT)
		sample:SetWide(MRP.S(190))
		sample:SetRole("Small")
		sample:SetColor(MRP.Color.TextMuted)

		local floor = vgui.Create("MRPTextEntry", row)
		floor:Dock(RIGHT)
		floor:DockMargin(0, 0, MRP.S(MRP.Space.SM), 0)
		floor:SetWide(MRP.S(130))
		floor:SetNumeric(true)
		floor:SetSuffix(" $ min.")
		floor:SetValue(tostring(rule.floor))

		local part = vgui.Create("MRPTextEntry", row)
		part:Dock(RIGHT)
		part:DockMargin(0, 0, MRP.S(MRP.Space.XXS), 0)
		part:SetWide(MRP.S(110))
		part:SetSuffix(" %")
		part:SetValue(partText(rule.part))

		local label = vgui.Create("MRPLabel", row)
		label:Dock(FILL)
		label:DockMargin(MRP.S(MRP.Space.XS), 0, 0, 0)
		label:SetText(family.label)

		local function apply()
			local p = tonumber((string.gsub(part:GetValue() or "", ",", "."))) or 0
			local f = tonumber(floor:GetValue() or "") or 0

			draft.families[family.key] = {
				part = math.Clamp(p, 0, 100) / 100,
				floor = math.Clamp(math.floor(f), 0, CFG.MaxPrice),
			}

			sample:SetText(example(family.key, draft))
		end

		part.OnChange = apply
		floor.OnChange = apply

		sample:SetText(example(family.key, draft))
	end

	 
	local head = body:Add("MRPSectionTitle")
	head:SetText(("Accessoires (%d)"):format(#entries))
	head:SetTall(MRP.S(26))

	local filters = body:Add("Panel")
	filters:SetTall(MRP.S(54))
	filters.Paint = function() end

	local familyPick = vgui.Create("MRPComboBox", filters)
	familyPick:Dock(RIGHT)
	familyPick:SetWide(MRP.S(260))
	familyPick:AddChoice("Toutes les familles", "*", true)
	familyPick:AddChoice("Sans nom", "?")
	familyPick:AddChoice("Hors vente", "off")

	for _, family in ipairs(MRP_GunShop.Families) do
		familyPick:AddChoice(family.label, family.key)
	end

	local search = vgui.Create("MRPSearch", filters)
	search:Dock(FILL)
	search:DockMargin(0, 0, MRP.S(MRP.Space.XS), 0)
	search:SetPlaceholder("Nom, nom TFA ou identifiant…")

	 
	 
	local bulk = body:Add("MRPRow")
	bulk:SetTall(MRP.S(42))

	local bulkOff = bulk:Add("MRPButton")
	bulkOff:SetVariant("ghost")
	bulkOff:SetIcon("close")
	bulkOff:SetButtonSize("sm")

	local bulkOn = bulk:Add("MRPButton")
	bulkOn:SetVariant("ghost")
	bulkOn:SetIcon("check")
	bulkOn:SetButtonSize("sm")

	local listHolder = body:Add("MRPColumn")
	listHolder:SetGap(MRP.Space.XXS)

	local filterText, filterFamily, shown = "", "*", ATT_PAGE
	local refill, matches

	function matches(item)
		if filterFamily == "?" then
			if MRP_GunShop.CentralName(item.id, draft) ~= "" then return false end
		elseif filterFamily == "off" then
			if not MRP_GunShop.AttOff(item.id, draft) then return false end
		elseif filterFamily ~= "*" and MRP_GunShop.FamilyOf(item.id, draft) ~= filterFamily then
			return false
		end

		if filterText == "" then return true end

		local hay = string.lower(shownName(item) .. " " .. item.tfa .. " " .. item.id)

		return string.find(hay, filterText, 1, true) ~= nil
	end

	local function attRow(item)
		local row = listHolder:Add("MRPPanel")
		row:SetTall(MRP.S(58))
		row:SetVariant("elevated")
		row:SetRadius(MRP.Radius.SM)
		row:SetPadding(MRP.Space.XXS)

		local selling = vgui.Create("MRPCheckBox", row)
		selling:Dock(RIGHT)
		selling:DockMargin(MRP.S(MRP.Space.XS), 0, 0, 0)
		selling:SetWide(MRP.S(130))
		selling:SetLabel("En vente")
		selling:SetChecked(not MRP_GunShop.AttOff(item.id, draft), true)
		selling:MRPTooltip("Décochée : retirée de la vente sur toutes les armes")
		selling.OnChange = function(_, state)
			if not state then
				setOff(item, true)

				return MRP.Notify(("« %s » retirée de la vente partout. Pensez à enregistrer.")
					:format(shownName(item)), "info")
			end

			local n = 0

			for _, weapon in ipairs(draft.weapons or {}) do
				if (accepts[weapon.class] or {})[item.id] then n = n + 1 end
			end

			MRP.Confirm("Remettre en vente", ("« %s » redevient cochable. L'ajouter "
				.. "aussi aux %d arme(s) qui l'acceptent, au prix de la règle ?")
				:format(shownName(item), n), function()
					setOff(item, false, true)
					MRP.Notify(("Remise en vente sur %d arme(s). Pensez à enregistrer.")
						:format(item.sold), "success")
				end, {
					confirmLabel = "Ajouter partout",
					cancelLabel = "Seulement l'autoriser",
					onCancel = function() setOff(item, false, false) end,
				})
		end

		local family = vgui.Create("MRPComboBox", row)
		family:Dock(RIGHT)
		family:SetWide(MRP.S(210))

		local current = MRP_GunShop.FamilyOf(item.id, draft)

		for _, f in ipairs(MRP_GunShop.Families) do
			family:AddChoice(f.label, f.key, f.key == current)
		end

		local name = vgui.Create("MRPTextEntry", row)
		name:Dock(RIGHT)
		name:DockMargin(0, 0, MRP.S(MRP.Space.XS), 0)
		name:SetWide(MRP.S(300))
		name:SetPlaceholder(item.tfa)
		name:SetValue(MRP_GunShop.CentralName(item.id, draft))

		local info = vgui.Create("Panel", row)
		info:Dock(FILL)
		info:DockMargin(MRP.S(MRP.Space.XS), 0, MRP.S(MRP.Space.XS), 0)
		info.Paint = function(_, w)
			local guessed = (draft.attdefs[item.id] or {}).family == nil
				and " (devinée)" or ""
			local fam = MRP_GunShop.Families[MRP_GunShop.FamilyOf(item.id, draft)]
			local sub = MRP_GunShop.AttOff(item.id, draft)
				and ("%s%s - hors vente - %s"):format(fam and fam.label or "?", guessed, item.id)
				or ("%s%s - sur %d arme(s) - %s"):format(fam and fam.label or "?",
					guessed, item.sold, item.id)

			MRP.Draw.Text(MRP.Truncate(shownName(item), MRP.Font.BodyStrong, w),
				MRP.Font.BodyStrong, 0, MRP.S(4), MRP.Color.Text)
			MRP.Draw.Text(MRP.Truncate(sub, MRP.Font.Small, w), MRP.Font.Small,
				0, MRP.S(4) + MRP.LineHeight("BodyStrong"), MRP.Color.TextMuted)
		end

		name.OnChange = function()
			defOf(item.id).name = MRP_GunShop.CleanName(name:GetValue())
		end

		family.OnSelect = function(_, _, key)
			if not MRP_GunShop.CleanFamilyKey(key) then return end

			defOf(item.id).family = key
		end
	end

	function refill()
		listHolder:Clear()

		local total, built = 0, 0

		for _, item in ipairs(entries) do
			if matches(item) then
				total = total + 1

				if built < shown then
					attRow(item)
					built = built + 1
				end
			end
		end

		if total == 0 then
			local none = listHolder:Add("MRPPlaceholder")
			none:SetIcon("search")
			none:SetTitle("Aucun accessoire")
			none:SetText("Rien ne correspond à cette recherche")
		elseif total > built then
			local more = listHolder:Add("MRPButton")
			more:SetVariant("ghost")
			more:SetIcon("plus")
			more:SetButtonSize("sm")
			more:SetLabel(("Afficher %d de plus (%d restants)")
				:format(math.min(ATT_PAGE, total - built), total - built))
			more.DoClick = function()
				shown = shown + ATT_PAGE
				refill()
			end
		end

		head:SetText(("Accessoires (%d sur %d)"):format(total, #entries))

		bulkOff:SetLabel(("Retirer de la vente les %d affichés"):format(total))
		bulkOff:SizeToLabel()
		 
		 
		local offCount = 0

		for _, item in ipairs(entries) do
			if matches(item) and MRP_GunShop.AttOff(item.id, draft) then offCount = offCount + 1 end
		end

		bulkOn:SetLabel(("Remettre en vente les %d hors vente affichés"):format(offCount))
		bulkOn:SizeToLabel()
		bulkOn:SetEnabled(offCount > 0)
		bulk:InvalidateLayout(true)

		 
		 
		timer.Simple(0, function()
			if not IsValid(listHolder) then return end

			listHolder:InvalidateLayout(true)
			body:InvalidateLayout(true)
		end)
	end

	local function filtered()
		local out = {}

		for _, item in ipairs(entries) do
			if matches(item) then out[#out + 1] = item end
		end

		return out
	end

	bulkOff.DoClick = function()
		local list = filtered()

		if #list == 0 then return end

		MRP.Confirm("Retirer de la vente", ("Les %d accessoire(s) affichés quittent "
			.. "toutes les armes, et n'entreront pas avec une arme ajoutée.")
			:format(#list), function()
				for _, item in ipairs(list) do setOff(item, true) end

				refill()
				MRP.Notify(("%d accessoire(s) retirés de la vente. Pensez à enregistrer.")
					:format(#list), "success")
			end, { confirmLabel = "Retirer partout", variant = "danger" })
	end

	bulkOn.DoClick = function()
		local list = {}

		for _, item in ipairs(filtered()) do
			if MRP_GunShop.AttOff(item.id, draft) then list[#list + 1] = item end
		end

		if #list == 0 then return end

		MRP.Confirm("Remettre en vente", ("Les %d accessoire(s) affichés redeviennent "
			.. "cochables. Les ajouter aussi à toutes les armes qui les acceptent, au "
			.. "prix de la règle ?"):format(#list), function()
				for _, item in ipairs(list) do setOff(item, false, true) end

				refill()
				MRP.Notify("Remis en vente sur toutes les armes. Pensez à enregistrer.", "success")
			end, {
				confirmLabel = "Ajouter partout",
				cancelLabel = "Seulement les autoriser",
				onCancel = function()
					for _, item in ipairs(list) do setOff(item, false, false) end

					refill()
				end,
			})
	end

	search.OnSearch = function(_, text)
		filterText = string.lower(string.Trim(text or ""))
		shown = ATT_PAGE
		refill()
	end

	familyPick.OnSelect = function(_, _, key)
		filterFamily = key or "*"
		shown = ATT_PAGE
		refill()
	end

	refill()

	 
	local footer = vgui.Create("MRPRow", frame.Body)
	footer:Dock(BOTTOM)
	footer:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	footer:SetAlign("right")

	local close = footer:Add("MRPButton")
	close:SetVariant("ghost")
	close:SetLabel("Retour au catalogue")
	close:SizeToLabel()
	close.DoClick = function() frame:Close() end

	local save = footer:Add("MRPButton")
	save:SetLabel("Enregistrer")
	save:SetIcon("check")
	save:SizeToLabel()
	save.DoClick = function()
		if hooks.onSave then hooks.onSave() end
	end
end

concommand.Add("mrp_gunshop_editor", function()
	MRP_GunShop.OpenEditor()
end, nil, "Ouvre l'editeur du catalogue (le serveur refusera d'enregistrer sans le privilege)")

net.Receive("mrp_gunshop.Unsold", function()
	local list = MRP.Net.ReadTable(60000)

	if MRP_GunShop.EditorAddUnsold then MRP_GunShop.EditorAddUnsold(list) end
end)

