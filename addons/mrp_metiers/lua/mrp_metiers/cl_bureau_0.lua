-- oink.industries
-- lua source: addons/mrp_metiers/lua/mrp_metiers/cl_bureau.lua


















local M = MRP.Metiers

local NET_BUREAU = "mrp_metiers.Bureau"

M.BureauEtat = M.BureauEtat or {}    

local function envoyer(op, metier, id)
	net.Start(NET_BUREAU)
	MRP.Net.WriteString(op, 16)
	MRP.Net.WriteString(metier or "", 32)
	MRP.Net.WriteString(id or "", 48)
	net.SendToServer()
end

function M.DemanderBureau(metier)
	envoyer("etat", metier)
end

 
function M.BureauEnvoyer(metier, id)
	envoyer("action", metier, id)
end

 
local vues = setmetatable({}, { __mode = "k" })

net.Receive(NET_BUREAU, function()
	local metier = MRP.Net.ReadString(32)
	local data = MRP.Net.ReadTable(32000)
	if not istable(data) then return end
	M.BureauEtat[metier] = data

	local shown = false
	for scroll, m in pairs(vues) do
		if IsValid(scroll) and m == metier then
			M.RemplirAtelier(scroll, data)
			shown = true
		end
	end

	 
	if not shown and data.ouvrir and M.OuvrirAtelierFenetre then M.OuvrirAtelierFenetre(data) end
end)

 
 
function M.BureauDef(ply)
	ply = ply or LocalPlayer()
	local metier, b = M.BureauDe(ply)
	if not metier then return nil end

	local actions = {}
	for _, a in ipairs(b.actions or {}) do
		actions[#actions + 1] = {
			label = a.label, icon = a.icon, tone = a.tone, keepOpen = a.keepOpen,
			enabled = a.enabled and function() return a.enabled(LocalPlayer()) end or nil,
			why = a.why and function() return a.why(LocalPlayer()) end or nil,
			onUse = function()
				if a.client then return a.client(LocalPlayer()) end
				envoyer("action", metier, a.id)
			end,
		}
	end

	if M.Collections[metier] then
		actions[#actions + 1] = {
			label = (M.Collections[metier].titre or "Mon carnet"), icon = "star",
			onUse = function() M.OuvrirCarnet(metier) end,
		}
	end

	local tabs = {}
	 
	if b.ameliorations ~= false and M.Outils[metier] and #M.OutilsDe(metier) > 0 then
		tabs[#tabs + 1] = {
			id = "ameliorations", label = "Améliorations", icon = "tool",
			build = function(body)
				local scroll = vgui.Create("MRPScrollPanel", body)
				scroll:Dock(FILL)
				vues[scroll] = metier
				local data = M.BureauEtat[metier]
				if data then M.RemplirAtelier(scroll, data) end
				M.DemanderBureau(metier)
			end,
			onShow = function() M.DemanderBureau(metier) end,
		}
	end
	 
	 
	 
	 
	 
	local function lieux()
		if MRP_GPS.MyJobGuidePOIs then return MRP_GPS.MyJobGuidePOIs() end
		return MRP_GPS.JobPOIs()
	end

	if MRP_GPS and MRP_GPS.JobPOIs then
		tabs[#tabs + 1] = {
			id = "lieux", label = "Où aller", icon = "pin",
			visible = function() return #lieux() > 0 end,
			build = function(body)
				local scroll = vgui.Create("MRPScrollPanel", body)
				scroll:Dock(FILL)
				scroll:SetItemSpacing(MRP.Space.XS)

				local from = LocalPlayer():GetPos()

				for _, poi in ipairs(lieux()) do
					local m = math.max(1, math.Round(poi.pos:Distance(from) * 0.01905))
					local dist = m >= 1000 and (string.gsub(("%.1f km"):format(m / 1000), "%.", ",")) or (m .. " m")

					local row = scroll:Add("MRPListItem")
					row:Dock(TOP)
					row:SetIcon("pin")
					row:SetLabel(("%s, à %s"):format(poi.name or "Lieu", dist))

					 
					if MRP_GPS.ToggleBalise then
						local function meta()
							local on = MRP_GPS.BaliseOn(poi.pos)
							row:SetMeta(on and MRP_GPS.BALISE_OFF_LABEL or MRP_GPS.BALISE_ON_LABEL)
							row:SetMetaColor(on and MRP.Color.TextMuted or MRP.Color.Success)
							row.mrpBaliseOn = on
						end
						meta()
						row.DoClick = function()
							MRP_GPS.ToggleBalise(poi.pos, poi.name, "mrp_gps.guide", { radius = MRP_GPS.ZoneRadius(poi), job = (poi.forJob or not poi.town) })
							meta()
						end
						row.Think = function(self)
							if (self.mrpNextMeta or 0) > RealTime() then return end
							self.mrpNextMeta = RealTime() + 0.5
							if MRP_GPS.BaliseOn(poi.pos) ~= self.mrpBaliseOn then meta() end
						end
					elseif MRP_GPS.GuideGoTo then
						row:SetMeta("Y aller")
						row:SetMetaColor(MRP.Color.Success)
						row.DoClick = function() MRP_GPS.GuideGoTo(poi) end
					elseif MRP_Phone and MRP_Phone.SetWaypoint then
						row:SetMeta("Y aller")
						row:SetMetaColor(MRP.Color.Success)
						row.DoClick = function()
							MRP_Phone.SetWaypoint(poi.pos, poi.name, nil, { job = (poi.forJob or not poi.town) })
							MRP.Notify(("Balise posée : %s."):format(poi.name or "le lieu"), "success", 3)
						end
					end
				end
			end,
		}
	end

	for _, t in ipairs(b.onglets or {}) do
		tabs[#tabs + 1] = {
			id = t.id, label = t.label, icon = t.icon, onShow = t.onShow,
			visible = t.visible and function() return t.visible(LocalPlayer()) end or nil,
			build = function(body, ent, host) return t.build(body, LocalPlayer(), host) end,
		}
	end

	return {
		title = b.titre or metier,
		subtitle = b.sousTitre or "Mon métier",
		icon = b.icone or "briefcase",
		actions = actions,
		tabs = tabs,
		actionsLabel = "Mon métier",
		actionsIcon = b.icone or "briefcase",
		memory = "metier." .. metier,
		metier = metier,
	}
end

 
function M.OuvrirBureau()
	local def = M.BureauDef()
	if not def then
		MRP.Notify("Votre métier n'a pas de menu.", "warning", 3)
		return
	end
	if MRP.Interact then MRP.Interact.Open(def) end
end

concommand.Add("mrp_metier", function() M.OuvrirBureau() end)

 
 
if MRP.Keys and MRP.Keys.Register then
	MRP.Keys.Register({
		id = "metier_bureau", group = "Métier", label = "Mon métier",
		help = "Le menu de votre métier : outils, véhicules, contrats, lieux.",
		convar = "mrp_metier_bureau_key", order = 5, groupIcon = "briefcase",
	})
end

hook.Add("PlayerButtonDown", "MRP.Metiers.BureauKey", function(ply, button)
	if not IsFirstTimePredicted() or ply ~= LocalPlayer() or button == 0 then return end
	if not MRP.Keys or button ~= MRP.Keys.Get("metier_bureau") then return end
	if vgui.GetKeyboardFocus() or gui.IsGameUIVisible() then return end

	M.OuvrirBureau()
end)

 
 
 

local PANEL = {}

function PANEL:Init()
	self:Rebuild()
end

function PANEL:Rebuild()
	self:Clear()
	self.mrpTeam = LocalPlayer():Team()

	local def = M.BureauDef()
	if not def then
		local e = self:Add("MRPEmptyState")
		e:Dock(FILL)
		e:SetIcon("briefcase")
		e:SetTitle("Votre métier n'a pas de menu")
		return
	end

	 
	local host = self:GetParent()
	while IsValid(host) and not host.m_mrpFrame do host = host:GetParent() end

	self.view = MRP.Interact.Build(self, def, IsValid(host) and host or self)
	self.nextRefresh = 0
end

function PANEL:Close() end    

function PANEL:Think()
	if LocalPlayer():Team() ~= self.mrpTeam then return self:Rebuild() end
	if not self.view or RealTime() < (self.nextRefresh or 0) then return end
	self.nextRefresh = RealTime() + 0.25
	self.view.refresh()
end

function PANEL:Paint() end

vgui.Register("MRPMetierBureau", PANEL, "Panel")

 
 
 

local function aUnBureau() return M.BureauDe(LocalPlayer()) ~= nil end

local function raccorder()
	if MRP_F4 and MRP_F4.AddTab then
		MRP_F4.AddTab({
			id = "metier", label = "Mon métier", icon = "briefcase",
			class = "MRPMetierBureau", order = 2, canSee = aUnBureau,
		})
	end
	if MRP_Context and MRP_Context.Provide then
		MRP_Context.Provide("mrp_metiers.bureau", {
			label = "Mon métier", icon = "briefcase", order = 5,
			canSee = aUnBureau,
			run = function() M.OuvrirBureau() end,
		})
	end
end

hook.Add("InitPostEntity", "MRP.Metiers.Bureau", function() raccorder() end)
if IsValid(LocalPlayer()) then timer.Simple(0, raccorder) end

