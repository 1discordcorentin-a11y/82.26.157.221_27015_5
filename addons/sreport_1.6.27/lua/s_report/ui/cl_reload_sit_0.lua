-- oink.industries
-- lua source: addons/sreport_1.6.27/lua/s_report/ui/cl_reload_sit.lua
local reload_font, gap = slib.createFont("Roboto", 18), slib.getTheme("margin")
local add_ico, remove_ico = Material("sreport/plus.png", "smooth noclamp"), Material("sreport/return.png", "smooth noclamp")
local ico_size = slib.getScaledSize(22, "y")
local green_col, red_col = Color(40,200,40), Color(200,40,40)

local w, h, y_offset = ScrW(), ScrH(), ico_size

local pressed, shouldDraw

hook.Add("HUDPaint", "sR:ReloadToSit", function()
    local lply = LocalPlayer()

    if !shouldDraw or !IsValid(lply) or !sReport.HasPermission(lply, "sReport_Sit") then return end
    if !input.IsMouseDown(MOUSE_LEFT) then return end

    local activeWep = lply:GetActiveWeapon()

    if !IsValid(activeWep) then return end

    local holdPly = activeWep:GetNWEntity("sR:PickedupPly")

    if !IsValid(holdPly) then return end

    local add_to_sit = (!sReport.GetNetVar(lply, "sit") and sReport.HasPermission(lply, "sReport_Sit"))

    if !add_to_sit and !sReport.hasSitPerms(lply, sReport.GetNetVar(lply, "sit")) then return end

    if input.IsKeyDown(KEY_R) then
        if !pressed then
            net.Start("sReport:Networking")

            if add_to_sit then
                net.WriteUInt(4, 3)
                net.WriteEntity(holdPly)
            else
                net.WriteUInt(2, 3)
                net.WriteUInt(2, 2)
                net.WriteString(holdPly:IsBot() and holdPly:EntIndex() or holdPly:SteamID64())
            end

            net.SendToServer()
        end

        pressed = true
    else
        pressed = false
    end

    surface.SetDrawColor(add_to_sit and green_col or red_col)
    surface.SetMaterial(add_to_sit and add_ico or remove_ico)
    surface.DrawTexturedRect(w * .5 - ico_size * .5, h * .5 + y_offset, ico_size, ico_size)

    draw.SimpleText(add_to_sit and slib.getLang("sreport", sReport.config.language, "add_to_sit") or slib.getLang("sreport", sReport.config.language, "remove_from_sit"), reload_font, w * .5, h * .5 + gap * 3 + ico_size + y_offset, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end)

hook.Add("PlayerSwitchWeapon", "sR:UpdateReloadToSit", function(ply, _, wep)
    shouldDraw = ply == LocalPlayer() and wep:GetClass() == "weapon_physgun"
end)
