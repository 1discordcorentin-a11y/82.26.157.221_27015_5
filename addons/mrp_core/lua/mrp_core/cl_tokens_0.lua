-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_tokens.lua

































local C = Color

 
 
 

MRP.Brand = {
	Ink    = C( 15,  15,  20),  
	Paper  = C(249, 247, 246),  
	Peach  = C(245, 162, 125),  
	Coral  = C(237, 107,  82),  

	 
	CoralInk = C(196,  71,  47),  

	




	Sky    = C(245, 162, 125),  
	Cyan   = C(241, 134, 103),  
	Blue   = C(237, 107,  82),  
	Deep   = C(217,  86,  62),  
	Violet = C(245, 162, 125),  
	White  = C(249, 247, 246),  
}

 
 
 
 
 
 

local PALETTE = {
	 
	Primary       = { 237, 107,  82 },
	PrimaryHover  = { 241, 128, 101 },
	PrimaryActive = { 217,  86,  62 },
	PrimarySoft   = { 237, 107,  82, 38 },
	PrimaryEdge   = { 245, 162, 125, 120 },

	 
	Accent        = { 245, 162, 125 },
	Violet        = { 245, 162, 125 },    
	Cyan          = { 241, 134, 103 },    

	 
	Sunken        = { 11,  11,  15 },
	Base          = { 15,  15,  20 },
	Surface       = { 22,  22,  28 },
	SurfaceHover  = { 29,  29,  36 },
	Elevated      = { 29,  29,  36 },
	Overlay       = { 38,  38,  46 },
	 
	Scrim         = { 15,  15,  20, 0 },

	 
	Border        = { 38,  38,  46 },
	BorderSoft    = { 38,  38,  46, 140 },
	BorderStrong  = { 51,  51,  60 },

	 
	Text          = { 249, 247, 246 },
	TextSoft      = { 201, 197, 195 },
	TextMuted     = { 154, 150, 154 },
	TextDisabled  = { 93,  91,  98 },
	TextInverse   = { 15,  15,  20 },
	TextOnBrand   = { 15,  15,  20 },

	 
	 
	Success       = { 63,  191, 134 },
	SuccessSoft   = { 63,  191, 134, 40 },
	Warning       = { 240, 192,  96 },
	WarningSoft   = { 240, 192,  96, 38 },
	Danger        = { 240,  68,  90 },
	DangerSoft    = { 240,  68,  90, 38 },
	Info          = { 142, 166, 255 },
	InfoSoft      = { 142, 166, 255, 38 },

	ControlBg      = { 29,  29,  36 },
	ControlBgHover = { 38,  38,  46 },

	




	HoverWash     = { 38,  38,  46, 255 },
	PressWash     = { 51,  51,  60, 255 },

	Shadow        = { 0, 0, 0, 255 },
}

 
 
 

MRP.Color = MRP.Color or {}

 
MRP.Color.Transparent = C(0, 0, 0, 0)
MRP.Color.White       = C(255, 255, 255)
MRP.Color.Black       = C(0, 0, 0)
MRP.Color.Ink         = C(15, 15, 20)
MRP.Color.Paper       = C(249, 247, 246)

 
 
 
MRP.Color.Money  = C(34, 168, 110)
MRP.Color.Debt   = C(240, 68, 90)
MRP.Color.Wanted = C(240, 68, 90)
MRP.Color.Armor  = C(142, 166, 255)
MRP.Color.Health = C(237, 107, 82)
MRP.Color.Hunger = C(240, 192, 96)
 
 
MRP.Color.Poison = C(124, 214, 52)
 
 
MRP.Color.Coin = MRP.Color.Coin or {}
MRP.Color.Coin.rouge = C(226, 58, 62)
MRP.Color.Coin.bleu  = C(52, 120, 230)

 
 
 
MRP.Color.OverlayBg     = C(15, 15, 20, 230)
MRP.Color.OverlayRaise  = C(38, 38, 46, 240)

 
 
MRP.Color.OverlayGlass  = C(15, 15, 20, 200)
MRP.Color.OverlayBorder = C(249, 247, 246, 22)
MRP.Color.OverlayTrack  = C(249, 247, 246, 40)
MRP.Color.OverlayText   = C(249, 247, 246)
MRP.Color.OverlaySoft   = C(217, 213, 211)
MRP.Color.OverlayMuted  = C(154, 150, 154)

 
 
MRP.Color.OverlayInk    = C(15, 15, 20)

 
 
MRP.Color.Cinema        = C(8, 8, 11)

 
 
 
 
 
 
 
 
 
 

local function stop(col, pos) return { col = col, pos = pos } end

MRP.Grad = MRP.Grad or {}

MRP.Grad.Brand = {
	angle = 45,
	stop(MRP.Brand.Peach, 0.00),
	stop(MRP.Brand.Coral, 1.00),
}

 
MRP.Grad.Ruban = MRP.Grad.Brand

 
MRP.Grad.Aurora = MRP.Grad.Brand

 
MRP.Grad.Action = {
	angle = 45,
	stop(MRP.Brand.Peach, 0.00),
	stop(MRP.Brand.Coral, 1.00),
}

 
MRP.Grad.ActionHover = {
	angle = 45,
	stop(C(247, 180, 148), 0.00),
	stop(C(241, 130, 108), 1.00),
}

MRP.Grad.Success = { angle = 45, stop(C(102, 214, 163), 0), stop(C(47, 168, 115), 1) }
MRP.Grad.Warning = { angle = 45, stop(C(246, 210, 128), 0), stop(C(226, 166, 52), 1) }
MRP.Grad.Danger  = { angle = 45, stop(C(246, 112, 128), 0), stop(C(214, 44, 68), 1) }
MRP.Grad.Money   = { angle = 45, stop(C(102, 214, 163), 0), stop(C(34, 168, 110), 1) }

 
 
 
MRP.Grad.Steel   = { angle = 45, stop(C(206, 212, 222), 0), stop(C(142, 152, 170), 1) }

 
 
 
MRP.Grad.Gold   = { angle = 45, stop(C(250, 216, 124), 0), stop(C(214, 160, 48), 1) }
MRP.Grad.Silver = { angle = 45, stop(C(228, 232, 240), 0), stop(C(162, 170, 186), 1) }
MRP.Grad.Bronze = { angle = 45, stop(C(234, 174, 126), 0), stop(C(178, 110, 66), 1) }
MRP.Grad.Podium = { MRP.Grad.Gold, MRP.Grad.Silver, MRP.Grad.Bronze }

MRP.Grad.SuccessHover = { angle = 45, stop(C(130, 222, 180), 0), stop(C(80, 184, 138), 1) }
MRP.Grad.DangerHover  = { angle = 45, stop(C(248, 138, 152), 0), stop(C(222, 82, 102), 1) }

 
 
MRP.Grad.Health = { angle = 0, stop(MRP.Brand.Peach, 0), stop(MRP.Brand.Coral, 1) }
MRP.Grad.Armor  = { angle = 0, stop(C(176, 192, 255), 0), stop(C(126, 150, 246), 1) }
MRP.Grad.Hunger = { angle = 0, stop(C(246, 210, 128), 0), stop(C(232, 176, 70), 1) }







MRP.Grad.Rarity = {
	[1] = { angle = 45, stop(C(184, 180, 182), 0), stop(C(141, 137, 140), 1) },
	[2] = { angle = 45, stop(C(127, 224, 176), 0), stop(C(63, 191, 134), 1) },
	[3] = { angle = 45, stop(C(156, 194, 255), 0), stop(C(90, 142, 240), 1) },
	[4] = { angle = 45, stop(C(199, 173, 255), 0), stop(C(150, 112, 240), 1) },
	[5] = { angle = 45, stop(C(255, 215, 116), 0), stop(C(226, 165, 42), 1) },
}

MRP.Color.Rarity = {
	[1] = C(161, 157, 159),
	[2] = C(99, 210, 155),
	[3] = C(111, 168, 255),
	[4] = C(178, 146, 255),
	[5] = C(245, 193, 78),
}

 
 
 
MRP.Grad.Veil = {
	angle = 90,
	stop(C(15, 15, 20, 0),   0.00),
	stop(C(15, 15, 20, 210), 1.00),
}

 
 
 
 
 
 
 
MRP.Dim = { Color = C(15, 15, 20), Alpha = 0.5, In = 0.9 }

 
MRP.Grad.CinemaShade = { angle = 90, stop(C(8, 8, 11, 0), 0), stop(C(8, 8, 11, 170), 1) }

 
 
 
MRP.Grad.Surface = { angle = 90, stop(C(22, 22, 28), 0), stop(C(22, 22, 28), 1) }
MRP.Grad.Window  = { angle = 90, stop(C(15, 15, 20), 0), stop(C(15, 15, 20), 1) }







MRP.Ambient = {
	dark = {
		base  = C(15, 15, 20),
		blobs = { C(237, 107, 82, 140), C(245, 162, 125, 100), C(70, 62, 96, 180) },
	},
	Size  = 0.62,    
	Drift = 0.07,    
	Speed = 0.05,    
}

 
 
 
 
 
 
 






MRP.Radius = {
	None = 0,
	XS   = 4,
	SM   = 6,
	MD   = 8,
	LG   = 10,
	XL   = 14,
	XXL  = 18,
	Pill = 999,
}









MRP.Spark = {
	Size  = 44,
	Small = 26,
	DX    = -54,
	DY    = -52,
	 
	Tiny  = 13,
}







MRP.HudScale = 1.35

 
 
function MRP.SH(px)
	return MRP.S(px * MRP.HudScale * (MRP.HudFit and MRP.HudFit() or 1))
end

 
 
MRP.LogoSize = {
	Screen = 96,
	Menu   = 64,
	Hud    = 48,
	Min    = 48,
}

MRP.Space = {
	[0] = 0,
	XXS = 3,
	XS  = 6,
	SM  = 11,
	MD  = 16,
	LG  = 23,
	XL  = 32,
	XXL = 44,
	Huge = 64,
}

MRP.Stroke = {
	Hair   = 1,
	Thin   = 2,
	Medium = 3,
	Thick  = 4,
}

 
 
 

 
MRP.Elevation = {
	 
	 
	 
	None   = { spread = 0, alpha = 0 },
	Low    = { spread = 0, alpha = 0 },
	Medium = { spread = 0, alpha = 0 },
	High   = { spread = 0, alpha = 0 },
	Modal  = { spread = 0, alpha = 0 },

	











	World  = { spread = 0,  alpha = 0  },
}

 
 
MRP.Duration = {
	Instant = 0.08,
	Fast    = 0.16,
	Base    = 0.26,
	Slow    = 0.42,
}






MRP.VifStyle = {
	FrameOpen = 0.24, FrameFade = 0.12, FrameDY = 16, FrameScale = 0.955,
	Page = 0.2, PageDY = 12, PageScale = 0.99,
	Item = 0.22, ItemDY = 10, ItemScale = 0.95,
	Stagger = 0.022, StaggerMax = 0.16, CascadeWindow = 0.5,
	Menu = 0.16, MenuScale = 0.92,
	Press = 0.05, HoverLift = 0,
	Enter = 0.2, EnterDY = 10, EnterScale = 0.98,

	 
	Plate = {
		 
		 
		Stiffness = 240, Damping = 26,    
		Rise = 12,                        
		Lean = 0.006, LeanMax = 3.5,      
		Pop = 0.3,                        
		PopFrom = 0.85,                   
		TailWidth = 9, TailLength = 11,   
	},

	 
	Fx = {
		SparkBreath = 0.06, SparkSway = 5, SparkHz = 1.6,
		GlintEvery = 3.4, GlintRun = 0.55, GlintWidth = 0.9, GlintColor = Color(255, 255, 255, 70),
		ButtonSpark = 20, ButtonSparkX = 10, ButtonSparkY = 8,
		ConfettiCount = 16, ConfettiSize = 8, ConfettiAlpha = 22, ConfettiDrift = 12,
		CardSpark = 22, PortraitPop = 0.08,
		 
		 
		TabLead = 26, TabTrail = 12, TabPop = 0.45,
		BurstRays = 6, BurstLen = 7, BurstThick = 2.5, BurstTime = 0.4,
	},
}








MRP.HintStyle = {
	KeyH = 17,         
	KeyPadX = 5.5,     
	KeyMin = 17,       
	TextGap = 5,       
	ItemGap = 13,      
	Font = 12.5,       
	KeyFont = 12,      
	Fade = 0.15,       
	Rise = 4,          
	MaxWidth = 0.42,   
	MarginX = 28,      
}







MRP.SceneStyle = {
	Fov = 50,
	 
	Frames = {
		corps  = { z = 37, h = 92 },
		buste  = { z = 52, h = 46 },
		jambes = { z = 22, h = 60 },
		pieds  = { z = 7,  h = 26 },
		tete   = { z = 63, h = 26 },
	},
	 
	 
	Lights = {
		{ dir = Vector(0.75, 0.45, 0.5), col = Vector(0.95, 0.92, 0.88) },   
		{ dir = Vector(0.6, -0.7, 0.1),  col = Vector(0.34, 0.36, 0.42) },   
		{ dir = Vector(-0.8, 0, 0.6),    col = Vector(0.42, 0.42, 0.44) },   
	},
	Ambient = 0.2,
	ZNear = 2, ZFar = 2000,
	 
	Open = 0.9, Move = 0.35,
	 
	 
	 
	 
	Arrive = { Veil = 0.22, Approach = 1.12, Appear = 0.45, SpotsAfter = 0.5, Spots = 0.3, Leave = 0.22 },
	Zoom = { Min = 0.55, Max = 1.3, Step = 0.08 },
	Turn = 0.45,           
	Idle = "idle_all_01",  
	Refresh = 0.5,         
	 
	Spot = { R = 10, RHover = 14, Hit = 18, Ring = 2, Icon = 12, Gap = 24, LabelGap = 10 },
}

 
MRP.Speed = {
	Snap = 24,
	Fast = 15,
	Base = 10,
	Slow = 6,
}









MRP.Cinema = {
	RatioShow = 2.39,    
	Open      = 1.6,     
	Fade      = 0.7,     
	Dissolve  = 0.6,     
	TextIn    = 0.9,     
	TextOut   = 0.6,     
	TextDelay = 0.5,     
	Drift     = 18,      
	TypeRate  = 30,      
	Close     = 0.8,     
	Hold      = 0.9,     
}











MRP.Feed = {
	ScanlineGap   = 4,       
	ScanlineAlpha = 22,
	VignetteAlpha = 190,     
	VignetteSize  = 0.34,    
	NoiseMin      = 10,      
	NoiseMax      = 235,     
	Bracket       = 46,      
	BracketInset  = 44,      
	Reticle       = 18,      
	RecBlink      = 1.0,     
	Transition    = 0.45,    

	 
	 
	Night = { brightness = 0.06, contrast = 1.55, colour = 0, mulr = 0, mulg = 0.35, mulb = 0, addr = 0, addg = 0.05, addb = 0 },
	 
	Day   = { brightness = -0.02, contrast = 1.12, colour = 0.72, mulr = 0, mulg = 0, mulb = 0, addr = 0, addg = 0, addb = 0.01 },
	 
	 
	 
	Thermal     = { brightness = -0.04, contrast = 0.6, colour = 0, mulr = 0, mulg = 0, mulb = 0, addr = 0, addg = 0, addb = 0 },
	ThermalHot  = 1,
	ThermalWarm = 0.68,
}








MRP.Medic = {
	Skin       = C(226, 176, 146),
	SkinShade  = C(198, 146, 116),
	SkinLine   = C(170, 118, 92),
	Blood      = C(150, 18, 28),
	BloodDeep  = C(96, 10, 18),
	BloodFresh = C(198, 34, 40),
	Bone       = C(240, 234, 220),
	BoneShade  = C(206, 196, 176),
	Steel      = C(196, 202, 210),
	SteelDark  = C(118, 126, 138),
	Gauze      = C(248, 246, 242),
	Strap      = C(44, 44, 54),
	Brass      = C(212, 168, 82),
	Thread     = MRP.Brand.Peach,

	SceneW     = 540,     
	SceneH     = 250,
	SilRatio   = 0.42,    

	PoolStart  = 26,      
	PoolMax    = 96,      
	PoolGrow   = 70,      
	PoolEvery  = 2.5,     
	PoolRange  = 1600,    
	DripEvery  = 0.9,     
}







MRP.Device = {
	Canvas   = 640,    
	Lift     = 0.06,   
	Reach    = 96,     
	FullDist = 260,    
	DrawDist = 700,    
	Pad      = 22,     
	Gap      = 12,     
	Button   = 58,     

	 
	 
	 
	Compact     = 360,   
	CompactPad  = 12,
	CompactBar  = 34,    
	CompactFoot = 46,    
	Arrow       = 46,    

	 
	 
	FocusFov    = 40,
	FocusMargin = 1.7,   

	 
	 
	Pointer     = 3.5,   
}








MRP.Dash = {
	Ink    = MRP.Brand.Paper,      
	Off    = C(70, 78, 86),        
	Accent = MRP.Brand.Coral,      
	Speed  = { 64, "bold" },       
	Small  = { 18, "semibold" },   
}












MRP.Book = {
	Cover      = C( 33,  29,  31),    
	CoverEdge  = C( 48,  42,  44),    
	Stitch     = C( 92,  80,  78),    
	Page       = C(243, 237, 226),    
	PageAged   = C(234, 226, 211),    
	PageBlock  = C(219, 209, 191),    
	Gutter     = { C(226, 217, 200), C(214, 204, 186), C(199, 188, 169) },    
	Rule       = C(198, 206, 214),    
	Margin     = C(237, 164, 146),    
	Ink        = C( 34,  30,  32),    
	InkSoft    = C( 74,  68,  66),    
	InkFaint   = C(134, 124, 116),    
	Hover      = C(196,  71,  47),    

	Width      = 1300,    
	Height     = 840,
	CoverPad   = 20,      
	Spine      = 12,      
	BlockStep  = 3,       
	BlockCount = 3,
	GutterBand = 10,      
	PagePad    = 54,      
	RuleGap    = 34,      
	Ribbon     = 22,      
	RibbonDrop = 70,      
	TabHeight  = 42,      
	TabGap     = 6,
	Corner     = 46,      
	Turn       = 0.42,    
}















local function accent(id, name, a, b, mid, ink)
	return { id = id, name = name, grad = { angle = 35, stop(a, 0), stop(b, 1) }, col = mid, ink = ink or C(255, 255, 255) }
end

MRP.Accent = {
	 
	{ id = "brand", name = "ModernlyRP", grad = MRP.Grad.Brand, col = MRP.Brand.Coral, ink = C(15, 15, 20) },
	 
	 
	accent("aurora", "Pêche", C(250, 196, 168), C(240, 140, 100), MRP.Brand.Peach, C(15, 15, 20)),
	accent("azur",      "Azur",      C(120, 186, 255), C(  0, 100, 253), C( 40, 132, 254)),
	accent("lagon",     "Lagon",     C( 94, 234, 212), C(  0, 150, 220), C( 20, 190, 210)),
	accent("menthe",    "Menthe",    C( 52, 216, 170), C( 10, 150, 110), C( 18, 184, 134)),
	accent("citron",    "Citron",    C(200, 240, 100), C( 70, 176,  60), C(128, 204,  70), C(18, 34, 12)),
	accent("soleil",    "Soleil",    C(255, 214, 110), C(226, 140,  22), C(238, 176,  48), C(46, 28, 4)),
	accent("corail",    "Corail",    C(255, 168, 120), C(236,  74,  74), C(246, 116,  92)),
	accent("framboise", "Framboise", C(255, 120, 170), C(206,  30, 110), C(232,  70, 140)),
	accent("lilas",     "Lilas",     C(200, 170, 255), C(120,  86, 246), C(160, 124, 252)),
	accent("indigo",    "Indigo",    C(130, 140, 255), C( 58,  48, 196), C( 92,  92, 236)),
	accent("graphite",  "Graphite",  C(176, 186, 204), C( 84,  94, 116), C(128, 140, 162)),
}

MRP.AccentById = {}
for _, a in ipairs(MRP.Accent) do MRP.AccentById[a.id] = a end









MRP.Phone = {
	Width        = 300,
	Height       = 660,
	Bezel        = 9,      
	Radius       = 46,     
	ScreenRadius = 38,     
	Margin       = 36,     
	Peek         = 0.40,   
	StatusBar    = 30,
	HomeBar      = 24,     
	Dock         = 86,
	Icon         = 54,     
	Label        = 17,     
	Header       = 52,     
	Pad          = 14,     
	Row          = 50,     
	Card         = 18,     

	 
	 
	Spring       = { stiffness = 210, damping = 21 },
	SpringSoft   = { stiffness = 120, damping = 17 },
	AppOpen      = 0.34,
	AppClose     = 0.26,
	PageSlide    = 0.30,
	LongPress    = 0.45,   
	Jiggle       = 1.6,    
	JiggleSpeed  = 14,
	EdgeFlip     = 0.55,   
	Banner       = 4.5,    

	 
	Shapes = {
		{ id = "squircle", name = "Arrondie", r = 0.30 },
		{ id = "cercle",   name = "Ronde",    r = 0.50 },
		{ id = "carre",    name = "Carree",   r = 0.14 },
	},

	






	Frames = {
		{ id = "argent",   name = "Argent",          col = C(226, 228, 232), edge = C(255, 255, 255) },
		{ id = "bleu",     name = "Bleu intense",    col = C( 58,  78, 124), edge = C(110, 130, 176) },
		{ id = "orange",   name = "Orange cosmique", col = C(234, 120,  58), edge = C(255, 170, 120) },
		{ id = "graphite", name = "Graphite",        col = C( 58,  60,  66), edge = C(110, 114, 124) },
		{ id = "accent",   name = "Accent" },
	},
	ScreenEdge = C(4, 4, 6),

	





	Walls = {
		{ id = "aube",    name = "Aube",     grad = { angle = 70, stop(C( 10,  40,  96), 0), stop(C( 34,  88, 190), 0.55), stop(C(120, 196, 250), 1) } },
		{ id = "minuit",  name = "Minuit",   grad = { angle = 80, stop(C(  6,  10,  22), 0), stop(C( 20,  30,  62), 1) } },
		{ id = "aurore",  name = "Aurore",   grad = { angle = 60, stop(C( 20,  24,  70), 0), stop(C( 70,  60, 170), 0.6), stop(C(141, 138, 253), 1) } },
		{ id = "lagon",   name = "Lagon",    grad = { angle = 75, stop(C(  4,  40,  56), 0), stop(C(  0, 120, 150), 0.6), stop(C( 94, 220, 210), 1) } },
		{ id = "braise",  name = "Braise",   grad = { angle = 70, stop(C( 40,  10,  24), 0), stop(C(150,  40,  70), 0.6), stop(C(255, 150, 110), 1) } },
		{ id = "foret",   name = "Forêt",    grad = { angle = 75, stop(C(  6,  28,  22), 0), stop(C( 20,  96,  70), 0.6), stop(C(120, 210, 150), 1) } },
		{ id = "encre",   name = "Encre",    grad = { angle = 90, stop(C( 22,  24,  30), 0), stop(C(  8,   9,  12), 1) } },
		{ id = "nuees",   name = "Nuées",    animated = true, grad = { angle = 80, stop(C(  8,  14,  34), 0), stop(C( 16,  34,  84), 1) },
		  blobs = { C(  0, 168, 245, 150), C(141, 138, 253, 130), C(  0, 100, 253, 140) } },
		{ id = "nebuleuse", name = "Nébuleuse", animated = true, grad = { angle = 80, stop(C( 14,   8,  30), 0), stop(C( 40,  14,  60), 1) },
		  blobs = { C(232,  70, 140, 130), C(141, 138, 253, 140), C(255, 168, 120, 100) } },
		{ id = "abysses", name = "Abysses",  animated = true, grad = { angle = 80, stop(C(  2,  18,  28), 0), stop(C(  4,  44,  64), 1) },
		  blobs = { C( 94, 234, 212, 110), C(  0, 150, 220, 140), C( 18, 184, 134, 100) } },
		{ id = "orage",   name = "Orage",    animated = true, grad = { angle = 80, stop(C(  6,   8,  20), 0), stop(C( 24,  22,  58), 1) },
		  blobs = { C(141, 138, 253, 140), C( 90, 200, 255, 120), C(200, 120, 255, 100) } },
		{ id = "crepuscule", name = "Crépuscule", animated = true, grad = { angle = 80, stop(C( 26,  10,  28), 0), stop(C( 70,  22,  44), 1) },
		  blobs = { C(255, 140,  90, 120), C(240,  80, 130, 120), C(255, 200, 120,  90) } },
	},
	Blob = { Size = 0.9, Drift = 0.18, Speed = 0.07 },   

	Scrim = C(0, 0, 0, 90),       
	Glass = C(255, 255, 255, 34),  
	GlassEdge = C(255, 255, 255, 40),
	OnWall = C(255, 255, 255),     
	OnWallSoft = C(255, 255, 255, 190),
}











MRP.Chat = {
	X = 0.012, Y = 0.43, W = 0.30, H = 0.32,
	MinW = 380, MinH = 220,

	Radius  = MRP.Radius.LG,
	Pad     = 10,      
	Header  = 34,      
	Entry   = 42,      
	Hear    = 24,      
	Suggest = 32,      
	SuggestMax = 7,
	Grip    = 16,      
	Scroll  = 4,       
	LineGap = 2,       
	MsgGap  = 5,       
	Emoji   = 1.15,    
	Picker  = 34,      
	PickerCols = 9,

	 
	TextSize = 17, TextMin = 13, TextMax = 26,

	 
	Life = 10, Fade = 1.2, LiveLines = 12, Keep = 400,
	Caret = 1.06,      
	TypingRate = 0.5,  

	 
	Bg        = C( 15,  15,  20, 210),
	Raise     = C( 38,  38,  46, 235),
	RaiseHover= C( 51,  51,  60, 240),
	Edge      = C(249, 247, 246,  22),
	Text      = C(249, 247, 246),
	Soft      = C(217, 213, 211),
	Muted     = C(154, 150, 154),
	Shadow    = C(  0,   0,   0, 210),
	Selection = C(237, 107,  82,  95),
	Link      = MRP.Brand.Peach,
	Mention   = C(245, 162, 125,  26),
	MentionBar= MRP.Brand.Coral,
	Join      = C( 63, 191, 134),
	Leave     = C(154, 150, 154),
	System    = C(201, 197, 195),
	Warning   = C(240, 192,  96),
	Danger    = C(240,  68,  90),
	Dead      = C(255, 200, 200),

	 
	 
	Palette = {
		blanc  = C(249, 247, 246),
		gris   = C(154, 150, 154),
		peche  = MRP.Brand.Peach,
		corail = MRP.Brand.Coral,
		rouge  = C(240,  68,  90),
		vert   = C( 63, 191, 134),
		jaune  = C(240, 192,  96),
		bleu   = C(142, 166, 255),
		violet = C(186, 150, 255),
		["or"] = C(255, 205,  80),
	},

	Rainbow = 90,      
	Shake   = 1.6,     
}








MRP.Pause = {
	Margin   = 64,     
	Nav      = 470,    
	NavCard  = 340,    
	Page     = 760,    
	CardW    = 1180,   
	CardH    = 760,
	Pad      = 32,     
	Gap      = 40,     

	ItemLg   = 60,     
	ItemSm   = 40,     
	ItemCard = 50,     
	Section  = 46,     
	Indent   = 22,     
	Shift    = 14,     
	Marker   = 4,      
	Icon     = 22,     
	IconSm   = 18,

	Blur     = 4,      
	BlurPass = 3,

	Stagger  = 0.03,   
	Slide    = 36,     
	In       = 0.34,   
	Out      = 0.18,   
	PageIn   = 0.24,   
	Marquee  = 18,     
	Hover    = 16,     
}







MRP.Reticle = {
	Dot     = 1.6,    
	Ring    = 6.5,    
	Stroke  = 1.3,    
	Alpha   = 210,    
	HitGrow = 1.25,   
}






MRP.PoseUI = {
	PanelW      = 980,    
	PanelBottom = 24,     
	TabH        = 40,     
	ChipH       = 34,     
	SearchW     = 300,    
	FootH       = 44,     
	CardW       = 118,    
	CardH       = 132,
	SheetW      = 440,    
	SheetMaxH   = 560,
	GhostAlpha  = 0.55,   
	MarkRange   = 2100,   
	MarkMax     = 64,     
	PointSize   = 12,     
	PillW       = 260,    
	TurnStep    = 15,     
	TurnFine    = 1,      
}






MRP.FantomeStyle = {
	Blend     = 0.42,   
	Shade     = 0.55,   
	Side      = 0.8,    
	FootAlpha = 50,     
	TurnStep  = 15,     
	TurnFine  = 5,      
}

MRP.Opacity = {
	Disabled = 0.38,
	Muted    = 0.62,
	Full     = 1,
}

 
 
 










MRP.ThemeName = "dark"
MRP.ThemeSerial = (MRP.ThemeSerial or 0) + 1

for key, rgba in pairs(PALETTE) do
	local col = MRP.Color[key]

	if col then
		col.r, col.g, col.b, col.a = rgba[1], rgba[2], rgba[3], rgba[4] or 255
	else
		MRP.Color[key] = C(rgba[1], rgba[2], rgba[3], rgba[4] or 255)
	end
end







function MRP.SetTheme() end
function MRP.UseTheme() end
function MRP.ToggleTheme() end

 
function MRP.IsDark() return true end

 
function MRP.Themes() return { "dark" } end









do
	local C = Color

	MRP.FxStyle = {
		 
		 
		SonsURL = "https://modernlyrp.fr/fx/sons/",

		 
		Money = {
			Count = 1.2, Hold = 2.6, Fade = 0.5, Y = 0.34, Size = 88, SizeSmall = 54,
			Bills = 22, BillsReduced = 8, Gravity = 1400,
			SndCount = "modernlyrp/heist/cash_count_01.ogg", SndDone = "gmodtower/misc/money.ogg",
		},
		 
		Stamp = {
			In = 0.16, Hold = 1.5, Fade = 0.4, Y = 0.44, Size = 60, Tilt = -7, Border = 5, Pad = 22,
			Snd = { url = "tampon_01.mp3", vol = 0.6 },
		},
		 
		 
		Confetti = {
			N = 70, Life = 2.4, Fade = 0.6, Y = 0.44, Size = 9, Speed = 950, Gravity = 1500, Drag = 1.6,
			Light = 0.4, Dark = 0.72,
		},
		 
		 
		Tag = {
			In = 0.13, Hold = 1.8, Fade = 0.45, Stagger = 0.11, Y = 0.1, Size = 38, SizeSub = 26,
			Gap = 8, Tilt = -5, Border = 3, Pad = 14, Max = 4,
			Snd = { url = "tampon_01.mp3", vol = 0.45 },
		},
		Float = { Life = 1.3, Rise = 90, Size = 30 },
		Combo = { Life = 2.6, X = 0.5, Y = 0.62, Size = 58, Snd = { url = "combo_01.mp3", vol = 0.35 } },
		Stars = { Step = 0.22, Hold = 2.2, Fade = 0.4, Y = 0.27, Size = 46, Gap = 10, Snd = { url = "etoile_01.mp3", vol = 0.4 } },
		Card = {
			 
			In = 0.4, Hold = 3.6, Fade = 0.45, W = 240, H = 300, Margin = 28, Radius = 12, Band = 6,
			Snd = { url = "carte_01.mp3", vol = 0.45 },
		},
		Shake = { Amplitude = 1.6, Frequency = 30 },

		 
		 
		Ecran = {
			neige = {
				Fond = C(250, 252, 255), Bord = C(204, 220, 240), Ombre = C(176, 196, 222),
				Flash = 0, FlashVie = 0.3,    
				Paquets = 3, Rayon = { 0.04, 0.09 }, Miettes = 8, RayonMiette = { 0.006, 0.018 },
				Vie = { 1.2, 1.8 }, Glisse = 0.12,
				Sons = { "player/footsteps/snow1.wav", "player/footsteps/snow3.wav", "player/footsteps/snow5.wav" },
				SonImpact = "physics/flesh/flesh_squishy_impact_hard2.wav",
			},
		},

		Tons = {
			ok = C(63, 191, 134), ko = C(240, 68, 90), record = C(245, 193, 78), rare = C(178, 146, 255),
		},

		 
		Particules = {
			eclats     = { C(196, 190, 184), C(150, 144, 140), C(232, 228, 222) },
			etincelles = { C(255, 214, 120), C(255, 170, 70), C(255, 240, 200) },
			poussiere  = { C(196, 170, 136), C(170, 148, 118) },
			eau        = { C(120, 190, 255), C(180, 225, 255), C(80, 150, 230) },
			copeaux    = { C(214, 168, 112), C(186, 136, 82), C(236, 200, 150) },
			feuilles   = { C(116, 176, 74), C(170, 196, 72), C(222, 150, 60) },
			billets    = { C(34, 168, 110), C(52, 190, 128) },
			fumee      = { C(170, 170, 176), C(130, 130, 138) },
			neige      = { C(250, 252, 255), C(226, 236, 248), C(204, 220, 240) },
		},

		 
		Carnet = {
			W = 1040, H = 680, Radius = 14, Spine = 26, Pad = 34,
			Couvertures = {
				bois  = { C(122, 84, 52), C(96, 64, 38), C(150, 108, 70) },    
				cuir  = { C(92, 52, 40), C(70, 38, 30), C(140, 88, 64) },
				metal = { C(92, 98, 108), C(70, 76, 86), C(150, 158, 170) },
			},
			Page = C(249, 247, 246), PageEdge = C(226, 220, 212), Ink = C(15, 15, 20),
			InkSoft = C(110, 104, 100), Silhouette = C(15, 15, 20, 38),
			 
			 
			Creux = C(40, 26, 16, 220), Eau = C(20, 30, 32),
		},

		 
		Ardoise = {
			Fond = C(40, 46, 44), Craie = C(244, 241, 232, 235), CraieDouce = C(244, 241, 232, 150),
		},
	}
end














do
	local C = Color

	MRP.JobBadge = {
		Paper = MRP.Brand.Paper,    
		Ink   = MRP.Brand.Ink,      
		Border = 2,

		 
		 
		Out = 6, Down = 3,

		Pop = 0.5,         
		Stagger = 0.07,    
		Hover = 0.14,      
		Muted = 0.55,      

		 
		Palette = {
			{ r = 237, g = 107, b =  82 },    
			{ r = 245, g = 162, b = 125 },    
			{ r = 255, g = 138, b =  41 },    
			{ r = 245, g = 193, b =  78 },    
			{ r = 63,  g = 191, b = 134 },    
			{ r = 0,   g = 190, b = 230 },    
			{ r = 95,  g = 140, b = 255 },    
			{ r = 160, g = 120, b = 255 },    
			{ r = 255, g = 105, b = 180 },    
			{ r = 229, g =  57, b =  70 },    
			{ r = 249, g = 247, b = 246 },    
			{ r = 15,  g =  15, b =  20 },    
		},

		 
		Styles = {
			 
			 
			eclat = {
				ry = 15, padX = 5, spikes = 16, spike = 5,
				tilt = -12, spin = 9, pulse = 0.04, pulseHz = 1.4,
			},
			 
			pastille = {
				h = 20, padX = 8, tilt = 8,
				wobble = 5, wobbleHz = 1.3, lines = 3, lineLen = 9, lineGap = 3, lineW = 2.5,
			},
			 
			tampon = {
				h = 20, padX = 7, r = 3, tilt = -9,
				slam = 1.7, thumpEvery = 3.2, thump = 0.12, inset = 2.5,
			},
			 
			banderole = {
				h = 19, padX = 9, tail = 10, notch = 5,
				tilt = 5, flap = 2.5, flapHz = 2.2, bob = 1.2,
			},
		},
	}
end










do
	local C = Color

	MRP.CasinoStyle = {
		 
		Pal = {
			ink      = C(12, 8, 16),
			plumDeep = C(22, 7, 32),
			plum     = C(44, 14, 62),
			plumHi   = C(70, 26, 94),
			gold     = C(236, 200, 128),
			goldDeep = C(168, 126, 62),
			cream    = C(250, 243, 230),
			soft     = C(212, 190, 222),
			neon     = C(240, 74, 172),
			red      = C(206, 34, 56),
			green    = C(32, 158, 96),
			black    = C(20, 18, 24),
			shadow   = C(0, 0, 0, 150),
		},

		 
		Paint = {
			Cabinet   = C(22, 26, 38),
			CabinetHi = C(38, 46, 66),
			Chrome    = C(196, 204, 214),
			Brass     = C(212, 170, 72),
			LeverKnob = C(210, 36, 48),
			Felt      = C(14, 58, 120),
			FeltDark  = C(9, 40, 88),
			Wood      = C(70, 40, 22),
			Leather   = C(24, 20, 20),
			Reel      = C(246, 244, 238),
		},

		 
		Cards = {
			InkRed = C(196, 24, 40), InkBlack = C(22, 22, 28),
			Paper = C(250, 249, 245), PaperEdge = C(214, 212, 204),
		},

		 
		Chips = {
			[100000] = { color = C(122, 18, 52), edge = C(250, 214, 120) },
			[25000] = { color = C(236, 110, 40), edge = C(255, 232, 214) },
			[5000] = { color = C(0, 100, 253),   edge = C(135, 214, 250) },
			[1000] = { color = C(232, 186, 48),  edge = C(255, 244, 214) },
			[500]  = { color = C(120, 72, 200),  edge = C(236, 226, 255) },
			[100]  = { color = C(28, 28, 32),    edge = C(230, 230, 236) },
			[25]   = { color = C(30, 140, 80),   edge = C(236, 250, 240) },
			[5]    = { color = C(200, 40, 48),   edge = C(255, 236, 236) },
			[1]    = { color = C(236, 236, 240), edge = C(120, 72, 200) },
		},
		ChipShadow = C(0, 0, 0, 120),    

		 
		Roulette = {
			rouge = C(196, 30, 42), noir = C(18, 18, 22), vert = C(18, 120, 64),
			line = C(255, 255, 255, 150), text = C(255, 255, 255, 225), soft = C(255, 255, 255, 120),
			Ball = C(246, 244, 236),
			BoardBg = C(8, 4, 12), BoardGold = C(222, 182, 90),
		},

		 
		Print = { name = C(240, 214, 150, 235), soft = C(240, 214, 150, 150), bj = C(240, 214, 150, 230) },
		Sign = { bg = C(42, 11, 58), ink = C(246, 240, 232) },

		 
		Dealer = { disc = C(240, 238, 232), ink = C(22, 22, 28) },

		 
		Slot = {
			ReelTop = C(250, 246, 238), ReelBottom = C(222, 214, 202),
			ReelShade = C(0, 0, 0, 120), Hot = C(255, 255, 255, 110),
		},

		 
		Vignette = { top = C(0, 0, 0, 160), bottom = C(0, 0, 0, 170) },
	}
end











do
	local C = Color

	MRP.Legiste = {
		 
		Cavalier = { fond = C(250, 204, 21), bord = C(176, 132, 0), encre = C(15, 15, 20) },
		 
		Craie = C(240, 240, 236, 220),
		 
		Housse = C(26, 26, 30),
		 
		Zip = C(120, 120, 128),
		 
		Sang = C(92, 6, 8, 235),
		SangBord = C(60, 2, 4, 200),
		 
		Ruban = { bande = C(250, 204, 21), encre = C(15, 15, 20), poteau = C(36, 36, 40) },
		 
		Anneau = C(245, 162, 125, 220),
		AnneauFait = C(34, 168, 110, 200),
		 
		Flash = C(255, 255, 255),
		Viseur = C(249, 247, 246, 230),
		 
		RubanTexte = 26,
		CavalierTexte = 40,
	}
end








do
	local C = Color

	MRP.LigueStyle = {
		 
		Gazon = { clair = C(86, 158, 72), fonce = C(70, 138, 58), grain = 0.06, taches = 2600 },
		 
		GazonBord = 0.86,
		 
		Bord = C(30, 30, 38), BordTeinte = 0.22,
		 
		Alveole = { trait = C(255, 255, 255, 120), fond = C(255, 255, 255, 18), taille = 20, epaisseur = 2 },
		MurAlpha = 120, MurNeutre = C(220, 226, 236, 70), ToitAlpha = 45,
		 
		Ligne = C(250, 250, 246, 215),
		Filet = { trait = C(255, 255, 255, 200), maille = 12 }, FiletAlpha = 190,
		ButSol = 0.55,           
		Dessous = C(18, 18, 24),
		 
		BalleLueur = { taille = 420, eclat = 2, duree = 1.2 },
	}
end

