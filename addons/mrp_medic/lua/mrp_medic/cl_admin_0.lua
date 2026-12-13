-- oink.industries
-- lua source: addons/mrp_medic/lua/mrp_medic/cl_admin.lua








local M = MRP_Medic
local NET = M.Net.Admin

 
 
 

function M.AdminSend(action, id, refresh)
	net.Start(NET)
	MRP.Net.WriteString(action, 16)

	if id then
		net.WriteUInt(id, 16)
		net.WriteBool(refresh == true)
	end

	net.SendToServer()
end

function M.AdminSpawnClear()
	MRP.Confirm("Retirer tous les points de réveil ?",
		"Ceux de cette carte. On se réveillera au point DarkRP habituel.", function()
		M.AdminSend("spawn_clear")
	end, { confirmLabel = "Tout retirer", variant = "danger" })
end

function M.AdminBedRemove()
	MRP.Confirm("Retirer le lit visé ?", "Il disparaît de la carte et de la base.", function()
		M.AdminSend("bed_remove")
	end, { confirmLabel = "Retirer", variant = "danger" })
end

 
local function downedPlayers()
	local list = {}

	for _, p in player.Iterator() do
		if M.IsDown(p) then list[#list + 1] = p end
	end

	return list
end

function M.AdminRevive()
	local choices = {}

	for _, p in ipairs(downedPlayers()) do
		choices[#choices + 1] = { label = MRP.NomStaff(p), data = p:EntIndex(), icon = "user" }
	end

	if #choices == 0 then
		return MRP.Notify("Personne n'est à terre.", "info", 4)
	end

	MRP.Choose("Relever un joueur", choices, function(_, _, id)
		M.AdminSend("revive", id, false)
	end, { subtitle = "Il se relève avec toute sa vie, sans facture." })
end

function M.AdminMission()
	local choices = { { label = "Au hasard", data = "auto", icon = "refresh" } }

	for _, id in ipairs(M.MissionGenreOrder) do
		local g = M.MissionGenres[id]
		choices[#choices + 1] = { label = g.label, data = id, icon = g.icon }
	end

	MRP.Choose("Lancer une mission", choices, function(_, _, genre)
		net.Start(NET)
		MRP.Net.WriteString("mission", 16)
		MRP.Net.WriteString(genre, 16)
		net.SendToServer()
	end, { subtitle = "Tout de suite, sans attendre le calme, sur un lieu d'intervention posé." })
end

 
 
 

local PAUSE = {
	stable = "stabilisé",
	transport = "en transport",
	bed = "au lit",
}

local listFrame

local function section(parent, text)
	local title = parent:Add("MRPSectionTitle")
	title:Dock(TOP)
	title:SetText(text)

	return title
end

local function empty(parent, icon, title, text)
	local slot = parent:Add("MRPPlaceholder")
	slot:Dock(TOP)
	slot:SetIcon(icon)
	slot:SetTitle(title)
	slot:SetText(text)
end

local function meters(units)
	return ("%d m"):format(math.Round((tonumber(units) or 0) * 0.019))
end

local function openList(data)
	if IsValid(listFrame) then listFrame:Remove() end

	listFrame = vgui.Create("MRPFrame")
	listFrame:SetTitle("Hôpital de cette carte")
	listFrame:SetSubtitle(("%s - médecins en service : %d"):format(game.GetMap(), tonumber(data.medics) or 0))
	listFrame:SetResponsiveSize(0.3, 0.6, 460, 420, 640, 820)
	listFrame:Open()

	local scroll = vgui.Create("MRPScrollPanel", listFrame.Body)
	scroll:Dock(FILL)
	scroll:SetItemSpacing(MRP.Space.XS)

	 
	local spawns = istable(data.spawns) and data.spawns or {}
	section(scroll, ("Points de réveil (%d)"):format(#spawns))

	if #spawns == 0 then empty(scroll, "pin", "Aucun point de réveil", "Les blessés se relèvent au point d'apparition habituel") end

	for i, s in ipairs(spawns) do
		local item = scroll:Add("MRPListItem")
		item:Dock(TOP)
		item:SetLabel(("Point de réveil %d"):format(i))
		item:SetIcon("pin")
		item:SetMeta(meters(s.dist))
		item.DoClick = function()
			MRP.Confirm(("Retirer le point de réveil %d ?"):format(i), "Il est à " .. meters(s.dist) .. " de vous.", function()
				M.AdminSend("spawn_del", i, true)
			end, { confirmLabel = "Retirer", variant = "danger" })
		end
	end

	 
	local beds = istable(data.beds) and data.beds or {}
	section(scroll, ("Lits (%d)"):format(#beds))

	if #beds == 0 then empty(scroll, "medkit", "Aucun lit posé", "Les lits posés sur cette carte s'afficheront ici") end

	for i, b in ipairs(beds) do
		local item = scroll:Add("MRPListItem")
		item:Dock(TOP)
		item:SetLabel(("Lit %d"):format(i))
		item:SetIcon("medkit")
		item:SetMeta(meters(b.dist))
		item.DoClick = function()
			MRP.Confirm(("Retirer le lit %d ?"):format(i), "Il est à " .. meters(b.dist) .. " de vous.", function()
				M.AdminSend("bed_del", tonumber(b.id) or 0, true)
			end, { confirmLabel = "Retirer", variant = "danger" })
		end
	end

	 
	local downed = istable(data.downed) and data.downed or {}
	section(scroll, ("À terre (%d)"):format(#downed))

	if #downed == 0 then empty(scroll, "heart", "Personne à terre", "Les blessés en attente de soins s'afficheront ici") end

	for _, d in ipairs(downed) do
		local name = tostring(d.name or "?")
		local state = PAUSE[d.pause] or ("%d s"):format(tonumber(d.left) or 0)

		local item = scroll:Add("MRPListItem")
		item:Dock(TOP)
		item:SetLabel(name .. (d.grave and ", blessure grave" or ""))
		item:SetIcon("heart")
		item:SetMeta(state)
		item:SetMetaColor(d.grave and MRP.Color.Danger or MRP.Color.Warning)
		item.DoClick = function()
			MRP.Confirm("Relever " .. name .. " ?", "Avec toute sa vie, sans facture ni prime.", function()
				M.AdminSend("revive", tonumber(d.id) or 0, true)
			end, { confirmLabel = "Relever" })
		end
	end
end

net.Receive(NET, function()
	local data = MRP.Net.ReadTable(32000)
	if istable(data) then openList(data) end
end)

function M.AdminList()
	M.AdminSend("list")
end

