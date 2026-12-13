-- oink.industries
-- lua source: addons/mrp_chasse/lua/mrp_chasse/sh_depecage.lua














local C = MRP_Chasse

C.Etape = { INTACTE = 0, PEAU = 1, TETE = 2, FINIE = 3 }

 
function C.Depece(ply)
	if not IsValid(ply) then return nil end
	local c = ply:GetNW2Entity("mrp_chasse.depece")
	if IsValid(c) and c.GetEtape and c:GetPreleveur() == ply and c:GetEtape() == C.Etape.PEAU then return c end
end

 
function C.CoupsRequis(e)
	return math.max(2, math.Round(C.Num("depec_coups") * (0.6 + 0.4 * ((e and e.place) or 1))))
end

 
 
hook.Add("SetupMove", "MRP_Chasse.Depecage", function(ply, mv, cmd)
	if not cmd:KeyDown(IN_ATTACK) or not C.Depece(ply) then return end
	mv:SetForwardSpeed(0)
	mv:SetSideSpeed(0)
	mv:SetUpSpeed(0)
end)

