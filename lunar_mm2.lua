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
    local function tools_of(pl)
        local found={}
        local bags={pl.Character,pl:FindFirstChild("Backpack")}
        for _,bag in ipairs(bags) do
            if bag then
                for _,o in ipairs(bag:GetChildren()) do
                    if o:IsA("Tool") then found[#found+1]=o.Name end
                end
            end
        end
        return found
    end
    local function get_role(pl)
        local ch=pl.Character
        if not ch then return "Saindo" end
        local hum=ch:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health<=0 then return "Morto" end
        local names={}
        for _,n in ipairs(tools_of(pl)) do names[#names+1]=n:lower() end
        local attr=pl:GetAttribute("Role") or ch:GetAttribute("Role")
        if type(attr)=="string" then
            local a=attr:lower()
            if a:find("murder") then return "Murderer" end
            if a:find("sheriff") then return "Sheriff" end
            if a:find("innocent") then return "Innocent" end
        end
        for _,n in ipairs(names) do
            if n:find("knife") then return "Murderer" end
        end
        for _,n in ipairs(names) do
            if n:find("gun") or n:find("revolver") or n:find("pistol") then return "Sheriff" end
        end
        return "Innocent"
    end
    local function part_of(ch,names) for _,n in ipairs(names) do local p=ch:FindFirstChild(n); if p then return p end end return nil end

    -- ===== ESP ENGINE v3 =====
    local espGui=Instance.new("ScreenGui")
    espGui.Name="LunarESP"; espGui.IgnoreGuiInset=true; espGui.ResetOnSpawn=false
    espGui.DisplayOrder=5; espGui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    local epok=pcall(function() espGui.Parent=gethui and gethui() or LP:WaitForChild("PlayerGui") end)
    if not epok or not espGui.Parent then pcall(function() espGui.Parent=LP:WaitForChild("PlayerGui") end) end

    local pool={}
    local ESPSTAT={targets=0,drawn=0,err="",roles="-"}

    local R6_BONES={
        {{"Head"},{"Torso"}},
        {{"Torso"},{"Left Arm"}},
        {{"Torso"},{"Right Arm"}},
        {{"Torso"},{"Left Leg"}},
        {{"Torso"},{"Right Leg"}},
    }
    local R15_BONES={
        {{"Head"},{"UpperTorso"}},
        {{"UpperTorso"},{"LowerTorso"}},
        {{"UpperTorso"},{"LeftUpperArm"}},{{"LeftUpperArm"},{"LeftLowerArm"}},{{"LeftLowerArm"},{"LeftHand"}},
        {{"UpperTorso"},{"RightUpperArm"}},{{"RightUpperArm"},{"RightLowerArm"}},{{"RightLowerArm"},{"RightHand"}},
        {{"LowerTorso"},{"LeftUpperLeg"}},{{"LeftUpperLeg"},{"LeftLowerLeg"}},{{"LeftLowerLeg"},{"LeftFoot"}},
        {{"LowerTorso"},{"RightUpperLeg"}},{{"RightUpperLeg"},{"RightLowerLeg"}},{{"RightLowerLeg"},{"RightFoot"}},
    }
    local MAX_BONES=#R15_BONES
    local CORNERS={{-1,-1,-1},{1,-1,-1},{1,1,-1},{-1,1,-1},{-1,-1,1},{1,-1,1},{1,1,1},{-1,1,1}}
    local EDGES={{1,2},{2,3},{3,4},{4,1},{5,6},{6,7},{7,8},{8,5},{1,5},{2,6},{3,7},{4,8}}
    local BODY_R6={"Head","Torso","Left Arm","Right Arm","Left Leg","Right Leg"}
    local BODY_R15={"Head","UpperTorso","LowerTorso","LeftUpperArm","LeftLowerArm","LeftHand",
                    "RightUpperArm","RightLowerArm","RightHand","LeftUpperLeg","LeftLowerLeg","LeftFoot",
                    "RightUpperLeg","RightLowerLeg","RightFoot"}

    local function PP(pl)
        local t=pool[pl]
        if not t then
            t={lines={},corners={},edges={},joints={},box=nil,boxstroke=nil,dot=nil,name=nil,
               hpbg=nil,hpfg=nil,hl=nil,dist=nil,reveal=nil}
            pool[pl]=t
        end
        return t
    end
    local function newframe(size)
        local f=Instance.new("Frame")
        f.BorderSizePixel=0; f.AnchorPoint=Vector2.new(0.5,0.5)
        f.BackgroundColor3=Color3.new(1,1,1); f.Visible=false; f.Parent=espGui
        if size then f.Size=size end
        return f
    end
    local function mkline(t,i) if not t.lines[i] then t.lines[i]=newframe() end return t.lines[i] end
    local function mkcorner(t,i) if not t.corners[i] then t.corners[i]=newframe() end return t.corners[i] end
    local function mkedge(t,i) if not t.edges[i] then t.edges[i]=newframe() end return t.edges[i] end
    local function mkjoint(t,i)
        if not t.joints[i] then
            t.joints[i]=newframe(UDim2.fromOffset(4,4))
            local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(1,0); c.Parent=t.joints[i]
        end
        return t.joints[i]
    end

    local function seg(f,x1,y1,x2,y2,color,th)
        if not f then return end
        local dx,dy=x2-x1,y2-y1
        local len=math.sqrt(dx*dx+dy*dy)
        if len<0.5 then f.Visible=false; return end
        f.Position=UDim2.fromOffset((x1+x2)/2,(y1+y2)/2)
        f.Size=UDim2.fromOffset(len,th or 1)
        f.Rotation=math.deg(math.atan2(dy,dx))
        f.BackgroundColor3=color
        f.Visible=true
    end

    local function ensure_box(t)
        if not t.box then
            local f=Instance.new("Frame")
            f.BackgroundTransparency=1; f.BorderSizePixel=0; f.Parent=espGui
            local s=Instance.new("UIStroke"); s.Thickness=1.5; s.Parent=f
            t.box=f; t.boxstroke=s
        end
    end
    local function ensure_dot(t)
        if not t.dot then
            t.dot=newframe(UDim2.fromOffset(7,7))
            local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(1,0); c.Parent=t.dot
        end
    end
    local function ensure_name(t)
        if not t.name then
            local l=Instance.new("TextLabel")
            l.BackgroundTransparency=1; l.Size=UDim2.new(0,260,0,16); l.AnchorPoint=Vector2.new(0.5,0.5)
            l.Font=Enum.Font.GothamBold; l.TextSize=13; l.TextColor3=Color3.new(1,1,1)
            l.TextStrokeTransparency=0.3; l.Text=""; l.Parent=espGui
            t.name=l
        end
    end
    local function ensure_hp(t)
        if not t.hpbg then
            local a=Instance.new("Frame"); a.BorderSizePixel=0; a.BackgroundColor3=Color3.fromRGB(20,20,20); a.Parent=espGui
            local b=Instance.new("Frame"); b.BorderSizePixel=0; b.Parent=espGui
            t.hpbg=a; t.hpfg=b
        end
    end

    local function hide_all(t)
        for _,f in ipairs(t.lines) do f.Visible=false end
        for _,f in ipairs(t.corners) do f.Visible=false end
        for _,f in ipairs(t.edges) do f.Visible=false end
        for _,f in ipairs(t.joints) do f.Visible=false end
        if t.box then t.box.Visible=false end
        if t.dot then t.dot.Visible=false end
        if t.name then t.name.Visible=false end
        if t.hpbg then t.hpbg.Visible=false end
        if t.hpfg then t.hpfg.Visible=false end
    end
    local function destroy_pool(t)
        for _,f in ipairs(t.lines) do if f then f:Destroy() end end
        for _,f in ipairs(t.corners) do if f then f:Destroy() end end
        for _,f in ipairs(t.edges) do if f then f:Destroy() end end
        for _,f in ipairs(t.joints) do if f then f:Destroy() end end
        for _,k in ipairs({"box","dot","name","hpbg","hpfg"}) do if t[k] then t[k]:Destroy() end end
        if t.hl then t.hl:Destroy() end
    end
    local function clear_esp()
        for pl,t in pairs(pool) do destroy_pool(t); pool[pl]=nil end
    end

    local function body_limits(ch)
        local list = ch:FindFirstChild("UpperTorso") and BODY_R15 or BODY_R6
        local mn,mx=nil,nil
        for _,nm in ipairs(list) do
            local p=ch:FindFirstChild(nm)
            if p and p:IsA("BasePart") then
                local h=p.Size/2
                for _,sx in ipairs({-1,1}) do
                    for _,sy in ipairs({-1,1}) do
                        for _,sz in ipairs({-1,1}) do
                            local w=(p.CFrame*Vector3.new(sx*h.X,sy*h.Y,sz*h.Z)).Position
                            if not mn then mn,mx=w,w
                            else
                                mn=Vector3.new(math.min(mn.X,w.X),math.min(mn.Y,w.Y),math.min(mn.Z,w.Z))
                                mx=Vector3.new(math.max(mx.X,w.X),math.max(mx.Y,w.Y),math.max(mx.Z,w.Z))
                            end
                        end
                    end
                end
            end
        end
        return mn,mx
    end

    local function w2s(p)
        local sp,on=Camera:WorldToScreenPoint(p)
        return sp.X,sp.Y,(on and sp.Z>0)
    end

    local function draw_player(pl)
        local t=PP(pl)
        hide_all(t)
        local ch=pl.Character
        local function off() if t.hl then t.hl.Enabled=false end end
        if pl==LP or not ch then off(); return end
        local hum=ch:FindFirstChildOfClass("Humanoid")
        local root=ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Torso")
        if not hum or hum.Health<=0 then off(); return end
        if not root then off(); return end

        local role=get_role(pl)
        local dist=(root.Position-Camera.CFrame.Position).Magnitude
        local hunted = (C.reveal and role=="Murderer")
        if dist>C.max_dist and not hunted then off(); return end

        local mn,mx=body_limits(ch)
        if not mn then off(); return end

        local minx,miny,maxx,maxy=math.huge,math.huge,-math.huge,-math.huge
        local pt={}
        local any=false
        for i,s in ipairs(CORNERS) do
            local wp=Vector3.new(
                (s[1]<0) and mn.X or mx.X,
                (s[2]<0) and mn.Y or mx.Y,
                (s[3]<0) and mn.Z or mx.Z)
            local x,y,vis=w2s(wp)
            pt[i]={x=x,y=y,on=vis}
            if vis then
                any=true
                if x<minx then minx=x end
                if x>maxx then maxx=x end
                if y<miny then miny=y end
                if y>maxy then maxy=y end
            end
        end
        if not any then off(); return end

        local W,H=maxx-minx,maxy-miny
        if W<2 or H<2 then off(); return end

        local col=C.role_on and (role_color[role] or C.esp_color) or C.esp_color
        if hunted then col=Color3.fromRGB(255,40,40) end
        local th=C.thickness or 1.5

        if C.box2d or hunted then
            ensure_box(t)
            t.box.Position=UDim2.fromOffset(minx,miny)
            t.box.Size=UDim2.fromOffset(W,H)
            t.boxstroke.Color=col
            t.boxstroke.Thickness=hunted and 3 or 1.5
            t.box.Visible=true
        end

        if C.corners then
            local L=math.clamp(math.min(W,H)*0.25,6,40)
            local segs={
                {minx,miny,minx+L,miny},{minx,miny,minx,miny+L},
                {maxx,miny,maxx-L,miny},{maxx,miny,maxx,miny+L},
                {minx,maxy,minx+L,maxy},{minx,maxy,minx,maxy-L},
                {maxx,maxy,maxx-L,maxy},{maxx,maxy,maxx,maxy-L},
            }
            for i,s in ipairs(segs) do seg(mkcorner(t,i),s[1],s[2],s[3],s[4],col,th) end
        end

        if C.box3d then
            for i,e in ipairs(EDGES) do
                local a,b=pt[e[1]],pt[e[2]]
                local f=mkedge(t,i)
                if a.on and b.on then seg(f,a.x,a.y,b.x,b.y,col,1)
                else f.Visible=false end
            end
        end

        if C.skeleton then
            local bones=(ch:FindFirstChild("UpperTorso") and R15_BONES or R6_BONES)
            local ji=0
            for i,b in ipairs(bones) do
                local a=part_of(ch,b[1])
                local c=part_of(ch,b[2])
                local f=mkline(t,i)
                if a and c and a~=c then
                    local ax,ay,av=w2s(a.Position)
                    local cx,cy,cv=w2s(c.Position)
                    if av and cv then
                        seg(f,ax,ay,cx,cy,col,th)
                        ji=ji+1; local j=mkjoint(t,ji)
                        j.Position=UDim2.fromOffset(ax,ay); j.BackgroundColor3=col; j.Visible=true
                        ji=ji+1; local j2=mkjoint(t,ji)
                        j2.Position=UDim2.fromOffset(cx,cy); j2.BackgroundColor3=col; j2.Visible=true
                    else f.Visible=false end
                else f.Visible=false end
            end
        end

        if C.snapline or hunted then
            seg(mkline(t,MAX_BONES+1),Camera.ViewportSize.X/2,Camera.ViewportSize.Y,
                (minx+maxx)/2,maxy,col,th)
        end

        if C.dot then
            local hp=ch:FindFirstChild("Head")
            if hp then
                local hx,hy,hv=w2s(hp.Position)
                if hv then
                    ensure_dot(t)
                    t.dot.Position=UDim2.fromOffset(hx,hy)
                    t.dot.BackgroundColor3=col
                    t.dot.Visible=true
                end
            end
        end

        if C.name or hunted then
            ensure_name(t)
            t.name.Position=UDim2.fromOffset((minx+maxx)/2,miny-16)
            if hunted then
                t.name.Text=pl.Name.."  << ASSASSINO >>"
            else
                t.name.Text=string.format("%s [%s] %dm",pl.Name,role,math.floor(dist/3))
            end
            t.name.TextColor3=col
            t.name.Visible=true
        end

        if C.health then
            ensure_hp(t)
            local f=math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1)
            local bx=minx-7
            t.hpbg.Position=UDim2.fromOffset(bx,miny)
            t.hpbg.Size=UDim2.fromOffset(3,H)
            t.hpbg.Visible=true
            t.hpfg.Position=UDim2.fromOffset(bx,miny+H*(1-f))
            t.hpfg.Size=UDim2.fromOffset(3,H*f)
            t.hpfg.BackgroundColor3=Color3.fromRGB(255*(1-f),255*f,60)
            t.hpfg.Visible=true
        end

        if C.chams then
            if not t.hl or t.hl.Parent~=ch then
                if t.hl then t.hl:Destroy() end
                t.hl=Instance.new("Highlight")
                t.hl.Parent=ch
                t.hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
                t.hl.FillTransparency=0.55
                t.hl.OutlineTransparency=0
            end
            t.hl.FillColor=col; t.hl.OutlineColor=col; t.hl.Enabled=true
        elseif t.hl then
            t.hl.Enabled=false
        end

        ESPSTAT.drawn=ESPSTAT.drawn+1
    end

    RunService.RenderStepped:Connect(function()
        if not running then return end
        local ok,err=pcall(function()
            Camera=Workspace.CurrentCamera
            if C.players and not C._preset then
                C._preset=true
                C.box2d=true; C.name=true; C.health=true; C.chams=true
            elseif not C.players and C._preset then
                C._preset=false
            end
            local anyOn = C.players or C.box2d or C.corners or C.box3d or C.skeleton
                or C.snapline or C.dot or C.name or C.health or C.chams or C.reveal
            if not anyOn then
                if next(pool)~=nil then clear_esp() end
                ESPSTAT.targets=0; ESPSTAT.drawn=0
                return
            end
            ESPSTAT.drawn=0
            ESPSTAT.targets=0
            local active={}
            for _,pl in ipairs(Players:GetPlayers()) do
                active[pl]=true
                if pl~=LP then ESPSTAT.targets=ESPSTAT.targets+1 end
                draw_player(pl)
            end
            for pl,t in pairs(pool) do
                if not active[pl] then
                    hide_all(t)
                    if t.hl then t.hl.Enabled=false end
                    destroy_pool(t)
                    pool[pl]=nil
                end
            end
        end)
        if not ok then ESPSTAT.err=tostring(err) end
    end)

    -- COIN (esp + auto-coleta)
    local coin_marks={}
    local last_coin=0

    local function clear_coins()
        for o,hl in pairs(coin_marks) do
            if hl and hl.Parent then hl:Destroy() end
            coin_marks[o]=nil
        end
    end

    local function is_coin_part(obj)
        if not obj:IsA("BasePart") then return false end
        local n=obj.Name:lower()
        if n:find("coin",1,true) then return true end
        if n:find("cash",1,true) then return true end
        return false
    end

    task.spawn(function()
        while running do
            pcall(function()
                local ch=LP.Character
                local root=ch and (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Torso"))
                local seen={}

                for _,obj in ipairs(Workspace:GetDescendants()) do
                    if is_coin_part(obj) then
                        seen[obj]=true
                        if C.coin_esp then
                            local hl=coin_marks[obj]
                            if not hl or hl.Parent~=obj then
                                if hl then hl:Destroy() end
                                hl=Instance.new("Highlight")
                                hl.FillColor=Color3.fromRGB(255,215,0)
                                hl.OutlineColor=Color3.fromRGB(255,215,0)
                                hl.FillTransparency=0.35
                                hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
                                hl.Parent=obj
                                coin_marks[obj]=hl
                            end
                        end

                        if C.auto_collect and root and firetouchinterest then
                            local d=(obj.Position-root.Position).Magnitude
                            if d<=400 and os.clock()-last_coin>0.05 and obj.CanTouch~=false then
                                last_coin=os.clock()
                                pcall(firetouchinterest,obj,root,0)
                                pcall(firetouchinterest,obj,root,1)
                            end
                        end
                    end
                end

                for obj,hl in pairs(coin_marks) do
                    if not seen[obj] then
                        if hl and hl.Parent then hl:Destroy() end
                        coin_marks[obj]=nil
                    end
                end
            end)
            task.wait(C.auto_collect and 0.1 or 0.35)
        end
    end)

    -- AUTO-GUN / AUTO-EQUIP
    local last_equip=0
    task.spawn(function()
        while running do
            pcall(function()
                if not C.auto_gun then return end
                if os.clock()-last_equip<0.5 then return end
                local ch=LP.Character
                local bp=LP:FindFirstChild("Backpack")
                if not ch or not bp then return end
                local want={"gun","revolver","knife"}
                for _,tool in ipairs(bp:GetChildren()) do
                    if tool:IsA("Tool") then
                        local nm=tool.Name:lower()
                        for _,w in ipairs(want) do
                            if nm:find(w,1,true) then
                                last_equip=os.clock()
                                tool.Parent=ch
                                log("[Lunar] equipou "..tool.Name)
                                return
                            end
                        end
                    end
                end
            end)
            task.wait(0.2)
        end
    end)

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

    local vt=newtab("VISUAL")
    sec(vt,"ESP")
    tog(vt,"Player ESP (liga tudo)","players")
    tog(vt,"Nome + Role","name")
    tog(vt,"HP Bar","health")
    tog(vt,"Chams","chams")

    sec(vt,"CAIXA")
    local boxLbl=Instance.new("TextLabel")
    boxLbl.Size=UDim2.new(1,-4,0,18); boxLbl.Position=UDim2.fromOffset(2,vt.y)
    boxLbl.BackgroundTransparency=1; boxLbl.Text="  nenhuma"
    boxLbl.TextXAlignment=Enum.TextXAlignment.Left
    boxLbl.TextColor3=Color3.fromRGB(160,200,255)
    boxLbl.Font=Enum.Font.Gotham; boxLbl.TextSize=11; boxLbl.Parent=vt.frame
    vt.y=vt.y+20
    local function setbox(kind)
        C.box2d=(kind=="Corpo")
        C.corners=(kind=="Pontas")
        C.box3d=(kind=="3D")
        boxLbl.Text="  "..((kind=="Nenhuma") and "nenhuma" or kind)
    end
    local brow=Instance.new("Frame")
    brow.Size=UDim2.new(1,-4,0,30); brow.Position=UDim2.fromOffset(2,vt.y)
    brow.BackgroundTransparency=1; brow.Parent=vt.frame
    local bx=0
    for _,k in ipairs({"Nenhuma","Corpo","Pontas","3D"}) do
        local bb=Instance.new("TextButton")
        bb.Size=UDim2.fromOffset(66,28); bb.Position=UDim2.fromOffset(bx,0)
        bb.BackgroundColor3=Color3.fromRGB(44,46,60); bb.BorderSizePixel=0
        bb.Text=k; bb.TextColor3=Color3.fromRGB(210,212,228)
        bb.Font=Enum.Font.GothamBold; bb.TextSize=11; bb.Parent=brow
        corner(bb,6)
        bb.Activated:Connect(function()
            if scrollMoved then return end
            setbox(k)
        end)
        bx=bx+70
    end
    vt.y=vt.y+38

    sec(vt,"LINHAS")
    tog(vt,"Esqueleto","skeleton")
    tog(vt,"Snapline","snapline")
    tog(vt,"Ponto","dot")

    sec(vt,"PERIGO")
    tog(vt,"Revelar Assassino","reveal")

    sec(vt,"ESTILO")
    step(vt,"Distancia",100,3000,100,function() return C.max_dist end,function(v) C.max_dist=v end)
    step(vt,"Espessura",1,5,1,function() return C.thickness or 1 end,function(v) C.thickness=v end)
    swrow(vt,"Cor ESP",function(c) C.esp_color=c end)
    tog(vt,"Colorir por papel","role_on")
    btn(vt,"Reset ESP",function()
        for _,t in pairs(pool) do destroy_pool(t) end
        pool={}; clear_coins(); log("[Lunar] ESP limpo")
    end,Color3.fromRGB(120,60,60))

    sec(vt,"STATUS")
    local statL=Instance.new("TextLabel")
    statL.Size=UDim2.new(1,-4,0,52); statL.Position=UDim2.fromOffset(2,vt.y)
    statL.BackgroundColor3=Color3.fromRGB(12,12,16); statL.BorderSizePixel=0
    statL.Text="..."; statL.TextXAlignment=Enum.TextXAlignment.Left
    statL.TextYAlignment=Enum.TextYAlignment.Top; statL.TextWrapped=true
    statL.TextColor3=Color3.fromRGB(150,255,170)
    statL.Font=Enum.Font.Code; statL.TextSize=10; statL.Parent=vt.frame
    corner(statL,6); vt.y=vt.y+60
    task.spawn(function()
        while running do
            pcall(function()
                statL.Text=string.format("alvos: %d | desenhando: %d\nlinha: box2d=%s skel=%s 3d=%s\nerro: %s",
                    ESPSTAT.targets,ESPSTAT.drawn,
                    tostring(C.box2d),tostring(C.skeleton),tostring(C.box3d),
                    (ESPSTAT.err=="" and "nenhum") or ESPSTAT.err)
            end)
            task.wait(0.4)
        end
    end)
    vt.h=vt.y
    vt.frame.Size=UDim2.new(1,0,0,vt.y)
    local mt=newtab("MISC"); sec(mt,"FARM"); tog(mt,"Coin ESP","coin_esp"); tog(mt,"Auto-Collect","auto_collect"); tog(mt,"Auto-Gun","auto_gun"); sec(mt,"SISTEMA"); btn(mt,"Reset ESP",function() for _,t in pairs(pool) do destroy_pool(t) end; pool={}; log("[Lunar] ESP limpo") end,Color3.fromRGB(90,60,60)); btn(mt,"DESLIGAR TUDO (Unload)",function() running=false; pcall(function() for _,t in pairs(pool) do destroy_pool(t) end end); pool={}; clear_coins(); pcall(function() gui:Destroy() end); pcall(function() espGui:Destroy() end); log("[Lunar] unloaded") end,Color3.fromRGB(150,50,50)); mt.h=mt.y; mt.frame.Size=UDim2.new(1,0,0,mt.y)

    local lt=newtab("LOGS"); sec(lt,"TERMINAL"); local term=Instance.new("TextLabel"); term.Size=UDim2.new(1,-4,0,180); term.Position=UDim2.fromOffset(2,lt.y); term.BackgroundColor3=Color3.fromRGB(8,10,8); term.BorderSizePixel=0; term.Text=""; term.TextXAlignment=Enum.TextXAlignment.Left; term.TextYAlignment=Enum.TextYAlignment.Top; term.TextColor3=Color3.fromRGB(120,255,140); term.Font=Enum.Font.Code; term.TextSize=11; term.TextWrapped=true; term.Parent=lt.frame; corner(term,6); lt.y=lt.y+188
    task.spawn(function() while running do pcall(function() local n=16; local s=#LOGS-n+1; if s<1 then s=1 end; local lines={} for i=s,#LOGS do lines[#lines+1]=LOGS[i] end; term.Text=table.concat(lines,"\n") end) task.wait(0.3) end end)
    btn(lt,"Copiar logs",function() if setclipboard then pcall(setclipboard,table.concat(LOGS,"\n")); log("[Lunar] logs copiados") else log("setclipboard indisponivel") end end); btn(lt,"Limpar logs",function() LOGS={}; term.Text="" end,Color3.fromRGB(90,60,60)); btn(lt,"Dump Tools",function() log("=== TOOLS ==="); for _,o in ipairs(Workspace:GetDescendants()) do if o:IsA("Tool") then log("  "..o.Name.." parent="..tostring(o.Parent and o.Parent.Name)) end end end); lt.h=lt.y; lt.frame.Size=UDim2.new(1,0,0,lt.y)

    local pt=newtab("PRC"); sec(pt,"PERFIL"); btn(pt,"Nome: "..LP.Name,function() if setclipboard then pcall(setclipboard,LP.Name) end end,Color3.fromRGB(40,44,58)); btn(pt,"Listar players + roles",function()
        log("=== PLAYERS ("..#Players:GetPlayers()..") ===")
        for _,pl in ipairs(Players:GetPlayers()) do
            local tools=tools_of(pl)
            local tstr=(#tools>0) and table.concat(tools,",") or "sem tool"
            log(string.format("  %s [%s] tools: %s",pl.Name,get_role(pl),tstr))
        end
    end); sec(pt,"TAMANHO"); local szr=Instance.new("Frame"); szr.Size=UDim2.new(1,-4,0,30); szr.Position=UDim2.fromOffset(2,pt.y); szr.BackgroundTransparency=1; szr.Parent=pt.frame; local sx2=0; for _,s in ipairs({{"P",SZ_P},{"M",SZ_M},{"G",SZ_G}}) do local bb=Instance.new("TextButton"); bb.Size=UDim2.fromOffset(76,30); bb.Position=UDim2.fromOffset(sx2,0); bb.BackgroundColor3=Color3.fromRGB(44,46,60); bb.BorderSizePixel=0; bb.Text=s[1]; bb.TextColor3=Color3.fromRGB(210,212,228); bb.Font=Enum.Font.GothamBold; bb.TextSize=12; bb.Parent=szr; corner(bb,6); local szv=s[2]; bb.Activated:Connect(function() if scrollMoved then return end; frame.Size=szv end); sx2=sx2+82 end; pt.y=pt.y+38; pt.h=pt.y; pt.frame.Size=UDim2.new(1,0,0,pt.y)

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
