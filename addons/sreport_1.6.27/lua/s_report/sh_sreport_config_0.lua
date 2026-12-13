-- oink.industries
-- lua source: addons/sreport_1.6.27/lua/s_report/sh_sreport_config.lua
sReport = sReport or {}

sReport.config = sReport.config or {}

 
 
 
 
 
 

sReport.config.reasons = {"RDM", "FailRP", "NLR", "RDA", "Other"}  

sReport.config.no_player_reasons = {  
    ["Other"] = true,
}

sReport.config.prefix = "[sReport] "   

sReport.config.chat_prefix = {Color(0,255,179), "[sReport] "}  

sReport.config.cooldown = 120  

sReport.config.char_limit = {  
    min = 5,
    max = 60
}

sReport.config.language = "en"  

sReport.config.close_after_report = 5  

sReport.config.prevent_push_offender = true  

sReport.config.move_popups_to_right = false  

sReport.config.reports_ui = {
    ["show_scroll_no_cursor"] = true,  
    ["show_details_no_cursor"] = true,  
}

sReport.config.max_reports = 1  

sReport.config.disable_rating = false  

sReport.config.sit_invite_keys = {  
    ["accept"] = {"[F8]", KEY_F8},
    ["decline"] = {"[F7]", KEY_F7}
}

sReport.config.force_movetype_on_endsit = true  

sReport.config.no_teleport_sit = false  

sReport.config.force_cooldown_reload_sit = 3  
sReport.config.force_cooldown_reload_sit_add_points = 5  

sReport.config.force_cooldown_command_sit = 3  
sReport.config.force_cooldown_command_add_points = 5  

sReport.config.close_sit_afk = 0  

sReport.config.debug = false  

 
 
 
 
 
 

sReport.config.chat_commands = {  
    ["@%s"] = "sreport_menu",
    ["!report"] = "sreport_menu",
    ["/report"] = "sreport_menu",
    
    ["!reportadmin"] = {"sreport_admin", "sReport_AdminMenu"},
    ["/reportadmin"] = {"sreport_admin", "sReport_AdminMenu"},
    
    ["!sreport"] = {"sreport_admin", "sReport_AdminMenu"},
    ["/sreport"] = {"sreport_admin", "sReport_AdminMenu"},
    
    ["!sreportactive"] = {"sreport_activemenu", "sReport_AdminMenu"},
    ["/sreportactive"] = {"sreport_activemenu", "sReport_AdminMenu"},
    ["!activereports"] = {"sreport_activemenu", "sReport_AdminMenu"},
    ["/activereports"] = {"sreport_activemenu", "sReport_AdminMenu"},
    ["!activesits"] = {"sreport_activemenu", "sReport_AdminMenu"},
    ["/activesits"] = {"sreport_activemenu", "sReport_AdminMenu"},

    ["!sreport_setsitpos%s"] = "sreport_setsitpos",
    ["!sreport_addsitpos%s"] = "sreport_addsitpos",
    ["/sreport_setsitpos%s"] = "sreport_setsitpos",
    ["/sreport_addsitpos%s"] = "sreport_addsitpos",
    ["!sreport_clearsitpos%s"] = "sreport_clearsitpos",
    ["/sreport_clearsitpos%s"] = "sreport_clearsitpos",
}

sReport.config.sits_command = {  
    ["!sit"] = true,
    ["/sit"] = true,
}


 
 
 
 
 
 

sReport.config.permissions = {  
    ["sReport_Popup"] = {  
        ["superadmin"] = true,
        ["owner"] = true
    },
    ["sReport_AdminMenu"] = {  
        ["superadmin"] = true,
        ["owner"] = true
    },
    ["sReport_ActiveMenu"] = {  
        ["superadmin"] = true,
        ["owner"] = true
    },
    ["sReport_Sit"] = {  
        ["superadmin"] = true,
        ["owner"] = true
    },
    ["sReport_CreateReport"] = {  
        ["*"] = true,
    },
    ["sReport_ManageSitPos"] = {  
        ["superadmin"] = true,
        ["owner"] = true
    },
    ["sReport_ManageOwnSitPos"] = {  
        ["superadmin"] = true,
        ["owner"] = true
    },
    ["sReport_ForceJoinSit"] = {  
        ["superadmin"] = true,
        ["owner"] = true
    }
}

hook.Add("loadCustomDarkRPItems", "sR:RegisterJobPerms", function()
    sReport.config.job_permissions = {  
         
         
         
         
         
         
         
         
         
         
         
         
         
         
         
         
         
         
         
         
         
    }
end)
