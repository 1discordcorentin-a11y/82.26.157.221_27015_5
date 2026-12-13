-- oink.industries
-- lua source: addons/mrp_gang/lua/mrp_gang/cl_identity.lua









local Pages = MRP_Gang.Pages

 
 
 

local SWATCH = {}

function SWATCH:Init()
	self.m_index = 1
	self:SetTall(MRP.S(44))
end

function SWATCH:SetIndex(index)
	self.m_index = index
	self:OnChange(index)
end

function SWATCH:GetIndex() return self.m_index end

function SWATCH:OnChange(index) end

 
function SWATCH:Cell(i, w)
	local count = #MRP_Gang.Palette
	local perRow = math.max(4, math.floor(w / MRP.S(44)))
	local rows = math.ceil(count / perRow)
	local size = math.min(MRP.S(38), (w - MRP.S(6) * (perRow - 1)) / perRow)
	local col = (i - 1) % perRow
	local row = math.floor((i - 1) / perRow)

	return col * (size + MRP.S(6)), row * (size + MRP.S(6)), size, rows
end

function SWATCH:PerformLayout(w, h)
	local _, _, size, rows = self:Cell(1, w)

	self:SetTall(rows * size + (rows - 1) * MRP.S(6))
end

function SWATCH:Paint(w, h)
	for i = 1, #MRP_Gang.Palette do
		local x, y, size = self:Cell(i, w)
		local color = MRP_Gang.Color(i)

		MRP.Draw.RoundedBox(x, y, size, size, MRP.S(MRP.Radius.SM), color)

		if i == self.m_index then
			 
			 
			 
			MRP.Draw.Outline(x, y, size, size, MRP.S(MRP.Radius.SM), MRP.S(MRP.Stroke.Thin), MRP.Color.Text)
			MRP.Icon("check", x + size / 2 - MRP.S(9), y + size / 2 - MRP.S(9),
				MRP.S(18), MRP.OnColor(color))
		end
	end
end

function SWATCH:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	local mx, my = self:CursorPos()

	for i = 1, #MRP_Gang.Palette do
		local x, y, size = self:Cell(i, self:GetWide())

		if mx >= x and mx <= x + size and my >= y and my <= y + size then
			MRP.Play("Select")

			return self:SetIndex(i)
		end
	end
end

vgui.Register("MRPGangSwatch", SWATCH, "Panel")

 
 
 

 
 
 
 
 
 
function MRP_Gang.IdentityForm(column, values)
	values = values or {}

	local state = { color = values.color or 1 }

	





	local name = column:Add("MRPTextEntry")
	name:SetPlaceholder("Nom de l'organisation")
	name:SetIcon("shield")
	name:SetMaximumCharCount(MRP_Gang.Limits.NameMax)
	name:SetValue(values.name or "")

	local tag = column:Add("MRPTextEntry")
	tag:SetPlaceholder(("Tag (%d à %d lettres)")
		:format(MRP_Gang.Limits.TagMin, MRP_Gang.Limits.TagMax))
	tag:SetMaximumCharCount(MRP_Gang.Limits.TagMax)
	tag:SetValue(values.tag or "")

	local motto = column:Add("MRPTextEntry")
	motto:SetPlaceholder("Devise (facultative)")
	motto:SetMaximumCharCount(MRP_Gang.Limits.MottoMax)
	motto:SetValue(values.motto or "")

	local colorTitle = column:Add("MRPSectionTitle")
	colorTitle:SetText("Couleur")

	local swatch = column:Add("MRPGangSwatch")
	swatch.m_index = state.color
	swatch.OnChange = function(_, index) state.color = index end

	local emblemTitle = column:Add("MRPSectionTitle")
	emblemTitle:SetText("Emblème")

	local emblem = column:Add("MRPTextEntry")
	emblem:SetPlaceholder("Adresse d'une image (facultative)")
	emblem:SetIcon("external")
	emblem:SetMaximumCharCount(MRP_Gang.Limits.URLMax)
	emblem:SetValue(values.emblem or "")

	local preview = column:Add("MRPImage")
	preview:SetTall(MRP.S(120))
	preview:SetIcon("shield")
	preview:SetFit("contain")

	if values.emblem and values.emblem ~= "" then preview:SetURL(values.emblem) end

	 
	 
	 
	emblem.OnValueChange = function(_, value)
		timer.Create("mrp_gang.Preview", 0.6, 1, function()
			if not IsValid(preview) then return end

			local url = string.Trim(value or "")

			if MRP.ValidURL(url, MRP_Gang.Limits.URLMax) and url ~= "" then
				preview:SetURL(url)
			end
		end)
	end

	local desc = column:Add("MRPTextEntry")
	desc:SetMultiline(true)
	desc:SetTall(MRP.S(96))
	desc:SetPlaceholder("Description : ce que vous êtes, ce que vous cherchez")
	desc:SetMaximumCharCount(MRP_Gang.Limits.DescMax)
	desc:SetValue(values.desc or "")

	return function()
		return {
			name = name:GetValue(),
			tag = tag:GetValue(),
			motto = motto:GetValue(),
			desc = desc:GetValue(),
			emblem = emblem:GetValue(),
			color = state.color,
		}
	end
end

 
 
 

function Pages.identity(parent, state)
	local scroll = vgui.Create("MRPScrollPanel", parent)
	scroll:Dock(FILL)

	local column = vgui.Create("MRPColumn", scroll)
	column:Dock(TOP)
	column:SetGap(MRP.Space.SM)

	if not MRP_Gang.Can("IDENTITY") then
		local empty = vgui.Create("MRPEmptyState", column)
		empty:Dock(TOP)
		empty:SetIcon("lock")
		empty:SetTitle("L'identité ne vous revient pas")
		empty:SetDescription("Votre rang ne permet pas de modifier le nom, la " ..
			"couleur ni la visibilité de l'organisation.")

		return
	end

	local read = MRP_Gang.IdentityForm(column, state)
	local cost = MRP_Gang.EditCost()

	if cost > 0 then
		local warn = column:Add("MRPLabel")
		warn:SetRole("Small")
		warn:SetWrap(true)
		warn:SetAutoHeight(true)
		warn:SetColor(MRP.Color.TextMuted)
		warn:SetText(("Enregistrer une modification coûte %s. Rien n'est prélevé " ..
			"si vous ne changez rien."):format(MRP.Money(cost)))
	end

	local save = vgui.Create("MRPButton", parent)
	save:Dock(BOTTOM)
	save:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	save:SetLabel(cost > 0
		and ("Enregistrer (%s)"):format(MRP.Money(cost))
		or "Enregistrer l'identité")
	save:SetIcon("check")
	save.DoClick = function()
		local values = read()
		local name, err = MRP_Gang.CheckName(values.name)

		if not name then return MRP.Notify(err, "warning") end

		local tag
		tag, err = MRP_Gang.CheckTag(values.tag)

		if not tag then return MRP.Notify(err, "warning") end

		local function send()
			MRP_Gang.Send("identity", values)
		end

		 
		 
		if cost > 0 then
			return MRP.Confirm("Modifier l'identité",
				("Enregistrer ces changements coûte %s, prélevés sur vous. " ..
					"Si rien n'a changé, rien ne sera prélevé.")
					:format(MRP.Money(cost)),
				send, { confirmLabel = "Payer et enregistrer" })
		end

		send()
	end
end

