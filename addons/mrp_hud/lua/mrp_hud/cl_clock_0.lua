-- oink.industries
-- lua source: addons/mrp_hud/lua/mrp_hud/cl_clock.lua
















































MRP_HUD.Mark = MRP_HUD.Mark or function() end
MRP_HUD.Since = MRP_HUD.Since or function() return 99 end
MRP_HUD.PushAt = MRP_HUD.PushAt or function() return false end
MRP_HUD.PopAt = MRP_HUD.PopAt or function() end
MRP_HUD.Bounce = MRP_HUD.Bounce or function() return 0 end
MRP_HUD.Burst = MRP_HUD.Burst or function() end

local CFG  = MRP_HUD.Config
local Draw = MRP.Draw

local fade = MRP.Fade

 
 
 















 
 
local M = {
	Height  = 28,
	PadX    = MRP.Space.SM,
	Icon    = 14,
	Gap     = MRP.Space.XS,
	Split   = MRP.Space.SM,    
	PlaceMax = 300,            
	Sticker = 22,              
}

local state = { intro = 0, w = 0, place = nil, placeA = 0 }

 
local A = {
	Height  = 24,
	PadX    = MRP.Space.SM,
	Icon    = 12,
	Max     = 260,     
	Every   = 0.2,     
	Sticker = 18,      
}

local aimed = { intro = 0, w = 0, at = 0, place = nil, placeA = 0 }

 
MRP_HUD.ClockRect = MRP_HUD.ClockRect or { x = 0, y = 0, w = 0, h = 0, visible = false }

 
 
 

 
 
local placeLast

local function placeOf(main, sub)
	if not main then return nil end

	local p = placeLast
	if p and p.main == main and p.sub == sub then return p end

	placeLast = { main = main, sub = sub }

	return placeLast
end

 
local function currentPlace()
	if not MRP_HUD.Opt("show_place", true) then return nil end
	if not (MRP_GPS and MRP_GPS.Here) then return nil end

	local street, zone = MRP_GPS.Here()

	if street then return placeOf(street.name, zone and zone.name or nil) end
	if zone then return placeOf(zone.name, nil) end

	local city = MRP_GPS.City and MRP_GPS.City()

	return placeOf(city, nil)
end










local function isPolice(ply)
	if MRP_Armory and MRP_Armory.IsPolice then return MRP_Armory.IsPolice(ply) end

	return ply.isCP ~= nil and ply:isCP() == true
end

local function aimedPlace()
	if not MRP_HUD.Opt("aimed_street", true) then return nil end
	if not (MRP_GPS and MRP_GPS.Where) then return nil end

	local me = LocalPlayer()

	if not (IsValid(me) and me:Alive() and isPolice(me)) then return nil end

	 
	if RealTime() < aimed.at then return aimed.place end

	aimed.at = RealTime() + A.Every

	 
	local seat = me:GetVehicle()
	local filter = { me }

	if IsValid(seat) then
		filter[2] = seat
		if IsValid(seat:GetParent()) then filter[3] = seat:GetParent() end
	end

	local start = EyePos()
	local tr = util.TraceLine({
		start = start,
		endpos = start + EyeVector() * 65536,
		filter = filter,
		mask = MASK_SHOT,
	})

	if not tr.Hit or tr.HitSky then
		aimed.place = nil
		return nil
	end

	local pos = tr.HitPos
	local ent = tr.Entity

	 
	if IsValid(ent) then
		local root = IsValid(ent:GetParent()) and ent:GetParent() or ent

		if root:IsPlayer() or root:IsVehicle() or root.IsGlideVehicle then pos = root:GetPos() end
	end

	local street, zone = MRP_GPS.Where(pos)
	local name = street and street.name or zone and zone.name

	aimed.place = name and { main = name, street = street ~= nil } or nil

	return aimed.place
end

local function placeKey(p)
	return p and (p.main .. "|" .. (p.sub or "")) or ""
end







local function stickers()
	local St = MRP.Sticker

	return St and St.Icon and St.Text and St or nil
end

local function paintClock(clock, period, place)
	local alpha = state.intro
	local St = stickers()

	local h     = MRP.S(M.Height)
	local padX  = St and 0 or MRP.S(M.PadX)
	local iconS = St and MRP.S(M.Sticker) or MRP.S(M.Icon)
	local gap   = MRP.S(M.Gap)
	local split = MRP.S(M.Split)

	 
	local clockW = 0
	local timeW, periodW = 0, 0

	if clock then
		timeW = MRP.TextWidth(clock, MRP.Font.WorldTitle)
		periodW = period and (MRP.TextWidth(period, MRP.Font.WorldText) + gap) or 0
		clockW = iconS + gap + timeW + periodW
	end

	 
	 
	local placeW, main, sub = 0, nil, nil

	if place then
		local maxW = MRP.S(M.PlaceMax)

		main = MRP.Truncate(place.main, MRP.Font.WorldTitle, maxW)

		local mainW = MRP.TextWidth(main, MRP.Font.WorldTitle)

		if place.sub and mainW + gap < maxW then
			sub = MRP.Truncate(place.sub, MRP.Font.WorldText, maxW - mainW - gap)
		end

		placeW = iconS + gap + mainW + (sub and (gap + MRP.TextWidth(sub, MRP.Font.WorldText)) or 0)
	end

	local target = padX * 2 + clockW + placeW + ((clock and place) and split * 2 or 0)

	 
	 
	 
	if state.w <= 0 then state.w = target end
	state.w = MRP.Approach(state.w, target, MRP.Speed.Fast)

	local w = math.Round(state.w)
	local ease = MRP.Ease.OutCubic(alpha)

	 
	 
	local x, y = MRP_HUD.Slot("clock", 10, w, h, h * ease)

	 
	 
	y = y - MRP.S(10) * (1 - ease)

	local rect = MRP_HUD.ClockRect
	rect.x, rect.y, rect.w, rect.h = x, y, w, h
	rect.visible = alpha > 0.01

	local r = MRP.S(MRP.Radius.LG)

	if not St then
		if not CFG.Surface then
			Draw.Shadow(x, y, w, h, r, MRP.Elevation.World)
		end

		Draw.RoundedBox(x, y, w, h, r, fade(MRP.Color.OverlayGlass, alpha))
		Draw.Outline(x, y, w, h, r, MRP.S(MRP.Stroke.Hair),
			fade(MRP.Color.OverlayBorder, alpha))
	end

	 
	 
	local tx = x + (w - target) / 2 + padX

	if clock then
		 
		 
		local nuit = MRP_Nuit and MRP_Nuit.Active and MRP_Nuit.Active()

		local swing = MRP_HUD.PushAt(tx + iconS / 2, y + (h - iconS) / 2,
			1, 22 * math.sin(MRP_HUD.Since("clock") * 18) * MRP_HUD.Bounce(MRP_HUD.Since("clock"), 0.5))

		if St then
			St.Icon(nuit and "moon" or "clock", tx + iconS / 2, y + h / 2, iconS,
				nuit and MRP.Brand.Peach or MRP.Brand.Sky, alpha)
		else
			MRP_HUD.Icon(nuit and "moon" or "clock", tx, y + (h - iconS) / 2, iconS,
				fade(nuit and MRP.Brand.Peach or MRP.Brand.Sky, alpha))
		end

		MRP_HUD.PopAt(swing)

		tx = tx + iconS + gap

		 
		 
		local age = MRP_HUD.Since("clock")
		local drop = age < 0.35 and MRP.SH(7) * (1 - MRP.Ease.OutBack(age / 0.35)) or 0
		local tick = age < 0.35 and alpha * math.min(1, age / 0.12) or alpha

		if St then
			St.Text(clock, MRP.Font.WorldTitle, tx, y + h / 2 - drop,
				fade(MRP.Color.OverlayText, tick), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			if period then
				St.Text(period, MRP.Font.WorldText, tx + timeW + gap, y + h / 2,
					fade(MRP.Color.OverlaySoft, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		else
			Draw.Text(clock, MRP.Font.WorldTitle, tx, y + h / 2 - drop,
				fade(MRP.Color.OverlayText, tick), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			if period then
				Draw.Text(period, MRP.Font.WorldText, tx + timeW + gap, y + h / 2,
					fade(MRP.Color.OverlayMuted, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end

		tx = tx + timeW + periodW
	end

	if place then
		if clock then
			tx = tx + split

			 
			 
			if not St then
				local sh = math.Round(h * 0.42)

				Draw.RoundedBox(tx, y + (h - sh) / 2, MRP.S(MRP.Stroke.Hair), sh, 0,
					fade(MRP.Color.OverlayBorder, alpha))
			end

			tx = tx + split
		end

		 
		local pa = alpha * state.placeA

		 
		local pinAge = MRP_HUD.Since("place")
		local pin = MRP_HUD.PushAt(tx + iconS / 2, y + (h + iconS) / 2, 1 + 0.3 * MRP_HUD.Bounce(pinAge, 0.4), 0,
			0, -MRP.SH(6) * MRP_HUD.Bounce(pinAge, 0.4))

		if St then
			St.Icon("pin", tx + iconS / 2, y + h / 2, iconS, MRP.Brand.Coral, alpha)
		else
			MRP_HUD.Icon("pin", tx, y + (h - iconS) / 2, iconS, fade(MRP.Brand.Sky, alpha))
		end

		MRP_HUD.PopAt(pin)

		 
		if St then MRP_HUD.Burst(tx + iconS / 2, y + h / 2, pinAge, 0.45, iconS * 0.8, MRP.Brand.Coral, 7) end

		tx = tx + iconS + gap

		local text = St and St.Text or Draw.Text

		text(main, MRP.Font.WorldTitle, tx, y + h / 2,
			fade(MRP.Color.OverlayText, pa), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if sub then
			text(sub, MRP.Font.WorldText, tx + MRP.TextWidth(main, MRP.Font.WorldTitle) + gap,
				y + h / 2, fade(St and MRP.Color.OverlaySoft or MRP.Color.OverlayMuted, pa), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end
end

 
local function paintAimed(place)
	local alpha = aimed.intro
	local St    = stickers()
	local h     = MRP.S(A.Height)
	local padX  = St and 0 or MRP.S(A.PadX)
	local iconS = St and MRP.S(A.Sticker) or MRP.S(A.Icon)
	local gap   = MRP.S(M.Gap)

	local main = MRP.Truncate(place.main, MRP.Font.WorldText, MRP.S(A.Max))
	local target = padX * 2 + iconS + gap + MRP.TextWidth(main, MRP.Font.WorldText)

	if aimed.w <= 0 then aimed.w = target end
	aimed.w = MRP.Approach(aimed.w, target, MRP.Speed.Fast)

	local w = math.Round(aimed.w)
	local ease = MRP.Ease.OutCubic(alpha)
	local x, y = MRP_HUD.Slot("aimed", 15, w, h, h * ease)

	y = y - MRP.S(6) * (1 - ease)

	local tx = x + (w - target) / 2 + padX
	local pa = alpha * aimed.placeA

	 
	if St then
		St.Icon("target", tx + iconS / 2, y + h / 2, iconS, MRP.Brand.Sky, alpha)
		St.Text(main, MRP.Font.WorldText, tx + iconS + gap, y + h / 2,
			fade(place.street and MRP.Color.OverlayText or MRP.Color.OverlaySoft, pa),
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		return
	end

	local r = MRP.S(MRP.Radius.MD)

	if not CFG.Surface then
		Draw.Shadow(x, y, w, h, r, MRP.Elevation.World)
	end

	Draw.RoundedBox(x, y, w, h, r, fade(MRP.Color.OverlayGlass, alpha))
	Draw.Outline(x, y, w, h, r, MRP.S(MRP.Stroke.Hair), fade(MRP.Color.OverlayBorder, alpha))

	MRP_HUD.Icon("target", tx, y + (h - iconS) / 2, iconS, fade(MRP.Brand.Sky, alpha))

	 
	Draw.Text(main, MRP.Font.WorldText, tx + iconS + gap, y + h / 2,
		fade(place.street and MRP.Color.OverlayText or MRP.Color.OverlayMuted, pa),
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function aimedFrame()
	local place = MRP_HUD.Source.ShouldDraw(LocalPlayer()) and aimedPlace() or nil

	if placeKey(place) ~= placeKey(aimed.shown) and place then
		aimed.placeA = 0
	end

	aimed.placeA = MRP.Approach(aimed.placeA, 1, MRP.Speed.Fast)
	aimed.intro = MRP.Approach(aimed.intro, place and 1 or 0, MRP.Speed.Base)

	if aimed.intro < 0.01 then
		aimed.w = 0
		aimed.shown = nil
		return
	end

	 
	aimed.shown = place or aimed.shown

	if aimed.shown then paintAimed(aimed.shown) end
end

 
 
 

local function clockFrame()
	CFG = MRP_HUD.Config

	local clock = MRP_HUD.Opt("show_clock", true)
		and MRP.Time and MRP.Time.Clock and MRP.Time.Clock()

	local place = MRP_HUD.Source.ShouldDraw(LocalPlayer()) and currentPlace() or nil

	if placeKey(place) ~= placeKey(state.place) then
		state.placeA = 0
		if place then MRP_HUD.Mark("place") end
	end

	




	if clock and clock ~= state.lastClock then
		state.lastClock = clock

		local hh, mm = string.match(clock, "(%d+):(%d+)")
		local quarter = hh and (tonumber(hh) * 4 + math.floor(tonumber(mm) / 15)) or nil

		if quarter and quarter ~= state.lastQuarter then
			if state.lastQuarter then MRP_HUD.Mark("clock") end
			state.lastQuarter = quarter
		end
	end

	state.place = place
	state.placeA = MRP.Approach(state.placeA, 1, MRP.Speed.Slow)

	state.intro = MRP.Approach(state.intro, (clock or place) and 1 or 0, MRP.Speed.Base)

	if state.intro < 0.01 then
		MRP_HUD.ClockRect.visible = false
		state.w = 0
		return
	end

	local period = clock and MRP_HUD.Opt("clock_period", true) and MRP.Time.Period
		and MRP.Time.Period() or nil

	 
	 
	if clock or place then
		 
		 
		local shown = state.shown or {}
		shown.clock, shown.period, shown.place = clock or nil, period, place
		state.shown = shown
	elseif state.shown then
		clock, period, place = state.shown.clock, state.shown.period, state.shown.place
	end

	paintClock(clock or nil, period, place)
end

local function paintFrame()
	clockFrame()
	aimedFrame()
end

hook.Add("HUDPaint", "MRP_HUD.Clock", function()
	 
	if MRP.Overlay and MRP.Overlay.Active() then return end

	 
	local screen = MRP.Draw.Screen

	if screen then screen(paintFrame) else paintFrame() end
end)

