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
 part(workspace,"MainIsland",Vector3.new(145,5,145),Vector3.new(0,-3,0),Color3.fromRGB(89,174,94),true,Enum.Material.Grass)
 part(workspace,"CentralPath",Vector3.new(18,.4,100),Vector3.new(0,0,25),Color3.fromRGB(211,188,140),true,Enum.Material.Sand)
 local spawn=Instance.new("SpawnLocation"); spawn.Name="PlayerSpawn"; spawn.Size=Vector3.new(9,1,9); spawn.Position=Vector3.new(0,1,55); spawn.Anchored=true; spawn.Neutral=true; spawn.Parent=workspace
 for i,z in ipairs(C.Zones) do
  local x=(i-1)*155-930
  local model=Instance.new("Model"); model.Name="Zone"..i; model:SetAttribute("ZoneIndex",i); model:SetAttribute("Cost",z.Cost); model.Parent=zoneFolder
  local ground=part(model,"Ground",Vector3.new(118,5,118),Vector3.new(x,-3,-100),z.Color,true,Enum.Material.Grass)
  local sign=part(model,"Sign",Vector3.new(22,12,1),Vector3.new(x,7,-158),Color3.fromRGB(40,50,65),true)
  local sg=Instance.new("SurfaceGui"); sg.Face=Enum.NormalId.Front; sg.Parent=sign
  local label=Instance.new("TextLabel"); label.Size=UDim2.fromScale(1,1); label.BackgroundTransparency=1; label.TextColor3=Color3.new(1,1,1); label.TextScaled=true; label.Font=Enum.Font.GothamBold; label.Text=z.Name.."\n"..(z.Cost==0 and "FREE" or (tostring(z.Cost).." coins")); label.Parent=sg
  local portal=part(workspace,"Portal_"..i,Vector3.new(9,1,9),Vector3.new(((i-1)%5-2)*18,1,22+math.floor((i-1)/5)*15),z.Color,true,Enum.Material.Neon)
  local prompt=Instance.new("ProximityPrompt"); prompt.ActionText="Travel / Unlock"; prompt.ObjectText=z.Name; prompt.HoldDuration=.4; prompt.Parent=portal
  prompt.Triggered:Connect(function(p)
   local data=p:FindFirstChild("GameData"); local ls=p:FindFirstChild("leaderstats"); if not data or not ls then return end
   local unlocked=data:FindFirstChild("Zone"..i)
   if not unlocked then return end
   if not unlocked.Value then
    if i>1 then local prev=data:FindFirstChild("Zone"..(i-1)); if not prev or not prev.Value then notice:FireClient(p,"Unlock the previous zone first"); return end end
    if ls.Coins.Value<z.Cost then notice:FireClient(p,"You need "..z.Cost.." coins"); return end
    ls.Coins.Value-=z.Cost; unlocked.Value=true; notice:FireClient(p,"Unlocked "..z.Name.."!")
   end
   local char=p.Character; local root=char and char:FindFirstChild("HumanoidRootPart"); if root then root.CFrame=CFrame.new(ground.Position+Vector3.new(0,5,0)) end
  end)
 end
end
makeMap()
local function addPet(p,name)
 local pets=p:FindFirstChild("Pets"); if not pets then return end
 local v=Instance.new("StringValue"); v.Name="Pet"..tostring(#pets:GetChildren()+1); v.Value=name; v.Parent=pets
end
local function spawnAnimal(d,index)
 local zoneIndex=d.Zone
 local z=C.Zones[zoneIndex]
 local x=(zoneIndex-1)*155-930+math.random(-42,42)
 local zz=-100+math.random(-42,42)
 local m=Instance.new("Model"); m.Name=d.Name; m:SetAttribute("AnimalName",d.Name); m:SetAttribute("Reward",d.Reward); m:SetAttribute("Rarity",d.Rarity); m:SetAttribute("FoodLevel",d.FoodLevel)
 local scale=d.Scale
 local body=part(m,"Body",Vector3.new(3.2,2.4,2.5)*scale,Vector3.new(x,1.3*scale,zz),d.Color,true); body.Shape=Enum.PartType.Ball
 local head=part(m,"Head",Vector3.new(1.8,1.8,1.8)*scale,Vector3.new(x,2.5*scale,zz-1.6*scale),d.Color,true); head.Shape=Enum.PartType.Ball
 local eyeColor=Color3.fromRGB(25,25,30)
 for n=-1,1,2 do local eye=part(m,"Eye",Vector3.new(.22,.28,.12)*scale,Vector3.new(x+n*.43*scale,2.65*scale,zz-2.37*scale),eyeColor,true); eye.Shape=Enum.PartType.Ball end
 local tag=Instance.new("BillboardGui"); tag.Name="AnimalInfo"; tag.Size=UDim2.fromOffset(150,38); tag.StudsOffset=Vector3.new(0,2.6*scale,0); tag.AlwaysOnTop=true; tag.Parent=head
 local txt=Instance.new("TextLabel"); txt.Size=UDim2.fromScale(1,1); txt.BackgroundTransparency=1; txt.TextColor3=Color3.new(1,1,1); txt.TextStrokeTransparency=.25; txt.TextScaled=true; txt.Font=Enum.Font.GothamBold; txt.Text=d.Name.." • "..d.Rarity; txt.Parent=tag
 m.PrimaryPart=body; m.Parent=animalsFolder
 local taken=false
 body.Touched:Connect(function(hit)
  if taken or not hit or not hit:IsDescendantOf(foodFolder) then return end
  local ownerId=hit:GetAttribute("OwnerUserId"); local p=ownerId and Players:GetPlayerByUserId(ownerId)
  if (hit:GetAttribute("FoodLevel") or 1)<d.FoodLevel then if p then notice:FireClient(p,"This animal needs a better food!"); end return end
  if not p then return end
  local data=p:FindFirstChild("GameData"); local ls=p:FindFirstChild("leaderstats")
  if not data or not ls then return end
  local zone=data:FindFirstChild("Zone"..zoneIndex)
  if not zone or not zone.Value then notice:FireClient(p,"Unlock this animal zone first"); return end
  taken=true; hit:Destroy()
  addPet(p,d.Name)
  ls.Coins.Value+=d.Reward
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
