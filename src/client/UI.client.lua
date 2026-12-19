local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local P=Players.LocalPlayer
local R=RS:WaitForChild("GameRemotes")
local C=require(RS:WaitForChild("Shared"):WaitForChild("Config"))
local gui=Instance.new("ScreenGui"); gui.Name="AnimalParkHUD"; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=true; gui.Parent=P:WaitForChild("PlayerGui")
local function corner(obj,r)
 local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r or 10); c.Parent=obj
end
local function button(name,text,size,pos,color,parent)
 local b=Instance.new("TextButton"); b.Name=name; b.Text=text; b.Size=size; b.Position=pos; b.BackgroundColor3=color
 b.TextColor3=Color3.new(1,1,1); b.TextScaled=true; b.Font=Enum.Font.GothamBold; b.Parent=parent or gui; corner(b,10); return b
end
local panel=Instance.new("Frame"); panel.Name="StatsPanel"; panel.Size=UDim2.fromOffset(220,112); panel.Position=UDim2.fromOffset(12,12)
panel.BackgroundColor3=Color3.fromRGB(28,39,50); panel.BackgroundTransparency=.08; panel.Parent=gui; corner(panel,14)
local stats=Instance.new("TextLabel"); stats.Size=UDim2.new(1,-16,1,-12); stats.Position=UDim2.fromOffset(8,6)
stats.BackgroundTransparency=1; stats.TextColor3=Color3.new(1,1,1); stats.TextXAlignment=Enum.TextXAlignment.Left
stats.TextYAlignment=Enum.TextYAlignment.Center; stats.TextScaled=true; stats.Font=Enum.Font.GothamBold; stats.Parent=panel
local notice=Instance.new("TextLabel"); notice.Name="Notice"; notice.Size=UDim2.new(1,-28,0,40); notice.Position=UDim2.new(0,14,0,132)
notice.BackgroundColor3=Color3.fromRGB(35,48,62); notice.BackgroundTransparency=.1; notice.TextColor3=Color3.new(1,1,1)
notice.TextScaled=true; notice.Font=Enum.Font.GothamBold; notice.Text="Throw food at an animal to tame it"; notice.Parent=gui; corner(notice,10)
local foodIndex=1
local foodButton=button("FoodButton","FOOD: "..C.Foods[foodIndex].Name,UDim2.fromOffset(190,44),UDim2.new(0,12,1,-112),Color3.fromRGB(185,105,45))
local throwButton=button("ThrowButton","THROW FOOD",UDim2.fromOffset(190,54),UDim2.new(1,-202,1,-68),Color3.fromRGB(45,155,85))
local upgradeButton=button("UpgradeButton","UPGRADE POWER",UDim2.fromOffset(190,44),UDim2.new(1,-202,1,-120),Color3.fromRGB(55,105,190))
local eggPanel=Instance.new("Frame"); eggPanel.Name="EggPanel"; eggPanel.Size=UDim2.fromOffset(200,148); eggPanel.Position=UDim2.new(1,-212,0,12)
eggPanel.BackgroundColor3=Color3.fromRGB(28,39,50); eggPanel.BackgroundTransparency=.1; eggPanel.Parent=gui; corner(eggPanel,12)
local eggTitle=Instance.new("TextLabel"); eggTitle.Size=UDim2.new(1,0,0,30); eggTitle.BackgroundTransparency=1; eggTitle.Text="HATCH PETS"
eggTitle.TextColor3=Color3.new(1,1,1); eggTitle.TextScaled=true; eggTitle.Font=Enum.Font.GothamBlack; eggTitle.Parent=eggPanel
for i,egg in ipairs(C.Eggs) do
 local b=button("Egg"..i,egg.Name.."  "..egg.Cost,UDim2.new(1,-12,0,34),UDim2.fromOffset(6,32+(i-1)*37),({Color3.fromRGB(65,135,205),Color3.fromRGB(135,85,190),Color3.fromRGB(195,135,45)})[i],eggPanel)
 b.Activated:Connect(function() R.HatchEgg:FireServer(egg.Name) end)
end
local petPanel=Instance.new("Frame"); petPanel.Name="PetPanel"; petPanel.Size=UDim2.fromOffset(200,155); petPanel.Position=UDim2.new(1,-212,0,172)
petPanel.BackgroundColor3=Color3.fromRGB(28,39,50); petPanel.BackgroundTransparency=.1; petPanel.Parent=gui; corner(petPanel,12)
local petTitle=Instance.new("TextLabel"); petTitle.Size=UDim2.new(1,0,0,30); petTitle.BackgroundTransparency=1; petTitle.Text="YOUR PETS"
petTitle.TextColor3=Color3.new(1,1,1); petTitle.TextScaled=true; petTitle.Font=Enum.Font.GothamBlack; petTitle.Parent=petPanel
local petList=Instance.new("ScrollingFrame"); petList.Size=UDim2.new(1,-10,1,-36); petList.Position=UDim2.fromOffset(5,32)
petList.BackgroundTransparency=1; petList.BorderSizePixel=0; petList.ScrollBarThickness=4; petList.CanvasSize=UDim2.new(); petList.Parent=petPanel
local layout=Instance.new("UIListLayout"); layout.Padding=UDim.new(0,4); layout.Parent=petList
local function showNotice(text)
 notice.Text=tostring(text)
 task.delay(3,function() if notice.Parent and notice.Text==text then notice.Text="Throw food at an animal to tame it" end end)
end
local function refreshPets()
 for _,child in ipairs(petList:GetChildren()) do if child:IsA("TextButton") then child:Destroy() end end
 local pets=P:FindFirstChild("Pets"); if not pets then return end
 local seen={}
 for _,pet in ipairs(pets:GetChildren()) do
  if not seen[pet.Value] then
   seen[pet.Value]=true
   local b=button("Equip_"..pet.Value,pet.Value.."  ["..(pet:GetAttribute("Rarity") or "Common").."]",UDim2.new(1,-4,0,32),UDim2.new(),Color3.fromRGB(65,105,125),petList)
   b.Activated:Connect(function() R.EquipPet:FireServer(pet.Value) end)
  end
 end
 petList.CanvasSize=UDim2.fromOffset(0,layout.AbsoluteContentSize.Y+6)
end
foodButton.Activated:Connect(function()
 foodIndex=foodIndex%#C.Foods+1
 foodButton.Text="FOOD: "..C.Foods[foodIndex].Name.." ("..C.Foods[foodIndex].Cost..")"
end)
throwButton.Activated:Connect(function()
 local camera=workspace.CurrentCamera
 local ray=camera:ViewportPointToRay(camera.ViewportSize.X/2,camera.ViewportSize.Y/2)
 R.ThrowFood:FireServer(foodIndex,ray.Origin+ray.Direction*180)
end)
upgradeButton.Activated:Connect(function() R.UpgradePower:FireServer() end)
R.Notice.OnClientEvent:Connect(showNotice)
R.HatchEgg.OnClientEvent:Connect(function(action,eggName) if action=="Prompt" then R.HatchEgg:FireServer(eggName) end end)
task.spawn(function()
 local ls=P:WaitForChild("leaderstats"); local coins=ls:WaitForChild("Coins"); local rebirths=ls:WaitForChild("Rebirths"); local power=P:WaitForChild("ThrowPower")
 local function update() stats.Text="COINS  "..coins.Value.."\nPOWER  "..power.Value.."\nREBIRTHS  "..rebirths.Value end
 coins.Changed:Connect(update); rebirths.Changed:Connect(update); power.Changed:Connect(update); update()
 local pets=P:WaitForChild("Pets"); pets.ChildAdded:Connect(refreshPets); pets.ChildRemoved:Connect(refreshPets); refreshPets()
end)
