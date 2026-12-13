-- oink.industries
-- lua source: addons/mrp_weapons/lua/mrp_permaweapons/cl_owned.lua
















MRP_Perma = MRP_Perma or {}

local P = MRP_Perma

 
P.Mine = P.Mine or {}

 
P.MineInfo = P.MineInfo or {}

net.Receive("mrp_perma.Mine", function()
	local list = MRP.Net.ReadTable(60000)
	local mine, info = {}, {}

	for _, item in ipairs(istable(list) and list or {}) do
		if istable(item) and isstring(item.class) then
			local kit = {}

			for _, att in ipairs(istable(item.kit) and item.kit or {}) do
				if isstring(att) then kit[att] = true end
			end

			mine[item.class] = kit
			info[item.class] = { org = item.org == true, sleep = isstring(item.sleep) and item.sleep or nil }
		end
	end

	P.Mine = mine
	P.MineInfo = info

	hook.Run("MRP_Perma.MineChanged", mine)
end)

 
function P.OwnsClass(_ply, class)
	return P.Mine[class] ~= nil
end

 
function P.OwnsAtt(_ply, class, att)
	local kit = P.Mine[class]

	return kit ~= nil and kit[att] == true
end

 
 
 
function P.OrgSleepOf(class)
	local info = P.MineInfo[class]

	return info and info.org and info.sleep or nil
end

 
 
 

 
local seen = nil

net.Receive("mrp_perma.SearchOrg", function()
	local list = nil

	if net.ReadBool() then
		list = {}

		for i = 1, net.ReadUInt(4) do
			list[i] = { class = MRP.Net.ReadString(64), name = MRP.Net.ReadString(64) }
		end
	end

	seen = list

	if MRP_Inventory and MRP_Inventory.RebuildSearch then MRP_Inventory.RebuildSearch() end
end)

hook.Add("MRP.Inventory.SearchExtra", "mrp_permaweapons.Org", function(content, _target, canTake)
	if not seen or #seen == 0 then return end

	local rowH = MRP.S(MRP.Space.MD) * 2 + MRP.LineHeight("Label") + MRP.LineHeight("Body")

	for _, item in ipairs(seen) do
		local p = content:Add("MRPPanel")
		p:Dock(TOP)
		p:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
		p:SetVariant("outline")
		p:SetRadius(MRP.Radius.LG)
		p:SetPadding(MRP.Space.MD)
		p:SetTall(rowH)

		if canTake then
			local seize = p:Add("MRPButton")
			seize:Dock(RIGHT)
			seize:SetWide(MRP.S(160))
			seize:SetVariant("danger")
			seize:SetIcon("weapon")
			seize:SetLabel("Saisir")

			seize.DoClick = function()
				 
				 
				net.Start("mrp_perma.SearchSeize")
					MRP.Net.WriteString(item.class, 64)
				net.SendToServer()

				seize:SetEnabled(false)
			end
		end

		local title = p:Add("MRPLabel")
		title:Dock(TOP)
		title:SetRole("Label")
		title:SetColor(MRP.Color.TextMuted)
		title:SetText("Arme d'organisation, saisissable")

		local val = p:Add("MRPLabel")
		val:Dock(TOP)
		val:SetRole("Body")
		val:SetText(item.name)
	end
end)

