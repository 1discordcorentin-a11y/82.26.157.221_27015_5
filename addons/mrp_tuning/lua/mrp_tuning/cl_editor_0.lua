-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_editor.lua
















MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

 
local function defaultPrice(slot, option)
	if slot.kind == "choice" then
		local opt = slot.optionByID[option]

		return opt and opt.price or 0
	end

	return slot.prices[option - 1] or 0
end

local function isGold(slot, option)
	return slot.kind == "tier" and option == T.GOLD_GRADE
end

 
local function toText(slot, option, amount)
	if isGold(slot, option) then
		return (string.gsub(MRP_Gold and MRP_Gold.Format(amount) or tostring(amount / 1000000), "%s*G$", ""))
	end

	return tostring(math.floor(amount))
end

local function fromText(slot, option, text)
	if isGold(slot, option) then
		return MRP_Gold and MRP_Gold.Parse(text) or nil
	end

	local n = tonumber((string.gsub(text or "", "[%s$]", "")))

	return n and math.floor(n) or nil
end

local function optionsOf(slot)
	local out = {}

	if slot.kind == "choice" then
		for _, opt in ipairs(slot.options) do out[#out + 1] = { key = opt.id, name = opt.name } end
	else
		for grade = 2, slot.maxGrade do out[#out + 1] = { key = grade, name = T.GradeName(grade) } end
	end

	return out
end

function T.OpenEditor()
	if IsValid(T.EditorUI) then T.EditorUI:Remove() end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Catalogue des pièces")
	frame:SetSubtitle("Prix par rareté, échelle des effets, pièces en vente")
	frame:SetShowLogo(true)
	frame:SetResponsiveSize(0.5, 0.82, 640, 560, 980, 1000)
	frame:Open()

	T.EditorUI = frame
	frame.OnClose = function() T.EditorUI = nil end

	local save = vgui.Create("MRPButton", frame.Body)
	save:Dock(BOTTOM)
	save:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	save:SetFullWidth(true)
	save:SetIcon("check")
	save:SetLabel("Enregistrer le catalogue")

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.SM)

	 
	local fields = {}

	for _, fam in ipairs(T.Families) do
		 
		local slots = {}
		for _, slot in ipairs(T.SlotsOf(fam.id)) do
			if not slot.studio and not slot.legacy and not slot.noEditor then slots[#slots + 1] = slot end
		end

		local cat = list:Add("MRPCategory")
		cat:SetTitle(fam.name)
		cat:SetCount(#slots)

		local col = cat:Add("MRPColumn")
		col:SetGap(MRP.Space.SM)

		for _, slot in ipairs(slots) do
			local f = { slot = slot, prices = {} }
			fields[#fields + 1] = f

			local title = col:Add("MRPLabel")
			title:SetRole("BodyStrong")
			title:SetText(slot.name)

			f.enabled = col:Add("MRPCheckBox")
			f.enabled:SetLabel("En vente")
			f.enabled:SetChecked(T.Enabled(slot.id), true)

			if slot.kind == "tier" and next(slot.effects) then
				local scaleLabel = col:Add("MRPLabel")
				scaleLabel:SetRole("Small")
				scaleLabel:SetColor(MRP.Color.TextSoft)
				scaleLabel:SetText("Échelle des effets (1 : le catalogue, 0 : aucun effet)")

				f.scale = col:Add("MRPSlider")
				f.scale:SetMin(0)
				f.scale:SetMax(2)
				f.scale:SetDecimals(2)
				f.scale:SetValue(T.Scale(slot.id), true)
			end

			for _, opt in ipairs(optionsOf(slot)) do
				 
				 
				 
				 
				local amount = (isGold(slot, opt.key) and T.CompUnlockBasePrice) and T.CompUnlockBasePrice(slot) or T.Price(slot, opt.key)

				local entry = col:Add("MRPTextEntry")
				entry:SetPlaceholder(opt.name .. " : " .. toText(slot, opt.key, defaultPrice(slot, opt.key)))
				entry:SetSuffix(isGold(slot, opt.key) and " G" or " $")
				entry:SetValue(toText(slot, opt.key, amount))

				f.prices[#f.prices + 1] = { key = opt.key, entry = entry, name = opt.name }
			end
		end
	end

	save.DoClick = function()
		local out = { slots = {} }
		local bad = {}

		for _, f in ipairs(fields) do
			local o = {}

			if not f.enabled:GetChecked() then o.enabled = false end

			if f.scale then
				local s = tonumber(f.scale:GetValue()) or 1
				if math.abs(s - 1) > 0.001 then o.scale = s end
			end

			for _, p in ipairs(f.prices) do
				local text = string.Trim(p.entry:GetValue() or "")

				if text ~= "" then
					local amount = fromText(f.slot, p.key, text)

					if not amount or amount < 0 then
						bad[#bad + 1] = f.slot.name .. " " .. p.name
					elseif amount ~= defaultPrice(f.slot, p.key) then
						o.prices = o.prices or {}
						o.prices[tostring(p.key)] = amount
					end
				end
			end

			if next(o) then out.slots[f.slot.id] = o end
		end

		 
		 
		 
		if #bad > 0 then
			return MRP.Notify(("Prix illisible : %s"):format(table.concat(bad, ", ")), "danger", 8)
		end

		net.Start("mrp_tuning.SaveCatalog")
			MRP.Net.WriteTable(out)
		net.SendToServer()
	end
end

concommand.Add("mrp_tuning_editor", function() T.OpenEditor() end, nil,
	"Ouvre l'éditeur du catalogue de pièces (superadmin)")

