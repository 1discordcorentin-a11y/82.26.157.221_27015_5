-- oink.industries
-- lua source: addons/modernlyrp_glide/lua/autorun/modernlyrp_glide_cameras.lua






AddCSLuaFile()
if not CLIENT then return end

local CAMERAS = {
    ["009"] = { Vector( -256, 0, 61 ), Angle( 4, 0, 0 ) },
    ["135"] = { Vector( -236, 0, 69 ), Angle( 4, 0, 0 ) },
    ["36099"] = { Vector( -245, 0, 60 ), Angle( 4, 0, 0 ) },
    ["599xx"] = { Vector( -245, 0, 56 ), Angle( 4, 0, 0 ) },
    ["arnage"] = { Vector( -292, 0, 78 ), Angle( 4, 0, 0 ) },
    ["camaro17"] = { Vector( -245, 0, 61 ), Angle( 4, 0, 0 ) },
    ["chalengerdemon"] = { Vector( -259, 0, 80 ), Angle( 4, 0, 0 ) },
    ["chargerhellcat"] = { Vector( -245, 0, 59 ), Angle( 4, 0, 0 ) },
    ["chiron"] = { Vector( -245, 0, 59 ), Angle( 4, 0, 0 ) },
    ["cobaltss"] = { Vector( -225, 0, 63 ), Angle( 4, 0, 0 ) },
    ["corvete14"] = { Vector( -245, 0, 61 ), Angle( 4, 0, 0 ) },
    ["corvete20"] = { Vector( -245, 0, 61 ), Angle( 4, 0, 0 ) },
    ["cumtinentalsuperpuper"] = { Vector( -271, 0, 78 ), Angle( 4, 0, 0 ) },
    ["dart68"] = { Vector( -245, 0, 53 ), Angle( 4, 0, 0 ) },
    ["dirt_s_larock_sprinter"] = { Vector( -229, 0, 68 ), Angle( 4, 0, 0 ) },
    ["dirt_s_zenden_cup"] = { Vector( -239, 0, 67 ), Angle( 4, 0, 0 ) },
    ["eldorado"] = { Vector( -245, 0, 60 ), Angle( 4, 0, 0 ) },
    ["exid_1982_ford_e_150_commercial_van"] = { Vector( -287, 0, 71 ), Angle( 4, 0, 0 ) },
    ["exid_1986_gmc_sierra"] = { Vector( -308, 0, 46 ), Angle( 4, 0, 0 ) },
    ["exid_1987_jeep_wrangler"] = { Vector( -255, 0, 56 ), Angle( 4, 0, 0 ) },
    ["exid_1992_harley_davidson_fat_boy_lo_vintage"] = { Vector( -178, 0, 56 ), Angle( 4, 0, 0 ) },
    ["exid_2002_ford_f_250"] = { Vector( -327, 0, 71 ), Angle( 4, 0, 0 ) },
    ["focusst"] = { Vector( -225, 0, 61 ), Angle( 4, 0, 0 ) },
    ["fusion"] = { Vector( -245, 0, 59 ), Angle( 4, 0, 0 ) },
    ["glide_mt07"] = { Vector( -168, 0, 43 ), Angle( 4, 0, 0 ) },
    ["glide_mt25"] = { Vector( -163, 0, 43 ), Angle( 4, 0, 0 ) },
    ["gt17"] = { Vector( -245, 0, 61 ), Angle( 4, 0, 0 ) },
    ["gtav_cheval_marshall"] = { Vector( -415, 0, 115 ), Angle( 4, 0, 0 ) },
    ["gtav_vapid_liberator"] = { Vector( -382, 0, 117 ), Angle( 4, 0, 0 ) },
    ["honcivicmugen"] = { Vector( -216, 0, 70 ), Angle( 4, 0, 0 ) },
    ["honcivicvti"] = { Vector( -226, 0, 66 ), Angle( 4, 0, 0 ) },
    ["honfit"] = { Vector( -216, 0, 70 ), Angle( 4, 0, 0 ) },
    ["honnsx17"] = { Vector( -253, 0, 54 ), Angle( 4, 0, 0 ) },
    ["impala64"] = { Vector( -259, 0, 57 ), Angle( 4, 0, 0 ) },
    ["jagcx75"] = { Vector( -245, 0, 66 ), Angle( 4, 0, 0 ) },
    ["koeageraone1"] = { Vector( -264, 0, 70 ), Angle( 4, 0, 0 ) },
    ["laferrari"] = { Vector( -234, 0, 45 ), Angle( 4, 0, 0 ) },
    ["lamhuracan14"] = { Vector( -258, 0, 69 ), Angle( 4, 0, 0 ) },
    ["lamreuvelto23"] = { Vector( -263, 0, 64 ), Angle( 4, 0, 0 ) },
    ["lamsestoelemento10"] = { Vector( -245, 0, 64 ), Angle( 4, 0, 0 ) },
    ["lamurus18"] = { Vector( -283, 0, 76 ), Angle( 4, 0, 0 ) },
    ["m330"] = { Vector( -235, 0, 62 ), Angle( 4, 0, 0 ) },
    ["m4"] = { Vector( -246, 0, 70 ), Angle( 4, 0, 0 ) },
    ["m590"] = { Vector( -236, 0, 69 ), Angle( 4, 0, 0 ) },
    ["mustang500"] = { Vector( -245, 0, 60 ), Angle( 4, 0, 0 ) },
    ["q7"] = { Vector( -272, 0, 60 ), Angle( 4, 0, 0 ) },
    ["r818"] = { Vector( -245, 0, 56 ), Angle( 4, 0, 0 ) },
    ["ramsrt10"] = { Vector( -304, 0, 71 ), Angle( 4, 0, 0 ) },
    ["raptorsvt"] = { Vector( -333, 0, 177 ), Angle( 4, 0, 0 ) },
    ["shelbyomni"] = { Vector( -225, 0, 56 ), Angle( 4, 0, 0 ) },
    ["spark"] = { Vector( -205, 0, 59 ), Angle( 4, 0, 0 ) },
    ["tt"] = { Vector( -225, 0, 64 ), Angle( 4, 0, 0 ) },
    ["veronss"] = { Vector( -245, 0, 61 ), Angle( 4, 0, 0 ) },
    ["vipersrt10"] = { Vector( -245, 0, 54 ), Angle( 4, 0, 0 ) },
    ["x5"] = { Vector( -290, 0, 53 ), Angle( 4, 0, 0 ) },
}

hook.Add( "PreRegisterSENT", "ModernlyRP.GlideCameras", function( ENT, class )
    local c = CAMERAS[class]
    if not c then return end
    ENT.CameraOffset = c[1]
    ENT.CameraAngleOffset = c[2]
end )

