-- LocalScript / StarterPlayerScripts. Tag wall BaseParts "XRayWall".
local P = game:GetService("Players")
local R = game:GetService("RunService")
local T = game:GetService("TweenService")
local C = game:GetService("CollectionService")
local U = game:GetService("UserInputService")
local me = P.LocalPlayer
local pg = me:WaitForChild("PlayerGui")
local rgb,dim,px = Color3.fromRGB,UDim2.new,UDim2.fromOffset
local gold,black,gray,white = rgb(255,209,22),rgb(13,13,15),rgb(36,36,39),rgb(245,245,240)
local cfg = {aim=false,smooth=65,radius=110,head=true,visible=true,team=true,
 esp=true,nick=true,hp=true,dist=true,range=0,outline=true,fill=true,alpha=65,hue=48,xray=false}
local links,marks,walls = {},{},{}
local function on(signal,f)
 table.insert(links,signal:Connect(f))
end
local function new(kind,parent,props)
 local o=Instance.new(kind)
 for k,v in pairs(props) do o[k]=v end
 o.Parent=parent
 return o
end
local function round(o,r)
 new("UICorner",o,{CornerRadius=UDim.new(0,r)})
end
local function animate(o,props)
 T:Create(o,TweenInfo.new(.18,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props):Play()
end
local gui=new("ScreenGui",pg,{Name="SigmaMoment",ResetOnSpawn=false,DisplayOrder=12,
 ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local function button(parent,title,x,y,w,h)
 local b=new("TextButton",parent,{Position=px(x,y),Size=px(w,h),BackgroundColor3=gray,
 Text=title,Font=Enum.Font.GothamBold,TextSize=14,TextColor3=white,BorderSizePixel=0})
 round(b,10)
 return b
end
local panel=new("CanvasGroup",gui,{Size=px(344,324),Position=dim(.5,0,.5,0),
 AnchorPoint=Vector2.new(.5,.5),BackgroundColor3=black,Active=true})
round(panel,17)
new("UIStroke",panel,{Color=gold,Transparency=.55})
local scale=new("UIScale",panel,{})
local function resize()
 local s=gui.AbsoluteSize
 scale.Scale=math.clamp(math.min((s.X-16)/344,(s.Y-12)/324),.1,1.15)
 panel.Position=dim(.5,0,.5,0)
end
on(gui:GetPropertyChangedSignal("AbsoluteSize"),resize)
resize()
local title=button(panel,'<i>SIGMA <font color="#FFD116">MOMENT</font></i>',12,4,224,46)
title.RichText=true
title.Font=Enum.Font.GothamBlack
title.TextSize=23
title.BackgroundTransparency=1
local hide=button(panel,"—",288,6,44,40)
local open=button(gui,"Σ",10,70,48,48)
open.Font=Enum.Font.GothamBlack
open.TextSize=26
open.BackgroundColor3=gold
open.TextColor3=black
open.Visible=false
local function show(value)
 open.Visible=not value
 panel.Visible=true
 animate(panel,{GroupTransparency=value and 0 or 1})
 if not value then task.delay(.2,function()
  if open.Parent and open.Visible then panel.Visible=false end
 end) end
end
on(hide.Activated,function() show(false) end)
on(open.Activated,function() show(true) end)
local touch,move
local function drag(b,start)
 on(b.InputBegan,function(i)
  if touch or (i.UserInputType~=Enum.UserInputType.Touch and i.UserInputType~=Enum.UserInputType.MouseButton1) then return end
  touch=i
  move=start(i.Position)
  move(i.Position)
 end)
end
on(U.InputChanged,function(i)
 if touch and (i==touch or (touch.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)) then move(i.Position) end
end)
on(U.InputEnded,function(i) if i==touch then touch,move=nil,nil end end)
drag(title,function(p)
 local a=panel.AbsolutePosition+panel.AbsoluteSize/2
 return function(q)
  local v=a+Vector2.new(q.X-p.X,q.Y-p.Y)
  local m=panel.AbsoluteSize/2
  local s=gui.AbsoluteSize
  panel.Position=px(math.clamp(v.X,m.X,math.max(m.X,s.X-m.X)),math.clamp(v.Y,m.Y,math.max(m.Y,s.Y-m.Y)))
 end
end)
local pages,tabs={},{}
local function paint(b,active)
 animate(b,{BackgroundColor3=active and gold or gray,TextColor3=active and black or white})
end
local function selectPage(n)
 for j,b in ipairs(tabs) do pages[j].Visible=j==n paint(b,j==n) end
end
for j,name in ipairs({"AIM","ESP","CHAMS","МИР","ЦЕЛИ","SILENT"}) do
 tabs[j]=button(panel,name,12+(j-1)*54,54,50,38)
 tabs[j].TextSize=11
 pages[j]=new("Frame",panel,{Position=px(12,101),Size=px(320,214),BackgroundTransparency=1})
 on(tabs[j].Activated,function() selectPage(j) end)
end
selectPage(1)
local function toggle(page,row,col,key,label,callback)
 local b=button(pages[page],label,col*163,row*53,157,46)
 paint(b,cfg[key])
 on(b.Activated,function()
  cfg[key]=not cfg[key]
  paint(b,cfg[key])
  if callback then callback() end
 end)
end
local function slider(page,row,key,label,lo,hi,step,unit)
 local b=button(pages[page],"",0,row*53,320,46)
 local bar=new("Frame",b,{Position=px(12,35),Size=px(296,5),BackgroundColor3=rgb(72,72,76),BorderSizePixel=0})
 round(bar,3)
 local fill=new("Frame",bar,{BackgroundColor3=gold,BorderSizePixel=0})
 round(fill,3)
 local knob=new("Frame",bar,{Size=px(14,14),AnchorPoint=Vector2.new(.5,.5),BackgroundColor3=white,BorderSizePixel=0})
 round(knob,7)
 local function update()
  local v=cfg[key]
  local t=(v-lo)/(hi-lo)
  b.Text=label.."    "..(key=="gravity" and v==0 and "Мир" or (key=="range" and v==0) and "Без лимита" or tostring(v)..unit).."\n"
  fill.Size=dim(t,0,1,0)
  knob.Position=dim(t,0,.5,0)
  if key=="hue" then fill.BackgroundColor3=Color3.fromHSV(v/360,1,1) knob.BackgroundColor3=fill.BackgroundColor3 end
 end
 update()
 drag(b,function()
  return function(p)
   local t=math.clamp((p.X-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1)
   cfg[key]=lo+math.round(t*(hi-lo)/step)*step
   update()
  end
 end)
end
toggle(1,0,0,"aim","Автоприцел")
cfg.circle=true
local overlay=new("ScreenGui",pg,{Name="SigmaFOV",ResetOnSpawn=false,DisplayOrder=11,
 ScreenInsets=Enum.ScreenInsets.None,ClipToDeviceSafeArea=false})
local circle=new("Frame",overlay,{AnchorPoint=Vector2.new(.5,.5),Position=dim(.5,0,.5,0),
 BackgroundTransparency=1,Visible=false})
round(circle,400)
new("UIStroke",circle,{Color=rgb(255,255,255),Thickness=1.5})
toggle(1,0,1,"circle","Круг FOV")
local zones={
 {"head","Голова","Head","Head"},
 {"body","Корпус","UpperTorso","Torso"},
 {"leftArm","Левая рука","LeftUpperArm","Left Arm"},
 {"rightArm","Правая рука","RightUpperArm","Right Arm"},
 {"leftLeg","Левая нога","LeftUpperLeg","Left Leg"},
 {"rightLeg","Правая нога","RightUpperLeg","Right Leg"}
}
for i,z in ipairs(zones) do
 toggle(5,math.floor((i-1)/2),(i-1)%2,z[1],z[2])
end
local excluded={}
local names=new("TextBox",pages[5],{Position=px(0,159),Size=px(320,46),BackgroundColor3=gray,
 Text="",ClearTextOnFocus=false,PlaceholderText="Исключить: @ник1, @ник2",TextColor3=white,
 PlaceholderColor3=rgb(195,195,195),TextSize=15,Font=Enum.Font.GothamMedium,ClipsDescendants=true})
round(names,10)
on(names:GetPropertyChangedSignal("Text"),function()
 table.clear(excluded)
 for name in names.Text:lower():gmatch("[%w_]+") do excluded[name]=true end
end)
slider(1,1,"smooth","Плавность",0,100,1,"%")
slider(1,2,"radius","Радиус",20,350,5," px")
toggle(1,3,0,"visible","Видимость")
toggle(1,3,1,"team","Только враги")
toggle(2,0,0,"esp","ESP")
toggle(2,0,1,"nick","Ник")
toggle(2,1,0,"hp","Здоровье")
toggle(2,1,1,"dist","Расстояние")
slider(2,2,"range","Дальность ESP",0,5000,50," studs")
toggle(3,0,0,"outline","Контур")
toggle(3,0,1,"fill","Заливка")
slider(3,1,"hue","Цвет заливки",0,360,1,"°")
slider(3,2,"alpha","Прозрачность",0,100,1,"%")
local function restore(w)
 if walls[w]~=nil then
  w.LocalTransparencyModifier=walls[w]
  walls[w]=nil
 end
end
local function fade(w)
 if cfg.xray and w:IsA("BasePart") and walls[w]==nil then
  walls[w]=w.LocalTransparencyModifier
  w.LocalTransparencyModifier=math.max(.78,walls[w])
 end
end
on(C:GetInstanceAddedSignal("XRayWall"),fade)
on(C:GetInstanceRemovedSignal("XRayWall"),restore)
toggle(4,0,0,"xray","X-Ray",function()
 if cfg.xray then
  for _,w in ipairs(C:GetTagged("XRayWall")) do fade(w) end
 else for w in pairs(walls) do restore(w) end end
end)
local function drop(p)
 local m=marks[p]
 if m then m.h:Destroy() m.gui:Destroy() marks[p]=nil end
end
on(P.PlayerRemoving,drop)
local function mark(p,c,root,d,hp)
 local m=marks[p]
 if m and m.c~=c then drop(p) m=nil end
 if not m then
  local h=new("Highlight",c,{Adornee=c,OutlineColor=gold,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop})
  local g=new("BillboardGui",gui,{AlwaysOnTop=true,Size=px(260,42),StudsOffsetWorldSpace=Vector3.new(0,3.6,0)})
  local l=new("TextLabel",g,{Size=dim(1,0,1,0),BackgroundTransparency=1,Font=Enum.Font.GothamBold,
   TextSize=13,TextColor3=white,TextStrokeTransparency=.2})
  m={h=h,gui=g,l=l,c=c}
  marks[p]=m
 end
 m.gui.Adornee=root
 m.h.Enabled=cfg.outline or cfg.fill
 m.h.FillColor=Color3.fromHSV(cfg.hue/360,1,1)
 m.h.FillTransparency=cfg.fill and cfg.alpha/100 or 1
 m.h.OutlineTransparency=cfg.outline and 0 or 1
 local parts={}
 if cfg.nick then table.insert(parts,p.Name) end
 if cfg.hp then table.insert(parts,math.ceil(hp).." HP") end
 if cfg.dist then table.insert(parts,math.round(d).." st") end
 m.l.TextSize=cfg.textSize
 m.gui.Size=px(34*cfg.textSize,42)
 m.l.Text=table.concat(parts,"  •  ")
end
local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Exclude
local target,elapsed=nil,1
local function CalculateBallisticDirection(origin, targetPart, bulletSpeed, gravity)
 if not (bulletSpeed>0 and bulletSpeed<math.huge and gravity>=0 and gravity<math.huge) then return nil end
 local offset=targetPart.Position-origin
 local velocity=targetPart.AssemblyLinearVelocity
 local t=offset.Magnitude/bulletSpeed
 if t<=0 then return nil end
 local function displacement(time)
  return offset+velocity*time+Vector3.new(0,0.5*gravity*time*time,0)
 end
 -- Include vertical correction in the estimated path as well.
 for i=1,3 do
  t=displacement(t).Magnitude/bulletSpeed
 end
 local aim=displacement(t)
 local length=aim.Magnitude
 if length>1e-6 and length<math.huge then return aim.Unit end
 return nil
end
local function FindClosestTarget(cam, updateEsp, muzzle, center)
 center=center or cam.ViewportSize/2
 local own=me.Character
 local origin=own and own:FindFirstChild("HumanoidRootPart")
 local life=own and own:FindFirstChildOfClass("Humanoid")
 local chosen
 local best=updateEsp and cfg.radius or cfg.silentRadius
 local eye=cam.CFrame.Position
 params.FilterDescendantsInstances={own,cam}
 for _,p in ipairs(P:GetPlayers()) do
  local c=p.Character
  local root=c and c:FindFirstChild("HumanoidRootPart")
  local hum=c and c:FindFirstChildOfClass("Humanoid")
  local enemy=not cfg.team or me.Neutral or p.Neutral or not me.Team or p.Team~=me.Team
  if p~=me and enemy and root and hum and hum.Health>0 and c:IsDescendantOf(workspace) then
   if updateEsp then
    local d=(root.Position-(origin and origin.Position or eye)).Magnitude
   if cfg.esp and (cfg.range==0 or d<=cfg.range) then mark(p,c,root,d,hum.Health) else drop(p) end
   end
   if ((updateEsp and cfg.aim) or (not updateEsp and cfg.silent)) and open.Visible and life and life.Health>0 then
    if not excluded[p.Name:lower()] then
     for _,z in ipairs(zones) do
      if cfg[z[1]] then
       local part=c:FindFirstChild(z[3]) or c:FindFirstChild(z[4])
       if part and part:IsA("BasePart") then
        local pos,seen=cam:WorldToViewportPoint(part.Position)
        local diff=(Vector2.new(pos.X,pos.Y)-center).Magnitude
        if seen and diff<best then
         local hit=cfg.visible and workspace:Raycast(eye,part.Position-eye,params)
         if not hit or hit.Instance:IsDescendantOf(c) then
          local block=muzzle and cfg.visible and workspace:Raycast(muzzle,part.Position-muzzle,params)
          if not block or block.Instance:IsDescendantOf(c) then chosen=part best=diff end
         end
        end
       end
      end
     end
    end
   end
  elseif updateEsp then drop(p) end
 end
 return chosen
end
cfg.speed=1000
cfg.gravity=0
cfg.ballistics=true
cfg.silent=false
toggle(4,0,1,"ballistics","Баллистика")
slider(4,1,"speed","Скорость пули",50,5000,50," st/s")
slider(4,2,"gravity","Гравитация",0,500,1,"")
cfg.silentRadius=165
cfg.silentCircle=true
cfg.textSize=13
cfg.bright=false
cfg.boost=75
local lighting=game:GetService("Lighting")
local original,applied={},{}
local function nightVision(enabled)
 local intensity=cfg.boost/100
 local level=math.floor(120+125*intensity)
 local values={
  Ambient=rgb(level,level,level),
  OutdoorAmbient=rgb(level,level,level),
  GlobalShadows=false,
  Brightness=2+intensity,
  ExposureCompensation=0.1+0.65*intensity
 }
 for key,value in pairs(values) do
  if enabled then
   if original[key]==nil or lighting[key]~=applied[key] then original[key]=lighting[key] end
   lighting[key]=value
   applied[key]=lighting[key]
  elseif original[key]~=nil then
   if lighting[key]==applied[key] then lighting[key]=original[key] end
   original[key],applied[key]=nil,nil
  end
 end
end
local timer,lastBoost=0,cfg.boost
on(R.Heartbeat,function(dt)
 if not cfg.bright then return end
 timer=timer+dt
 if timer>=.25 or cfg.boost~=lastBoost then
  timer,lastBoost=0,cfg.boost
  nightVision(true)
 end
end)
local ring=circle:Clone()
ring:FindFirstChildOfClass("UIStroke").Color=gold
ring.Parent=overlay
toggle(6,0,0,"silent","Silent Aim")
toggle(6,0,1,"silentCircle","Круг FOV")
slider(6,1,"silentRadius","Silent FOV",20,350,5," px")
slider(2,3,"textSize","Текст ESP",10,24,1," px")
toggle(4,3,0,"bright","Ночное зрение",function() nightVision(cfg.bright) end)
slider(3,3,"boost","Ночное зрение",1,100,1,"%")
local function currentGravity()
 return cfg.gravity==0 and workspace.Gravity or cfg.gravity
end
-- Weapon LocalScript: use the returned unit vector instead of the usual shot
-- direction when non-nil. Pass actual gravity (including zero) and muzzle speed.
local api=new("BindableFunction",gui,{Name="ShotDirection"})
api.OnInvoke=function(origin,speed,gravity,viewportCenter)
 local cam=workspace.CurrentCamera
 if not (cam and open.Visible and cfg.silent) then return nil end
 local part=FindClosestTarget(cam,false,origin,viewportCenter)
 if not part then return nil end
 if not cfg.ballistics then
  local delta=part.Position-origin
  return delta.Magnitude>1e-6 and delta.Unit or nil
 end
 return CalculateBallisticDirection(origin,part,speed or cfg.speed,gravity or currentGravity())
end
local binding="SigmaMomentCamera_"..game:GetService("HttpService"):GenerateGUID(false)
R:BindToRenderStep(binding,Enum.RenderPriority.Camera.Value+1,function(dt)
 local cam=workspace.CurrentCamera
 if not cam then return end
 ring.Visible=cfg.silent and cfg.silentCircle
 if ring.Size.X.Offset~=2*cfg.silentRadius then ring.Size=px(2*cfg.silentRadius,2*cfg.silentRadius) end
 circle.Visible=cfg.aim and cfg.circle
 if circle.Size.X.Offset~=2*cfg.radius then circle.Size=px(2*cfg.radius,2*cfg.radius) end
 if not open.Visible then target=nil end
 elapsed=elapsed+dt
 if elapsed>=(cfg.aim and open.Visible and .08 or .16) then elapsed=0 target=FindClosestTarget(cam,true) end

 if cfg.aim and open.Visible and target and target:IsDescendantOf(workspace) then
  local pos,seen=cam:WorldToViewportPoint(target.Position)
  local ratio=(Vector2.new(pos.X,pos.Y)-cam.ViewportSize/2).Magnitude/cfg.radius
  if not seen or ratio>=1 then target=nil return end
  local cf=cam.CFrame
  if (target.Position-cf.Position).Magnitude>.01 then
   local strength=.94-.22*ratio*ratio
   local k=1-math.exp(-dt*strength/math.max(.012,cfg.smooth*.0035))
   local point=target.Position
   if cfg.ballistics then
    local dir=CalculateBallisticDirection(cf.Position,target,cfg.speed,currentGravity())
    if not dir then return end
    point=cf.Position+dir*100
   end
   cam.CFrame=cf:Lerp(CFrame.lookAt(cf.Position,point),k)
  end
 end
end)
local done=false
local function unload()
 if done then return end
 done=true
 R:UnbindFromRenderStep(binding)
 for _,link in ipairs(links) do link:Disconnect() end
 for p in pairs(marks) do drop(p) end
 for w in pairs(walls) do restore(w) end
 nightVision(false)
 overlay:Destroy()
 gui:Destroy()
end
local quit=button(pages[4],"Выгрузить",163,159,157,46)
quit.TextColor3=rgb(255,115,91)
on(quit.Activated,function()
 unload()
 script:Destroy()
end)
on(script.Destroying,unload)
panel.GroupTransparency=1
show(true)
