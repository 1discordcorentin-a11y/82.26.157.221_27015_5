-- oink.industries
-- lua source: addons/mrp_inventory/lua/mrp_inventory/cl_bank.lua


























MRP_Inventory = MRP_Inventory or {}

 
MRP_Inventory.Vault = MRP_Inventory.Vault or {}
MRP_Inventory.VaultSlots = MRP_Inventory.VaultSlots or 0

local frame

 
 
 

 
local function move(uid, toBank)
	net.Start("mrp_inventory.BankMove")
		net.WriteUInt(uid, 32)
		net.WriteBool(toBank)
	net.SendToServer()
end

 
local function rebuild()
	if not IsValid(frame) then return end

	frame:SetSubtitle(("Coffre %d/%d, sac %d/%d")
		:format(#MRP_Inventory.Vault, MRP_Inventory.VaultSlots,
			#MRP_Inventory.Bag, MRP_Inventory.SlotCount))

	frame.Content:Clear()

	local tab = frame.Tabs:GetActiveTab()

	 
	 
	 
	if tab ~= "vault" and tab ~= "bag" and tab ~= "carried" then
		hook.Run("MRP.Inventory.BankTabBuild", tab, frame.Content, frame)

		return
	end

	if tab == "carried" then
		return MRP_Inventory.BuildCarriedList(frame.Content, {
			empty = "Vous ne portez aucune arme à déposer.",
			meta = "Déposer",
			pending = "Dépôt…",
			onClick = function(class)
				net.Start("mrp_inventory.BankStore")
					MRP.Net.WriteString(class, MRP_Inventory.Config.MaxClass)
				net.SendToServer()
			end,
		})
	end

	if tab == "bag" then
		if #MRP_Inventory.Bag == 0 then
			local empty = frame.Content:Add("MRPEmptyState")
			empty:Dock(TOP)
			empty:SetIcon("license")
			empty:SetTitle("Le sac est vide")
			empty:SetDescription("Rien de rangé sur vous. Une arme en main se dépose depuis l'onglet « Sur moi ».")

			return
		end

		return MRP_Inventory.BuildItemGrid(frame.Content, MRP_Inventory.Bag,
			MRP_Inventory.SlotCount, {
				label = "Déposer dans le coffre",
				icon = "arrowdown",
				onClick = function(item) move(item.uid, true) end,
			})
	end

	if #MRP_Inventory.Vault == 0 then
		local empty = frame.Content:Add("MRPEmptyState")
		empty:Dock(TOP)
		empty:SetIcon("bank")
		empty:SetTitle("Le coffre est vide")
		empty:SetDescription(("%d emplacements vous attendent. Déposez depuis l'onglet « Sac ».")
			:format(MRP_Inventory.VaultSlots))

		return
	end

	MRP_Inventory.BuildItemGrid(frame.Content, MRP_Inventory.Vault,
		MRP_Inventory.VaultSlots, {
			label = "Retirer vers le sac",
			icon = "arrowup",
			onClick = function(item) move(item.uid, false) end,
		})
end

 
 
 

 
 
function MRP_Inventory.RebuildBank()
	rebuild()
end

local function closeFrame()
	if IsValid(frame) then
		frame.m_silent = true

		frame:Close()
	end

	frame = nil
end

MRP_Inventory.CloseBankFrame = closeFrame

 
local function show(ent)
	if not IsValid(frame) then
		frame = vgui.Create("MRPFrame")
		frame:SetIcon("bank")
		frame:SetResponsiveSize(0.54, 0.68, 700, 500, 1120, 880)

		 
		 
		 
		frame:SetVeil(false)

		frame:Open()

		frame.OnClose = function(self)
			 
			 
			if not self.m_silent then
				net.Start("mrp_inventory.BankClose")
				net.SendToServer()
			end

			frame = nil
		end

		frame.Tabs = vgui.Create("MRPTabs", frame.Body)
		frame.Tabs:Dock(TOP)
		frame.Tabs:DockMargin(0, 0, 0, MRP.S(MRP.Space.MD))
		frame.Tabs:AddTab("vault", "Coffre", "bank")
		 
		 
		 
		 
		frame.Tabs:AddTab("bag", "Sac", "license")
		frame.Tabs:AddTab("carried", "Sur moi", "shield")

		 
		 
		 
		hook.Run("MRP.Inventory.BankTabs", frame.Tabs, frame)

		frame.Tabs.OnTabChanged = function() rebuild() end

		local footer = vgui.Create("MRPRow", frame.Body)
		footer:Dock(BOTTOM)
		footer:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
		footer:SetAlign("between")

		local hint = footer:Add("MRPLabel")
		hint:SetRole("Caption")
		hint:SetColor(MRP.Color.TextMuted)
		hint:SetText("Le coffre ne se fouille pas et ne tombe pas à la mort. " ..
			"S'éloigner ferme la fenêtre.")
		hint:SizeToContentsX()

		footer:SizeToChildren()

		frame.Content = vgui.Create("MRPScrollPanel", frame.Body)
		frame.Content:Dock(FILL)
		frame.Content:SetItemSpacing(MRP.Space.SM)

		MRP_Inventory.WatchCarried(frame, "carried", rebuild)
	end

	local title = IsValid(ent) and ent.GetBankTitle and ent:GetBankTitle() or ""

	frame:SetTitle(title ~= "" and title or "Banque")

	rebuild()
end

 
 
 

net.Receive("mrp_inventory.BankSync", function()
	local ent = net.ReadEntity()

	MRP_Inventory.VaultSlots = net.ReadUInt(8)

	local items = MRP.Net.ReadTable(48000)

	MRP_Inventory.Vault = istable(items) and items or {}

	show(ent)
end)

net.Receive("mrp_inventory.BankClose", function()
	closeFrame()
end)

 
 
 
 
hook.Add("MRP.Inventory.Synced", "MRP.Inventory.BankRefresh", function()
	if IsValid(frame) then rebuild() end
end)

