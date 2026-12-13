-- oink.industries
-- lua source: addons/vip_appartements/lua/aptinst/cl_armory.lua










local UI = AptInst.UI
local send = AptInst.Send

local frame

local function label(name)
	name = tostring(name or "?")
	if name:sub(1, 1) == "#" and language then name = language.GetPhrase(name:sub(2)) end
	return name
end

local function section(column, text)
	local t = column:Add("MRPSectionTitle")
	t:SetText(text)
	return t
end

local function build(data)
	local first = not IsValid(frame)
	if first then
		frame = vgui.Create("MRPFrame")
		frame:SetIcon("weapon")
		frame:SetTitle("Armurerie")
		frame:SetResponsiveSize(0.36, 0.64, 520, 460, 760, 800)
	end
	frame:SetSubtitle("Vos armes permanentes : lesquelles vous portez")

	if IsValid(frame.AptBody) then frame.AptBody:Remove() end
	local body = vgui.Create("Panel", frame.Body)
	body:Dock(FILL)
	frame.AptBody = body

	local column = UI.scroller(body)

	if #data.carried + #data.rack == 0 then
		UI.empty(column, "weapon", "Aucune arme permanente",
			"Les armes permanentes se rangent ici : vous choisissez lesquelles vous portez, les autres vous attendent.")
		return first and frame:Open()
	end

	local full = data.cap > 0 and #data.carried >= data.cap

	 
	section(column, data.cap > 0 and ("Sur vous (%d sur %d)"):format(#data.carried, data.cap) or "Sur vous")
	UI.hint(column, "Le choix s'applique à votre sortie de l'appartement.")
	if #data.carried == 0 then
		UI.empty(column, "weapon", "Rien sur vous", "Prenez une arme au râtelier.")
	end
	for _, w in ipairs(data.carried) do
		UI.actionRow(column, {
			icon = "weapon", iconColor = MRP.Color.Success, title = label(w.name), subtitle = "Portée",
			subtitleColor = MRP.Color.Success,
			button = "Ranger", buttonIcon = "arrowdown", variant = "secondary",
			onClick = function() send("perma_store", { class = w.class }) end,
		})
	end

	 
	section(column, "Au râtelier")
	if #data.rack == 0 then
		UI.empty(column, "lock", "Râtelier vide", "Les armes que vous rangez ici vous attendent, dans tous vos appartements.")
	end
	for _, w in ipairs(data.rack) do
		local _, btn = UI.actionRow(column, {
			icon = "weapon", iconColor = MRP.Color.TextMuted, title = label(w.name),
			subtitle = w.over and "Au-delà de la limite" or "Rangée",
			button = "Prendre", buttonIcon = "arrowup", variant = "primary",
			onClick = function() send("perma_take", { class = w.class }) end,
		})
		if IsValid(btn) and full then btn:SetEnabled(false) end
	end
	if full and #data.rack > 0 then
		UI.hint(column, ("Vous portez déjà %d armes permanentes : rangez-en une pour en prendre une autre."):format(data.cap), MRP.Color.TextSoft)
	end

	if first then frame:Open() end
end

net.Receive("AptInst.Armory", function()
	local data = MRP.Net.ReadTable()
	if not istable(data) then return end
	data.carried = data.carried or {}
	data.rack = data.rack or {}
	data.cap = tonumber(data.cap) or 0
	build(data)
end)

 
hook.Add("AptInst.ShellChanged", "AptInst.Armory", function()
	if IsValid(frame) then frame:Close() end
end)

 

