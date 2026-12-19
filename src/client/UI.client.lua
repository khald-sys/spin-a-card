local P=game:GetService("Players").LocalPlayer
local RS=game:GetService("ReplicatedStorage")
local R=RS:WaitForChild("GameRemotes")
local gui=Instance.new("ScreenGui") gui.Name="AnimalHUD" gui.ResetOnSpawn=false gui.Parent=P:WaitForChild("PlayerGui")
local function button(name,txt,size,pos,color)
 local b=Instance.new("TextButton") b.Name=name b.Text=txt b.Size=size b.Position=pos b.BackgroundColor3=color b.TextColor3=Color3.new(1,1,1) b.TextScaled=true b.Font=Enum.Font.GothamBold b.Parent=gui
 local c=Instance.new("UICorner",b) c.CornerRadius=UDim.new(0,12) return b
end
local msg=Instance.new("TextLabel",gui) msg.Size=UDim2.fromOffset(250,42) msg.Position=UDim2.fromOffset(12,12) msg.BackgroundColor3=Color3.fromRGB(25,35,45) msg.TextColor3=Color3.new(1,1,1) msg.TextScaled=true msg.Text="Throw food to tame animals"
local names={"APPLE","CARROT","BERRY","GOLDEN TREAT"} local food=1
local choose=button("Food","FOOD: "..names[food],UDim2.fromOffset(155,44),UDim2.fromOffset(12,62),Color3.fromRGB(190,95,45))
choose.Activated:Connect(function() food=food%#names+1 choose.Text="FOOD: "..names[food] end)
local toss=button("Throw","THROW FOOD",UDim2.fromOffset(160,58),UDim2.new(1,-172,1,-78),Color3.fromRGB(45,155,85))
local up=button("Upgrade","UPGRADE POWER",UDim2.fromOffset(160,48),UDim2.new(1,-172,1,-132),Color3.fromRGB(55,105,190))
toss.Activated:Connect(function()
 local cam=workspace.CurrentCamera local v=cam.ViewportSize/2 local ray=cam:ViewportPointToRay(v.X,v.Y)
 R.ThrowFood:FireServer(food,ray.Origin+ray.Direction*100)
end)
up.Activated:Connect(function() R.UpgradePower:FireServer() end)
R.Notice.OnClientEvent:Connect(function(t) msg.Text=t task.delay(3,function() if msg.Parent then msg.Text="Throw food to tame animals" end end) end)