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
local zoneNames={"Forest","Savanna","Desert","Jungle","Ocean","Mountains","Taiga","Winter","Prehistoric Forest","Deep Waters","Hell","Ancient Ruins","Mythical Paradise","Shadow Realm","Harvest Fields"}
local zoneColors={
 Color3.fromRGB(70,145,75),Color3.fromRGB(170,165,85),Color3.fromRGB(220,175,105),Color3.fromRGB(55,135,75),Color3.fromRGB(55,145,175),
 Color3.fromRGB(115,120,130),Color3.fromRGB(70,120,90),Color3.fromRGB(205,225,240),Color3.fromRGB(75,115,65),Color3.fromRGB(35,105,145),
 Color3.fromRGB(115,65,60),Color3.fromRGB(145,125,95),Color3.fromRGB(105,95,165),Color3.fromRGB(65,55,95),Color3.fromRGB(180,145,75)}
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
