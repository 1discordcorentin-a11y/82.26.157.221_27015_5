-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police/cl_code.lua














local P = MRP_Police

local function S(n) return MRP.S(n) end

local function copie()
	local out = {}

	for _, e in ipairs(P.Code()) do
		out[#out + 1] = { id = e.id, label = e.label, minutes = e.minutes, amende = e.amende, caution = e.caution, contravention = e.contravention }
	end

	return out
end

function P.OuvrirEditeurCode()
	if IsValid(P.EditeurCode) then P.EditeurCode:Remove() end

	local rows = copie()

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Code pénal")
	f:SetSubtitle("Délits : durée de détention, amende et caution. Contraventions : amende seule.")
	f:SetResponsiveSize(0.55, 0.8, 760, 560, 1100, 1000)
	f:Open()

	P.EditeurCode = f

	local footer = vgui.Create("MRPRow", f.Body)
	footer:Dock(BOTTOM)
	footer:DockMargin(0, S(MRP.Space.SM), 0, 0)
	footer:SetGap(MRP.Space.XS)

	local list = vgui.Create("MRPScrollPanel", f.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XS)

	local rebuild

	local function ligne(e)
		local row = list:Add("MRPRow")
		row:Dock(TOP)
		row:SetGap(MRP.Space.XS)

		local nom = row:Add("MRPTextEntry")
		nom:SetWide(S(330))
		nom:SetValue(e.label or "")
		nom:SetPlaceholder("Intitulé")
		nom.OnChange = function(self) e.label = self:GetValue() end

		local kind = row:Add("MRPCheckBox")
		kind:SetWide(S(170))
		kind:SetLabel("Contravention")
		kind:SetChecked(e.contravention == true, true)
		kind.OnChange = function(_, on)
			e.contravention = on or nil
			rebuild()
		end

		if not e.contravention then
			local min = row:Add("MRPTextEntry")
			min:SetWide(S(110))
			min:SetNumeric(true)
			min:SetValue(tostring(e.minutes or 1))
			min:SetSuffix("min")
			min.OnChange = function(self) e.minutes = tonumber(self:GetValue()) or 0 end
		end

		local amende = row:Add("MRPTextEntry")
		amende:SetWide(S(140))
		amende:SetNumeric(true)
		amende:SetValue(tostring(e.amende or 0))
		amende:SetSuffix("$")
		amende.OnChange = function(self) e.amende = tonumber(self:GetValue()) or 0 end

		if not e.contravention then
			local caution = row:Add("MRPTextEntry")
			caution:SetWide(S(170))
			caution:SetNumeric(true)
			caution:SetValue((tonumber(e.caution) or 0) > 0 and tostring(e.caution) or "")
			 
			local defaut = P.CautionChef and P.CautionChef({ amende = e.amende }) or math.floor((e.amende or 0) * P.CautionFacteur())
			caution:SetPlaceholder(("Caution : %s"):format(MRP.Money(defaut)))
			caution:SetSuffix("$")
			caution:SetTooltip("Caution de ce délit. Vide : l'amende multipliée par le réglage « Caution par défaut ».")
			caution.OnChange = function(self) e.caution = tonumber(self:GetValue()) or nil end
		end

		local del = row:Add("MRPIconButton")
		del:SetIcon("trash")
		del:SetTooltip("Retirer")
		del.DoClick = function()
			for i, x in ipairs(rows) do
				if x == e then table.remove(rows, i) break end
			end

			rebuild()
		end
	end

	rebuild = function()
		list:GetCanvas():Clear()

		for _, e in ipairs(rows) do ligne(e) end

		list:InvalidateLayout(true)
	end

	local function button(text, icon, variant, onClick)
		local b = footer:Add("MRPButton")
		b:SetLabel(text)
		b:SetIcon(icon)
		b:SetVariant(variant)
		b:SizeToLabel()
		b.DoClick = onClick
		return b
	end

	button("Délit", "plus", "ghost", function()
		rows[#rows + 1] = { label = "", minutes = 1, amende = 2500 }
		rebuild()
	end)

	button("Contravention", "plus", "ghost", function()
		rows[#rows + 1] = { label = "", amende = 1250, contravention = true }
		rebuild()
	end)

	button("Revenir à l'origine", "refresh", "ghost", function()
		MRP.Confirm("Code d'origine", "Remettre le code pénal validé le 29/09 ? Vos modifications seront perdues.", function()
			net.Start("mrp_police.SaveCode")
				net.WriteBool(true)
			net.SendToServer()

			f:Close()
		end)
	end)

	button("Enregistrer", "check", "primary", function()
		local clean, why = P.NettoyerCode(rows)

		if not clean then return MRP.Notify(why or "Code invalide.", "danger") end

		net.Start("mrp_police.SaveCode")
			net.WriteBool(false)
			MRP.Net.WriteTable(clean)
		net.SendToServer()

		f:Close()
	end)

	rebuild()
end

