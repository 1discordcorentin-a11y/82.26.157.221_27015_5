-- oink.industries
-- lua source: addons/mrp_delits/lua/mrp_delits/cl_hud.lua













local D = MRP_Delits

local S = D.ClientState or {}
D.ClientState = S

 
 
 

net.Receive(D.Net.Vol, function()
	local genre = net.ReadUInt(3)
	net.ReadEntity()
	local duree = net.ReadFloat()

	if genre == D.VOL_DEBUT then
		S.vol = { debut = CurTime(), fin = CurTime() + math.max(0.1, duree) }
	else
		S.vol = nil
		if genre == D.VOL_REUSSI then
			S.issue = { ok = true, t = CurTime() }
		elseif genre == D.VOL_VIDE then
			S.issue = { ok = false, t = CurTime() }
		end
	end
end)

 
 
 

local function estCible(ent, me)
	return IsValid(ent) and ent:IsPlayer() and ent ~= me and ent:Alive() and not ent:GetNoDraw()
		and not ent:InVehicle() and ent:GetMoveType() ~= MOVETYPE_NOCLIP
end

local function viser(me)
	local portee = D.Num("portee")
	local eye, aim = me:EyePos(), me:GetAimVector()
	local best, bestD

	for _, p in ipairs(player.GetAll()) do
		if estCible(p, me) then
			local dir = p:WorldSpaceCenter() - eye
			local d = dir:Length()
			if d <= portee + 40 then
				dir:Normalize()
				if aim:Dot(dir) >= 0.8 and (not bestD or d < bestD) then best, bestD = p, d end
			end
		end
	end

	return best
end

local function parDerriere(me, cible)
	local fwd = cible:EyeAngles():Forward()
	fwd.z = 0
	fwd:Normalize()

	local dir = me:GetPos() - cible:GetPos()
	dir.z = 0
	if dir:LengthSqr() < 1 then return true end
	dir:Normalize()

	return math.deg(math.acos(math.Clamp(fwd:Dot(dir), -1, 1))) >= D.Num("angle")
end

local function voleur(me)
	return me:GetNW2String(D.NWSpec, "") == D.SPEC
end

hook.Remove("MRP_ID.BlockTarget", "MRP_Delits.Tire")

 
 
 

local function SH(n) return MRP.SH and MRP.SH(n) or MRP.S(n) end

local K_INVITE = "delits.invite"

local function keyWidth(name)
	return MRP.TextWidth(name, MRP.Font.HudStrong) + SH(6) * 2
end

 
 
local function ligne(touche, toucheOn, icon, tone, texte, sous, cx, y, attenue, age)
	local St = MRP.Sticker
	local fTxt, fSous = MRP.Font.HudStrong, MRP.Font.HudText
	local gap = SH(8)
	local iconD = SH(26)

	local tw, th = MRP.TextSize(texte, fTxt)
	local kw = touche and keyWidth(touche) or 0
	local rowW = tw + (touche and (kw + gap) or 0) + (icon and (iconD + gap) or 0)
	local rowH = math.max(th, icon and iconD or SH(18))
	local x = cx - rowW / 2
	local ry = y + rowH / 2

	local pushed = St.Push(cx, ry, 1 + 0.2 * St.Bounce(age or 99, 0.3))

	if icon then
		St.Icon(icon, x + iconD / 2, ry, iconD, tone)
		x = x + iconD + gap
	end

	if touche then
		St.Key(touche, x, ry, toucheOn, MRP.Brand.Coral)
		x = x + kw + gap
	end

	St.Text(texte, fTxt, x, ry, attenue and MRP.Color.OverlaySoft or MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	St.Pop(pushed)

	local h = rowH
	if sous then
		local _, sh = MRP.TextSize(sous, fSous)
		St.Text(sous, fSous, cx, y + rowH + SH(4), MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		h = h + SH(4) + sh
	end

	return h
end

 
local function invite(mode, touche, texte, cx, y, attenue)
	local St = MRP.Sticker
	local now = RealTime()

	if mode ~= S.stMode or now - (S.stSeen or 0) > 0.3 then St.Mark(K_INVITE) end
	S.stMode, S.stSeen = mode, now

	return ligne(touche, false, nil, nil, texte, nil, cx, y, attenue, St.Since(K_INVITE))
end

local function paint()
	local me = LocalPlayer()
	if not IsValid(me) or not MRP.Draw or not (MRP.Sticker and MRP.Sticker.Key) then return end

	local cx, y = ScrW() / 2, ScrH() / 2 + SH(42)
	local St = MRP.Sticker

	 
	local v = S.vol
	if v then
		if CurTime() > v.fin + 1.5 then
			S.vol = nil
		else
			local frac = (CurTime() - v.debut) / (v.fin - v.debut)
			local touche = MRP.Keys.Bind("+use")
			local h = ligne(touche, true, nil, nil, "Main dans la poche…", "Restez dans son dos",
				cx, y, false, CurTime() - v.debut)
			local w, bh = SH(260), SH(12)
			St.Bar(cx - w / 2, y + h + SH(8), w, bh, frac, MRP.Brand.Coral)
			S.stMode = nil
			return
		end
	end

	 
	local is = S.issue
	if is and CurTime() - is.t < 1.2 then
		if not is.ok then
			ligne(nil, false, "wallet", MRP.Color.OverlayMuted, "Poches vides", nil, cx, y, true, CurTime() - is.t)
		elseif not (MRP.Fx and MRP.Fx.Money) then
			ligne(nil, false, "wallet", MRP.Color.Success, "Portefeuille !", nil, cx, y, false, CurTime() - is.t)
		end
		S.stMode = nil
		return
	end

	 
	if not voleur(me) or me:InVehicle() or not me:Alive() or not D.ArmeOk(me) then return end
	if MRP_Police and MRP_Police.EstMenotte and MRP_Police.EstMenotte(me) then return end

	local cible = viser(me)
	if not cible or not parDerriere(me, cible) then return end

	invite(1, MRP.Keys.Bind("+use"), "Maintenir pour faire les poches", cx, y)
end

hook.Add("HUDPaint", "MRP_Delits.Hud", function()
	if MRP.Draw and MRP.Draw.Screen then
		MRP.Draw.Screen(paint)
	else
		paint()
	end
end)

 
hook.Remove("HUDPaint", "MRP_Delits.Cris")

