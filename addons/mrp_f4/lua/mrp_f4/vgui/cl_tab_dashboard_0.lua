-- oink.industries
-- lua source: addons/mrp_f4/lua/mrp_f4/vgui/cl_tab_dashboard.lua












local CFG = MRP_F4.Config
local L = MRP_F4.L

local PANEL = {}

function PANEL:Init()
	self.Stats = self:Add("MRPGrid")
	self.Stats:Dock(TOP)
	self.Stats:SetColumns(MRP.Responsive({ sm = 1, md = 1, lg = 3, xl = 3 }))
	self.Stats:SetGap(MRP.Space.SM)
	self.Stats:SetRowHeight(180)
	self.Stats:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))

	self:AddPlayersCard()
	self:AddMoneyCard()
	self:AddJobsCard()

	self.Body = self:Add("Panel")
	self.Body:Dock(FILL)

	self:AddSide()
	self:AddActions()
end





function PANEL:AddSide()
	local P = MRP_Police
	local cops = P and isfunction(P.Effectif) and isfunction(P.EffectifActif) and P.EffectifActif()

	if not MRP_F4.Opt("staff_visible", true) and not cops then return end

	self.Side = self.Body:Add("Panel")
	self.Side:Dock(RIGHT)
	self.Side:SetWide(MRP.S(320))
	self.Side:DockMargin(MRP.S(MRP.Space.SM), 0, 0, 0)

	if cops then self:AddPolice() end

	self:AddStaff()
end

 
 
 

 
function PANEL:AddCard(title)
	local card = self.Stats:Add("MRPPanel")

	card:SetVariant("elevated")
	card:SetPadding(MRP.Space.MD)

	local header = card:Add("MRPLabel")

	header:Dock(TOP)
	header:SetRole("Label")
	header:SetUppercase(true)
	header:SetLetterSpacing(1)
	header:SetColor(MRP.Color.TextMuted)
	header:SetText(title)
	header:SetTall(MRP.S(22))

	card.Content = card:Add("Panel")
	card.Content:Dock(FILL)
	card.Content:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)

	return card
end

function PANEL:AddPlayersCard()
	local card = self:AddCard(L.PlayersOnline)

	local ring = card.Content:Add("MRPProgressRing")

	ring:SetThickness(MRP.Stroke.Thick + 3)
	ring:SetRole("Title")
	ring:SetGradient(MRP.Grad.Brand)

	card.Content.PerformLayout = function(panel, w, h)
		local size = math.min(w, h)

		ring:SetSize(size, size)
		ring:SetPos((w - size) / 2, (h - size) / 2)
	end

	ring.Think = function(panel)
		local online = player.GetCount()
		local maximum = math.max(1, game.MaxPlayers())

		panel:SetFraction(online / maximum)
		panel:SetText(online .. " / " .. maximum)
	end
end

function PANEL:AddMoneyCard()
	local card = self:AddCard(L.Wallet)

	card.Content.Paint = function(panel, w, h)
		local ply = LocalPlayer()

		 
		 
		MRP.Draw.Text(MRP_F4.Money(MRP_F4.Wallet()), MRP.Font.MoneyMedium,
			w / 2, h / 2 - MRP.S(6), MRP.Color.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		local job = RPExtraTeams and RPExtraTeams[ply:Team()]
		local salary = job and job.salary or 0

		MRP.Draw.Text(L.Salary .. " : " .. MRP_F4.Money(salary), MRP.Font.Small,
			w / 2, h / 2 + MRP.S(24), MRP.Color.TextMuted,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end





function PANEL:AddJobsCard()
	local card = self:AddCard(L.JobSpread)

	local rows = {}
	local total = 0
	local nextRefresh = 0

	local function refresh()
		local counts = {}

		total = 0

		for _, ply in player.Iterator() do
			local index = ply:Team()

			counts[index] = (counts[index] or 0) + 1
			total = total + 1
		end

		local list = {}

		for index, amount in pairs(counts) do
			list[#list + 1] = {
				name = team.GetName(index),
				color = team.GetColor(index),
				amount = amount,
			}
		end

		table.sort(list, function(a, b) return a.amount > b.amount end)

		rows = {}

		for i = 1, math.min(5, #list) do rows[i] = list[i] end

		if #list > 5 then
			local rest = 0

			for i = 6, #list do rest = rest + list[i].amount end

			rows[#rows + 1] = { name = L.Other, color = MRP.Color.TextDisabled, amount = rest }
		end
	end

	refresh()

	card.Content.Paint = function(panel, w, h)
		if nextRefresh < CurTime() then
			nextRefresh = CurTime() + 2
			refresh()
		end

		local lineH = MRP.S(22)
		local dot = MRP.S(8)
		local y = 0

		for _, row in ipairs(rows) do
			local frac = total > 0 and (row.amount / total) or 0

			MRP.Draw.Circle(dot / 2, y + lineH / 2, dot / 2, row.color)

			MRP.Draw.Text(MRP.Truncate(row.name, MRP.Font.Small, w * 0.58 - dot),
				MRP.Font.Small, dot + MRP.S(MRP.Space.XS), y + lineH / 2,
				MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			MRP.Draw.Text(math.Round(frac * 100) .. " %", MRP.Font.Small,
				w, y + lineH / 2, MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

			y = y + lineH
		end
	end
end

 
 
 








function PANEL:AddPolice()
	local card = self.Side:Add("MRPPanel")

	card:Dock(TOP)
	card:SetTall(MRP.S(84))
	card:SetVariant("elevated")
	card:SetPadding(MRP.Space.MD)
	card:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))

	local count, nextCount = 0, 0

	local face = card:Add("Panel")

	face:Dock(FILL)
	face:SetMouseInputEnabled(false)
	face.Paint = function(_, w, h)
		local P = MRP_Police
		if not (P and isfunction(P.Effectif)) then return end

		if nextCount < CurTime() then
			nextCount = CurTime() + 1
			count = P.Effectif()
		end

		local d = math.min(h, MRP.S(44))
		local cx, cy = d / 2, h / 2
		local St = MRP.Sticker

		if St and St.Icon then
			St.Icon("license", cx, cy, d - MRP.S(4), MRP.Color.Warning)
		else
			MRP.Draw.Circle(cx, cy, d / 2, MRP.Color.Warning)
			MRP.Icon("license", cx - MRP.S(12), cy - MRP.S(12), MRP.S(24), MRP.Color.TextInverse)
		end

		local tx = d + MRP.S(MRP.Space.SM)

		MRP.Draw.Text(tostring(count), MRP.Font.Title, tx, cy + MRP.S(2), MRP.Color.Text,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		MRP.Draw.Text(count > 1 and (L.CopsOnline or "policiers en ligne") or (L.CopOnline or "policier en ligne"), MRP.Font.Small, tx, cy + MRP.S(2),
			MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
end

function PANEL:AddStaff()
	if not MRP_F4.Opt("staff_visible", true) then return end

	local card = self.Side:Add("MRPPanel")

	card:Dock(FILL)
	card:SetVariant("elevated")
	card:SetPadding(MRP.Space.MD)

	local title = card:Add("MRPSectionTitle")

	title:Dock(TOP)
	title:SetText(L.StaffOnline)
	title:SetTall(MRP.S(28))
	title:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))

	local list = card:Add("MRPScrollPanel")

	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XS)

	local staff = MRP_F4.StaffOnline()

	if #staff == 0 then
		local empty = list:Add("MRPEmptyState")

		empty:SetIcon("shield")
		empty:SetTitle(L.NoStaff)
		empty:SetDescription(L.NoStaffDesc)
		empty:SetTall(MRP.S(200))

		return
	end

	for _, entry in ipairs(staff) do
		self:AddStaffRow(list, entry.ply, entry.rank)
	end
end

function PANEL:AddStaffRow(list, ply, rank)
	local row = list:Add("MRPPanel")

	row:SetVariant("outline")
	row:SetRadius(MRP.Radius.MD)
	row:SetTall(MRP.S(60))
	row:SetPadding(MRP.Space.SM)

	local avatar = row:Add("MRPAvatar")

	avatar:Dock(LEFT)
	avatar:SetWide(MRP.S(60) - MRP.S(MRP.Space.SM) * 2)
	avatar:SetPlayer(ply, 64)
	avatar:FollowJob(ply)
	avatar:DockMargin(0, 0, MRP.S(MRP.Space.SM), 0)

	local info = row:Add("Panel")

	info:Dock(FILL)
	info.Paint = function(panel, w, h)
		if not IsValid(ply) then return end

		MRP.Draw.Text(MRP.Truncate(ply:Nick(), MRP.Font.SmallStrong, w),
			MRP.Font.SmallStrong, 0, h / 2 - MRP.S(2),
			MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

		MRP.Draw.Text(rank.name, MRP.Font.Micro, 0, h / 2 + MRP.S(2),
			MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
end

 
 
 

function PANEL:AddActions()
	local card = self.Body:Add("MRPPanel")

	card:Dock(FILL)
	card:SetVariant("elevated")
	card:SetPadding(MRP.Space.MD)

	local title = card:Add("MRPSectionTitle")

	title:Dock(TOP)
	title:SetText(L.QuickActions)
	title:SetTall(MRP.S(28))
	title:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))

	local list = card:Add("MRPScrollPanel")

	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.SM)

	local ply = LocalPlayer()
	local grids = {}

	for _, action in ipairs(CFG.Actions) do
		if not action.canSee or action.canSee(ply) then
			local category = action.category or ""

			if not grids[category] then
				local heading = list:Add("MRPLabel")

				heading:SetRole("Label")
				heading:SetUppercase(true)
				heading:SetLetterSpacing(1)
				heading:SetColor(MRP.Color.TextMuted)
				heading:SetText(category)
				heading:SetTall(MRP.S(22))

				local grid = list:Add("MRPGrid")

				grid:SetMinColumn(220)
				grid:SetGap(MRP.Space.XS)

				grids[category] = grid
			end

			local btn = grids[category]:Add("MRPButton")

			btn:SetVariant("secondary")
			btn:SetButtonSize("sm")
			btn:SetLabel(action.label)
			btn:SetIcon(action.icon)
			btn.DoClick = function() action.run(ply) end
		end
	end
end

vgui.Register("MRPF4Dashboard", PANEL, "Panel")

