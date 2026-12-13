-- oink.industries
-- lua source: addons/mrp_concession/lua/mrp_concession/cl_gift.lua















MRP_Concession = MRP_Concession or {}

local C = MRP_Concession

 
C.MyGifts = C.MyGifts or {}

net.Receive("mrp_concession.MyGifts", function()
	local set = {}

	for _ = 1, net.ReadUInt(8) do set[net.ReadUInt(32)] = true end

	C.MyGifts = set
end)

local function send(op, data)
	net.Start("mrp_concession.Gift")
		MRP.Net.WriteString(op, 16)
		MRP.Net.WriteTable(data or {})
	net.SendToServer()
end

 
function C.GiftOpen() send("ask") end

 
function C.GiftTakeOpen() send("list") end

 
 
 







local function pickVehicle(title, vehicles, onPick)
	local frame = vgui.Create("MRPFrame")
	frame:SetTitle(title)
	frame:SetSubtitle("Tous les véhicules Glide du serveur, en vente ou non.")
	frame:SetBodyPadding(MRP.Space.LG)
	frame:SetDraggable(false)
	frame:SetSize(MRP.S(480), MRP.S(200))

	local search = vgui.Create("MRPSearch", frame.Body)
	search:Dock(TOP)
	search:SetPlaceholder("Rechercher un véhicule...")
	search:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))

	local itemH = MRP.S(38)
	local gap = MRP.S(MRP.Space.XS)
	local rows = math.Clamp(#vehicles, 1, 8)

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(TOP)
	list:SetItemSpacing(MRP.Space.XS)
	list:SetTall(rows * itemH + (rows - 1) * gap)

	local buttons = {}

	for _, v in ipairs(vehicles) do
		local btn = list:Add("MRPButton")
		btn:SetVariant("secondary")
		btn:SetLabel(("%s (%s%s)"):format(v.name, v.cat, v.sold and ", en vente" or ""))
		btn:SetTall(itemH)
		btn.DoClick = function()
			frame:Close()
			onPick(v)
		end

		buttons[#buttons + 1] = { panel = btn, text = string.lower(v.name .. " " .. v.class .. " " .. v.cat) }
	end

	 
	search.OnSearch = function(_, text)
		text = string.lower(string.Trim(text or ""))

		for _, b in ipairs(buttons) do
			b.panel:SetVisible(text == "" or string.find(b.text, text, 1, true) ~= nil)
		end

		list:GetCanvas():InvalidateLayout(true)
		list:InvalidateLayout(true)
	end

	local bar = vgui.Create("Panel", frame.Body)
	bar:Dock(BOTTOM)
	bar:SetTall(MRP.S(34))
	bar:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	bar.Paint = function() end

	local cancel = vgui.Create("MRPButton", bar)
	cancel:Dock(RIGHT)
	cancel:SetVariant("ghost")
	cancel:SetButtonSize("sm")
	cancel:SetLabel("Annuler")
	cancel:SizeToLabel(MRP.Space.MD)
	cancel.DoClick = function() frame:Close() end

	frame:InvalidateLayout(true)
	frame.Body:InvalidateLayout(true)

	local tall = 0

	for _, child in ipairs(frame.Body:GetChildren()) do
		if child:IsVisible() then
			local _, top, _, bottom = child:GetDockMargin()
			tall = tall + child:GetTall() + (top or 0) + (bottom or 0)
		end
	end

	frame:SetTall(math.min(frame:HeaderHeight() + frame:BodyPadding() * 2 + tall, ScrH() * 0.9))
	frame:Open()

	search:RequestFocus()
end

 
 
 

 
local function choosePaint(v, onPick)
	local choices = {}

	for i, p in ipairs(C.Paints) do choices[i] = { label = p.name } end

	choices[#choices + 1] = { label = "Teinte libre (code hexadécimal)", icon = "edit" }

	MRP.Choose(("Couleur de %s"):format(v.name), choices, function(i)
		if C.Paints[i] then return onPick(C.Paints[i].index, C.Paints[i].name) end

		MRP.Prompt("Teinte libre", "Code hexadécimal de la couleur, par exemple #1A1A1E.", function(text)
			local hex = string.match(string.Trim(tostring(text or "")), "^#?(%x%x%x%x%x%x)$")

			if not hex then
				return MRP.Notify("Code invalide : six chiffres hexadécimaux, par exemple #1A1A1E.", "warning")
			end

			onPick(C.CustomPaint(tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)),
				"teinte libre #" .. string.upper(hex))
		end, { placeholder = "#1A1A1E" })
	end, { subtitle = "« Origine » : le véhicule tel que son auteur l'a peint." })
end

 
local function chooseSkin(v, onPick)
	local model = scripted_ents.GetMember(v.class, "ChassisModel")
	local n = (isstring(model) and isfunction(NumModelSkins)) and (tonumber(NumModelSkins(model)) or 1) or 1

	if n < 2 then return onPick(-1, nil) end

	local choices = {}
	for k = 1, n do choices[k] = { label = ("Livrée %d"):format(k) } end

	MRP.Choose(("Livrée de %s"):format(v.name), choices, function(i)
		onPick(i - 1, ("livrée %d"):format(i))
	end, { subtitle = "Le modèle en a plusieurs. Le joueur pourra en changer à l'atelier de tuning." })
end

local function giveFlow(data)
	local players = istable(data.players) and data.players or {}
	local vehicles = istable(data.vehicles) and data.vehicles or {}

	if #players == 0 then return MRP.Notify("Aucun joueur connecté.", "warning") end
	if #vehicles == 0 then return MRP.Notify("Aucun véhicule Glide sur le serveur.", "warning") end

	table.sort(players, function(a, b) return string.lower(tostring(a.name)) < string.lower(tostring(b.name)) end)

	local choices = {}

	for i, p in ipairs(players) do
		choices[i] = { label = p.ready and tostring(p.name) or (tostring(p.name) .. ", sans personnage"), icon = "user" }
	end

	MRP.Choose("Offrir un véhicule : à qui ?", choices, function(i)
		local p = players[i]
		if not p then return end

		pickVehicle(("Offrir un véhicule à %s"):format(p.name), vehicles, function(v)
			choosePaint(v, function(paint, paintName)
				chooseSkin(v, function(skin, skinName)
					MRP.Confirm(("Offrir %s ?"):format(v.name),
						("Le véhicule entre dans le garage du personnage que joue %s, en %s%s, sans rien payer. "
							.. "Il n'est mis en vente nulle part : lui seul le sort du garage."):format(p.name, paintName,
							skinName and (", " .. skinName) or ""),
						function() send("give", { sid = p.sid, class = v.class, paint = paint, skin = skin }) end,
						{ confirmLabel = "Offrir", variant = "primary" })
				end)
			end)
		end)
	end, { subtitle = "Le véhicule va au personnage qu'il joue en ce moment." })
end

 
 
 

local function takeFlow(data)
	local gifts = istable(data.gifts) and data.gifts or {}

	if #gifts == 0 then return MRP.Notify("Aucun véhicule offert dans les garages.", "info") end

	local choices = {}

	for i, g in ipairs(gifts) do
		choices[i] = {
			label = ("%s, à %s%s, le %s"):format(g.name, g.to, g.online and "" or " (absent)", os.date("%d/%m/%Y", g.at or 0)),
			icon = "key",
		}
	end

	MRP.Choose("Retirer un véhicule offert", choices, function(i)
		local g = gifts[i]
		if not g then return end

		MRP.Confirm(("Retirer %s ?"):format(g.name),
			("Il quitte le garage de %s (offert le %s par %s). S'il est dehors, il disparaît ; les pièces de tuning "
				.. "montées partent avec lui."):format(g.to, os.date("%d/%m/%Y", g.at or 0), g.by or "l'équipe"),
			function() send("take", { id = g.id }) end,
			{ confirmLabel = "Retirer", variant = "danger" })
	end)
end

net.Receive("mrp_concession.GiftData", function()
	local kind = MRP.Net.ReadString(16)
	local data = MRP.Net.ReadTable(65536)

	if not istable(data) then return end

	if kind == "give" then giveFlow(data) elseif kind == "take" then takeFlow(data) end
end)

