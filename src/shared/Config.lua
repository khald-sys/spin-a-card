local C = {}
C.StartingCoins = 150
C.StartingFood = 25
C.BasePower = 85
C.ThrowCooldown = 0.75
C.UpgradeBaseCost = 70
C.SaveKey = "TFA_PlayerData_v3"

local foodNames = {"Apple","Carrot","Berry","Banana","Watermelon","Corn","Mushroom","Grapes","Pumpkin","Melon","Coconut","Honey","Fish Treat","Cookie","Donut","Golden Apple","Rainbow Candy","Star Fruit","Dragon Snack","Royal Feast"}
local foodColors = {
 Color3.fromRGB(225,55,55),Color3.fromRGB(255,135,35),Color3.fromRGB(145,75,220),Color3.fromRGB(245,220,75),
 Color3.fromRGB(70,180,90),Color3.fromRGB(250,205,65),Color3.fromRGB(220,210,190),Color3.fromRGB(120,65,180),
 Color3.fromRGB(235,125,35),Color3.fromRGB(245,165,65),Color3.fromRGB(145,95,55),Color3.fromRGB(255,190,75),
 Color3.fromRGB(90,160,230),Color3.fromRGB(175,110,70),Color3.fromRGB(230,110,160),Color3.fromRGB(255,205,55),
 Color3.fromRGB(100,220,210),Color3.fromRGB(180,240,100),Color3.fromRGB(80,210,120),Color3.fromRGB(255,235,150)
}
C.Foods = {}
for i, name in ipairs(foodNames) do
 C.Foods[i] = {Name=name, Color=foodColors[i], Cost=math.max(0,(i-1)*9), Multiplier=1+(i-1)*0.07, Level=i}
end

local zoneNames = {"Forest","Savanna","Desert","Jungle","Ocean","Mountains","Taiga","Winter","Prehistoric Forest","Deep Waters","Volcano","Ancient Ruins","Mythical Paradise","Shadow Realm","Harvest Fields"}
local zoneColors = {
 Color3.fromRGB(70,145,75),Color3.fromRGB(170,165,85),Color3.fromRGB(220,175,105),Color3.fromRGB(55,135,75),Color3.fromRGB(55,145,175),
 Color3.fromRGB(115,120,130),Color3.fromRGB(70,120,90),Color3.fromRGB(205,225,240),Color3.fromRGB(75,115,65),Color3.fromRGB(35,105,145),
 Color3.fromRGB(115,65,60),Color3.fromRGB(145,125,95),Color3.fromRGB(105,95,165),Color3.fromRGB(65,55,95),Color3.fromRGB(180,145,75)
}
C.Zones = {}
for i, name in ipairs(zoneNames) do
 C.Zones[i] = {Name=name, Color=zoneColors[i], RequiredPower=85+(i-1)*95}
end

local species = {"Bunny","Fox","Panda","Tiger","Bear","Deer","Cat","Dog","Koala","Penguin","Monkey","Elephant","Giraffe","Lion","Wolf","Frog","Turtle","Owl","Parrot","Zebra","Horse","Hedgehog","Raccoon","Otter","Crocodile","Flamingo","Peacock","Llama","Kangaroo","Sloth","Dolphin","Unicorn","Phoenix","Dragon"}
local rarityNames = {"Common","Uncommon","Rare","Epic","Legendary"}
local rarityColors = {
 Color3.fromRGB(225,220,205),Color3.fromRGB(105,195,120),Color3.fromRGB(85,150,240),Color3.fromRGB(175,100,230),Color3.fromRGB(255,190,55)
}
local rewards = {15,35,80,180,500}
C.Animals = {}
for s, name in ipairs(species) do
 local zone = math.clamp(math.ceil(s*#C.Zones/#species),1,#C.Zones)
 for r, rarity in ipairs(rarityNames) do
  table.insert(C.Animals, {
   Name=rarity.." "..name, Species=name, Color=rarityColors[r], Rarity=rarity,
   Reward=rewards[r]*zone, FoodLevel=r, Zone=zone, Scale=1+(r-1)*0.12
  })
 end
end

C.Eggs = {
 {Name="Meadow Egg",Cost=100,Pool={"Bunny","Fox","Dog","Cat","Deer"}},
 {Name="Wild Egg",Cost=450,Pool={"Panda","Tiger","Bear","Koala","Penguin","Monkey","Wolf"}},
 {Name="Mythic Egg",Cost=1800,Pool={"Lion","Elephant","Giraffe","Peacock","Unicorn","Phoenix","Dragon"}}
}
return C
