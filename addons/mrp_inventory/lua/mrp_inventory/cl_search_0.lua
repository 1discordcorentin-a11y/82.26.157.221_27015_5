-- oink.industries
-- lua source: addons/mrp_inventory/lua/mrp_inventory/cl_search.lua











MRP_Inventory = MRP_Inventory or {}

local frame
local channel

 
 
 

net.Receive("mrp_inventory.SearchProgress", function()
	local duration = math.Clamp(net.ReadFloat(), 0, 30)

	channel = { start = SysTime(), finish = SysTime() + duration }
end)






local function paintChannelSticker(x, y, w, frac, age)
	local St = MRP.Sticker
	local d = MRP.SH(30)
	local gap = MRP.SH(10)
	local bx, bw = x + (d + gap) / 2, w - (d + gap) / 2
	local cx, cy = bx - gap - d / 2, y - MRP.SH(8)

	local pushed = St.Push(cx, cy, 1 + 0.4 * St.Bounce(age, 0.35))

	St.Icon("search", cx, cy, d, MRP.Color.Primary)

	St.Pop(pushed)

	St.Text("Fouille en cours…", MRP.Font.HudStrong, bx, y - MRP.SH(6), MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	St.Bar(bx, y, bw, MRP.SH(10), frac, MRP.Color.OverlayText)
end

hook.Add("HUDPaint", "MRP.Inventory.SearchChannel", function()
	 
	if MRP.Overlay and MRP.Overlay.Active() then return end

	if not channel then return end

	local now = SysTime()

	if now >= channel.finish then
		channel = nil

		return
	end

	local frac = math.Clamp((now - channel.start) / math.max(0.01, channel.finish - channel.start), 0, 1)

	local w, h = MRP.SH(208), MRP.SH(7)
	local x, y = ScrW() / 2 - w / 2, ScrH() * 0.62
	local radius = h / 2

	 
	if MRP.Sticker and MRP.Draw.Screen then
		MRP.Draw.Screen(paintChannelSticker, x, y, w, frac, now - channel.start)
		return
	end

	 
	 
	 
	MRP.Draw.RoundedBox(x, y, w, h, radius, MRP.Color.OverlayTrack)

	if frac > 0 then
		MRP.Draw.RoundedBox(x, y, math.max(h, w * frac), h, radius, MRP.Color.OverlayText)
	end

	draw.SimpleText("Fouille en cours…", MRP.Font.HudStrong, ScrW() / 2,
		y - MRP.SH(7), MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end)

 
 
 

local function closeFrame()
	if IsValid(frame) then
		frame.m_silent = true

		frame:Close()
	end

	frame = nil
end

 
 
 
 
local dernier = nil

 
local function show(target, canTake, items)
	channel = nil

	dernier = { target, canTake, items }

	if not IsValid(frame) then
		frame = vgui.Create("MRPFrame")
		frame:SetIcon("search")
		frame:SetResponsiveSize(0.48, 0.6, 640, 440, 1000, 800)
		frame:Open()

		frame.OnClose = function(self)
			 
			 
			 
			if not self.m_silent then
				net.Start("mrp_inventory.SearchClose")
				net.SendToServer()
			end

			frame = nil
		end

		frame.Content = vgui.Create("MRPScrollPanel", frame.Body)
		frame.Content:Dock(FILL)
		frame.Content:SetItemSpacing(MRP.Space.SM)
	end

	frame:SetTitle("Fouille de " .. (IsValid(target) and target:Nick() or "…"))
	frame:SetSubtitle(canTake and ("%d objet(s) : cliquez pour prendre"):format(#items)
		or ("%d objet(s), consultation seule"):format(#items))

	frame.Content:Clear()

	 
	 
	 
	hook.Run("MRP.Inventory.SearchExtra", frame.Content, target, canTake)

	if #items == 0 then
		local empty = frame.Content:Add("MRPEmptyState")
		empty:Dock(TOP)
		empty:SetIcon("search")
		empty:SetTitle("Rien sur elle")
		empty:SetDescription("Cette personne ne transporte aucun objet.")

		return
	end

	local grid = frame.Content:Add("MRPGrid")
	grid:Dock(TOP)
	grid:SetMinColumn(164)
	grid:SetGap(MRP.Space.SM)
	grid:SetRowHeight(184)

	for _, item in ipairs(items) do
		local card = grid:Add("MRPInventoryCard")
		card:Setup(item)

		if canTake then
			card:SetActions({
				{ label = "Prendre", icon = "plus", onClick = function()
					net.Start("mrp_inventory.SearchTake")
						net.WriteUInt(item.uid, 32)
					net.SendToServer()
				end },
			})
		else
			 
			 
			card:MRPTooltip("Consultation seule : vous ne pouvez rien prendre.")
		end
	end
end

net.Receive("mrp_inventory.SearchSync", function()
	local target = net.ReadEntity()
	local canTake = net.ReadBool()
	local items = MRP.Net.ReadTable(48000)

	show(target, canTake, istable(items) and items or {})
end)

net.Receive("mrp_inventory.SearchClose", function()
	closeFrame()
end)

 
 
 

 
 
 
 
 
 
 
 
 
 
 
function MRP_Inventory.RebuildSearch()
	if not IsValid(frame) or not dernier then return end

	show(dernier[1], dernier[2], dernier[3])
end

 
 
 
 
 
 
 
 
 
 

do
MRP_Inventory.Staff = MRP_Inventory.Staff or {}

local S = MRP_Inventory.Staff

local ACT_ITEM, ACT_WEAPON, ACT_CLEAR = 1, 2, 3

local staffFrame

 
 
 

 
function S.OpenAimed()
	net.Start("mrp_inventory.StaffOpen")
		net.WriteBool(false)
	net.SendToServer()
end

 
function S.OpenChoose()
	local players = {}

	for _, p in ipairs(player.GetAll()) do
		if p ~= LocalPlayer() then players[#players + 1] = p end
	end

	if #players == 0 then return MRP.Notify("Aucun autre joueur connecté.", "info") end

	table.sort(players, function(a, b) return string.lower(MRP.NomStaff(a)) < string.lower(MRP.NomStaff(b)) end)

	local choices = {}
	for i, p in ipairs(players) do choices[i] = { label = MRP.NomStaff(p), icon = "user" } end

	MRP.Choose("Fouiller qui ?", choices, function(index)
		local target = players[index]
		if not IsValid(target) then return end

		net.Start("mrp_inventory.StaffOpen")
			net.WriteBool(true)
			net.WriteEntity(target)
		net.SendToServer()
	end)
end

local function act(kind, write)
	net.Start("mrp_inventory.StaffAct")
		net.WriteUInt(kind, 2)
		if write then write() end
	net.SendToServer()
end

 
 
 

local function closeStaffFrame()
	if IsValid(staffFrame) then
		staffFrame.m_silent = true
		staffFrame:Close()
	end

	staffFrame = nil
end

local function show(target, slots, items, held)
	if not IsValid(staffFrame) then
		staffFrame = vgui.Create("MRPFrame")
		staffFrame:SetIcon("search")
		staffFrame:SetResponsiveSize(0.5, 0.66, 680, 480, 1040, 860)
		staffFrame:Open()

		staffFrame.OnClose = function(self)
			if not self.m_silent then
				net.Start("mrp_inventory.StaffClose")
				net.SendToServer()
			end

			staffFrame = nil
		end

		staffFrame.Content = vgui.Create("MRPScrollPanel", staffFrame.Body)
		staffFrame.Content:Dock(FILL)
		staffFrame.Content:SetItemSpacing(MRP.Space.SM)
	end

	local nom = IsValid(target) and MRP.NomStaff(target) or "…"

	staffFrame:SetTitle("Fouille (équipe) : " .. nom)
	staffFrame:SetSubtitle(("%d arme(s) en main, %d/%d emplacement(s) du sac"):format(#held, #items, slots))

	local content = staffFrame.Content
	content:Clear()

	 
	local t1 = content:Add("MRPSectionTitle")
	t1:Dock(TOP)
	t1:SetText("En main")

	if #held == 0 then
		local row = content:Add("MRPListItem")
		row:Dock(TOP)
		row:SetLabel("Aucune arme qui se retire")
		row:SetIcon("shield")
		row:SetMuted(true)
	end

	for _, w in ipairs(held) do
		local row = content:Add("MRPListItem")
		row:Dock(TOP)
		row:SetLabel(language.GetPhrase(w.name))
		row:SetIcon("shield")
		row:SetMeta("Retirer")
		row:SetMetaColor(MRP.Color.Danger)
		row:MRPTooltip(w.class)

		row.DoClick = function()
			act(ACT_WEAPON, function() MRP.Net.WriteString(w.class, 64) end)

			row:SetMeta("…")
			row:SetMuted(true)
			row.DoClick = nil
		end
	end

	 
	local t2 = content:Add("MRPSectionTitle")
	t2:Dock(TOP)
	t2:SetText("Sac")

	if #items == 0 then
		local empty = content:Add("MRPEmptyState")
		empty:Dock(TOP)
		empty:SetIcon("search")
		empty:SetTitle("Sac vide")
		empty:SetDescription("Cette personne ne transporte aucun objet.")

		return
	end

	local clear = content:Add("MRPButton")
	clear:Dock(TOP)
	clear:SetVariant("danger")
	clear:SetIcon("trash")
	clear:SetLabel("Vider tout le sac")
	clear.DoClick = function()
		MRP.Confirm("Vider le sac de " .. nom .. " ?",
			"Les " .. #items .. " objet(s) sont détruits, sans retour possible. Son coffre de banque n'est pas touché.",
			function() act(ACT_CLEAR) end,
			{ confirmLabel = "Vider", variant = "danger" })
	end

	local grid = content:Add("MRPGrid")
	grid:Dock(TOP)
	grid:SetMinColumn(164)
	grid:SetGap(MRP.Space.SM)
	grid:SetRowHeight(184)

	for _, item in ipairs(items) do
		local card = grid:Add("MRPInventoryCard")
		card:Setup(item)
		card:SetActions({
			{ label = "Retirer (détruit)", icon = "trash", variant = "danger", onClick = function()
				act(ACT_ITEM, function() net.WriteUInt(item.uid, 32) end)
			end },
		})
	end
end

net.Receive("mrp_inventory.StaffSync", function()
	local target = net.ReadEntity()
	local slots = net.ReadUInt(8)
	local items = MRP.Net.ReadTable(48000)
	local held = MRP.Net.ReadTable(8000)

	show(target, slots, istable(items) and items or {}, istable(held) and held or {})
end)

net.Receive("mrp_inventory.StaffClose", function()
	closeStaffFrame()
end)
end

