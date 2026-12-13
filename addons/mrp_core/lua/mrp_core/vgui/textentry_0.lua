-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/textentry.lua































local PANEL = {}

AccessorFunc(PANEL, "m_placeholder", "Placeholder")
AccessorFunc(PANEL, "m_icon",        "Icon")
AccessorFunc(PANEL, "m_radius",      "Radius")
AccessorFunc(PANEL, "m_role",        "Role")
AccessorFunc(PANEL, "m_suffix",      "Suffix")







local FORWARD = {
	"SetValue", "GetValue", "SetText", "GetText",
	"SetNumeric", "SetEditable", "SetEnabled",
	"RequestFocus", "KillFocus", "HasFocus",
	"SetCaretPos", "GetCaretPos", "SelectAllText", "SelectAllOnFocus",
	"SetUpdateOnType", "SetHistoryEnabled", "SetTabbingDisabled",
	"SetAllowNonAsciiCharacters", "SetDrawLanguageID", "SetMaximumCharCount",
}

for _, name in ipairs(FORWARD) do
	PANEL[name] = function(self, ...)
		local entry = self.Entry

		if not IsValid(entry) or not entry[name] then return end

		return entry[name](entry, ...)
	end
end







local EVENTS = { "OnEnter", "OnChange", "OnValueChange", "OnLoseFocus", "OnGetFocus" }

for _, name in ipairs(EVENTS) do
	PANEL[name] = function() end
end

function PANEL:Init()
	self.m_placeholder = ""
	self.m_icon = nil
	self.m_radius = MRP.Radius.MD
	self.m_role = "Body"
	self.m_suffix = nil
	self.m_multiline = false

	self:SetTall(MRP.S(54))
	self:SetCursor("beam")

	local entry = vgui.Create("DTextEntry", self)
	entry:Dock(FILL)
	entry:SetPaintBackground(false)
	entry:SetDrawLanguageID(false)
	entry:SetFont(MRP.Font.Body)
	entry:SetTextColor(MRP.Color.Text)
	entry:SetCursorColor(MRP.Color.Primary)
	entry:SetHighlightColor(MRP.Color.PrimarySoft)

	 
	entry.Paint = function(inner)
		 
		if self.m_secret and MRP.Streamer and MRP.Streamer() then
			local n = utf8.len(inner:GetText()) or 0

			if n > 0 then
				MRP.Draw.Text(string.rep("•", n), inner:GetFont() or MRP.Font.Body, MRP.S(3), inner:GetTall() / 2,
					MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end

			return
		end

		inner:DrawTextEntryText(MRP.Color.Text, MRP.Color.PrimarySoft, MRP.Color.Primary)
	end

	








	local KEEP = { OnGetFocus = true, OnLoseFocus = true }

	for _, name in ipairs(EVENTS) do
		local original = KEEP[name] and entry[name]

		entry[name] = function(inner, ...)
			if original then original(inner, ...) end
			return self[name](self, ...)
		end
	end

	self.Entry = entry

	self:ApplyPadding()
end

 
 
 
function PANEL:ApplyPadding()
	local pad = MRP.S(MRP.Space.MD)
	local left = pad

	if self.m_icon then
		left = left + MRP.S(23) + MRP.S(MRP.Space.SM)
	end

	local right = pad

	if self.m_suffix then
		right = right + MRP.TextWidth(self.m_suffix, MRP.Font.Small) + MRP.S(MRP.Space.SM)
	end

	 
	 
	local top = self.m_multiline and MRP.S(MRP.Space.SM) or 0

	self.m_padLeft = left

	self:DockPadding(left, top, right, top)

	return self
end

function PANEL:SetIcon(icon)
	self.m_icon = icon
	self:ApplyPadding()

	return self
end

function PANEL:SetSuffix(text)
	self.m_suffix = text
	self:ApplyPadding()

	return self
end

 
function PANEL:SetMultiline(state)
	self.m_multiline = state and true or false

	if IsValid(self.Entry) then self.Entry:SetMultiline(self.m_multiline) end

	self:ApplyPadding()

	return self
end

 
function PANEL:SetSecret(state)
	self.m_secret = state and true or false

	return self
end

function PANEL:SetFont(font)
	if IsValid(self.Entry) then self.Entry:SetFont(font) end

	return self
end

 
function PANEL:SetRole(role)
	self.m_role = role

	self:SetFont(MRP.Font[role] or MRP.Font.Body)

	return self
end

 
function PANEL:OnMousePressed()
	if IsValid(self.Entry) then self.Entry:RequestFocus() end
end

function PANEL:Paint(w, h)
	local focused = IsValid(self.Entry) and self.Entry:HasFocus()
	local hovered = self:IsHovered() or self:IsChildHovered()

	local focus = MRP.Motion(self, "focus", focused and 1 or 0, MRP.Speed.Fast)
	local hover = MRP.Motion(self, "hover", hovered and 1 or 0, MRP.Speed.Fast)

	local r = MRP.S(self.m_radius)

	 
	 
	MRP.Draw.RoundedBox(0, 0, w, h, r,
		MRP.Mix(MRP.Color.ControlBg, MRP.Color.ControlBgHover, hover))

	if focus > 0.01 then
		MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Thin), MRP.Alpha(MRP.Color.Primary, 255 * focus))
	end

	if self.m_icon then
		local size = MRP.S(23)

		MRP.Icon(self.m_icon, MRP.S(MRP.Space.MD), (h - size) / 2, size,
			MRP.Mix(MRP.Color.TextMuted, MRP.Color.Primary, focus))
	end

	 
	 
	if self.m_placeholder ~= "" and self:GetText() == "" then
		MRP.Draw.Text(self.m_placeholder, MRP.Font[self.m_role] or MRP.Font.Body,
			self.m_padLeft or MRP.S(MRP.Space.MD),
			self.m_multiline and MRP.S(MRP.Space.SM) + MRP.S(2) or h / 2,
			MRP.Color.TextDisabled, TEXT_ALIGN_LEFT,
			self.m_multiline and TEXT_ALIGN_TOP or TEXT_ALIGN_CENTER)
	end

	if self.m_suffix then
		MRP.Draw.Text(self.m_suffix, MRP.Font.Small, w - MRP.S(MRP.Space.MD), h / 2,
			MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("MRPTextEntry", PANEL, "Panel")








local SEARCH = {}

function SEARCH:Init()
	self:SetIcon("search")
	self:SetPlaceholder("Rechercher...")
	self:SetUpdateOnType(true)
end

 
function SEARCH:OnSearch(text) end

function SEARCH:OnValueChange(text)
	self:OnSearch(text)
end

vgui.Register("MRPSearch", SEARCH, "MRPTextEntry")

