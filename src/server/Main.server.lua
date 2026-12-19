local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local DSS=game:GetService("DataStoreService")
local Debris=game:GetService("Debris")
local C=require(RS:WaitForChild("Shared"):WaitForChild("Config"))
local Store=DSS:GetDataStore("ThrowFoodAnimals_v1")
local rem=Instance.new("Folder",RS) rem.Name="GameRemotes"
local function remote(n) local r=Instance.new("RemoteEvent",rem) r.Name=n return r end
local throw=remote("ThrowFood") local upgrade=remote("UpgradePower") local notice=remote("Notice")
local animals=Instance.new("Folder",workspace) animals.Name="Animals"
local foods=Instance.new("Folder",workspace) foods.Name="Food"
local cooldown={}
local function part(parent,n,size,pos,color,anchored)
 local p=Instance.new("Part") p.Name=n p.Size=size p.Position=pos p.Color=color p.Anchored=anchored~=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth p.Parent=parent return p
end
part(workspace,"Island",Vector3.new(180,2,180),Vector3.new(0,-1,0),Color3.fromRGB(92,185,95)).Material=Enum.Material.Grass
part(workspace,"Path",Vector3.new(18,.3,65),Vector3.new(0,.2,5),Color3.fromRGB(220,205,165)).Material=Enum.Material.Sand
part(workspace,"ThrowPlatform",Vector3.new(44,2,30),Vector3.new(0,0,48),Color3.fromRGB(90,160,230))
local sp=Instance.new("SpawnLocation",workspace) sp.Size=Vector3.new(8,1,8) sp.Position=Vector3.new(0,2,55) sp.Anchored=true sp.Neutral=true
local function spawnAnimal(d,i)
 local m=Instance.new("Model") m.Name=d.Name m:SetAttribute("AnimalName",d.Name) m:SetAttribute("Reward",d.Reward) m:SetAttribute("Rarity",d.Rarity)
 local x=((i-1)%5-2)*13 local z=-24-math.floor((i-1)/5)*16
 local b=part(m,"Body",Vector3.new(4,3,3),Vector3.new(x,2,z),d.Color) b.Shape=Enum.PartType.Ball
 local h=part(m,"Head",Vector3.new(2.4,2.4,2.4),Vector3.new(x,3.2,z-2),d.Color) h.Shape=Enum.PartType.Ball
 local pr=Instance.new("ProximityPrompt",b) pr.ActionText="Collect" pr.ObjectText=d.Name pr.HoldDuration=.3
 pr.Triggered:Connect(function(p)
  if m:GetAttribute("Taken") then return end m:SetAttribute("Taken",true)
  local s=p:FindFirstChild("leaderstats") if s then s.Coins.Value+=d.Reward end
  notice:FireClient(p,"Collected "..d.Name.."! +"..d.Reward.." coins")
  m:Destroy() task.delay(8,function() spawnAnimal(d,i) end)
 end)
 m.Parent=animals
end
for i,d in ipairs(C.Animals) do spawnAnimal(d,i) end
local function load(p)
 local data={} pcall(function() data=Store:GetAsync("u"..p.UserId) or {} end)
 local ls=Instance.new("Folder",p) ls.Name="leaderstats"
 local coins=Instance.new("IntValue",ls) coins.Name="Coins" coins.Value=tonumber(data.Coins) or C.StartingCoins
 local power=Instance.new("IntValue",p) power.Name="ThrowPower" power.Value=tonumber(data.Power) or C.BasePower
end
local function save(p)
 local ls=p:FindFirstChild("leaderstats") local power=p:FindFirstChild("ThrowPower") if not ls or not power then return end
 pcall(function() Store:SetAsync("u"..p.UserId,{Coins=ls.Coins.Value,Power=power.Value}) end)
end
throw.OnServerEvent:Connect(function(p,index,target)
 if typeof(target)~="Vector3" or not p.Character then return end
 if cooldown[p] and os.clock()-cooldown[p]<C.ThrowCooldown then return end cooldown[p]=os.clock()
 local ls=p:FindFirstChild("leaderstats") local power=p:FindFirstChild("ThrowPower") if not ls or not power then return end
 if ls.Coins.Value<C.FoodCost then notice:FireClient(p,"Not enough coins!") return end
 local d=C.Foods[math.clamp(tonumber(index) or 1,1,#C.Foods)]
 local root=p.Character:FindFirstChild("HumanoidRootPart") if not root then return end
 ls.Coins.Value-=C.FoodCost
 local f=part(foods,d.Name,Vector3.new(1.3,1.3,1.3),root.Position+Vector3.new(0,2,0),d.Color,false)
 f.Shape=Enum.PartType.Ball f:SetNetworkOwner(nil)
 local delta=target-root.Position if delta.Magnitude<1 then delta=root.CFrame.LookVector end
 f.AssemblyLinearVelocity=delta.Unit*power.Value*d.Multiplier+Vector3.new(0,18,0) Debris:AddItem(f,8)
end)
upgrade.OnServerEvent:Connect(function(p)
 local ls=p:FindFirstChild("leaderstats") local power=p:FindFirstChild("ThrowPower") if not ls or not power then return end
 local cost=C.UpgradeCost+math.floor((power.Value-C.BasePower)*1.5)
 if ls.Coins.Value<cost then notice:FireClient(p,"Need "..cost.." coins") return end
 ls.Coins.Value-=cost power.Value+=15 notice:FireClient(p,"Throw power upgraded!")
end)
Players.PlayerAdded:Connect(load) Players.PlayerRemoving:Connect(function(p) save(p) cooldown[p]=nil end)
game:BindToClose(function() for _,p in ipairs(Players:GetPlayers()) do save(p) end end)