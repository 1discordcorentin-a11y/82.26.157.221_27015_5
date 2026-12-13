-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_agent/cl_formations.lua









local M = MRP_Agent

net.Receive("mrp_agent.Mes", function()
	local n = net.ReadUInt(4)
	local mes = {}

	for _ = 1, n do mes[MRP.Net.ReadString(16)] = true end

	M.Mes = mes
end)

function M.DemanderFormations()
	net.Start("mrp_agent.FormListe")
	net.SendToServer()
end

local fenetre

local function construire(data)
	local scroll = fenetre.mrpScroll
	scroll:Clear()

	if #data.agents == 0 then
		local vide = scroll:Add("MRPLabel")
		vide:Dock(TOP)
		vide:SetRole("Body")
		vide:SetColor(MRP.Color.TextMuted)
		vide:SetWrap(true)
		vide:SetText("Aucun autre agent connecté pour l'instant.")
		return
	end

	for _, a in ipairs(data.agents) do
		local row = scroll:Add("MRPPanel")
		row:Dock(TOP)
		row:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
		row:DockPadding(MRP.S(MRP.Space.MD), MRP.S(54), MRP.S(MRP.Space.MD), MRP.S(MRP.Space.SM))

		local base = row.Paint
		row.Paint = function(self, w, h)
			if base then base(self, w, h) end
			local pad = MRP.S(MRP.Space.MD)
			draw.SimpleText(a.nom, MRP.Font.BodyStrong, pad, MRP.S(12), MRP.Color.Text)
			local sous = a.grade ~= "" and a.grade or a.unite
			if a.matricule > 0 then sous = ("%s, matricule %02d"):format(sous, a.matricule) end
			draw.SimpleText(("%s (%s)"):format(sous, a.unite), MRP.Font.Small, pad, MRP.S(32), MRP.Color.TextMuted)
		end

		for i, f in ipairs(data.formations) do
			local box = row:Add("MRPCheckBox")
			box:Dock(TOP)
			box:SetLabel(f.nom)
			box:SetChecked(a.has[f.id] == true, true)
			box.OnChange = function(_, on)
				net.Start("mrp_agent.Former")
					net.WriteUInt(a.uid, 16)
					net.WriteUInt(i, 4)
					net.WriteBool(on)
				net.SendToServer()
			end
		end

		 
		row:SetTall(MRP.S(54) + #data.formations * MRP.S(34) + MRP.S(MRP.Space.SM) * 2)
	end
end

net.Receive("mrp_agent.FormListe", function()
	local data = MRP.Net.ReadTable(40000)
	if not istable(data) or not istable(data.agents) then return end

	if not IsValid(fenetre) then
		local frame = vgui.Create("MRPFrame")
		frame:SetTitle("Formations")
		frame:SetSubtitle("Cochez ce que chaque agent a appris : l'armurerie ne prête ces armes qu'aux agents formés.")
		frame:SetVeil(false)
		frame:SetResponsiveSize(0.34, 0.7, 520, 420, 680, 900)

		local scroll = vgui.Create("MRPScrollPanel", frame.Body)
		scroll:Dock(FILL)
		frame.mrpScroll = scroll

		fenetre = frame
		frame:Open()
	end

	construire(data)
end)

