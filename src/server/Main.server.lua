local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local DSS=game:GetService("DataStoreService")
local Debris=game:GetService("Debris")
local TweenService=game:GetService("TweenService")
local C=require(RS:WaitForChild("Shared"):WaitForChild("Config"))
local Store=DSS:GetDataStore("ThrowFoodAnimals_v2")
local rem=Instance.new("Folder"); rem.Name="GameRemotes"; rem.Parent=RS
local function remote(n) local r=Instance.new("RemoteEvent"); r.Name=n; r.Parent=rem; return r end
local throw=remote("ThrowFood"); local upgrade=remote("UpgradePower"); local notice=remote("Notice"); local buyZone=remote("BuyZone")
local animalsFolder=Instance.new("Folder"); animalsFolder.Name="Animals"; animalsFolder.Parent=workspace
local foodFolder=Instance.new("Folder"); foodFolder.Name="Food"; foodFolder.Parent=workspace
local zoneFolder=Instance.new("Folder"); zoneFolder.Name="Zones"; zoneFolder.Parent=workspace
local cooldown={}
local function part(parent,n,size,pos,color,anchored,material)
 local p=Instance.new("Part"); p.Name=n; p.Size=size; p.Position=pos; p.Color=color; p.Anchored=anchored~=false; p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth; p.Material=material or Enum.Material.SmoothPlastic; p.Parent=parent; return p
end
local function makeMap()
 -- Central hub: player plots, food shop, sell stall and training area.
 part(workspace,"MainHub",Vector3.new(230,5,170),Vector3.new(0,-3,85),Color3.fromRGB(105,190,105),true,Enum.Material.Grass)
 local spawn=Instance.new("SpawnLocation"); spawn.Name="PlayerSpawn"; spawn.Size=Vector3.new(10,1,10); spawn.Position=Vector3.new(0,1,135); spawn.Anchored=true; spawn.Neutral=true; spawn.Parent=workspace
 local function stand(name,pos,color,labelText)
  local model=Instance.new("Model"); model.Name=name; model.Parent=workspace
  part(model,"Base",Vector3.new(15,2,12),pos,color,true,Enum.Material.SmoothPlastic)
  local roof=part(model,"Roof",Vector3.new(16,1,13),pos+Vector3.new(0,8,0),color,true,Enum.Material.SmoothPlastic)
  local postColor=Color3.fromRGB(245,235,210)
  for _,x in ipairs({-6.5,6.5}) do for _,z in ipairs({-5,5}) do part(model,"Post",Vector3.new(1,8,1),pos+Vector3.new(x,4,z),postColor,true) end end
  local sign=part(model,"Sign",Vector3.new(11,3,.6),pos+Vector3.new(0,5,-5.7),Color3.fromRGB(35,45,58),true)
  local gui2=Instance.new("SurfaceGui"); gui2.Face=Enum.NormalId.Front; gui2.Parent=sign
  local txt=Instance.new("TextLabel"); txt.Size=UDim2.fromScale(1,1); txt.BackgroundTransparency=1; txt.Text=labelText; txt.TextColor3=Color3.new(1,1,1); txt.TextScaled=true; txt.Font=Enum.Font.GothamBold; txt.Parent=gui2
 end
 stand("FoodShop",Vector3.new(-78,1,40),Color3.fromRGB(65,145,220),"FOOD SHOP")
 stand("SellStand",Vector3.new(78,1,40),Color3.fromRGB(220,75,75),"SELL")
 stand("TrainingStand",Vector3.new(0,1,25),Color3.fromRGB(65,175,105),"TRAIN POWER")
 -- Player plot row facing the central courtyard.
 for plot=1,5 do
  local px=-88+(plot-1)*44
  local m=Instance.new("Model"); m.Name="PlayerPlot"..plot; m.Parent=workspace
  part(m,"PlotFloor",Vector3.new(38,2,42),Vector3.new(px,-.5,105),Color3.fromRGB(205,190,145),true,Enum.Material.WoodPlanks)
  for _,dx in ipairs({-17,17}) do for _,dz in ipairs({-19,19}) do
   part(m,"FencePost",Vector3.new(1.2,5,1.2),Vector3.new(px+dx,2,105+dz),Color3.fromRGB(130,90,55),true,Enum.Material.Wood)
  end end
  for slot=1,6 do
   local sx=px-12+((slot-1)%3)*12; local sz=95+math.floor((slot-1)/3)*17
   part(m,"AnimalPen",Vector3.new(10,.5,13),Vector3.new(sx,.8,sz),Color3.fromRGB(125,170,100),true,Enum.Material.Grass)
  end
  local sign=part(m,"PlotSign",Vector3.new(12,5,1),Vector3.new(px,4,83),Color3.fromRGB(65,75,85),true)
  local sg=Instance.new("SurfaceGui"); sg.Face=Enum.NormalId.Front; sg.Parent=sign
  local tl=Instance.new("TextLabel"); tl.Size=UDim2.fromScale(1,1); tl.BackgroundTransparency=1; tl.Text="PLAYER "..plot; tl.TextColor3=Color3.new(1,1,1); tl.TextScaled=true; tl.Font=Enum.Font.GothamBold; tl.Parent=sg
 end
 -- Long throwing runway with biomes arranged one after another.
 part(workspace,"ThrowingRunway",Vector3.new(22,1,2550),Vector3.new(0,-.2,-1120),Color3.fromRGB(215,195,150),true,Enum.Material.Sand)
 local biomeColors={
  Color3.fromRGB(70,145,75),Color3.fromRGB(170,165,85),Color3.fromRGB(220,175,105),
  Color3.fromRGB(55,135,75),Color3.fromRGB(55,145,175),Color3.fromRGB(115,120,130),
  Color3.fromRGB(70,120,90),Color3.fromRGB(205,225,240),Color3.fromRGB(75,115,65),
  Color3.fromRGB(35,105,145),Color3.fromRGB(115,65,60),Color3.fromRGB(145,125,95),
  Color3.fromRGB(105,95,165),Color3.fromRGB(65,55,95),Color3.fromRGB(180,145,75)
 }
 for i,z in ipairs(C.Zones) do
  local centerZ=-120-(i-1)*165
  local model=Instance.new("Model"); model.Name="Biome_"..i; model:SetAttribute("ZoneIndex",i); model.Parent=zoneFolder
  part(model,"BiomeGround",Vector3.new(150,4,165),Vector3.new(0,-2,centerZ),biomeColors[i] or z.Color,true,Enum.Material.Grass)
  local sign=part(model,"BiomeSign",Vector3.new(26,12,2),Vector3.new(0,7,centerZ-72),Color3.fromRGB(40,50,65),true)
  local sg=Instance.new("SurfaceGui"); sg.Face=Enum.NormalId.Front; sg.Parent=sign
  local label=Instance.new("TextLabel"); label.Size=UDim2.fromScale(1,1); label.BackgroundTransparency=1; label.Text=z.Name; label.TextColor3=Color3.new(1,1,1); label.TextScaled=true; label.Font=Enum.Font.GothamBold; label.Parent=sg
  -- Simple themed scenery around the edges, keeping the runway clear.
  for n=1,14 do
   local side=(n%2==0) and 1 or -1
   local px=side*math.random(48,66); local pz=centerZ+math.random(-65,65)
   if i==3 then
    part(model,"Cactus",Vector3.new(2,math.random(7,12),2),Vector3.new(px,3,pz),Color3.fromRGB(45,145,70),true,Enum.Material.SmoothPlastic)
   elseif i==8 then
    local snow=part(model,"SnowRock",Vector3.new(math.random(5,9),math.random(3,6),math.random(5,9)),Vector3.new(px,1,pz),Color3.fromRGB(225,235,245),true,Enum.Material.Snow); snow.Shape=Enum.PartType.Ball
   elseif i==5 or i==10 then
    local rock=part(model,"CoralRock",Vector3.new(5,4,5),Vector3.new(px,1,pz),Color3.fromRGB(80,175,185),true,Enum.Material.SmoothPlastic); rock.Shape=Enum.PartType.Ball
   else
    part(model,"TreeTrunk",Vector3.new(2,9,2),Vector3.new(px,3,pz),Color3.fromRGB(105,75,45),true,Enum.Material.Wood)
    local crown=part(model,"TreeTop",Vector3.new(10,10,10),Vector3.new(px,10,pz),i==2 and Color3.fromRGB(185,165,75) or Color3.fromRGB(55,145,75),true,Enum.Material.Grass); crown.Shape=Enum.PartType.Ball
   end
  end
 end
 -- Training bars visible in the hub.
 for bar=1,3 do
  local x=-14+(bar-1)*14
  part(workspace,"PullupBar",Vector3.new(1,8,1),Vector3.new(x,4,8),Color3.fromRGB(55,55,65),true,Enum.Material.Metal)
  part(workspace,"PullupBarTop",Vector3.new(9,1,1),Vector3.new(x+4,8,8),Color3.fromRGB(55,55,65),true,Enum.Material.Metal)
 end
end
makeMap()
local function addPet(p,name)
 local pets=p:FindFirstChild("Pets"); if not pets then return end
 local v=Instance.new("StringValue"); v.Name="Pet"..tostring(#pets:GetChildren()+1); v.Value=name; v.Parent=pets
end
local function spawnAnimal(d,index)
 local zi=d.Zone
 local x=math.random(-42,42)
 local zz=-120-(zi-1)*165+math.random(-58,58)
 local sc=d.Scale
 local m=Instance.new("Model"); m.Name=d.Name
 m:SetAttribute("AnimalName",d.Name); m:SetAttribute("Reward",d.Reward); m:SetAttribute("Rarity",d.Rarity); m:SetAttribute("FoodLevel",d.FoodLevel)
 local function piece(n,size,offset,color,shape)
  local p=part(m,n,size*sc,Vector3.new(x,0,zz)+offset*sc,color,true)
  if shape then p.Shape=shape end
  return p
 end
 local body=piece("Body",Vector3.new(2.8,1.8,1.7),Vector3.new(0,1.65,0),d.Color,Enum.PartType.Ball)
 local head=piece("Head",Vector3.new(1.35,1.35,1.25),Vector3.new(0,2.55,-1.05),d.Color,Enum.PartType.Ball)
 local dark=Color3.fromRGB(35,29,30); local cream=Color3.fromRGB(245,224,190)
 local function ball(n,s,o,c) return piece(n,s,o,c,Enum.PartType.Ball) end
 local function limb(n,s,o,c) return piece(n,s,o,c,Enum.PartType.Ball) end
 for _,dx in ipairs({-.82,.82}) do for _,dz in ipairs({-.48,.48}) do
  limb("Leg",Vector3.new(.42,.95,.43),Vector3.new(dx,.68,dz),d.Color)
  ball("Paw",Vector3.new(.46,.22,.48),Vector3.new(dx,.2,dz),dark)
 end end
 for _,side in ipairs({-1,1}) do
  ball("Eye",Vector3.new(.19,.24,.14),Vector3.new(side*.31,2.68,-1.64),dark)
  ball("EyeHighlight",Vector3.new(.065,.075,.045),Vector3.new(side*.34,2.75,-1.735),Color3.new(1,1,1))
  ball("Cheek",Vector3.new(.25,.15,.09),Vector3.new(side*.48,2.35,-1.61),Color3.fromRGB(245,155,155))
 end
 ball("Muzzle",Vector3.new(.48,.34,.38),Vector3.new(0,2.27,-1.72),cream)
 ball("Nose",Vector3.new(.18,.13,.14),Vector3.new(0,2.32,-1.94),dark)
 ball("Belly",Vector3.new(1.75,1.15,.18),Vector3.new(0,1.55,-.84),Color3.fromRGB(245,222,190))
 local species=d.Name:match("%s+([%a]+)$") or d.Name
 if species=="Bunny" or species=="Kangaroo" then
  for _,side in ipairs({-1,1}) do limb("LongEar",Vector3.new(.3,1.25,.25),Vector3.new(side*.43,3.55,-1.02),d.Color) end
 elseif species=="Fox" or species=="Wolf" or species=="Cat" then
  for _,side in ipairs({-1,1}) do limb("PointedEar",Vector3.new(.38,.85,.3),Vector3.new(side*.48,3.35,-1.02),d.Color) end
  ball("BushyTail",Vector3.new(.8,.8,1.7),Vector3.new(0,1.8,1.35),species=="Fox" and Color3.fromRGB(225,115,40) or d.Color)
 elseif species=="Bear" or species=="Panda" or species=="Koala" then
  for _,side in ipairs({-1,1}) do ball("RoundEar",Vector3.new(.58,.58,.3),Vector3.new(side*.65,3.05,-1.02),d.Color) end
  if species=="Panda" then for _,side in ipairs({-1,1}) do ball("EyePatch",Vector3.new(.34,.48,.16),Vector3.new(side*.31,2.68,-1.7),dark) end end
 elseif species=="Elephant" then
  for _,side in ipairs({-1,1}) do ball("BigEar",Vector3.new(1.15,1.35,.28),Vector3.new(side*.82,2.45,-.9),Color3.fromRGB(145,150,155)) end
  limb("Trunk",Vector3.new(.42,1.35,.48),Vector3.new(0,1.65,-2),Color3.fromRGB(145,150,155))
 elseif species=="Giraffe" then
  limb("LongNeck",Vector3.new(.72,2.3,.72),Vector3.new(0,3.25,-.72),Color3.fromRGB(225,175,65))
  for _,side in ipairs({-1,1}) do limb("Horn",Vector3.new(.18,.7,.18),Vector3.new(side*.38,4.55,-.95),Color3.fromRGB(125,90,45)) end
  for k=1,5 do ball("Spots",Vector3.new(.32,.32,.12),Vector3.new((k%2==0 and .65 or -.65),1.2+(k%3)*.48,-.78),Color3.fromRGB(135,85,35)) end
 elseif species=="Deer" or species=="Horse" or species=="Zebra" or species=="Llama" then
  for _,side in ipairs({-1,1}) do limb("Ear",Vector3.new(.24,.65,.22),Vector3.new(side*.5,3.25,-1),d.Color) end
  if species=="Deer" then for _,side in ipairs({-1,1}) do limb("Antler",Vector3.new(.16,1.15,.16),Vector3.new(side*.38,3.8,-1),Color3.fromRGB(115,75,40)) end end
  if species=="Zebra" then for k=1,4 do limb("Stripe",Vector3.new(.12,1.45,.12),Vector3.new(-1+k*.4,1.65,-.1),dark) end end
 elseif species=="Penguin" then
  ball("WhiteBelly",Vector3.new(1.75,1.55,.28),Vector3.new(0,1.55,-.82),cream)
  for _,side in ipairs({-1,1}) do limb("Flipper",Vector3.new(.28,1.35,.62),Vector3.new(side*1.35,1.6,0),dark) end
  ball("Beak",Vector3.new(.38,.22,.5),Vector3.new(0,2.35,-1.8),Color3.fromRGB(245,160,35))
 elseif species=="Parrot" or species=="Peacock" or species=="Flamingo" or species=="Owl" or species=="Phoenix" or species=="Dragon" then
  for _,side in ipairs({-1,1}) do limb("Wing",Vector3.new(.35,1.4,1.25),Vector3.new(side*1.35,2,0),d.Color) end
  if species=="Peacock" then for k=1,5 do ball("TailFeather",Vector3.new(.42,.8,.2),Vector3.new((k-3)*.42,2.15,1.55),Color3.fromRGB(40,175,155)) end end
  if species=="Flamingo" then for _,side in ipairs({-1,1}) do limb("LongLeg",Vector3.new(.18,1.6,.18),Vector3.new(side*.42,.45,.15),Color3.fromRGB(235,125,155)) end end
  if species=="Dragon" then for _,side in ipairs({-1,1}) do limb("Horn",Vector3.new(.2,.8,.2),Vector3.new(side*.4,3.35,-1),dark) end end
 elseif species=="Tiger" or species=="Lion" then
  for k=1,3 do
   for _,side in ipairs({-1,1}) do
    ball("FaceMark",Vector3.new(.10,.30,.08),Vector3.new(side*(.48+k*.10),2.52-(k%2)*.22,-1.58),Color3.fromRGB(65,45,35))
   end
  end
  if species=="Lion" then ball("Mane",Vector3.new(2.05,2.05,.72),Vector3.new(0,2.55,-.72),Color3.fromRGB(185,112,42)) end
 elseif species=="Frog" then
  for _,side in ipairs({-1,1}) do
   ball("EyeBulge",Vector3.new(.48,.48,.42),Vector3.new(side*.48,3.05,-1.08),d.Color)
   ball("FrogPupil",Vector3.new(.19,.22,.13),Vector3.new(side*.48,3.08,-1.46),dark)
  end
 elseif species=="Hedgehog" then
  for k=1,9 do
   local a=(k-1)*math.pi/8-math.pi/2
   local quill=piece("Quill",Vector3.new(.22,.85,.22),Vector3.new(math.sin(a)*.9,2.55+math.cos(a)*.5,.15),Color3.fromRGB(95,75,60),Enum.PartType.Ball)
   quill.CFrame=CFrame.new(quill.Position)*CFrame.Angles(0,0,a*.55)
  end
 elseif species=="Crocodile" then
  limb("LongSnout",Vector3.new(.65,.48,1.35),Vector3.new(0,2.2,-1.8),Color3.fromRGB(85,145,75))
  ball("Tail",Vector3.new(.65,.65,2),Vector3.new(0,1.55,1.75),d.Color)
 elseif species=="Unicorn" then
  limb("Horn",Vector3.new(.2,1.25,.2),Vector3.new(0,3.55,-1.35),Color3.fromRGB(255,220,90))
  ball("ColorfulMane",Vector3.new(.5,1,.5),Vector3.new(.65,2.65,-.95),Color3.fromRGB(190,105,230))
 elseif species=="Turtle" then
  ball("Shell",Vector3.new(2.35,1.15,2),Vector3.new(0,2,.15),Color3.fromRGB(100,85,55))
 elseif species=="Dolphin" or species=="Otter" or species=="Monkey" or species=="Raccoon" or species=="Sloth" then
  ball("Tail",Vector3.new(.65,.65,1.5),Vector3.new(0,1.55,1.5),d.Color)
 end
 local tag=Instance.new("BillboardGui"); tag.Name="AnimalInfo"; tag.Size=UDim2.fromOffset(165,42); tag.StudsOffset=Vector3.new(0,4.8*sc,0); tag.AlwaysOnTop=true; tag.Parent=head
 local txt=Instance.new("TextLabel"); txt.Size=UDim2.fromScale(1,1); txt.BackgroundTransparency=1; txt.TextColor3=Color3.new(1,1,1); txt.TextStrokeTransparency=.2; txt.TextScaled=true; txt.Font=Enum.Font.GothamBold; txt.Text=d.Name.." • "..d.Rarity; txt.Parent=tag
 m.PrimaryPart=body; m.Parent=animalsFolder
 local taken=false
 body.Touched:Connect(function(hit)
  if taken or not hit or not hit:IsDescendantOf(foodFolder) then return end
  local ownerId=hit:GetAttribute("OwnerUserId"); local p=ownerId and Players:GetPlayerByUserId(ownerId)
  if (hit:GetAttribute("FoodLevel") or 1)<d.FoodLevel then if p then notice:FireClient(p,"This animal needs a better food!") end return end
  if not p then return end
  local data=p:FindFirstChild("GameData"); local ls=p:FindFirstChild("leaderstats")
  if not data or not ls then return end
  local zone=data:FindFirstChild("Zone"..zi)
  if not zone then return end
  if not zone.Value then
   local power=p:FindFirstChild("ThrowPower")
   local requiredPower=1+(zi-1)*165
   if not power or power.Value<requiredPower then
    notice:FireClient(p,"Need "..requiredPower.." Throw Power to reach "..C.Zones[zi].Name)
    return
   end
   zone.Value=true
   notice:FireClient(p,"New biome unlocked: "..C.Zones[zi].Name.."!")
  end
  taken=true; hit:Destroy(); addPet(p,d.Name); ls.Coins.Value+=d.Reward
  local count=data:FindFirstChild("AnimalsTamed"); if count then count.Value+=1 end
  notice:FireClient(p,"Tamed "..d.Name.."! +"..d.Reward.." coins")
  local effect=part(workspace,"TameEffect",Vector3.new(1,1,1),body.Position,Color3.fromRGB(255,220,90),true,Enum.Material.Neon); effect.Shape=Enum.PartType.Ball
  TweenService:Create(effect,TweenInfo.new(.35),{Size=Vector3.new(7,7,7),Transparency=1}):Play(); Debris:AddItem(effect,.4)
  m:Destroy()
  task.delay(12,function() if workspace then spawnAnimal(d,index) end end)
 end)
end
for i,d in ipairs(C.Animals) do spawnAnimal(d,i) end
local function load(p)
 local raw={}; pcall(function() raw=Store:GetAsync("u"..p.UserId) or {} end)
 local ls=Instance.new("Folder"); ls.Name="leaderstats"; ls.Parent=p
 local coins=Instance.new("IntValue"); coins.Name="Coins"; coins.Value=math.max(0,tonumber(raw.Coins) or C.StartingCoins); coins.Parent=ls
 local rebirth=Instance.new("IntValue"); rebirth.Name="Rebirths"; rebirth.Value=math.max(0,tonumber(raw.Rebirths) or 0); rebirth.Parent=ls
 local power=Instance.new("IntValue"); power.Name="ThrowPower"; power.Value=math.max(C.BasePower,tonumber(raw.Power) or C.BasePower); power.Parent=p
 local data=Instance.new("Folder"); data.Name="GameData"; data.Parent=p
 local tamed=Instance.new("IntValue"); tamed.Name="AnimalsTamed"; tamed.Value=tonumber(raw.Tamed) or 0; tamed.Parent=data
 for i=1,#C.Zones do local v=Instance.new("BoolValue"); v.Name="Zone"..i; v.Value=(i==1) or (raw.Zones and raw.Zones[i]==true) or false; v.Parent=data end
 local pets=Instance.new("Folder"); pets.Name="Pets"; pets.Parent=p
 if type(raw.Pets)=="table" then for _,name in ipairs(raw.Pets) do if type(name)=="string" and #name<80 then addPet(p,name) end end end
end
local function save(p)
 local ls=p:FindFirstChild("leaderstats"); local power=p:FindFirstChild("ThrowPower"); local data=p:FindFirstChild("GameData"); local pets=p:FindFirstChild("Pets")
 if not ls or not power or not data then return end
 local zones={}; for i=1,#C.Zones do local v=data:FindFirstChild("Zone"..i); zones[i]=v and v.Value or false end
 local petList={}; if pets then for _,v in ipairs(pets:GetChildren()) do table.insert(petList,v.Value) end end
 pcall(function() Store:SetAsync("u"..p.UserId,{Coins=ls.Coins.Value,Power=power.Value,Rebirths=ls.Rebirths.Value,Tamed=data.AnimalsTamed.Value,Zones=zones,Pets=petList}) end)
end
throw.OnServerEvent:Connect(function(p,index,target)
 if typeof(target)~="Vector3" or not p.Character then return end
 if cooldown[p] and os.clock()-cooldown[p]<C.ThrowCooldown then return end
 local ls=p:FindFirstChild("leaderstats"); local power=p:FindFirstChild("ThrowPower"); if not ls or not power then return end
 local idx=math.clamp(math.floor(tonumber(index) or 1),1,#C.Foods); local d=C.Foods[idx]
 if ls.Coins.Value<d.Cost then notice:FireClient(p,"Need "..d.Cost.." coins for "..d.Name); return end
 local root=p.Character:FindFirstChild("HumanoidRootPart"); if not root then return end
 local delta=target-root.Position; if delta.Magnitude<1 then delta=root.CFrame.LookVector end
 if delta.Magnitude>150 then delta=delta.Unit*150 end
 cooldown[p]=os.clock(); ls.Coins.Value-=d.Cost
 local f=part(foodFolder,d.Name,Vector3.new(1.1,1.1,1.1),root.Position+Vector3.new(0,2,0),d.Color,false,Enum.Material.Neon)
 f.Shape=Enum.PartType.Ball; f:SetAttribute("OwnerUserId",p.UserId); f:SetAttribute("FoodLevel",idx); f:SetNetworkOwner(nil)
 f.AssemblyLinearVelocity=delta.Unit*power.Value*d.Multiplier+Vector3.new(0,16,0)
 Debris:AddItem(f,7)
end)
upgrade.OnServerEvent:Connect(function(p)
 local ls=p:FindFirstChild("leaderstats"); local power=p:FindFirstChild("ThrowPower"); if not ls or not power then return end
 local cost=C.UpgradeCost+math.floor((power.Value-C.BasePower)*2)
 if ls.Coins.Value<cost then notice:FireClient(p,"Upgrade costs "..cost.." coins"); return end
 ls.Coins.Value-=cost; power.Value+=15; notice:FireClient(p,"Throw power upgraded!")
end)
Players.PlayerAdded:Connect(load)
Players.PlayerRemoving:Connect(function(p) save(p); cooldown[p]=nil end)
game:BindToClose(function() for _,p in ipairs(Players:GetPlayers()) do save(p) end end)
