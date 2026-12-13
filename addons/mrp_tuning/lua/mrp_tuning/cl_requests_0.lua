-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_requests.lua















MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

local S = function(v) return MRP.S(v) end

T.ClientRequests = T.ClientRequests or {}
T.MyPass = T.MyPass or nil

 
 
 

local function openRequest()
	net.Start("mrp_tuning.RequestOpen")
	net.SendToServer()
end

net.Receive("mrp_tuning.PassOffer", function()
	local mech = net.ReadString()
	local car = net.ReadString()
	local life = net.ReadUInt(16)

	T.MyPass = { mech = mech, car = car, expires = CurTime() + life }

	MRP.Confirm("L'atelier vous est ouvert",
		("%s vous laisse préparer votre demande pour %s, sans lui : choisissez vos pièces et votre carrosserie, puis envoyez-la. "
			.. "Rien n'est payé ni monté : il vous enverra le devis. Vous avez 30 minutes (touche %s, « Ma demande au garage »).")
			:format(mech, car, MRP.Keys.Bind("+menu_context")),
		openRequest, { confirmLabel = "Ouvrir l'atelier", cancelLabel = "Plus tard" })
end)

local function registerTile()
	if not MRP_Context or not MRP_Context.Provide then return end

	MRP_Context.Provide("mrp_tuning.request", {
		label = "Ma demande au garage",
		icon = "tool",
		order = 12,
		canSee = function()
			local p = T.MyPass

			return p ~= nil and p.expires > CurTime()
		end,
		run = openRequest,
	})
end

registerTile()
hook.Add("InitPostEntity", "mrp_tuning.RequestTile", registerTile)

 
 
 

net.Receive("mrp_tuning.Requests", function()
	local list = MRP.Net.ReadTable()

	T.ClientRequests = istable(list) and list or {}
	hook.Run("MRP_Tuning.Requests")

	 
	if IsValid(T.RequestDetailUI) then
		local id = T.RequestDetailUI.m_requestID
		local alive = false

		for _, r in ipairs(T.ClientRequests) do
			if r.id == id then alive = true break end
		end

		if not alive then T.RequestDetailUI:Remove() end
	end
end)

local nextAsk = 0

 
function T.AskRequests()
	if RealTime() < nextAsk then return end
	nextAsk = RealTime() + 1

	net.Start("mrp_tuning.RequestsAsk")
	net.SendToServer()
end

 
function T.RequestDetail(r)
	if not istable(r) then return end
	if IsValid(T.RequestDetailUI) then T.RequestDetailUI:Remove() end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Demande de " .. tostring(r.client or "client"))
	frame:SetSubtitle(tostring(r.car or "Voiture") .. " : prix des pièces indicatifs, votre main-d'œuvre en plus")
	frame:SetBodyPadding(MRP.Space.LG)
	frame:SetSize(S(600), S(560))
	frame:Center()
	frame:MakePopup()
	frame.m_requestID = r.id
	T.RequestDetailUI = frame

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XXS)

	for _, l in ipairs(r.lines or {}) do
		local item = list:Add("MRPListItem")
		item:SetLabel(tostring(l.name or "?") .. " - " .. tostring(l.option or ""))
		item:SetIcon(l.kind == "paint" and "palette" or (T.SlotIcon and T.SlotIcon(l.slot) or "tool"))
		item:SetMeta(T.Money(tonumber(l.price) or 0))
		item:SetCursor("arrow")
	end

	local help = vgui.Create("MRPLabel", frame.Body)
	help:Dock(BOTTOM)
	help:DockMargin(0, S(MRP.Space.SM), 0, 0)
	help:SetRole("Small")
	help:SetColor(MRP.Color.TextSoft)
	help:SetWrap(true)
	help:SetAutoHeight(true)
	help:SetText("Pour la traiter : ouvrez l'atelier sur sa voiture. Les pièces demandées y sont marquées « Demandé », "
		.. "et la cabine de peinture s'ouvre avec sa carrosserie dans le panier. Vous envoyez ensuite le devis, comme d'habitude.")

	local total = vgui.Create("MRPLabel", frame.Body)
	total:Dock(BOTTOM)
	total:DockMargin(0, S(MRP.Space.SM), 0, 0)
	total:SetRole("BodyStrong")
	total:SetText("Pièces et peinture : " .. T.Money(tonumber(r.total) or 0))
end

