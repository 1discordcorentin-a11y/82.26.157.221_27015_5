-- oink.industries
-- lua source: addons/mrp_medic/lua/mrp_medic/cl_npc.lua












local M = MRP_Medic

 
local CARE_HP, CARE_ARMOR = 1, 2

local function ask(what)
	net.Start(M.Net.NPC)
	net.WriteUInt(what, 2)
	net.SendToServer()
end

local function priced(label, price)
	return price > 0 and ("%s - %s"):format(label, MRP.Money(price)) or (label .. " - gratuit")
end

net.Receive(M.Net.NPC, function()
	local price = net.ReadUInt(32)
	local hp = net.ReadUInt(16)
	local max = net.ReadUInt(16)

	local armor, armorPrice = 0, 0

	if net.ReadBool() then
		armor = net.ReadUInt(16)
		armorPrice = net.ReadUInt(32)
	end

	 
	 
	local shown = max > 0 and math.min(100, math.ceil(hp / max * 100)) or 100
	local missing = math.max(0, 100 - shown)

	if armor <= 0 then
		local message = ("Il vous manque %d PV. Le soigneur vous remet sur pied"):format(missing)
		message = message .. (price > 0 and (" pour %s."):format(MRP.Money(price)) or ", gratuitement.")

		MRP.Confirm("Soins", message, function() ask(CARE_HP) end, {
			confirmLabel = price > 0 and ("Se faire soigner - %s"):format(MRP.Money(price)) or "Se faire soigner",
			cancelLabel = "Non merci",
		})

		return
	end

	 
	local choices = {}
	local subtitle

	if missing > 0 then
		subtitle = ("%d PV et %d points de gilet à remettre"):format(missing, armor)

		choices[#choices + 1] = { label = priced("Vie et gilet", price + armorPrice), icon = "medkit", data = CARE_HP + CARE_ARMOR }
		choices[#choices + 1] = { label = priced("Vie seule", price), icon = "medkit", data = CARE_HP }
	else
		subtitle = ("%d points de gilet à remettre"):format(armor)
	end

	choices[#choices + 1] = { label = priced("Remplir le gilet", armorPrice), icon = "shield", data = CARE_ARMOR }

	MRP.Choose("Soins", choices, function(_, _, what) ask(what) end, {
		subtitle = subtitle,
		cancelLabel = "Non merci",
	})
end)

