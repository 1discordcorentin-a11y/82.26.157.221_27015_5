-- oink.industries
-- lua source: addons/vip_appartements/lua/aptinst/cl_hifi.lua






if not MRP_Radio then return end

MRP_Radio.AddSource("vip_appartements", function(out)
	local shell = AptInst.CurrentShell and AptInst.CurrentShell()
	if not shell or AptInst.Loading then return end
	local id = shell:GetNW2String("AptRadio", "")
	if id ~= "" then out[#out + 1] = { key = "apt", station = id, inside = true } end
end)

local function current()
	local shell = AptInst.CurrentShell and AptInst.CurrentShell()
	return shell and shell:GetNW2String("AptRadio", "") or ""
end

net.Receive("AptInst.Hifi", function()
	local canControl = net.ReadBool()
	local owner = MRP.Net.ReadString(64) or ""
	MRP_Radio.OpenPicker({
		title = "Chaîne hi-fi", icon = "music",
		subtitle = owner ~= "" and ("Chez " .. owner) or "Dans l'appartement",
		canControl = canControl,
		readOnly = "Seuls le propriétaire et ses accès permanents changent la radio. Votre volume, lui, est à vous.",
		current = current,
		onPick = function(id) AptInst.Send("radio_set", { id = id }) end,
		valid = function() return AptInst.CurrentShell and AptInst.CurrentShell() ~= nil end,
	})
end)

