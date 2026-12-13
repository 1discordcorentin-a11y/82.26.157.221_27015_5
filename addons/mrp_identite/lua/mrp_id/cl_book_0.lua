-- oink.industries
-- lua source: addons/mrp_identite/lua/mrp_id/cl_book.lua













MRP_ID = MRP_ID or {}

local ROWS = nil

net.Receive("mrp_id.Book", function()
	ROWS = MRP.Net.ReadTable() or {}

	hook.Run("MRP.ID.BookArrived")
end)

local function request()
	net.Start("mrp_id.Book")
	net.SendToServer()
end

 
 
 
 
 
 
local function forget(index, name)
	MRP.Confirm(("Oublier %s ?"):format(name),
		"Vous oublierez son nom, et elle oubliera le vôtre : il faudra vous présenter de nouveau pour vous reconnaître.",
		function()
			net.Start("mrp_id.Forget")
				net.WriteUInt(index, 16)
			net.SendToServer()
		end,
		{ confirmLabel = "Oublier", variant = "danger" })
end

 
 
 

local PANEL = {}

function PANEL:Init()
	self.m_query = ""

	local head = vgui.Create("MRPColumn", self)
	head:Dock(TOP)
	head:SetGap(MRP.Space.XS)

	local search = head:Add("MRPSearch")
	search:SetPlaceholder("Rechercher un nom")
	search.OnSearch = function(_, value)
		self.m_query = MRP.Fold(value or "")
		self:Fill()
	end

	 
	 
	local tip = head:Add("MRPLabel")
	tip:SetRole("Caption")
	tip:SetColor(MRP.Color.TextMuted)
	tip:SetText("Clic droit sur un nom pour le retirer de votre carnet.")

	self.m_scroll = vgui.Create("MRPScrollPanel", self)
	self.m_scroll:Dock(FILL)
	self.m_scroll:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	self.m_scroll:SetItemSpacing(MRP.Space.XS)

	hook.Add("MRP.ID.BookArrived", self, function() self:Fill() end)

	if ROWS then self:Fill() else request() end
end

function PANEL:Fill()
	local list = self.m_scroll

	if not IsValid(list) then return end

	 
	 
	list:GetCanvas():Clear()

	local rows = ROWS or {}
	local query = self.m_query
	local shown = 0

	for index, row in ipairs(rows) do
		local name = row.n or MRP_ID.UnknownLabel()

		if query == "" or string.find(MRP.Fold(name), query, 1, true) then
			local item = list:Add("MRPListItem")

			item:SetLabel(name)
			item:SetIcon("user")
			item:SetMeta(row.o == 1 and "en ligne"
				or ("connu le %s"):format(os.date("%d/%m/%Y", row.a or 0)))

			if row.o == 1 then item:SetMetaColor(MRP.Color.Success) end

			item.DoRightClick = function()
				MRP.Menu({
					{ label = "Retirer du carnet", icon = "trash", variant = "danger",
					  onClick = function() forget(index, name) end },
				})
			end

			shown = shown + 1
		end
	end

	if shown == 0 then
		local empty = list:Add("MRPEmptyState")

		empty:SetIcon("users")
		empty:SetTitle(query ~= "" and "Personne de ce nom"
			or "Vous ne connaissez encore personne")
		empty:SetDescription(query ~= ""
			and "Aucune de vos connaissances ne porte ce nom."
			or "Regardez quelqu'un et présentez-vous : vous retiendrez son nom, et il retiendra le vôtre.")
	end
end

vgui.Register("MRPIdBook", PANEL, "Panel")

 
 
 

local frame

function MRP_ID.OpenBook()
	if IsValid(frame) then
		frame:Close()
		frame = nil

		return
	end

	request()

	frame = vgui.Create("MRPFrame")
	frame:SetTitle("Carnet")
	frame:SetSubtitle("Les personnes que vous connaissez")
	frame:SetResponsiveSize(0.38, 0.62, 460, 420, 640, 760)
	frame:Open()

	local panel = vgui.Create("MRPIdBook", frame.Body)
	panel:Dock(FILL)
end

concommand.Add("mrp_id", function() MRP_ID.OpenBook() end,
	nil, "Ouvre le carnet des personnes que vous connaissez.")

 
 
 

hook.Add("InitPostEntity", "MRP_ID.F4", function()
	if not MRP_F4 or not MRP_F4.AddTab then return end

	MRP_F4.AddTab({
		id = "carnet",
		label = "Carnet",
		icon = "users",
		class = "MRPIdBook",
		order = 6,
	})
end)

