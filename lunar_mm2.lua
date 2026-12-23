-- LUNAR | MM2-PT | Luau | Arceus/Delta (Android)
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/whesleydev/mm2-hub/main/lunar_mm2.lua"))()

local ok, err = pcall(function()
    local Players=game:GetService("Players")
    local RunService=game:GetService("RunService")
    local UIS=game:GetService("UserInputService")
    local Workspace=game:GetService("Workspace")
    local ReplicatedStorage=game:GetService("ReplicatedStorage")

    local t0=os.clock(); while not Players.LocalPlayer and os.clock()-t0<10 do task.wait(0.1) end
    local LP=Players.LocalPlayer; if not LP then error("LocalPlayer nulo") end
    local Camera=Workspace.CurrentCamera

    local running=true
    local LOGS={}
    local function log(s) local str=tostring(s); LOGS[#LOGS+1]=str; if #LOGS>500 then table.remove(LOGS,1) end; print(str) end

    local C={ players=false,name=false,health=false,box2d=false,corners=false,box3d=false,skeleton=false,snapline=false,dot=false,chams=false,reveal=false, coin_esp=false,auto_collect=false,auto_gun=false,noclip=false,fly=false, max_dist=1000, esp_color=Color3.fromRGB(130,200,255), role_on=true, ox=0, oy=0, fly_speed=60 }
    local role_color={Murderer=Color3.fromRGB(255,60,60),Sheriff=Color3.fromRGB(60,140,255),Innocent=Color3.fromRGB(60,220,120)}
    local function get_role(pl) local ch=pl.Character; if not ch then return "Innocent" end; local function has(n) for _,c in ipairs({ch,pl:FindFirstChild("Backpack")}) do if c then for _,o in ipairs(c:GetChildren()) do if o:IsA("Tool") and o.Name:lower():find(n) then return true end end end end return false end; if has("knife") then return "Murderer" end; if has("gun") or has("revolver") then return "Sheriff" end; return "Innocent" end
    local function part_of(ch,names) for _,n in ipairs(names) do local p=ch:FindFirstChild(n); if p then return p end end return nil end

    -- ===== ESP por GUI (coordenada real da tela, sem Drawing) =====
    local espGui=Instance.new("ScreenGui"); espGui.Name="LunarESP"; espGui.IgnoreGuiInset=false; espGui.ResetOnSpawn=false; espGui.DisplayOrder=2
    local epok=pcall(function() espGui.Parent=LP:WaitForChild("PlayerGui") end)
    if not epok or not espGui.Parent then pcall(function() espGui.Parent=gethui and gethui() or game:GetService("CoreGui") end) end

    local pool={}
    local function PP(pl) local t=pool[pl]; if not t then t={bars={},joints={},box=nil,boxstroke=nil,dot=nil,dotc=nil,name=nil,hpbg=nil,hpfg=nil,hl=nil}; pool[pl]=t end return t end
    local function bar(t,i) if not t.bars[i] then local f=Instance.new("Frame"); f.BorderSizePixel=0; f.AnchorPoint=Vector2.new(0.5,0.5); f.BackgroundColor3=Color3.new(1,1,1); f.Visible=false; f.Parent=espGui; local uc=Instance.new("UICorner"); uc.CornerRadius=UDim.new(1,0); uc.Parent=f; t.bars[i]=f end return t.bars[i] end
    local function joint(t,i) if not t.joints[i] then local f=Instance.new("Frame"); f.Size=UDim2.fromOffset(4,4); f.AnchorPoint=Vector2.new(0.5,0.5); f.BorderSizePixel=0; f.BackgroundColor3=Color3.new(1,1,1); f.Visible=false; f.Parent=espGui; local uc=Instance.new("UICorner"); uc.CornerRadius=UDim.new(1,0); uc.Parent=f; t.joints[i]=f end return t.joints[i] end
    local function setbar(f,x1,y1,x2,y2,color,th) local dx,dy=x2-x1,y2-y1; local len=math.sqrt(dx*dx+dy*dy); if len<0.5 then f.Visible=false; return end; f.Position=UDim2.fromOffset((x1+x2)/2,(y1+y2)/2); f.Size=UDim2.fromOffset(len,th); f.Rotation=math.deg(math.atan2(dy,dx)); f.BackgroundColor3=color; f.Visible=true end
    local function ensure_box(t) if not t.box then local f=Instance.new("Frame"); f.BackgroundTransparency=1; f.BorderSizePixel=0; f.Parent=espGui; t.box=f; local s=Instance.new("UIStroke"); s.Thickness=1.5; s.Parent=f; t.boxstroke=s end end
    local function ensure_dot(t) if not t.dot then local f=Instance.new("Frame"); f.Size=UDim2.fromOffset(7,7); f.AnchorPoint=Vector2.new(0.5,0.5); f.BorderSizePixel=0; f.Parent=espGui; local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(1,0); c.Parent=f; t.dot=f end end
    local function ensure_name(t) if not t.name then local l=Instance.new("TextLabel"); l.BackgroundTransparency=1; l.Size=UDim2.new(0,200,0,16); l.AnchorPoint=Vector2.new(0.5,0.5); l.Font=Enum.Font.GothamBold; l.TextSize=13; l.TextColor3=Color3.new(1,1,1); l.TextStrokeTransparency=0.3; l.Text=""; l.Parent=espGui; t.name=l end end
    local function ensure_hp(t) if not t.hpbg then local a=Instance.new("Frame"); a.BorderSizePixel=0; a.BackgroundColor3=Color3.fromRGB(20,20,20); a.Parent=espGui; t.hpbg=a; local b=Instance.new("Frame"); b.BorderSizePixel=0; b.Parent=espGui; t.hpfg=b end end
    local function hide_all(t) for _,f in ipairs(t.bars) do f.Visible=false end; for _,f in ipairs(t.joints) do f.Visible=false end; if t.box then t.box.Visible=false end; if t.dot then t.dot.Visible=false end; if t.name then t.name.Visible=false end; if t.hpbg then t.hpbg.Visible=false end; if t.hpfg then t.hpfg.Visible=false end end
    local function destroy_pool(t) for _,f in ipairs(t.bars) do if f then f:Destroy() end end; for _,f in ipairs(t.joints) do if f then f:Destroy() end end; for _,k in ipairs({"box","dot","name","hpbg","hpfg"}) do if t[k] then t[k]:Destroy() end end; if t.hl then t.hl:Destroy() end end

    local function project_box(ch)
        local cf,size=ch:GetBoundingBox(); local hx,hy,hz=size.X/2,size.Y/2,size.Z/2
        local sg={{-1,-1,-1},{1,-1,-1},{1,1,-1},{-1,1,-1},{-1,-1,1},{1,-1,1},{1,1,1},{-1,1,1}}
        local pts,minx,maxx,miny,maxy,allf={},math.huge,-math.huge,math.huge,-math.huge,true
        for i,s in ipairs(sg) do local w=(cf*CFrame.new(s[1]*hx,s[2]*hy,s[3]*hz)).Position; local sp,on=Camera:WorldToViewportPoint(w); local vis=(on and sp.Z>0); pts[i]={x=sp.X,y=sp.Y,on=vis}; if not vis then allf=false else minx=math.min(minx,sp.X); maxx=math.max(maxx,sp.X); miny=math.min(miny,sp.Y); maxy=math.max(maxy,sp.Y) end end
        return pts,minx,maxx,miny,maxy,allf
    end
    local BONES={ {{"Head"},{"UpperTorso","Torso"}},{{"UpperTorso"},{"LowerTorso","Torso"}},{{"UpperTorso","Torso"},{"LeftUpperArm","Left Arm"}},{{"LeftUpperArm","Left Arm"},{"LeftLowerArm","Left Arm"}},{{"LeftLowerArm","Left Arm"},{"LeftHand","Left Arm"}},{{"UpperTorso","Torso"},{"RightUpperArm","Right Arm"}},{{"RightUpperArm","Right Arm"},{"RightLowerArm","Right Arm"}},{{"RightLowerArm","Right Arm"},{"RightHand","Right Arm"}},{{"LowerTorso","Torso"},{"LeftUpperLeg","Left Leg"}},{{"LeftUpperLeg","Left Leg"},{"LeftLowerLeg","Left Leg"}},{{"LeftLowerLeg","Left Leg"},{"LeftFoot","Left Leg"}},{{"LowerTorso","Torso"},{"RightUpperLeg","Right Leg"}},{{"RightUpperLeg","Right Leg"},{"RightLowerLeg","Right Leg"}},{{"RightLowerLeg","Right Leg"},{"RightFoot","Right Leg"}} }

    local function draw_player(pl)
        local t=PP(pl); hide_all(t); local ch=pl.Character
        local function off() if t.hl then t.hl.Enabled=false end end
        if not ch or pl==LP then off(); return end
        local hum=ch:FindFirstChildOfClass("Humanoid"); local root=ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Torso")
        if not hum or not root or hum.Health<=0 then off(); return end
        if (root.Position-Camera.CFrame.Position).Magnitude>C.max_dist then off(); return end
        local pts,a,b,c,d,front=project_box(ch); if not front then off(); return end
        local ox,oy=C.ox,C.oy; local minx,maxx,miny,maxy=a+ox,b+ox,c+oy,d+oy
        if maxx<0 or minx>Camera.ViewportSize.X or maxy<0 or miny>Camera.ViewportSize.Y then off(); return end
        local role=get_role(pl); local col=C.role_on and (role_color[role] or C.esp_color) or C.esp_color
        local head=part_of(ch,{"Head"})
        if C.box2d then ensure_box(t); t.box.Position=UDim2.fromOffset(minx,miny); t.box.Size=UDim2.fromOffset(maxx-minx,maxy-miny); t.boxstroke.Color=col; t.box.Visible=true end
        if C.corners then local w,h=maxx-minx,maxy-miny; local L=math.min(w,h)*0.22; local seg={{minx,miny,minx+L,miny},{minx,miny,minx,miny+L},{maxx,miny,maxx-L,miny},{maxx,miny,maxx,miny+L},{minx,maxy,minx+L,maxy},{minx,maxy,minx,maxy-L},{maxx,maxy,maxx-L,maxy},{maxx,maxy,maxx,maxy-L}}; for i,sg in ipairs(seg) do setbar(bar(t,2+i),sg[1],sg[2],sg[3],sg[4],col,2) end end
        if C.box3d then local e={{1,2},{2,3},{3,4},{4,1},{5,6},{6,7},{7,8},{8,5},{1,5},{2,6},{3,7},{4,8}}; for i,pair in ipairs(e) do local pa,pb=pts[pair[1]],pts[pair[2]]; if pa.on and pb.on then setbar(bar(t,20+i),pa.x+ox,pa.y+oy,pb.x+ox,pb.y+oy,col,1) else bar(t,20+i).Visible=false end end end
        if C.skeleton then local i=40; local pmap={}; for _,bn in ipairs(BONES) do local aa=part_of(ch,bn[1]); local bb=part_of(ch,bn[2]); if aa and bb and aa~=bb then local pa=Camera:WorldToViewportPoint(aa.Position); local pb=Camera:WorldToViewportPoint(bb.Position); if pa.Z>0 and pb.Z>0 then setbar(bar(t,i),pa.X+ox,pa.Y+oy,pb.X+ox,pb.Y+oy,col,2); pmap[aa]=pa; pmap[bb]=pb end i=i+1 end end; local ji=0; for _,sp in pairs(pmap) do ji=ji+1; local f=joint(t,ji); f.Position=UDim2.fromOffset(sp.X+ox,sp.Y+oy); f.BackgroundColor3=col; f.Visible=true end end
        if C.snapline then setbar(bar(t,1),Camera.ViewportSize.X/2,Camera.ViewportSize.Y,(minx+maxx)/2,maxy,col,1) end
        if C.dot and head then local hp=Camera:WorldToViewportPoint(head.Position); if hp.Z>0 then ensure_dot(t); t.dot.Position=UDim2.fromOffset(hp.X+ox,hp.Y+oy); t.dot.BackgroundColor3=col; t.dot.Visible=true end end
        if C.name then ensure_name(t); t.name.Position=UDim2.fromOffset((minx+maxx)/2,miny-18); t.name.Text=pl.Name.." ["..role.."]"; t.name.TextColor3=col; t.name.Visible=true end
        if C.health then ensure_hp(t); local f=math.clamp(hum.Health/hum.MaxHealth,0,1); local bx,by=minx-8,miny; local bw,bh=3,(maxy-miny); t.hpbg.Position=UDim2.fromOffset(bx,by); t.hpbg.Size=UDim2.fromOffset(bw,bh); t.hpbg.Visible=true; t.hpfg.Position=UDim2.fromOffset(bx,by+bh*(1-f)); t.hpfg.Size=UDim2.fromOffset(bw,bh*f); t.hpfg.BackgroundColor3=Color3.fromRGB(255*(1-f),255*f,60); t.hpfg.Visible=true end
        if C.chams then if not t.hl or t.hl.Parent~=ch then if t.hl then t.hl:Destroy() end; t.hl=Instance.new("Highlight"); t.hl.Parent=ch; t.hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop; t.hl.FillTransparency=0.5; t.hl.OutlineTransparency=0 end; t.hl.FillColor=col; t.hl.OutlineColor=col; t.hl.Enabled=true elseif t.hl then t.hl.Enabled=false end
        if C.reveal and role=="Murderer" then setbar(bar(t,5),Camera.ViewportSize.X/2,Camera.ViewportSize.Y,(minx+maxx)/2,(miny+maxy)/2,Color3.fromRGB(255,0,0),2); ensure_name(t); end
    end

    RunService.RenderStepped:Connect(function()
        if not running then return end
        pcall(function()
            Camera=Workspace.CurrentCamera; local active={}
            for _,pl in ipairs(Players:GetPlayers()) do active[pl]=true; draw_player(pl) end
            local rem={}
            for pl,t in pairs(pool) do if not active[pl] then hide_all(t); if t.hl then t.hl.Enabled=false end; if not pl.Parent then rem[#rem+1]=pl end end end
            for _,pl in ipairs(rem) do destroy_pool(pool[pl]); pool[pl]=nil end
        end)
    end)

    -- COIN
    local coin_marks={}; local last_coin=0
    local function clear_coins() for o,hl in pairs(coin_marks) do if hl and hl.Parent then hl:Destroy() end coin_marks[o]=nil end end
    task.spawn(function() while running do pcall(function() local ch=LP.Character; local root=ch and (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Torso")); if not C.coin_esp then clear_coins() end; local seen={}; for _,obj in ipairs(Workspace:GetDescendants()) do local nm=obj.Name; if nm=="CoinVisual" and obj:IsA("BasePart") then if C.coin_esp then seen[obj]=true; local hl=coin_marks[obj]; if not hl or hl.Parent~=obj then if hl then hl:Destroy() end; hl=Instance.new("Highlight"); hl.FillColor=Color3.fromRGB(255,215,0); hl.OutlineColor=Color3.fromRGB(255,215,0); hl.FillTransparency=0.35; hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop; hl.Parent=obj; coin_marks[obj]=hl end end elseif nm=="Coin_Server" and obj:IsA("BasePart") then if C.auto_collect and root and firetouchinterest and os.clock()-last_coin>0.4 and (obj.Position-root.Position).Magnitude<=80 then last_coin=os.clock(); pcall(firetouchinterest,obj,root,0); task.wait(); pcall(firetouchinterest,obj,root,1) end end end; if C.coin_esp then for obj,hl in pairs(coin_marks) do if not seen[obj] then if hl and hl.Parent then hl:Destroy() end coin_marks[obj]=nil end end end end) task.wait(0.3) end end)

    -- FLY (com subir/descer) + NOCLIP
        local fly_bv=nil; local fly_bg=nil; local flyUp=false; local flyDown=false
    RunService.Heartbeat:Connect(function()
        if not running then return end
        pcall(function()
            local ch=LP.Character
            if ch then
                for _,p in ipairs(ch:GetDescendants()) do
                    if p:IsA("BasePart") then
                        if C.noclip then p.CanCollide=false elseif not p:FindFirstChild("Handle") then p.CanCollide=true end
                    end
                end
            end
            local hrp=ch and ch:FindFirstChild("HumanoidRootPart"); local hum=ch and ch:FindFirstChildOfClass("Humanoid")
            if C.fly and hrp and hum then
                hum.PlatformStand=true; hum.AutoRotate=false
                if not fly_bv or fly_bv.Parent~=hrp then if fly_bv then fly_bv:Destroy() end; fly_bv=Instance.new("BodyVelocity"); fly_bv.MaxForce=Vector3.new(1e6,1e6,1e6); fly_bv.P=4000; fly_bv.Parent=hrp end
                if not fly_bg or fly_bg.Parent~=hrp then if fly_bg then fly_bg:Destroy() end; fly_bg=Instance.new("BodyGyro"); fly_bg.MaxTorque=Vector3.new(1e6,1e6,1e6); fly_bg.P=20000; fly_bg.D=3000; fly_bg.Parent=hrp end
                local cam=Workspace.CurrentCamera
                local look=cam.CFrame.LookVector; local right=cam.CFrame.RightVector
                local mv=Vector3.new(look.X,0,look.Z); if mv.Magnitude>0.001 then mv=mv.Unit else mv=Vector3.new(0,0,-1) end
                local rt=Vector3.new(right.X,0,right.Z); if rt.Magnitude>0.001 then rt=rt.Unit end
                local dir=Vector3.new(0,0,0)
                if UIS:IsKeyDown(Enum.KeyCode.W) then dir=dir+mv end
                if UIS:IsKeyDown(Enum.KeyCode.S) then dir=dir-mv end
                if UIS:IsKeyDown(Enum.KeyCode.D) then dir=dir+rt end
                if UIS:IsKeyDown(Enum.KeyCode.A) then dir=dir-rt end
                local hm=hum.MoveDirection; if hm.Magnitude>0.05 then dir=dir+Vector3.new(hm.X,0,hm.Z) end
                if dir.Magnitude>0 then dir=dir.Unit end
                local sp=C.fly_speed
                local vy=0
                if flyUp or UIS:IsKeyDown(Enum.KeyCode.Space) then vy=sp end
                if flyDown or UIS:IsKeyDown(Enum.KeyCode.LeftShift) then vy=-sp end
                fly_bv.Velocity=Vector3.new(dir.X*sp, vy, dir.Z*sp)
                fly_bg.CFrame=CFrame.new(hrp.Position, hrp.Position+Vector3.new(look.X,0,look.Z))
            else
                if fly_bv then fly_bv:Destroy(); fly_bv=nil end
                if fly_bg then fly_bg:Destroy(); fly_bg=nil end
                if hum and hum.PlatformStand and not C.fly then hum.PlatformStand=false; hum.AutoRotate=true end
            end
        end)
    end)
    local function fire_remote(path,args,is_func)
        local r=ReplicatedStorage; for _,n in ipairs(path) do if r then r=r:FindFirstChild(n) end end
        if not r then log("[x] remote nao achado: "..table.concat(path,".")); return end
        local a=args or {}; local okr,res=pcall(function() if is_func then return r:InvokeServer(table.unpack(a)) else r:FireServer(table.unpack(a)) end end)
        log((okr and "[ok] " or "[x] ")..table.concat(path,".").." "..tostring(res))
    end

    -- ==================== MENU ====================
    local function corner(o,r) local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r or 8); c.Parent=o; if o:IsA("Frame") then local st=Instance.new("UIStroke"); st.Color=Color3.fromRGB(80,90,120); st.Thickness=1; st.Transparency=0.55; st.Parent=o end; return c end
    local gui=Instance.new("ScreenGui"); gui.Name="LunarMM2"; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=true; gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling; gui.DisplayOrder=10
    local pok=pcall(function() gui.Parent=gethui and gethui() or game:GetService("CoreGui") end); if not pok or not gui.Parent then gui.Parent=LP:WaitForChild("PlayerGui") end

    local SZ_P=UDim2.fromOffset(252,300); local SZ_M=UDim2.fromOffset(304,360); local SZ_G=UDim2.fromOffset(360,440)
    local frame=Instance.new("Frame"); frame.Size=SZ_M; frame.Position=UDim2.new(0.5,-152,0.5,-180); frame.BackgroundColor3=Color3.fromRGB(17,17,22); frame.BorderSizePixel=0; frame.Active=true; frame.Parent=gui; corner(frame,10); local _fs=Instance.new("UIStroke"); _fs.Thickness=1.6; _fs.Color=Color3.fromRGB(120,160,220); _fs.Transparency=0.18; _fs.Parent=frame; local _fg=Instance.new("UIGradient"); _fg.Color=ColorSequence.new(Color3.fromRGB(22,22,30),Color3.fromRGB(14,14,18)); _fg.Rotation=90; _fg.Parent=frame
    local title=Instance.new("TextLabel"); title.Size=UDim2.new(1,0,0,34); title.BackgroundColor3=Color3.fromRGB(24,24,31); title.BorderSizePixel=0; title.Text="  LUNAR"; title.TextColor3=Color3.fromRGB(230,230,240); title.Font=Enum.Font.GothamBold; title.TextSize=14; title.TextXAlignment=Enum.TextXAlignment.Left; title.Parent=frame; corner(title,10)
    local minB=Instance.new("TextButton"); minB.Size=UDim2.fromOffset(30,22); minB.Position=UDim2.new(1,-36,0,6); minB.BackgroundColor3=Color3.fromRGB(40,40,48); minB.BorderSizePixel=0; minB.Text="-"; minB.TextColor3=Color3.fromRGB(220,220,228); minB.Font=Enum.Font.GothamBold; minB.TextSize=16; minB.Parent=title; corner(minB,6)
    local body=Instance.new("Frame"); body.Size=UDim2.new(1,0,1,-34); body.Position=UDim2.fromOffset(0,34); body.BackgroundTransparency=1; body.Parent=frame
    do local dg,di,ds,sp; title.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dg=true; ds=input.Position; sp=frame.Position; input.Changed:Connect(function() if input.UserInputState==Enum.UserInputState.End then dg=false end end) end end); title.InputChanged:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch then di=input end end); UIS.InputChanged:Connect(function(input) if input==di and dg then local dd=input.Position-ds; frame.Position=UDim2.new(sp.X.Scale,sp.X.Offset+dd.X,sp.Y.Scale,sp.Y.Offset+dd.Y) end end); local mn=false; minB.Activated:Connect(function() mn=not mn; body.Visible=not mn; frame.Size=(mn and UDim2.fromOffset(frame.AbsoluteSize.X,34)) or SZ_M; minB.Text=(mn and "+") or "-" end) end

    local TABS={"VISUAL","MOV","COMBAT","MISC","LOGS","PRC"}
    local tabbtns={}; local tx=8
    for _,nm in ipairs(TABS) do local bb=Instance.new("TextButton"); bb.Size=UDim2.fromOffset(44,26); bb.Position=UDim2.fromOffset(tx,6); bb.BackgroundColor3=Color3.fromRGB(30,30,38); bb.BorderSizePixel=0; bb.Text=nm; bb.TextColor3=Color3.fromRGB(150,150,165); bb.Font=Enum.Font.GothamBold; bb.TextSize=10; bb.Parent=body; corner(bb,7); tabbtns[nm]=bb; tx=tx+47 end
    local viewport=Instance.new("Frame"); viewport.Size=UDim2.new(1,-12,1,-46); viewport.Position=UDim2.fromOffset(6,40); viewport.BackgroundTransparency=1; viewport.ClipsDescendants=true; viewport.Parent=body

    local tabsdata={}; local activeTab="VISUAL"; local scrollMoved=false; local scrollY=0; local scrollOff=0; local scrollActive=false
    local function newtab(nm) local cf=Instance.new("Frame"); cf.BackgroundTransparency=1; cf.Size=UDim2.new(1,0,0,0); cf.Position=UDim2.fromOffset(0,0); cf.Visible=false; cf.Parent=viewport; local t={frame=cf,y=0,h=0,offset=0}; tabsdata[nm]=t; return t end
    local function switch(nm) activeTab=nm; for n,t in pairs(tabsdata) do t.frame.Visible=(n==nm); if n==nm then t.offset=0; t.frame.Position=UDim2.fromOffset(0,0) end end; for n,bb in pairs(tabbtns) do bb.BackgroundColor3=(n==nm) and Color3.fromRGB(52,90,150) or Color3.fromRGB(30,30,38); bb.TextColor3=(n==nm) and Color3.fromRGB(255,255,255) or Color3.fromRGB(150,150,165) end end
    local function sec(t,txt) local l=Instance.new("TextLabel"); l.Size=UDim2.new(1,-4,0,18); l.Position=UDim2.fromOffset(2,t.y); l.BackgroundTransparency=1; l.Text=" "..txt; l.TextXAlignment=Enum.TextXAlignment.Left; l.TextColor3=Color3.fromRGB(110,170,255); l.Font=Enum.Font.GothamBold; l.TextSize=10; l.Parent=t.frame; t.y=t.y+22 end
    local function tog(t,label,key) local r=Instance.new("TextButton"); r.Size=UDim2.new(1,-4,0,32); r.Position=UDim2.fromOffset(2,t.y); r.BackgroundColor3=Color3.fromRGB(30,30,38); r.BorderSizePixel=0; r.Text=""; r.AutoButtonColor=false; r.Parent=t.frame; corner(r,7); local lb=Instance.new("TextLabel"); lb.Size=UDim2.new(1,-60,1,0); lb.Position=UDim2.fromOffset(12,0); lb.BackgroundTransparency=1; lb.Text=label; lb.TextXAlignment=Enum.TextXAlignment.Left; lb.TextColor3=Color3.fromRGB(212,214,228); lb.Font=Enum.Font.Gotham; lb.TextSize=12; lb.Parent=r; local p=Instance.new("TextLabel"); p.Size=UDim2.fromOffset(42,20); p.Position=UDim2.new(1,-50,0.5,-10); p.TextSize=10; p.Font=Enum.Font.GothamBold; p.Parent=r; corner(p,10); local function rd() local on=C[key]; p.Text=(on and "ON") or "OFF"; p.BackgroundColor3=(on and Color3.fromRGB(70,140,90)) or Color3.fromRGB(52,54,68); p.TextColor3=(on and Color3.fromRGB(255,255,255)) or Color3.fromRGB(150,150,165) end; r.Activated:Connect(function() if scrollMoved then return end; C[key]=not C[key]; rd() end); rd(); t.y=t.y+38 end
    local function step(t,label,minv,maxv,stepv,get,set) local r=Instance.new("Frame"); r.Size=UDim2.new(1,-4,0,32); r.Position=UDim2.fromOffset(2,t.y); r.BackgroundColor3=Color3.fromRGB(30,30,38); r.BorderSizePixel=0; r.Parent=t.frame; corner(r,7); local lb=Instance.new("TextLabel"); lb.Size=UDim2.new(1,-120,1,0); lb.Position=UDim2.fromOffset(12,0); lb.BackgroundTransparency=1; lb.Text=label; lb.TextXAlignment=Enum.TextXAlignment.Left; lb.TextColor3=Color3.fromRGB(212,214,228); lb.Font=Enum.Font.Gotham; lb.TextSize=12; lb.Parent=r; local val=Instance.new("TextLabel"); val.Size=UDim2.fromOffset(46,20); val.Position=UDim2.new(1,-92,0.5,-10); val.BackgroundColor3=Color3.fromRGB(44,46,60); val.TextColor3=Color3.fromRGB(220,220,235); val.Font=Enum.Font.GothamBold; val.TextSize=11; val.Text=tostring(math.floor(get())); val.Parent=r; corner(val,6); local minus=Instance.new("TextButton"); minus.Size=UDim2.fromOffset(24,24); minus.Position=UDim2.new(1,-72,0.5,-12); minus.BackgroundColor3=Color3.fromRGB(54,54,66); minus.BorderSizePixel=0; minus.Text="-"; minus.TextColor3=Color3.fromRGB(230,230,240); minus.Font=Enum.Font.GothamBold; minus.TextSize=14; minus.Parent=r; corner(minus,6); local plus=Instance.new("TextButton"); plus.Size=UDim2.fromOffset(24,24); plus.Position=UDim2.new(1,-42,0.5,-12); plus.BackgroundColor3=Color3.fromRGB(54,54,66); plus.BorderSizePixel=0; plus.Text="+"; plus.TextColor3=Color3.fromRGB(230,230,240); plus.Font=Enum.Font.GothamBold; plus.TextSize=14; plus.Parent=r; corner(plus,6); local function upd() local v=get(); val.Text=tostring(math.floor(v)) end; minus.Activated:Connect(function() if scrollMoved then return end; local v=math.clamp(get()-stepv,minv,maxv); set(v); upd() end); plus.Activated:Connect(function() if scrollMoved then return end; local v=math.clamp(get()+stepv,minv,maxv); set(v); upd() end); t.y=t.y+38 end
    local function btn(t,label,onclick,bg) local r=Instance.new("TextButton"); r.Size=UDim2.new(1,-4,0,32); r.Position=UDim2.fromOffset(2,t.y); r.BackgroundColor3=bg or Color3.fromRGB(46,70,120); r.BorderSizePixel=0; r.Text=label; r.TextColor3=Color3.fromRGB(235,238,255); r.Font=Enum.Font.GothamBold; r.TextSize=12; r.Parent=t.frame; corner(r,7); r.Activated:Connect(function() if scrollMoved then return end; onclick() end); t.y=t.y+38 end
    local function swrow(t,label,onpick) local r=Instance.new("Frame"); r.Size=UDim2.new(1,-4,0,52); r.Position=UDim2.fromOffset(2,t.y); r.BackgroundColor3=Color3.fromRGB(30,30,38); r.BorderSizePixel=0; r.Parent=t.frame; corner(r,7); local lb=Instance.new("TextLabel"); lb.Size=UDim2.new(1,-8,0,16); lb.Position=UDim2.fromOffset(10,4); lb.BackgroundTransparency=1; lb.Text=label; lb.TextXAlignment=Enum.TextXAlignment.Left; lb.TextColor3=Color3.fromRGB(212,214,228); lb.Font=Enum.Font.Gotham; lb.TextSize=11; lb.Parent=r; local pal={Color3.fromRGB(130,200,255),Color3.fromRGB(255,80,80),Color3.fromRGB(120,255,140),Color3.fromRGB(255,200,60),Color3.fromRGB(200,120,255),Color3.fromRGB(255,255,255),Color3.fromRGB(60,220,220),Color3.fromRGB(255,120,200)}; local sx=10; for _,col in ipairs(pal) do local sw=Instance.new("TextButton"); sw.Size=UDim2.fromOffset(22,22); sw.Position=UDim2.fromOffset(sx,22); sw.BackgroundColor3=col; sw.BorderSizePixel=0; sw.Text=""; sw.Parent=r; corner(sw,11); sw.Activated:Connect(function() if scrollMoved then return end; onpick(col) end); sx=sx+26 end; t.y=t.y+58 end

    local vt=newtab("VISUAL"); sec(vt,"ESP"); tog(vt,"Player ESP","players"); tog(vt,"Nome + Role","name"); tog(vt,"HP Bar","health"); sec(vt,"CAIXA (uma por vez)")
    local boxLbl=Instance.new("TextLabel"); boxLbl.Size=UDim2.new(1,-4,0,18); boxLbl.Position=UDim2.fromOffset(2,vt.y); boxLbl.BackgroundTransparency=1; boxLbl.Text="  nenhuma"; boxLbl.TextXAlignment=Enum.TextXAlignment.Left; boxLbl.TextColor3=Color3.fromRGB(160,200,255); boxLbl.Font=Enum.Font.Gotham; boxLbl.TextSize=11; boxLbl.Parent=vt.frame; vt.y=vt.y+20
    local function setbox(kind) C.box2d=(kind=="Corpo"); C.corners=(kind=="Pontas"); C.box3d=(kind=="3D"); boxLbl.Text="  "..((kind=="Nenhuma") and "nenhuma" or kind) end
    local brow=Instance.new("Frame"); brow.Size=UDim2.new(1,-4,0,30); brow.Position=UDim2.fromOffset(2,vt.y); brow.BackgroundTransparency=1; brow.Parent=vt.frame; local bx=0
    for _,k in ipairs({"Nenhuma","Corpo","Pontas","3D"}) do local bb=Instance.new("TextButton"); bb.Size=UDim2.fromOffset(66,28); bb.Position=UDim2.fromOffset(bx,0); bb.BackgroundColor3=Color3.fromRGB(44,46,60); bb.BorderSizePixel=0; bb.Text=k; bb.TextColor3=Color3.fromRGB(210,212,228); bb.Font=Enum.Font.GothamBold; bb.TextSize=11; bb.Parent=brow; corner(bb,6); bb.Activated:Connect(function() if scrollMoved then return end; setbox(k) end); bx=bx+70 end
    vt.y=vt.y+38; sec(vt,"LINHAS"); tog(vt,"Esqueleto","skeleton"); tog(vt,"Snapline","snapline"); tog(vt,"Ponto","dot"); tog(vt,"Chams","chams"); sec(vt,"AJUSTE"); step(vt,"Distancia",100,2000,100,function() return C.max_dist end,function(v) C.max_dist=v end); step(vt,"Offset X",-400,400,5,function() return C.ox end,function(v) C.ox=v end); step(vt,"Offset Y",-400,400,5,function() return C.oy end,function(v) C.oy=v end); swrow(vt,"Cor ESP",function(c) C.esp_color=c end); tog(vt,"Colorir por papel","role_on"); btn(vt,"Reset ESP",function() for _,t in pairs(pool) do destroy_pool(t) end; pool={}; clear_coins(); log("[Lunar] ESP limpo") end,Color3.fromRGB(120,60,60)); vt.h=vt.y; vt.frame.Size=UDim2.new(1,0,0,vt.y)

    local ct=newtab("COMBAT"); sec(ct,"ASSASSINO"); tog(ct,"Revelar Assassino","reveal"); sec(ct,"REMOTES (exploratorio)"); btn(ct,"Give Weapon",function() fire_remote({"Remotes","Gameplay","GiveWeapon"},{},false) end); btn(ct,"GetCoin x30",function() local r=ReplicatedStorage; for _,n in ipairs({"Remotes","Gameplay","GetCoin"}) do r=r and r:FindFirstChild(n) end; if r then for i=1,30 do pcall(function() r:FireServer() end) end; log("[ok] GetCoin x30") else log("[x] GetCoin nao achado") end end); btn(ct,"GiveXP",function() fire_remote({"Remotes","Inventory","GiveXP"},{},false) end); btn(ct,"EliminatePlayer (assassino)",function() local r=ReplicatedStorage; for _,n in ipairs({"Remotes","Gameplay","EliminatePlayer"}) do r=r and r:FindFirstChild(n) end; local m=nil; for _,pl in ipairs(Players:GetPlayers()) do if pl~=LP and get_role(pl)=="Murderer" then m=pl end end; if r and m then local okr,res=pcall(function() return r:InvokeServer(m) end); log((okr and "[ok] Eliminate -> " or "[x] ")..tostring(res)) else log("[x] remote/alvo indisponivel") end end,Color3.fromRGB(120,50,50)); ct.h=ct.y; ct.frame.Size=UDim2.new(1,0,0,ct.y)
    local mov=newtab("MOV"); sec(mov,"VOAR"); tog(mov,"Voar (WASD + pad)","fly"); step(mov,"Velocidade voo",20,400,10,function() return C.fly_speed end,function(v) C.fly_speed=v end); sec(mov,"COLISAO"); tog(mov,"Atravessar paredes (noclip)","noclip"); local _tip=Instance.new("TextLabel"); _tip.Size=UDim2.new(1,-8,0,30); _tip.Position=UDim2.fromOffset(4,mov.y); _tip.BackgroundTransparency=1; _tip.Text="  Voo: WASD move, Space sobe, Shift desce"; _tip.TextXAlignment=Enum.TextXAlignment.Left; _tip.TextColor3=Color3.fromRGB(150,160,185); _tip.Font=Enum.Font.Gotham; _tip.TextSize=11; _tip.Parent=mov.frame; mov.y=mov.y+34; mov.h=mov.y; mov.frame.Size=UDim2.new(1,0,0,mov.y)


    local mt=newtab("MISC"); sec(mt,"FARM"); tog(mt,"Coin ESP","coin_esp"); tog(mt,"Auto-Collect","auto_collect"); tog(mt,"Auto-Gun","auto_gun"); sec(mt,"SISTEMA"); btn(mt,"Reset ESP",function() for _,t in pairs(pool) do destroy_pool(t) end; pool={}; log("[Lunar] ESP limpo") end,Color3.fromRGB(90,60,60)); btn(mt,"DESLIGAR TUDO (Unload)",function() running=false; pcall(function() for _,t in pairs(pool) do destroy_pool(t) end end); pool={}; clear_coins(); pcall(function() gui:Destroy() end); pcall(function() espGui:Destroy() end); log("[Lunar] unloaded") end,Color3.fromRGB(150,50,50)); mt.h=mt.y; mt.frame.Size=UDim2.new(1,0,0,mt.y)

    local lt=newtab("LOGS"); sec(lt,"TERMINAL"); local term=Instance.new("TextLabel"); term.Size=UDim2.new(1,-4,0,180); term.Position=UDim2.fromOffset(2,lt.y); term.BackgroundColor3=Color3.fromRGB(8,10,8); term.BorderSizePixel=0; term.Text=""; term.TextXAlignment=Enum.TextXAlignment.Left; term.TextYAlignment=Enum.TextYAlignment.Top; term.TextColor3=Color3.fromRGB(120,255,140); term.Font=Enum.Font.Code; term.TextSize=11; term.TextWrapped=true; term.Parent=lt.frame; corner(term,6); lt.y=lt.y+188
    task.spawn(function() while running do pcall(function() local n=16; local s=#LOGS-n+1; if s<1 then s=1 end; local lines={} for i=s,#LOGS do lines[#lines+1]=LOGS[i] end; term.Text=table.concat(lines,"\n") end) task.wait(0.3) end end)
    btn(lt,"Copiar logs",function() if setclipboard then pcall(setclipboard,table.concat(LOGS,"\n")); log("[Lunar] logs copiados") else log("setclipboard indisponivel") end end); btn(lt,"Limpar logs",function() LOGS={}; term.Text="" end,Color3.fromRGB(90,60,60)); btn(lt,"Dump Tools",function() log("=== TOOLS ==="); for _,o in ipairs(Workspace:GetDescendants()) do if o:IsA("Tool") then log("  "..o.Name.." parent="..tostring(o.Parent and o.Parent.Name)) end end end); lt.h=lt.y; lt.frame.Size=UDim2.new(1,0,0,lt.y)

    local pt=newtab("PRC"); sec(pt,"PERFIL"); btn(pt,"Nome: "..LP.Name,function() if setclipboard then pcall(setclipboard,LP.Name) end end,Color3.fromRGB(40,44,58)); btn(pt,"Listar players (logs)",function() log("=== PLAYERS ("..#Players:GetPlayers()..") ==="); for _,pl in ipairs(Players:GetPlayers()) do log("  "..pl.Name.." ["..get_role(pl).."]") end end); sec(pt,"TAMANHO"); local szr=Instance.new("Frame"); szr.Size=UDim2.new(1,-4,0,30); szr.Position=UDim2.fromOffset(2,pt.y); szr.BackgroundTransparency=1; szr.Parent=pt.frame; local sx2=0; for _,s in ipairs({{"P",SZ_P},{"M",SZ_M},{"G",SZ_G}}) do local bb=Instance.new("TextButton"); bb.Size=UDim2.fromOffset(76,30); bb.Position=UDim2.fromOffset(sx2,0); bb.BackgroundColor3=Color3.fromRGB(44,46,60); bb.BorderSizePixel=0; bb.Text=s[1]; bb.TextColor3=Color3.fromRGB(210,212,228); bb.Font=Enum.Font.GothamBold; bb.TextSize=12; bb.Parent=szr; corner(bb,6); local szv=s[2]; bb.Activated:Connect(function() if scrollMoved then return end; frame.Size=szv end); sx2=sx2+82 end; pt.y=pt.y+38; pt.h=pt.y; pt.frame.Size=UDim2.new(1,0,0,pt.y)

    UIS.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then local p=input.Position; local ap=viewport.AbsolutePosition; local as=viewport.AbsoluteSize; if p.X>=ap.X and p.X<=ap.X+as.X and p.Y>=ap.Y and p.Y<=ap.Y+as.Y then scrollMoved=false; scrollY=p.Y; scrollOff=tabsdata[activeTab].offset or 0; scrollActive=true end end end)
    UIS.InputChanged:Connect(function(input) if scrollActive and (input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseMovement) then local dy=input.Position.Y-scrollY; if math.abs(dy)>10 then scrollMoved=true end; local t=tabsdata[activeTab]; local vh=viewport.AbsoluteSize.Y; local minOff=math.min(0,vh-t.h); local off=math.clamp(scrollOff+dy,minOff,0); t.offset=off; t.frame.Position=UDim2.fromOffset(0,off) end end)
    UIS.InputEnded:Connect(function(input) if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then scrollActive=false; task.delay(0.06,function() scrollMoved=false end) end end)
    for _,nm in ipairs(TABS) do tabbtns[nm].Activated:Connect(function() if scrollMoved then return end; switch(nm) end) end
    switch("VISUAL")

    -- FLY PAD (botoes subir/descer, aparece quando VOAR ligado)
    local pad=Instance.new("Frame"); pad.Size=UDim2.fromOffset(64,150); pad.Position=UDim2.new(1,-84,0.5,-75); pad.BackgroundTransparency=1; pad.Visible=false; pad.Parent=espGui
    local up=Instance.new("TextButton"); up.Size=UDim2.fromOffset(64,64); up.Position=UDim2.fromOffset(0,0); up.BackgroundColor3=Color3.fromRGB(50,90,150); up.BackgroundTransparency=0.25; up.BorderSizePixel=0; up.Text="▲ SUBIR"; up.TextColor3=Color3.fromRGB(255,255,255); up.Font=Enum.Font.GothamBold; up.TextSize=13; up.Parent=pad; corner(up,12)
    local dn=Instance.new("TextButton"); dn.Size=UDim2.fromOffset(64,64); dn.Position=UDim2.fromOffset(0,86); dn.BackgroundColor3=Color3.fromRGB(150,60,60); dn.BackgroundTransparency=0.25; dn.BorderSizePixel=0; dn.Text="▼ DESCER"; dn.TextColor3=Color3.fromRGB(255,255,255); dn.Font=Enum.Font.GothamBold; dn.TextSize=13; dn.Parent=pad; corner(dn,12)
    up.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then flyUp=true end end)
    up.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then flyUp=false end end)
    dn.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then flyDown=true end end)
    dn.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then flyDown=false end end)
    task.spawn(function() while running do pcall(function() pad.Visible=C.fly end) task.wait(0.2) end end)

    log("[Lunar] carregado — place "..game.PlaceId.." | ESP GUI + fly buttons")
end)

if ok then print("[Lunar] EXECUTOU OK") else warn("[Lunar] ERRO: "..tostring(err)) end
