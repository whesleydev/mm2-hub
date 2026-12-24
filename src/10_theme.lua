-- ================================ TEMA
local THEME={
bg=Color3.fromRGB(11,12,15),
panel=Color3.fromRGB(19,21,26),
metalA=Color3.fromRGB(62,68,82),
metalB=Color3.fromRGB(20,22,27),
line=Color3.fromRGB(74,84,104),
accent=Color3.fromRGB(148,186,255),
text=Color3.fromRGB(232,237,247),
sub=Color3.fromRGB(136,146,166),
ok=Color3.fromRGB(118,225,152),
danger=Color3.fromRGB(255,96,96),
}

local cfg={
-- esp (cada um independente)
name=false,role=false,dist=false,hp=false,
box="none",skeleton=false,spline=false,dot=false,chams=false,reveal=false,
maxdist=1500,thickness=1,byrole=true,color=Color3.fromRGB(148,186,255),
-- mov
fly=false,flyspeed=55,noclip=false,ghost=false,infjump=false,
walkspeed=16,jumppower=50,bombjump=false,wallhop=false,
-- anti
antiafk=false,antivoid=false,antifling=false,
-- farm
coin_esp=false,autocollect=false,coinradius=400,
autofarm=false,undery=-55,travel="tp",farmsafe=true,farmradius=80,
-- combat
autoequip=false,autoswing=false,escape=false,escape_radius=45,
aim=false,autofire=false,autokill=false,fleesheriff=false,aimdist=250,killdist=16,headshot=true,
aimstyle="Cabeca",aimsmooth=50,
hitboxex=false,hitboxscale=2,hitboxparts="Cabeca",hitboxmurderer=true,
killaura=false,killaura_radius=10,reach=false,reach_size=1.5,
notifymurderer=false,flingmurderer=false,autogun=false,
follow=false,follow_target=nil,
farmhover=true,farmhide_dist=30,collect_dist=12,
pickup=false,pickup_radius=45,silent=false,autokill_onlymurderer=false,skin=false,
dumphook=false,silent_remote="",silent_remote_on=false,uiscale=0.85,autoupdate=false,
-- esp estetica
col_murderer=Color3.fromRGB(255,60,60),
col_sheriff=Color3.fromRGB(70,140,255),
col_innocent=Color3.fromRGB(90,220,130),
esp_trans=0,
boxfill=false,boxfill_alpha=80,
skel_thick=1.2,spline_thick=1.2,spline_origin="baixo",
dot_size=4,text_size=12,
cham_alpha=60,cham_outline=true,
only_murderer=false,esp_hz=0,
-- ui
blur=true,
}

