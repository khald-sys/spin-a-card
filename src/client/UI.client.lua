local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local P=Players.LocalPlayer
local R=RS:WaitForChild("GameRemotes")
local C=require(RS:WaitForChild("Shared"):WaitForChild("Config"))
local gui=Instance.new("ScreenGui"); gui.Name="AnimalHUD"; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=true; gui.Parent=P:WaitForChild("PlayerGui")
local function make(class,name,size,pos,color)
 local o=Instance.new(class); o.Name=name; o.Size=size; o.Position=pos; o.BackgroundColor3=color; o.Parent=gui
 if o:IsA("TextButton") then o.TextColor3=Color3.new(1,1,1); o.TextScaled=true; o.Font=Enum.Font.GothamBold; local corner=Instance.new("UICorner"); corner.CornerRadius=UDim.new(0,12); corner.Parent=o end
 return o
end
local panel=make("Frame","TopPanel",UDim2.fromOffset(220,88),UDim2.fromOffset(10,10),Color3.fromRGB(28,38,48)); panel.BackgroundTransparency=.12
local corner=Instance.new("UICorner"); corner.CornerRadius=UDim.new(0,14); corner.Parent=panel
local stats=make("TextLabel","Stats",UDim2.new(1,-12,1,-10),UDim2.fromOffset(6,5),Color3.fromRGB(28,38,48)); stats.BackgroundTransparency=1; stats.TextColor3=Color3.new(1,1,1); stats.TextScaled=true; stats.Font=Enum.Font.GothamBold; stats.TextXAlignment=Enum.TextXAlignment.Left
local msg=make("TextLabel","Notice",UDim2.new(1,-30,0,38),UDim2.new(0,15,0,108),Color3.fromRGB(35,45,55)); msg.BackgroundTransparency=.12; msg.TextColor3=Color3.new(1,1,1); msg.TextScaled=true; msg.Font=Enum.Font.GothamBold; msg.Text="Throw food to tame animals"
local foodIndex=1
local choose=make("TextButton","FoodButton",UDim2.fromOffset(170,44),UDim2.new(0,12,1,-110),Color3.fromRGB(190,105,45))
local toss=make("TextButton","ThrowButton",UDim2.fromOffset(170,54),UDim2.new(1,-182,1,-72),Color3.fromRGB(45,155,85)); toss.Text="THROW FOOD"
local up=make("TextButton","UpgradeButton",UDim2.fromOffset(170,44),UDim2.new(1,-182,1,-122),Color3.fromRGB(55,105,190)); up.Text="UPGRADE POWER"
local function refreshFood() choose.Text="FOOD: "..C.Foods[foodIndex].Name.."  ("..C.Foods[foodIndex].Cost..")" end
refreshFood()
choose.Activated:Connect(function() foodIndex=foodIndex%#C.Foods+1; refreshFood() end)
toss.Activated:Connect(function()
 local cam=workspace.CurrentCamera; local v=cam.ViewportSize/2; local ray=cam:ViewportPointToRay(v.X,v.Y)
 R.ThrowFood:FireServer(foodIndex,ray.Origin+ray.Direction*100)
end)
up.Activated:Connect(function() R.UpgradePower:FireServer() end)
R.Notice.OnClientEvent:Connect(function(t) msg.Text=t; task.delay(3,function() if msg.Parent then msg.Text="Throw food to tame animals" end end) end)
task.spawn(function()
 local ls=P:WaitForChild("leaderstats"); local coins=ls:WaitForChild("Coins"); local rebirths=ls:WaitForChild("Rebirths"); local power=P:WaitForChild("ThrowPower")
 local function update() stats.Text="COINS  "..coins.Value.."\nPOWER  "..power.Value.."     REBIRTHS  "..rebirths.Value end
 coins.Changed:Connect(update); rebirths.Changed:Connect(update); power.Changed:Connect(update); update()
end)
