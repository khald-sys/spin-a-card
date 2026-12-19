local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local DSS = game:GetService("DataStoreService")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local C = require(RS:WaitForChild("Shared"):WaitForChild("Config"))
local Store = DSS:GetDataStore(C.SaveKey)

local remotes = RS:FindFirstChild("GameRemotes") or Instance.new("Folder")
remotes.Name = "GameRemotes"; remotes.Parent = RS
local function getRemote(name)
 local r = remotes:FindFirstChild(name) or Instance.new("RemoteEvent")
 r.Name = name; r.Parent = remotes; return r
end
local throwRemote = getRemote("ThrowFood")
local upgradeRemote = getRemote("UpgradePower")
local hatchRemote = getRemote("HatchEgg")
local equipRemote = getRemote("EquipPet")
local noticeRemote = getRemote("Notice")
local animalsFolder = workspace:FindFirstChild("Animals") or Instance.new("Folder")
animalsFolder.Name = "Animals"; animalsFolder.Parent = workspace
local foodFolder = workspace:FindFirstChild("ThrownFood") or Instance.new("Folder")
foodFolder.Name = "ThrownFood"; foodFolder.Parent = workspace
local plotsFolder = workspace:FindFirstChild("PlayerPlots") or Instance.new("Folder")
plotsFolder.Name = "PlayerPlots"; plotsFolder.Parent = workspace
local cooldown, plotByPlayer, followers = {}, {}, {}

local function makePart(parent,name,size,cf,color,material,shape)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.CFrame=cf; p.Anchored=true
 p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
 p.Color=color; p.Material=material or Enum.Material.SmoothPlastic
 if shape then p.Shape=shape end
 p.Parent=parent; return p
end
local function makeTextSign(parent,name,text,cf,size,color)
 local p=makePart(parent,name, size, cf, color)
 local gui=Instance.new("SurfaceGui"); gui.Face=Enum.NormalId.Front; gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud; gui.PixelsPerStud=45; gui.Parent=p
 local t=Instance.new("TextLabel"); t.Size=UDim2.fromScale(1,1); t.BackgroundTransparency=1
 t.Text=text; t.TextColor3=Color3.new(1,1,1); t.TextScaled=true; t.Font=Enum.Font.GothamBlack; t.Parent=gui
 return p
end
local function makeTree(parent,x,z,leafColor)
 makePart(parent,"Tree Trunk",Vector3.new(2.2,9,2.2),CFrame.new(x,4.5,z),Color3.fromRGB(105,72,42),Enum.Material.Wood)
 makePart(parent,"Tree Canopy",Vector3.new(10,10,10),CFrame.new(x,10,z),leafColor,Enum.Material.Grass,Enum.PartType.Ball)
end

local function buildMap()
 if workspace:FindFirstChild("TFA_Map") then return end
 local map=Instance.new("Folder"); map.Name="TFA_Map"; map.Parent=workspace
 makePart(map,"Central Park",Vector3.new(230,3,190),CFrame.new(0,-1.5,65),Color3.fromRGB(92,166,91),Enum.Material.Grass)
 makePart(map,"Main Path",Vector3.new(18,.35,150),CFrame.new(0,.15,40),Color3.fromRGB(220,199,160),Enum.Material.Concrete)
 makePart(map,"Hub Cross Path",Vector3.new(190,.35,14),CFrame.new(0,.18,50),Color3.fromRGB(220,199,160),Enum.Material.Concrete)
 makePart(map,"Spawn Plaza",Vector3.new(48,.5,34),CFrame.new(0,.35,125),Color3.fromRGB(238,220,183),Enum.Material.Concrete)
 local spawn=Instance.new("SpawnLocation"); spawn.Name="AnimalParkSpawn"; spawn.Size=Vector3.new(9,1,9)
 spawn.CFrame=CFrame.new(0,1,132); spawn.Anchored=true; spawn.Neutral=true; spawn.Parent=map
 local shop=makePart(map,"Food Shop",Vector3.new(22,5,8),CFrame.new(-52,2.8,58),Color3.fromRGB(125,78,48),Enum.Material.Wood)
 makePart(map,"Food Shop Roof",Vector3.new(24,1,10),CFrame.new(-52,5.8,58),Color3.fromRGB(238,163,58),Enum.Material.Wood)
 makeTextSign(map,"Food Shop Sign","FOOD MARKET",CFrame.new(-52,8.5,53),Vector3.new(18,5,1),Color3.fromRGB(44,91,135))
 makePart(map,"Upgrade Stall",Vector3.new(22,5,8),CFrame.new(52,2.8,58),Color3.fromRGB(65,115,175),Enum.Material.Wood)
 makePart(map,"Upgrade Roof",Vector3.new(24,1,10),CFrame.new(52,5.8,58),Color3.fromRGB(48,80,130),Enum.Material.Wood)
 makeTextSign(map,"Upgrade Sign","POWER UPGRADES",CFrame.new(52,8.5,53),Vector3.new(18,5,1),Color3.fromRGB(44,91,135))
 makeTextSign(map,"Welcome Board","THROW FOOD FOR ANIMALS",CFrame.new(0,10,105),Vector3.new(30,7,1),Color3.fromRGB(45,105,160))
 for i=1,10 do
  makeTree(map,-100+(i%5)*48, 10+math.floor(i/5)*155, Color3.fromRGB(48,142,67))
 end

 -- Five personal animal gardens around the hub; each has six display pens.
 for i=1,5 do
  local x=-100+(i-1)*50
  local plot=Instance.new("Model"); plot.Name="Plot"..i; plot:SetAttribute("PlotIndex",i); plot.Parent=plotsFolder
  makePart(plot,"Plot Floor",Vector3.new(42,1,38),CFrame.new(x,.1,175),Color3.fromRGB(198,180,135),Enum.Material.WoodPlanks)
  for _,dx in ipairs({-21,21}) do
   makePart(plot,"Fence",Vector3.new(.8,4,38),CFrame.new(x+dx,2,175),Color3.fromRGB(120,82,49),Enum.Material.Wood)
  end
  for _,dz in ipairs({-19,19}) do
   makePart(plot,"Fence",Vector3.new(42,4,.8),CFrame.new(x,2,175+dz),Color3.fromRGB(120,82,49),Enum.Material.Wood)
  end
  for slot=1,6 do
   local sx=x-13+((slot-1)%3)*13; local sz=165+math.floor((slot-1)/3)*18
   makePart(plot,"Pet Display Pad "..slot,Vector3.new(10,.5,10),CFrame.new(sx,.85,sz),Color3.fromRGB(115,160,95),Enum.Material.Grass)
  end
  local sign=makeTextSign(plot,"Plot Owner","UNCLAIMED",CFrame.new(x,5,154),Vector3.new(14,5,1),Color3.fromRGB(45,75,105))
  plot:SetAttribute("OwnerUserId",0)
 end

 -- Fifteen themed biomes along a straight feeding runway.
 local runway=makePart(map,"Biome Runway",Vector3.new(22,1,2450),CFrame.new(0,-.2,-1120),Color3.fromRGB(218,198,153),Enum.Material.Sand)
 for i,zone in ipairs(C.Zones) do
  local z=-120-(i-1)*165
  local biome=Instance.new("Model"); biome.Name="Biome_"..i; biome:SetAttribute("ZoneIndex",i); biome.Parent=map
  makePart(biome,"Biome Ground",Vector3.new(150,4,165),CFrame.new(0,-2,z),zone.Color,Enum.Material.Grass)
  makeTextSign(biome,"Biome Sign",zone.Name,CFrame.new(0,8,z-72),Vector3.new(28,12,2),Color3.fromRGB(40,50,65))
  for n=1,16 do
   local side=n%2==0 and 1 or -1
   local x=side*math.random(48,68); local zz=z+math.random(-65,65)
   if i==3 then
    makePart(biome,"Cactus",Vector3.new(2,math.random(7,12),2),CFrame.new(x,3,zz),Color3.fromRGB(45,145,70),Enum.Material.Grass)
   elseif i==8 then
    makePart(biome,"Snow Rock",Vector3.new(7,4,7),CFrame.new(x,1,zz),Color3.fromRGB(225,235,245),Enum.Material.Snow,Enum.PartType.Ball)
   elseif i==5 or i==10 then
    makePart(biome,"Coral",Vector3.new(6,5,6),CFrame.new(x,1,zz),Color3.fromRGB(80,175,185),Enum.Material.SmoothPlastic,Enum.PartType.Ball)
   else
    makeTree(biome,x,zz,zone.Color:Lerp(Color3.fromRGB(40,150,70),.35))
   end
  end
 end
 -- Egg pedestals in the hub.
 for i,egg in ipairs(C.Eggs) do
  local x=-12+(i-1)*12
  makePart(map,egg.Name.." Pedestal",Vector3.new(7,2,7),CFrame.new(x,1.3,25),Color3.fromRGB(110,80,55),Enum.Material.Wood)
  local model=makePart(map,egg.Name,Vector3.new(4,5,4),CFrame.new(x,4.7,25),({Color3.fromRGB(90,180,255),Color3.fromRGB(175,100,255),Color3.fromRGB(255,190,65)})[i],Enum.Material.SmoothPlastic,Enum.PartType.Ball)
  model:SetAttribute("EggName",egg.Name)
  local prompt=Instance.new("ProximityPrompt"); prompt.ActionText="Hatch • "..egg.Cost.." Coins"; prompt.ObjectText=egg.Name
  prompt.HoldDuration=.35; prompt.MaxActivationDistance=12; prompt.Parent=model
  prompt.Triggered:Connect(function(player) hatchRemote:FireClient(player,"Prompt",egg.Name) end)
 end
end
buildMap()

local function createAnimalModel(d, index)
 local zone=C.Zones[d.Zone]; local centerZ=-120-(d.Zone-1)*165
 local x=math.random(-38,38); local z=centerZ+math.random(-48,48)
 local m=Instance.new("Model"); m.Name=d.Name; m:SetAttribute("AnimalName",d.Name)
 m:SetAttribute("Reward",d.Reward); m:SetAttribute("FoodLevel",d.FoodLevel); m:SetAttribute("Zone",d.Zone)
 local scale=d.Scale
 local function piece(name,size,offset,color,shape)
  local p=Instance.new("Part"); p.Name=name; p.Size=size*scale; p.CFrame=CFrame.new(Vector3.new(x,0,z)+offset*scale)
  p.Anchored=true; p.CanCollide=false; p.Color=color; p.Material=Enum.Material.SmoothPlastic
  if shape then p.Shape=shape end; p.Parent=m; return p
 end
 local body=piece("Body",Vector3.new(2.8,1.8,1.7),Vector3.new(0,1.65,0),d.Color,Enum.PartType.Ball)
 local head=piece("Head",Vector3.new(1.35,1.35,1.25),Vector3.new(0,2.55,-1.05),d.Color,Enum.PartType.Ball)
 local dark=Color3.fromRGB(35,29,30); local cream=Color3.fromRGB(245,224,190)
 local function ball(n,s,o,c) return piece(n,s,o,c,Enum.PartType.Ball) end
 for _,dx in ipairs({-.82,.82}) do for _,dz in ipairs({-.48,.48}) do
  ball("Leg",Vector3.new(.42,.95,.43),Vector3.new(dx,.68,dz),d.Color)
 end end
 for _,side in ipairs({-1,1}) do
  ball("Eye",Vector3.new(.19,.24,.14),Vector3.new(side*.31,2.68,-1.64),dark)
  ball("Eye Shine",Vector3.new(.065,.075,.045),Vector3.new(side*.34,2.75,-1.735),Color3.new(1,1,1))
  ball("Cheek",Vector3.new(.25,.15,.09),Vector3.new(side*.48,2.35,-1.61),Color3.fromRGB(245,155,155))
 end
 ball("Muzzle",Vector3.new(.48,.34,.38),Vector3.new(0,2.27,-1.72),cream)
 ball("Nose",Vector3.new(.18,.13,.14),Vector3.new(0,2.32,-1.94),dark)
 local species=d.Species
 if species=="Bunny" or species=="Kangaroo" then
  for _,side in ipairs({-1,1}) do piece("Long Ear",Vector3.new(.3,1.25,.25),Vector3.new(side*.43,3.55,-1.02),d.Color,Enum.PartType.Ball) end
 elseif species=="Fox" or species=="Wolf" or species=="Cat" or species=="Dog" then
  for _,side in ipairs({-1,1}) do piece("Pointed Ear",Vector3.new(.38,.85,.3),Vector3.new(side*.48,3.35,-1.02),d.Color,Enum.PartType.Ball) end
  ball("Tail",Vector3.new(.7,.7,1.6),Vector3.new(0,1.8,1.35),Color3.fromRGB(225,115,40))
 elseif species=="Panda" or species=="Bear" or species=="Koala" then
  for _,side in ipairs({-1,1}) do ball("Round Ear",Vector3.new(.58,.58,.3),Vector3.new(side*.65,3.05,-1.02),dark) end
 elseif species=="Elephant" then
  ball("Big Ear L",Vector3.new(1.1,1.3,.25),Vector3.new(-.8,2.45,-.9),d.Color)
  ball("Big Ear R",Vector3.new(1.1,1.3,.25),Vector3.new(.8,2.45,-.9),d.Color)
  piece("Trunk",Vector3.new(.42,1.35,.48),Vector3.new(0,1.65,-2),d.Color,Enum.PartType.Ball)
 elseif species=="Giraffe" then
  piece("Long Neck",Vector3.new(.72,2.3,.72),Vector3.new(0,3.25,-.72),d.Color,Enum.PartType.Ball)
  for k=1,5 do ball("Spot",Vector3.new(.32,.32,.12),Vector3.new((k%2==0 and .65 or -.65),1.2+(k%3)*.48,-.78),Color3.fromRGB(135,85,35)) end
 elseif species=="Penguin" then
  ball("White Belly",Vector3.new(1.75,1.55,.28),Vector3.new(0,1.55,-.82),cream)
  ball("Beak",Vector3.new(.38,.22,.5),Vector3.new(0,2.35,-1.8),Color3.fromRGB(245,160,35))
 elseif species=="Lion" then ball("Mane",Vector3.new(2.05,2.05,.72),Vector3.new(0,2.55,-.72),Color3.fromRGB(185,112,42))
 elseif species=="Turtle" then ball("Shell",Vector3.new(2.35,1.15,2),Vector3.new(0,2,.15),Color3.fromRGB(100,85,55))
 elseif species=="Unicorn" or species=="Dragon" then
  piece("Horn",Vector3.new(.2,1.1,.2),Vector3.new(0,3.5,-1.25),Color3.fromRGB(255,220,90),Enum.PartType.Ball)
 end
 local info=Instance.new("BillboardGui"); info.Size=UDim2.fromOffset(170,42); info.StudsOffset=Vector3.new(0,3.7*scale,0); info.AlwaysOnTop=true; info.Parent=head
 local txt=Instance.new("TextLabel"); txt.Size=UDim2.fromScale(1,1); txt.BackgroundTransparency=1
 txt.Text=d.Name.."  •  "..d.Rarity; txt.TextColor3=Color3.new(1,1,1); txt.TextStrokeTransparency=.2
 txt.TextScaled=true; txt.Font=Enum.Font.GothamBold; txt.Parent=info
 local hit=Instance.new("Part"); hit.Name="FeedHitbox"; hit.Size=Vector3.new(5,5,5)*scale
 hit.CFrame=CFrame.new(x,2.4*scale,z); hit.Anchored=true; hit.Transparency=1; hit.CanCollide=false; hit.CanTouch=true; hit.Parent=m
 m.PrimaryPart=hit; m.Parent=animalsFolder
 local consumed=false
 body.Touched:Connect(function(food)
  if consumed or not food:IsDescendantOf(foodFolder) then return end
  local ownerId=food:GetAttribute("OwnerUserId"); local player=ownerId and Players:GetPlayerByUserId(ownerId)
  if not player then return end
  local foodLevel=food:GetAttribute("FoodLevel") or 1
  if foodLevel<d.FoodLevel then noticeRemote:FireClient(player,"This animal needs a better food!"); return end
  local stats=player:FindFirstChild("leaderstats"); local pets=player:FindFirstChild("Pets")
  if not stats or not pets then return end
  local zoneValue=player:FindFirstChild("ZoneUnlocks") and player.ZoneUnlocks:FindFirstChild("Zone"..d.Zone)
  if not zoneValue then return end
  local power=player:FindFirstChild("ThrowPower")
  if not zoneValue.Value then
   if not power or power.Value<C.Zones[d.Zone].RequiredPower then
    noticeRemote:FireClient(player,"Need "..C.Zones[d.Zone].RequiredPower.." power for "..zone.Name); return
   end
   zoneValue.Value=true
   noticeRemote:FireClient(player,"Biome unlocked: "..zone.Name.."!")
  end
  consumed=true; food:Destroy()
  stats.Coins.Value+=d.Reward
  local pet=Instance.new("StringValue"); pet.Name="Pet_"..tostring(#pets:GetChildren()+1); pet.Value=d.Species; pet:SetAttribute("Rarity",d.Rarity); pet.Parent=pets
  noticeRemote:FireClient(player,"Tamed "..d.Name.."! +"..d.Reward.." coins")
  local fx=makePart(workspace,"Tame Sparkle",Vector3.new(1,1,1),CFrame.new(body.Position),Color3.fromRGB(255,220,90),Enum.Material.Neon,Enum.PartType.Ball)
  TweenService:Create(fx,TweenInfo.new(.35),{Size=Vector3.new(7,7,7),Transparency=1}):Play(); Debris:AddItem(fx,.4)
  m:Destroy()
  task.delay(14,function() createAnimalModel(d,index) end)
 end)
end
-- Spawn three animals in every biome, selected from that biome's roster.
for zoneIndex=1,#C.Zones do
 local roster={}
 for _,d in ipairs(C.Animals) do if d.Zone==zoneIndex then table.insert(roster,d) end end
 for n=1,3 do
  local d=roster[math.random(1,#roster)]
  createAnimalModel(d,zoneIndex*10+n)
 end
end

local function assignPlot(player)
 for _,plot in ipairs(plotsFolder:GetChildren()) do
  if plot:GetAttribute("OwnerUserId")==0 then
   plot:SetAttribute("OwnerUserId",player.UserId); plotByPlayer[player]=plot
   local sign=plot:FindFirstChild("Plot Owner",true)
   if sign then
    local gui=sign:FindFirstChildOfClass("SurfaceGui"); local label=gui and gui:FindFirstChildOfClass("TextLabel")
    if label then label.Text=player.DisplayName.."'s GARDEN" end
   end
   return
  end
 end
 noticeRemote:FireClient(player,"All gardens are occupied. You can still play!")
end
local function releasePlot(player)
 local plot=plotByPlayer[player]
 if plot then
  plot:SetAttribute("OwnerUserId",0)
  local sign=plot:FindFirstChild("Plot Owner",true); local gui=sign and sign:FindFirstChildOfClass("SurfaceGui")
  local label=gui and gui:FindFirstChildOfClass("TextLabel"); if label then label.Text="UNCLAIMED" end
 end
 plotByPlayer[player]=nil
end

local function spawnFollower(player)
 local old=followers[player]; if old then old:Destroy(); followers[player]=nil end
 local name=player:GetAttribute("EquippedPet")
 if not name or name=="None" then return end
 local pet=Instance.new("Part"); pet.Name="EquippedPet_"..name; pet.Shape=Enum.PartType.Ball
 pet.Size=Vector3.new(2,2,2); pet.Anchored=true; pet.CanCollide=false; pet.Material=Enum.Material.SmoothPlastic
 local colors={Bunny=Color3.fromRGB(245,235,235),Fox=Color3.fromRGB(225,125,55),Panda=Color3.fromRGB(245,245,235),Dog=Color3.fromRGB(170,125,80),Cat=Color3.fromRGB(130,130,145),Unicorn=Color3.fromRGB(220,150,240),Dragon=Color3.fromRGB(90,190,125)}
 pet.Color=colors[name] or Color3.fromRGB(175,155,220); pet.Parent=workspace; followers[player]=pet
end
RunService.Heartbeat:Connect(function()
 for player,pet in pairs(followers) do
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  if pet.Parent and root then pet.CFrame=root.CFrame*CFrame.new(3,1.5,3) end
 end
end)

local function loadPlayer(player)
 local raw={}; local ok,data=pcall(function() return Store:GetAsync("u"..player.UserId) end)
 if ok and type(data)=="table" then raw=data end
 local stats=Instance.new("Folder"); stats.Name="leaderstats"; stats.Parent=player
 local coins=Instance.new("IntValue"); coins.Name="Coins"; coins.Value=math.max(0,tonumber(raw.Coins) or C.StartingCoins); coins.Parent=stats
 local rebirths=Instance.new("IntValue"); rebirths.Name="Rebirths"; rebirths.Value=math.max(0,tonumber(raw.Rebirths) or 0); rebirths.Parent=stats
 local power=Instance.new("IntValue"); power.Name="ThrowPower"; power.Value=math.max(C.BasePower,tonumber(raw.Power) or C.BasePower); power.Parent=player
 local pets=Instance.new("Folder"); pets.Name="Pets"; pets.Parent=player
 if type(raw.Pets)=="table" then
  for _,entry in ipairs(raw.Pets) do
   if type(entry)=="table" and type(entry.Name)=="string" then
    local v=Instance.new("StringValue"); v.Name="Pet_"..(#pets:GetChildren()+1); v.Value=entry.Name; v:SetAttribute("Rarity",entry.Rarity or "Common"); v.Parent=pets
   end
  end
 end
 local zones=Instance.new("Folder"); zones.Name="ZoneUnlocks"; zones.Parent=player
 for i=1,#C.Zones do
  local v=Instance.new("BoolValue"); v.Name="Zone"..i; v.Value=(i==1) or (type(raw.Zones)=="table" and raw.Zones[i]==true) or false; v.Parent=zones
 end
 player:SetAttribute("EquippedPet",type(raw.EquippedPet)=="string" and raw.EquippedPet or "None")
 player.CharacterAdded:Connect(function() task.wait(1); spawnFollower(player) end)
 player:GetAttributeChangedSignal("EquippedPet"):Connect(function() spawnFollower(player) end)
 assignPlot(player)
end
local function savePlayer(player)
 local stats=player:FindFirstChild("leaderstats"); local power=player:FindFirstChild("ThrowPower")
 local pets=player:FindFirstChild("Pets"); local zones=player:FindFirstChild("ZoneUnlocks")
 if not stats or not power or not pets or not zones then return end
 local petData={}; for _,v in ipairs(pets:GetChildren()) do table.insert(petData,{Name=v.Value,Rarity=v:GetAttribute("Rarity") or "Common"}) end
 local zoneData={}; for i=1,#C.Zones do local v=zones:FindFirstChild("Zone"..i); zoneData[i]=v and v.Value or false end
 local data={Coins=stats.Coins.Value,Rebirths=stats.Rebirths.Value,Power=power.Value,Pets=petData,Zones=zoneData,EquippedPet=player:GetAttribute("EquippedPet") or "None"}
 pcall(function() Store:SetAsync("u"..player.UserId,data) end)
end
Players.PlayerAdded:Connect(loadPlayer)
Players.PlayerRemoving:Connect(function(player)
 savePlayer(player); cooldown[player]=nil; releasePlot(player)
 if followers[player] then followers[player]:Destroy(); followers[player]=nil end
end)
game:BindToClose(function() for _,player in ipairs(Players:GetPlayers()) do savePlayer(player) end end)

throwRemote.OnServerEvent:Connect(function(player,foodIndex,target)
 if typeof(target)~="Vector3" or not player.Character then return end
 local now=os.clock(); if cooldown[player] and now-cooldown[player]<C.ThrowCooldown then return end
 local stats=player:FindFirstChild("leaderstats"); local power=player:FindFirstChild("ThrowPower")
 local root=player.Character:FindFirstChild("HumanoidRootPart")
 if not stats or not power or not root then return end
 local index=math.clamp(math.floor(tonumber(foodIndex) or 1),1,#C.Foods)
 local foodData=C.Foods[index]
 if stats.Coins.Value<foodData.Cost then noticeRemote:FireClient(player,"Need "..foodData.Cost.." coins for "..foodData.Name); return end
 local delta=target-root.Position; if delta.Magnitude<1 then delta=root.CFrame.LookVector end
 if delta.Magnitude>250 then delta=delta.Unit*250 end
 cooldown[player]=now; stats.Coins.Value-=foodData.Cost
 local food=Instance.new("Part"); food.Name=foodData.Name; food.Shape=Enum.PartType.Ball
 food.Size=Vector3.new(1.1,1.1,1.1); food.Color=foodData.Color; food.Material=Enum.Material.Neon
 food.CanCollide=false; food.Position=root.Position+Vector3.new(0,2,0); food.Parent=foodFolder
 food:SetAttribute("OwnerUserId",player.UserId); food:SetAttribute("FoodLevel",index)
 food.AssemblyLinearVelocity=delta.Unit*power.Value*foodData.Multiplier+Vector3.new(0,16,0)
 Debris:AddItem(food,7)
end)
upgradeRemote.OnServerEvent:Connect(function(player)
 local stats=player:FindFirstChild("leaderstats"); local power=player:FindFirstChild("ThrowPower")
 if not stats or not power then return end
 local cost=C.UpgradeBaseCost+math.floor((power.Value-C.BasePower)*1.8)
 if stats.Coins.Value<cost then noticeRemote:FireClient(player,"Upgrade costs "..cost.." coins"); return end
 stats.Coins.Value-=cost; power.Value+=20
 noticeRemote:FireClient(player,"Throw power upgraded to "..power.Value.."!")
end)
hatchRemote.OnServerEvent:Connect(function(player,eggName)
 local chosen
 for _,egg in ipairs(C.Eggs) do if egg.Name==eggName then chosen=egg break end end
 local stats=player:FindFirstChild("leaderstats"); local pets=player:FindFirstChild("Pets")
 if not chosen or not stats or not pets then return end
 if stats.Coins.Value<chosen.Cost then noticeRemote:FireClient(player,"Need "..chosen.Cost.." coins to hatch this egg"); return end
 stats.Coins.Value-=chosen.Cost
 local name=chosen.Pool[math.random(1,#chosen.Pool)]
 local rarityRoll=math.random(1,100); local rarity=rarityRoll>98 and "Legendary" or (rarityRoll>85 and "Epic" or (rarityRoll>60 and "Rare" or "Common"))
 local pet=Instance.new("StringValue"); pet.Name="Pet_"..(#pets:GetChildren()+1); pet.Value=name; pet:SetAttribute("Rarity",rarity); pet.Parent=pets
 player:SetAttribute("EquippedPet",name)
 noticeRemote:FireClient(player,"Hatched "..rarity.." "..name.."!")
end)
equipRemote.OnServerEvent:Connect(function(player,petName)
 if type(petName)~="string" then return end
 if petName=="None" then player:SetAttribute("EquippedPet","None"); return end
 local pets=player:FindFirstChild("Pets"); if not pets then return end
 for _,v in ipairs(pets:GetChildren()) do
  if v.Value==petName then player:SetAttribute("EquippedPet",petName); return end
 end
 noticeRemote:FireClient(player,"You do not own that pet!")
end)
