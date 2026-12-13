-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/apps/garage.lua











local P = MRP_Phone

local app = P.RegisterApp("garage", {
	name = "Garage",
	icon = "key",
	accent = "corail",
	order = 22,
	folder = "patrimoine",
	desc = "Ses véhicules : sortis ou non, carburant, distance ; les retrouver.",
	available = function() return RCD ~= nil end,
	rates = { locate = 1 },
})

 
 
 

if SERVER then
	 
	include("mrp_phone/apps_sv/garage.lua")
	return
end

 
 
 

local Draw = MRP.Draw
local T = MRP.Phone
local UI = P.UI

local CAR = {}

function CAR:Init()
	self:SetText("")
	self:SetCursor("hand")
	self:SetTall(P.S(96))
end

function CAR:DoClick()
	if not self.v.out then return end
	MRP.Play("Click")
	if self.OnLocate then self:OnLocate(self.v) end
end

function CAR:Paint(w, h)
	local v = self.v
	if not v then return end

	local hover = v.out and MRP.Motion(self, "h", self:IsHovered() and 1 or 0, MRP.Speed.Fast) or 0
	local r = P.S(T.Card)

	Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Surface)
	if hover > 0.01 then Draw.RoundedBox(0, 0, w, h, r, MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover)) end

	local pad = P.S(T.Pad)
	local s = P.S(40)
	UI.IconChip(pad, P.S(14), s, "key", P.AccentOf(v.out and "corail" or "graphite"))

	local x = pad + s + P.S(12)
	local fh = draw.GetFontHeight(P.F("title"))
	Draw.Text(MRP.Truncate(v.name, P.F("title"), w - x - pad), P.F("title"), x, P.S(14), MRP.Color.Text)

	local status = not v.out and "Au garage"
		or v.driven and "Quelqu'un le conduit !"
		or ("Sorti, à " .. (v.dist or 0) .. " m" .. (v.locked == false and ", ouvert" or v.locked and ", verrouillé" or ""))
	Draw.Text(status, P.F("sub"), x, P.S(14) + fh, v.driven and MRP.Color.Danger or v.out and MRP.Color.TextSoft or MRP.Color.TextMuted)

	 
	if v.fuel then
		local by = h - P.S(22)
		UI.Bar(pad, by, w - pad * 2 - P.S(60), P.S(8), v.fuel, v.fuel < 0.25 and MRP.Color.Warning or nil)
		Draw.Text(math.floor(v.fuel * 100) .. " %", P.F("caption"), w - pad, by + P.S(4), MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	elseif v.out then
		Draw.Text("Toucher pour le localiser", P.F("caption"), pad, h - P.S(18), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("MRPPhoneCar", CAR, "DButton")

function app.build(page, A)
	local state = page:Add("MRPPhoneState")
	state:Setup("loading")

	 
	 
	local column = page:Add("MRPColumn")
	column:SetGap(MRP.Space.SM)

	local cards = {}

	local function refresh()
		A:Request("fetch", nil, function(ok, msg, d)
			if not IsValid(page) then return end
			if not ok then return state:Setup("error", msg or "Pas de réseau.") end

			for _, c in ipairs(cards) do c:Remove() end
			cards = {}

			if #d.list == 0 then
				state:SetVisible(true)
				state:Setup("empty", "Aucun véhicule. Le concessionnaire vous attend.", "key")
				return
			end

			state:SetVisible(false)

			for _, v in ipairs(d.list) do
				local c = column:Add("MRPPhoneCar")
				c.v = v
				c.OnLocate = function(_, car)
					A:Request("locate", { id = car.id }, function(ok2, msg2, res)
						if not ok2 then return P.OS.Toast(msg2 or "Introuvable.", "warning") end
						if P.SetWaypoint then P.SetWaypoint(Vector(res.pos.x, res.pos.y, res.pos.z), car.name) end
						P.OS.Toast("Balise posée sur " .. car.name .. ".", "success")
					end)
				end
				cards[#cards + 1] = c
			end

			page:InvalidateLayout(true)
		end)
	end

	refresh()
	A:Every(4, refresh)

	local note = page:Add("MRPPanel")
	note:SetTall(P.S(40))
	note.Paint = function(_, w)
		for i, l in ipairs(MRP.WrapText("Sortir et ranger un véhicule se font au concessionnaire.", P.F("caption"), w - P.S(12))) do
			Draw.Text(l, P.F("caption"), P.S(6), (i - 1) * draw.GetFontHeight(P.F("caption")), MRP.Color.TextMuted)
		end
	end
end

