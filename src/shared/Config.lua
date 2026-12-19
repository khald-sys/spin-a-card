local C={}
C.StartingCoins=100 C.FoodCost=5 C.ThrowCooldown=1 C.BasePower=85 C.UpgradeCost=50
C.Animals={
{Name="Bunny",Color=Color3.fromRGB(235,220,205),Rarity="Common",Reward=25},
{Name="Fox",Color=Color3.fromRGB(230,115,45),Rarity="Uncommon",Reward=50},
{Name="Panda",Color=Color3.fromRGB(35,35,40),Rarity="Rare",Reward=100},
{Name="Tiger",Color=Color3.fromRGB(245,155,35),Rarity="Epic",Reward=250},
{Name="Dragon",Color=Color3.fromRGB(90,190,130),Rarity="Legendary",Reward=1000}}
C.Foods={
{Name="Apple",Color=Color3.fromRGB(220,65,65),Multiplier=1},
{Name="Carrot",Color=Color3.fromRGB(255,145,45),Multiplier=1.2},
{Name="Berry",Color=Color3.fromRGB(145,75,220),Multiplier=1.5},
{Name="Golden Treat",Color=Color3.fromRGB(255,205,55),Multiplier=2}}
return C