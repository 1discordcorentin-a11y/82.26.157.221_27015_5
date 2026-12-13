-- oink.industries
-- lua source: addons/mrp_inventory/lua/mrp_inventory/cl_container.lua
















MRP_Inventory = MRP_Inventory or {}

 
 
 

 
 
 
 
 
 
 
 
function MRP_Inventory.BuildItemGrid(parent, items, slots, action)
	local grid = parent:Add("MRPGrid")
	grid:Dock(TOP)
	grid:SetMinColumn(164)
	grid:SetGap(MRP.Space.SM)
	grid:SetRowHeight(184)

	for index = 1, math.max(slots or 0, #items) do
		local item = items[index]

		if item then
			local card = grid:Add("MRPInventoryCard")
			card:Setup(item)

			local act = action.resolve and action.resolve(item) or (not action.resolve and action)

			card:SetActions(act and {
				{
					label = act.label,
					icon = act.icon,
					variant = act.variant,
					onClick = function() act.onClick(item) end,
				},
			} or {})
		else
			grid:Add("MRPInventorySlot")
		end
	end

	return grid
end

 
 
 

 
 
 
 
 
 
 
 
function MRP_Inventory.BuildCarriedList(parent, opts)
	local carried, kept, service = MRP_Inventory.CarriedWeapons()

	if #carried == 0 then
		local empty = parent:Add("MRPEmptyState")
		empty:Dock(TOP)
		empty:SetIcon("shield")
		empty:SetTitle(service and "En service" or "Les mains vides")
		empty:SetDescription(service and "Vos armes ne passent pas par le sac pendant le service : vous n'avez que votre dotation."
			or opts.empty or "Vous ne portez aucune arme.")

		 
		if not service and MRP_Inventory.AddKeptRows then MRP_Inventory.AddKeptRows(parent, kept) end

		return
	end

	for _, entry in ipairs(carried) do
		local row = parent:Add("MRPListItem")
		row:Dock(TOP)
		row:SetLabel(entry.name)
		row:SetIcon("shield")

		if entry.pending then
			row:SetMeta(opts.pending)
			row:SetMetaColor(MRP.Color.Info)
			row:SetMuted(true)
		elseif entry.allowed then
			row:SetMeta(opts.meta)
			row:SetMetaColor(MRP.Color.Success)

			row.DoClick = function()
				opts.onClick(entry.class)

				 
				 
				 
				MRP_Inventory.MarkPending(entry.class)

				row:SetMeta(opts.pending)
				row:SetMetaColor(MRP.Color.Info)
				row:SetMuted(true)
				row.DoClick = nil
			end
		else
			row:SetMeta("Refusé")
			row:SetMetaColor(MRP.Color.Danger)
			row:SetMuted(true)
			row:MRPTooltip(entry.reason or "Cette arme ne se range pas.")
		end
	end

	if MRP_Inventory.AddKeptRows then MRP_Inventory.AddKeptRows(parent, kept) end
end

 
 
 

 
 
 
 
 
 
 
 
 
 
function MRP_Inventory.WatchCarried(frame, tabID, rebuild)
	frame.m_nextWatch = 0
	frame.m_signature = nil

	 
	 
	local baseThink = frame.Think

	frame.Think = function(self)
		baseThink(self)

		if self.m_nextWatch > CurTime() then return end

		self.m_nextWatch = CurTime() + 0.25

		if self.Tabs:GetActiveTab() ~= tabID then return end

		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		local classes = {}

		for _, wep in ipairs(ply:GetWeapons()) do
			if IsValid(wep) then classes[#classes + 1] = wep:GetClass() end
		end

		table.sort(classes)

		local signature = table.concat(classes, ",")
		local changed = signature ~= self.m_signature

		self.m_signature = signature

		if MRP_Inventory.SweepPending(ply) then changed = true end

		if changed then rebuild() end
	end
end

