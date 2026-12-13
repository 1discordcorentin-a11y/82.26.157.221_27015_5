-- oink.industries
-- lua source: addons/sreport_1.6.27/lua/s_report/ui/cl_report_popup.lua
sReport = sReport or {} 

local report_w = slib.getScaledSize(260, "x")
local gap = slib.getTheme("margin")
local textcol, maincol, maincol_12, textcolor_60, white_transparacy_col = slib.getTheme("textcolor"), slib.getTheme("maincolor"), slib.getTheme("maincolor", 12), slib.getTheme("textcolor", -60), Color(255,255,255,100)
local maincol_12_200, maincol_0_240 = table.Copy(maincol_12), table.Copy(maincol)
local green_col, red_col, warning_col, border_offender_col = Color(0,200,0), Color(200,0,0), Color(200,0,0,70), Color(200,0,0)
local closed_reports_col, open_reports_col = Color(74, 222, 128), Color(250, 204, 21)
local open_lock_ico, closed_lock_ico, warning_ico, unclaim_ico, check_ico, claim_ico, info_ico, staff_ico = Material("sReport/open-lock.png", "smooth"), Material("sReport/closed-lock.png", "smooth"), Material("sReport/warning64.png", "smooth"), Material("sReport/unclaim.png", "smooth"), Material("sReport/check.png", "smooth"), Material("sReport/claim.png", "smooth"), Material("sReport/information.png", "smooth"), Material("sReport/shield32.png")
local scroll_bg = slib.getTheme("accentcolor")
scroll_bg.a = 150
maincol_12_200.a = 200
maincol_0_240.a = 240

local ticketH, topBarH = slib.getScaledSize(105, "y"), slib.getScaledSize(22, "y")
local detailsH = slib.getScaledSize(32, "y")
local scrollW = 12

local getChildrenTree

getChildrenTree = function(pnl)
    local childs = {}

    for k,v in ipairs(pnl:GetChildren()) do
        table.insert(childs, v)

        if v:HasChildren() then
            for k,v in ipairs(getChildrenTree(v)) do
                table.insert(childs, v)
            end
        end
    end

    return childs
end

local function isHoveredWithinBounds(pnl)
    if !vgui.CursorVisible() then return false end

    local hovered = pnl:IsHovered()

    if !hovered then
        pnl.childrenTree = pnl.childrenTree or getChildrenTree(pnl)

        for k,v in ipairs(pnl.childrenTree) do
            if v:IsHovered() then
                hovered = true

                break
            end
        end
    end

    return hovered
end

if IsValid(sReport.reports_list) then sReport.reports_list:Remove() end

local function createReportsList()
    local ico_size = topBarH * .7
    local status_font = slib.createFont("Roboto", 17)

    sReport.reports_list = vgui.Create("EditablePanel")
    sReport.reports_list:SetPos(sReport.config.move_popups_to_right and ScrW() - report_w - gap * 2 or gap * 2, gap * 2)
    sReport.reports_list:SetSize(report_w, (ticketH + gap * 2 - topBarH) * 6 + topBarH + detailsH)
    sReport.reports_list.childsHeight = 0
    sReport.reports_list.ticketsOpen = 0
    sReport.reports_list.ticketsClaimed = 0
        
    sReport.reports_list.updateStatus = function()
        sReport.reports_list.ticketsClaimed = 0
        sReport.reports_list.ticketsOpen = 0

        for k,v in ipairs(sReport.reports) do
            if v.claimed then
                sReport.reports_list.ticketsClaimed = sReport.reports_list.ticketsClaimed + 1
            else
                sReport.reports_list.ticketsOpen = sReport.reports_list.ticketsOpen + 1
            end
        end

        if sReport.reports_list.ticketsClaimed <= 0 and sReport.reports_list.ticketsOpen <= 0 then
            sReport.reports_list.scrollpanel.HasTickets = false
        end
    end


    sReport.reports_list.Paint = function(s, w, h)
        if !s.scrollpanel.HasTickets or (!vgui.CursorVisible() and (!sReport.config.reports_ui or !sReport.config.reports_ui["show_details_no_cursor"])) then return end
        
        surface.SetFont(status_font)
        local ticketsHasW = surface.GetTextSize(s.ticketsOpen)
        local ticketsClaimedW = surface.GetTextSize(s.ticketsClaimed)

        local iconGap = gap * 4
        local totalW = ticketsHasW + ticketsClaimedW + iconGap + ico_size * 2
        local xPos, yPos = w * .5 - totalW * .5, s.childsHeight + gap * 2

        surface.SetDrawColor(open_reports_col)
        surface.SetMaterial(open_lock_ico)
        surface.DrawTexturedRect(xPos, yPos, ico_size, ico_size)

        draw.SimpleText(s.ticketsOpen, status_font, xPos + ico_size, yPos, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        surface.SetDrawColor(closed_reports_col)
        surface.SetMaterial(closed_lock_ico)
        surface.DrawTexturedRect(xPos + ticketsHasW + ico_size + iconGap, yPos, ico_size, ico_size)

        draw.SimpleText(s.ticketsClaimed, status_font, xPos + ticketsHasW + ico_size * 2 + iconGap, yPos, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    sReport.reports_list.scrollpanel = vgui.Create("DScrollPanel", sReport.reports_list)
    sReport.reports_list.scrollpanel:SetSize(sReport.reports_list:GetWide(), sReport.reports_list:GetTall() - detailsH)
    sReport.reports_list.scrollpanel:GetCanvas().OnSizeChanged = function(_, _, newH)
        sReport.reports_list.childsHeight = math.min(newH + gap, sReport.reports_list.scrollpanel:GetTall() + gap)
    end

    local scr = sReport.reports_list.scrollpanel:GetVBar()
    scr:SetHideButtons(true)
    scr:SetWide(scrollW)

    scr.oldSetUp = scr.SetUp
    scr.SetUp = function(_, barSize, canvasSize)
        sReport.reports_list.scrollpanel.enableScroll = canvasSize > barSize

        if sReport.reports_list.scrollpanel.HasTickets and canvasSize < barSize then
            canvasSize = barSize + 1
        end

        scr:oldSetUp(barSize, canvasSize)
    end

    scr.Paint = function(_, w, h) end    
    scr.btnUp.Paint = function(_, w, h) end
    scr.btnDown.Paint = function(_, w, h) end
    scr.btnGrip.Paint = function(_, w, h)
        if sReport.reports_list.scrollpanel.enableScroll and (vgui.CursorVisible() or (sReport.config.reports_ui and sReport.config.reports_ui["show_scroll_no_cursor"])) then
            draw.RoundedBoxEx(h * .5, w - 4, h * 0.03, 4, h - h * 0.06, scroll_bg, true, true, true, true)
        end
    end

    sReport.reports_list.scrollpanel.Resize = function(w)
        report_w = (w or slib.getScaledSize(250, "x")) + gap * 2

        if sReport.config.move_popups_to_right then
            sReport.reports_list.scrollpanel:SetPos(ScrW() - report_w - gap * 2, gap * 2)
        end

        sReport.reports_list.scrollpanel:SetWide(report_w)
        sReport.reports_list:SetWide(report_w)

        for k,v in ipairs(sReport.reports_list.scrollpanel:GetChildren()) do
            if !IsValid(v) or !v.Resized then continue end

            v.Resized()
        end
    end
end

sReport.AddTicket = function(report_id)
    sReport.reports_list:MoveToFront()
    
    local ticket_data = sReport.reports[report_id]

    if !IsValid(ticket_data.reporter) then return end
    
    local offender_nick, reporter_nick, offender_sid64, reporter_sid64 = IsValid(ticket_data.offender) and ticket_data.offender:Nick() or slib.getLang("sreport", sReport.config.language, "no_offender"), ticket_data.reporter:Nick(), IsValid(ticket_data.offender) and ticket_data.offender:SteamID64(), ticket_data.reporter:SteamID64()
    local title_font, sid_font, comment_font = slib.createFont("Roboto", 17), slib.createFont("Roboto", 12), slib.createFont("Roboto", 13)

    surface.SetFont(title_font)
    local offender_nick_w, offender_nick_h = surface.GetTextSize(offender_nick)

    local avatar_size = slib.getScaledSize(45, "y")
    local ico_size = topBarH * .7

    surface.SetFont(title_font)
    local normal_w = surface.GetTextSize(reporter_nick.." - "..(sReport.config.reasons[ticket_data.reason] or sReport.config.reasons[#sReport.config.reasons]))

    if normal_w + gap * 6 + ico_size * 2 > report_w then
        sReport.reports_list.scrollpanel.Resize(normal_w + gap * 6 + ico_size * 2)
    end

    local report = vgui.Create("EditablePanel", sReport.reports_list.scrollpanel)
    report:Dock(TOP)
    report:DockMargin(0,0,0,gap * 2)
    report:SetTall(ticketH - topBarH)
    report.Paint = function(s, w, h)
        local isHovered = isHoveredWithinBounds(s)
        surface.SetDrawColor(isHovered and maincol or maincol_0_240)
        surface.DrawRect(0, 0, w, h)

        surface.SetDrawColor(isHovered and maincol_12 or maincol_12_200)
        surface.DrawRect(0, 0, w, topBarH)

        draw.SimpleText(reporter_nick.." - "..(sReport.config.reasons[ticket_data.reason] or sReport.config.reasons[#sReport.config.reasons]), title_font, gap * 2 + ico_size, topBarH * .5, textcol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        local claimed = sReport.reports[report_id] and sReport.reports[report_id].claimed

        if IsValid(claimed) and claimed != LocalPlayer() then
            surface.SetDrawColor(color_white)
            surface.SetMaterial(staff_ico)
            surface.DrawTexturedRect(gap, topBarH * 1.5 - ico_size * .5, ico_size, ico_size)

            draw.SimpleText(claimed:Nick(), title_font, gap * 2 + ico_size, topBarH * 1.5, textcol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local wanted_col = !claimed and red_col or green_col

        surface.SetDrawColor(color_white)
        surface.SetMaterial(!claimed and open_lock_ico or closed_lock_ico)
        surface.DrawTexturedRect(gap, topBarH * .5 - ico_size * .5, ico_size, ico_size)

        if IsValid(claimed) and claimed != LocalPlayer() then return end

        draw.SimpleText(offender_nick, title_font, gap * 4 + avatar_size, topBarH + gap * 5, textcol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    report.Resized = function()
        report.button_container:SetSize(report_w, topBarH + gap)
        report.button_container:SetPos(0, ticketH - report.button_container:GetTall())
        report.claimbutton:SetPos(report_w - topBarH, 0)
    end

    report.uncollapsed_h = ticketH - topBarH
    report.collapsed_h = ticketH
    report.topbar_h = topBarH

    local avatar = vgui.Create(IsValid(ticket_data.offender) and "AvatarImage" or "EditablePanel", report)
    avatar:SetPos(gap * 2, topBarH + gap * 2)
    avatar:SetSize(avatar_size, avatar_size)
    if IsValid(ticket_data.offender) then
        avatar:SetPlayer(ticket_data.offender, 64)
        avatar.PaintOver = function(s,w,h)
            surface.SetDrawColor(warning_col)
            surface.DrawRect(0,0,2,h)
            surface.DrawRect(w - 2,0,2,h)
            surface.DrawRect(2,0,w-4,2)
            surface.DrawRect(2,h -2,w-4,2)
        end
    else
        avatar.PaintOver = function(s,w,h)
            local ico_size = h * .7

            surface.SetDrawColor(maincol_12_200)
            surface.DrawRect(0,0,w,h)

            surface.SetDrawColor(color_white)
            surface.SetMaterial(info_ico)
            surface.DrawTexturedRect(w * .5 - ico_size * .5, h * .5 - ico_size * .5, ico_size, ico_size)
        end
    end

    report.avatar = avatar

    local parsed_comment

    local comment_container = vgui.Create("EditablePanel", report)
    comment_container:SetSize(sReport.reports_list.scrollpanel:GetWide() - avatar_size - gap * 6, ticketH - topBarH * 2 - gap * 2)
    comment_container:SetPos(gap * 4 + avatar_size, topBarH + gap * 2 + offender_nick_h)
    comment_container:SetMouseInputEnabled(false)
    comment_container.Paint = function(s,w,h)
        parsed_comment:Draw(0, 0, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    parsed_comment = markup.Parse("<colour=255,255,255><font="..comment_font..">"..ticket_data.comment.."</font></colour>", comment_container:GetWide())

    local button_container = vgui.Create("EditablePanel", report)
    button_container:SetSize(report_w, topBarH + gap)
    button_container:SetPos(0, ticketH - button_container:GetTall())
    button_container:DockPadding(0,gap,gap,gap)
    button_container.Paint = function(s,w,h)
        surface.SetDrawColor(isHoveredWithinBounds(report) and maincol_12 or maincol_12_200)
        surface.DrawRect(0,0,w,h)
    end

    report.button_container = button_container

    button_container.AddButton = function(name, func, dock)
        local button = vgui.Create("SButton", button_container)
        button:Dock(dock or LEFT)
        button:DockMargin(gap,0,0,0)
        button:setTitle(isfunction(name) and name() or name)
        button.DoClick = function()
            func(IsValid(ticket_data.offender) and ticket_data.offender or ticket_data.reporter, offender_sid64 or reporter_sid64)
        end

        if isfunction(name) then
            button.PaintOver = function(s,w,h)
                s:setTitle(name())
            end
        end

        return button
    end

    button_container.AddButton(function() return sReport.IsSitActive and slib.getLang("sreport", sReport.config.language, "end_sit") or slib.getLang("sreport", sReport.config.language, "sit") end, function() net.Start("sReport:Networking") net.WriteUInt(2, 3) net.WriteUInt(0, 2) net.WriteUInt(report_id, 16) net.SendToServer() end)
    
    if IsValid(ticket_data.offender) then
        button_container.AddButton(function() return (IsValid(ticket_data.offender) and ticket_data.offender:IsFlagSet(FL_FROZEN)) and slib.getLang("sreport", sReport.config.language, "unfreeze") or slib.getLang("sreport", sReport.config.language, "freeze") end, sReport.toggleFreeze)
        button_container.AddButton(slib.getLang("sreport", sReport.config.language, "ban"), sReport.ban)
        button_container.AddButton(slib.getLang("sreport", sReport.config.language, "kick"), sReport.kick)
    end

    button_container.AddButton(slib.getLang("sreport", sReport.config.language, "bring"), function() sReport.bring(IsValid(ticket_data.offender) and ticket_data.offender or ticket_data.reporter) end)
    button_container.AddButton(slib.getLang("sreport", sReport.config.language, "goto"), function() sReport.goto(IsValid(ticket_data.offender) and ticket_data.offender or ticket_data.reporter) end)

    report.button_container = button_container

    local button_size = topBarH * .6

    report.claimbutton = vgui.Create("SButton", report)
    report.claimbutton:SetSize(topBarH, topBarH)
    report.claimbutton:SetPos(report_w - topBarH - scrollW, 0)
    report.claimbutton.Paint = function(s, w, h)
        local claimedMe = ticket_data.claimed == LocalPlayer()

        surface.SetDrawColor(slib.lerpColor(s, s:IsHovered() and color_white or white_transparacy_col, 2))
        surface.SetMaterial(claimedMe and check_ico or claim_ico)
        surface.DrawTexturedRect(w * .5 - button_size * .5,h * .5 - button_size * .5,button_size,button_size)
    end

    report.claimbutton.DoClick = function()
        net.Start("sReport:Networking")
        net.WriteUInt(1, 3)
        net.WriteUInt(report_id, 16)
        net.SendToServer()
    end

    sReport.report_panels[report_id] = report

    surface.PlaySound("ui/hint.wav")

    sReport.reports_list.scrollpanel.HasTickets = true

    return report
end

hook.Add("Think", "sR:InitReportsList", function()
    if vgui.Exists("DScrollPanel") then
        createReportsList()

        hook.Remove("Think", "sR:InitReportsList")
    end
end)

hook.Add("sR:ReportNetworked", "sR:RecalculateTicketListHeight", function()
    sReport.reports_list.updateStatus()
end)
