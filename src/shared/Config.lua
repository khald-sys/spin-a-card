local C={}
C.StartingCoins=150
C.ThrowCooldown=.85
C.BasePower=78
C.UpgradeCost=65
local foodNames={"Apple","Carrot","Berry","Banana","Watermelon","Corn","Mushroom","Grapes","Pumpkin","Melon","Coconut","Honey","Fish Treat","Cookie","Donut","Golden Apple","Rainbow Candy","Star Fruit","Dragon Snack","Royal Feast"}
local foodColors={
 Color3.fromRGB(225,55,55),Color3.fromRGB(255,135,35),Color3.fromRGB(145,75,220),Color3.fromRGB(245,220,75),
 Color3.fromRGB(70,180,90),Color3.fromRGB(250,205,65),Color3.fromRGB(220,210,190),Color3.fromRGB(120,65,180),
 Color3.fromRGB(235,125,35),Color3.fromRGB(245,165,65),Color3.fromRGB(145,95,55),Color3.fromRGB(255,190,75),
 Color3.fromRGB(90,160,230),Color3.fromRGB(175,110,70),Color3.fromRGB(230,110,160),Color3.fromRGB(255,205,55),
 Color3.fromRGB(100,220,210),Color3.fromRGB(180,240,100),Color3.fromRGB(80,210,120),Color3.fromRGB(255,235,150)}
C.Foods={}
for i,n in ipairs(foodNames) do C.Foods[i]={Name=n,Color=foodColors[i],Multiplier=1+(i-1)*.075,Cost=math.max(3,(i-1)*8+5)} end
local zoneNames={"Meadow","Forest","Desert","Snow Valley","Candy Hills","Jungle","Volcano","Ocean Cove","Sky Islands","Crystal Cave","Moon Garden","Dragon Peaks","Rainbow World"}
local zoneColors={
 Color3.fromRGB(95,190,95),Color3.fromRGB(50,145,80),Color3.fromRGB(220,180,95),Color3.fromRGB(190,220,245),
 Color3.fromRGB(245,145,190),Color3.fromRGB(65,155,100),Color3.fromRGB(190,75,45),Color3.fromRGB(60,160,190),
 Color3.fromRGB(135,175,235),Color3.fromRGB(125,95,190),Color3.fromRGB(70,85,155),Color3.fromRGB(180,90,65),Color3.fromRGB(225,115,200)}
C.Zones={}
for i,n in ipairs(zoneNames) do C.Zones[i]={Name=n,Color=zoneColors[i],Cost=i==1 and 0 or math.floor(180*(1.85^(i-2)))} end
local species={"Bunny","Fox","Panda","Tiger","Bear","Deer","Cat","Dog","Koala","Penguin","Monkey","Elephant","Giraffe","Lion","Wolf","Frog","Turtle","Owl","Parrot","Zebra","Horse","Hedgehog","Raccoon","Otter","Crocodile","Flamingo","Peacock","Llama","Kangaroo","Sloth","Dolphin","Unicorn","Phoenix","Dragon"}
local rarities={"Common","Uncommon","Rare","Epic","Legendary"}
local rarityColors={Color3.fromRGB(225,220,205),Color3.fromRGB(105,195,120),Color3.fromRGB(85,150,240),Color3.fromRGB(175,100,230),Color3.fromRGB(255,190,55)}
local rewards={15,35,80,180,500}
C.Animals={}
for s,name in ipairs(species) do
 for r,rarity in ipairs(rarities) do
  local zone=math.clamp(math.ceil(s*13/#species),1,13)
  local base=rarityColors[r]
  local tint=Color3.new(math.clamp(base.R+(s%3)*.035,0,1),math.clamp(base.G+(s%4)*.025,0,1),math.clamp(base.B+(s%5)*.02,0,1))
  table.insert(C.Animals,{Name=rarity.." "..name,Color=tint,Rarity=rarity,Reward=rewards[r]*zone,FoodLevel=r,Zone=zone,Scale=1+(r-1)*.12})
 end
end
return C
