-- Example: put VoxelBuilder in ReplicatedStorage, this Script in ServerScriptService, press Play.
local VB = require(game:GetService("ReplicatedStorage"):WaitForChild("VoxelBuilder"))

local stone = VB.Stone({ name = "Ruby Stone", color = Color3.fromRGB(200, 40, 70), gem = Color3.fromRGB(255, 120, 150), scale = 2 })
stone:PivotTo(CFrame.new(0, 4, 0))
stone.Parent = workspace

for rarity = 1, 5 do
	local a = VB.Animal("Snow Fox " .. rarity, rarity, 1)
	a:PivotTo(CFrame.new(rarity * 8, 0, 10))
	VB.Label(a, a.Name, "Rarity " .. rarity, Color3.fromRGB(255, 200, 60))
	a.Parent = workspace
end
