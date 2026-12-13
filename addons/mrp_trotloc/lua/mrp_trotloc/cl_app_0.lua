-- oink.industries
-- lua source: addons/mrp_trotloc/lua/mrp_trotloc/cl_app.lua









local L = MRP_TrotLoc
local app = L.App
if not app then return end

local P = MRP_Phone
local Draw = MRP.Draw
local UI = P.UI

function app.build(page, A)
	local d

	 
	local card = page:Add("MRPPanel")
	card:SetTall(P.S(132))
	card.Paint = function(self, w, h)
		Draw.RoundedBox(0, 0, w, h, P.S(MRP.Phone.Card), MRP.Color.Surface)
		if not d then return end

		local pad = P.S(MRP.Phone.Pad)
		local gap = P.S(4)
		local y = pad
		local ride = d.ride

		local function line(text, role, col)
			local font = P.F(role)
			Draw.Text(text, font, pad, y, col)
			y = y + draw.GetFontHeight(font) + gap
		end

		local function para(text, role, col)
			local font = P.F(role)
			local fh = draw.GetFontHeight(font)
			for _, l in ipairs(MRP.WrapText(text, font, w - pad * 2)) do
				Draw.Text(l, font, pad, y, col)
				y = y + fh
			end
			y = y + gap
		end

		if ride then
			line("Course en cours", "caption", MRP.Color.TextMuted)
			line(L.Km(ride.m), "big", MRP.Color.Text)
			line("À payer à la fin : " .. MRP.Money(ride.due), "body", MRP.Color.TextSoft)
			line(ride.station and ("Dans la station " .. ride.station) or "Hors station", "sub",
				ride.station and MRP.Color.Success or MRP.Color.Warning)
		else
			line("Louer une trottinette", "title", MRP.Color.Text)
			para("Approchez-vous d'une trottinette, visez-la et scannez son QR code.", "sub", MRP.Color.TextSoft)
			para(("%s au déverrouillage, puis %s par km."):format(MRP.Money(d.unlock), MRP.Money(d.km)), "caption", MRP.Color.TextMuted)
			if (tonumber(d.caution) or 0) > 0 then
				para(("Caution de %s au scan, rendue à la fin moins le prix de la course."):format(MRP.Money(d.caution)), "caption", MRP.Color.TextMuted)
			end
		end

		 
		local want = math.ceil(y - gap + pad)
		if math.abs(want - h) > 1 then
			self:SetTall(want)
			page:InvalidateLayout()
		end
	end

	 
	local action = UI.Button(page, "Scanner le QR code", "target", function(btn)
		if not d then return end

		local what = d.ride and "finish" or "scan"
		btn:SetLoading(true)
		A:Request(what, nil, function(ok, msg)
			if IsValid(btn) then btn:SetLoading(false) end
			if msg then P.OS.Toast(msg, ok and "success" or "warning") end
			if ok then MRP.Play("Success") end
			if A.refresh then A.refresh() end
		end)
	end)
	page:Add(action, MRP.Space.SM)
	action:SetTall(P.S(52))

	 
	page:Section("Stations")

	local state = page:Add("MRPPhoneState")
	state:Setup("loading")

	local group = page:Group()
	local rows, sig = {}, nil

	local function fillStations()
		local ids = {}
		for _, s in ipairs(d.stations) do ids[#ids + 1] = s.id end
		local newSig = table.concat(ids, ",")

		if #d.stations == 0 then
			state:SetVisible(true)
			state:Setup("empty", "Aucune station pour l'instant.", "pin")
		else
			state:SetVisible(false)
		end

		if newSig ~= sig then
			sig = newSig
			for _, r in pairs(rows) do if IsValid(r) then r:Remove() end end
			rows = {}

			for _, s in ipairs(d.stations) do
				local id = s.id
				rows[id] = group:Row({ icon = "pin", accent = "menthe", title = s.name, sub = " ", chevron = true, onClick = function()
					local st
					for _, x in ipairs(d.stations) do if x.id == id then st = x end end
					if not st then return end
					if P.SetWaypoint then P.SetWaypoint(Vector(st.pos[1], st.pos[2], st.pos[3]), "Trottinettes " .. st.name) end
					P.OS.Toast("Balise posée sur la station " .. st.name .. ".", "success")
				end })
			end

			if P.Apps.gps and P.CanUseApp and P.CanUseApp(LocalPlayer(), "gps") then
				rows.map = group:Row({ icon = "pin", title = "Voir sur la carte", chevron = true, onClick = function()
					P.OS.OpenApp("gps")
				end })
			end

			group:InvalidateLayout(true)
		end

		for _, s in ipairs(d.stations) do
			local r = rows[s.id]
			if IsValid(r) then
				r:SetSub(s.free == 0 and "Aucune trottinette libre" or s.free == 1 and "1 trottinette libre" or (s.free .. " trottinettes libres"))
				r:SetValue(s.dist >= 1000 and L.Km(s.dist) or (s.dist .. " m"))
			end
		end
	end

	 
	local function refresh()
		A:Request("fetch", nil, function(ok, msg, data)
			if not IsValid(page) then return end
			if not ok then return state:Setup("error", msg or "Pas de réseau.") end

			d = data

			if d.ride then
				action:SetLabel(d.ride.station and "Terminer la course" or ("Terminer ici (+" .. MRP.Money(d.outside) .. ")"))
				action:SetIcon("lock")
			else
				action:SetLabel("Scanner le QR code")
				action:SetIcon("target")
			end

			fillStations()
			page:InvalidateLayout(true)
		end)
	end

	A.refresh = refresh
	refresh()
	A:Every(2, refresh)
end

