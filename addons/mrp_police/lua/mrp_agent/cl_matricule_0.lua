-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_agent/cl_matricule.lua









local M = MRP_Agent

local saisie

function M.OuvrirChoix()
	 
	 
	if IsValid(saisie) then return end

	saisie = MRP.Prompt("Votre matricule",
		("Un numéro de %d à %d, à vous pour toute votre carrière au R.P.D. : il figurera sur votre badge et sur la plaque au-dessus de votre uniforme."):format(M.MatMin, M.MatMax),
		function(n)
			n = math.floor(tonumber(n) or 0)
			if n < M.MatMin or n > M.MatMax then return end

			net.Start("mrp_agent.Choisir")
				net.WriteUInt(n, 14)
			net.SendToServer()
		end,
		{ numeric = true, min = M.MatMin, max = M.MatMax, placeholder = "Par exemple 427", confirmLabel = "Valider",
			keepOpen = true })
end

 
 
net.Receive("mrp_agent.Choisir", function()
	if net.ReadBool() then
		if IsValid(saisie) then saisie:Close() end
		saisie = nil
		return
	end

	M.OuvrirChoix()
end)

 
 
 

local liste

net.Receive("mrp_agent.MatListe", function()
	local rows = MRP.Net.ReadTable(20000)
	if not istable(rows) then return end

	if IsValid(liste) then liste:Close() end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Matricules attribués")
	frame:SetSubtitle(#rows == 0 and "Aucun numéro pris pour l'instant." or ("%d numéro%s pris"):format(#rows, #rows > 1 and "s" or ""))
	frame:SetVeil(false)
	frame:SetResponsiveSize(0.3, 0.6, 460, 360, 620, 820)
	liste = frame

	local scroll = vgui.Create("MRPScrollPanel", frame.Body)
	scroll:Dock(FILL)

	for _, r in ipairs(rows) do
		local row = scroll:Add("MRPPanel")
		row:Dock(TOP)
		row:SetTall(MRP.S(48))
		row:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))

		local base = row.Paint
		row.Paint = function(self, w, h)
			if base then base(self, w, h) end
			local pad = MRP.S(MRP.Space.MD)
			draw.SimpleText(tostring(r.n), MRP.Font.H3, pad, h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(r.nom or "?", MRP.Font.Body, pad + MRP.S(80), h / 2 - MRP.S(8), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText((r.t or 0) > 0 and ("depuis le " .. os.date("%d/%m/%Y", r.t)) or "", MRP.Font.Small,
				pad + MRP.S(80), h / 2 + MRP.S(10), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		local lib = row:Add("MRPButton")
		lib:Dock(RIGHT)
		lib:DockMargin(0, MRP.S(8), MRP.S(8), MRP.S(8))
		lib:SetVariant("danger")
		lib:SetLabel("Libérer")
		lib:SizeToLabel()
		lib.DoClick = function()
			MRP.Confirm(("Libérer le %d ?"):format(r.n),
				("%s devra choisir un autre numéro."):format(r.nom or "Son agent"),
				function()
					net.Start("mrp_agent.Staff")
						MRP.Net.WriteString("liberer", 12)
						net.WriteUInt(r.n, 14)
					net.SendToServer()
				end)
		end
	end

	frame:Open()
end)

