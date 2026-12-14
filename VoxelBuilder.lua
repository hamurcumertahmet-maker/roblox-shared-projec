--!strict
-- VoxelBuilder: build voxel-style stones and animals from code in Roblox.
-- Put this ModuleScript in ReplicatedStorage and require it.
local VoxelBuilder = {}

local function part(model: Model, size: Vector3, cf: CFrame, color: Color3, mat: Enum.Material?, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.Size, p.CFrame, p.Color = size, cf, color
	p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = model
	return p
end

local function hash(str: string): number
	local h = 7
	for i = 1, #str do h = (h * 31 + string.byte(str, i)) % 1000003 end
	return h
end

export type StoneOptions = {
	name: string,
	color: Color3,
	scale: number?,
	moss: boolean?,      -- green top
	gem: Color3?,        -- some glass gem cubes
	glow: Color3?,       -- some neon cubes
}

-- A round voxel stone. Same name = same shape every time.
function VoxelBuilder.Stone(o: StoneOptions): Model
	local s = o.scale or 1
	local m = Instance.new("Model")
	m.Name = o.name
	local rng = Random.new(hash(o.name))
	local cell = 0.42 * s
	local NX, NY, NZ = 6, 5, 6
	local cx, cy, cz = (NX - 1) / 2, (NY - 1) / 2, (NZ - 1) / 2
	local core = part(m, Vector3.one * cell, CFrame.new(), o.color)
	core.Transparency = 1
	core.Name = "Core"
	local filled: { [string]: boolean } = {}
	local function key(x, y, z) return x .. "," .. y .. "," .. z end
	for x = 0, NX - 1 do for y = 0, NY - 1 do for z = 0, NZ - 1 do
		local d = ((x - cx) / 3.1) ^ 2 + ((y - cy) / 2.6) ^ 2 + ((z - cz) / 3.1) ^ 2
		if d <= 1 - rng:NextNumber(0, 0.25) then filled[key(x, y, z)] = true end
	end end end
	local light = o.color:Lerp(Color3.new(1, 1, 1), 0.18)
	local dark = o.color:Lerp(Color3.new(0, 0, 0), 0.22)
	for x = 0, NX - 1 do for y = 0, NY - 1 do for z = 0, NZ - 1 do
		if filled[key(x, y, z)] then
			local hidden = filled[key(x + 1, y, z)] and filled[key(x - 1, y, z)] and filled[key(x, y + 1, z)]
				and filled[key(x, y - 1, z)] and filled[key(x, y, z + 1)] and filled[key(x, y, z - 1)]
			if not hidden then -- only build the cubes you can see
				local r = rng:NextNumber()
				local col = r < 0.33 and dark or (r < 0.66 and o.color or light)
				local mat = Enum.Material.SmoothPlastic
				if o.moss and not filled[key(x, y + 1, z)] and y >= cy then col = Color3.fromRGB(80, 175, 60) end
				if o.gem and rng:NextNumber() < 0.22 then col = o.gem mat = Enum.Material.Glass end
				if o.glow and rng:NextNumber() < 0.2 then col = o.glow mat = Enum.Material.Neon end
				part(m, Vector3.one * cell, CFrame.new((x - cx) * cell, (y - cy) * cell, (z - cz) * cell), col, mat)
			end
		end
	end end end
	m.PrimaryPart = core
	return m
end

-- A blocky animal. rarity 1..5 adds wings, crown and glow. Same name = same look.
function VoxelBuilder.Animal(name: string, rarity: number, scale: number?, glowColor: Color3?): Model
	local h = hash(name)
	local s = (scale or 1) * (1 + (rarity - 1) * 0.18)
	local m = Instance.new("Model")
	m.Name = name
	local col = Color3.fromHSV((h % 360) / 360, 0.35 + (h % 5) * 0.08, 0.95)
	local dark = col:Lerp(Color3.new(0, 0, 0), 0.35)
	local lightC = col:Lerp(Color3.new(1, 1, 1), 0.45)
	local glow = glowColor or Color3.fromRGB(255, 200, 60)
	local V = Vector3.new
	local function at(x, y, z) return CFrame.new(x * s, y * s, z * s) end
	local long = h % 3 == 0
	local body = part(m, V(2, 1.6, long and 3.4 or 2.6) * s, at(0, 1.8, 0), col)
	for _, x in { -0.65, 0.65 } do for _, z in { -0.9, 0.9 } do part(m, V(0.6, 1.1, 0.6) * s, at(x, 0.55, z), dark) end end
	part(m, V(1.8, 1.6, 1.5) * s, at(0, 2.9, -1.7), col)
	part(m, V(1, 0.6, 0.5) * s, at(0, 2.5, -2.55), lightC)
	for _, x in { -0.45, 0.45 } do
		part(m, V(0.32, 0.36, 0.1) * s, at(x, 3.1, -2.47), Color3.fromRGB(20, 20, 25))
		local ear = (h % 4 == 0) and 1.3 or 0.6
		part(m, V(0.45, ear, 0.4) * s, at(x * 1.4, 3.7 + ear / 2, -1.6), dark)
	end
	part(m, V(0.5, 0.5, 1.1) * s, at(0, 2.2, 1.8), dark)
	if rarity >= 3 then for _, x in { -1, 1 } do part(m, V(2.4, 0.3, 1.6) * s, at(x * 2, 2.9, 0.2) * CFrame.Angles(0, 0, x * 0.5), lightC) end end
	if rarity >= 4 then part(m, V(1.2, 0.5, 1) * s, at(0, 4, -1.7), Color3.fromRGB(255, 205, 40), Enum.Material.Neon) end
	if rarity >= 5 then
		local l = Instance.new("PointLight"); l.Color = glow; l.Range = 12; l.Brightness = 2; l.Parent = body
		for i = -1, 1 do part(m, V(0.4, 0.9, 0.4) * s, at(0, 3, i * 0.8), glow, Enum.Material.Neon) end
	end
	m.PrimaryPart = body
	body.PivotOffset = body.CFrame:Inverse() -- pivot at the feet
	return m
end

-- A small name tag above a model that stays the same size in the world.
function VoxelBuilder.Label(model: Model, title: string, sub: string, color: Color3)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromScale(4.5, 1.25)
	gui.StudsOffsetWorldSpace = Vector3.new(0, model:GetExtentsSize().Y + 0.8, 0)
	gui.MaxDistance = 40
	for i, text in { title, sub } do
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(1, 0.5)
		t.Position = UDim2.fromScale(0, (i - 1) * 0.5)
		t.Font = Enum.Font.FredokaOne
		t.TextScaled = true
		t.TextColor3 = i == 1 and Color3.new(1, 1, 1) or color
		t.TextStrokeTransparency = 0
		t.Text = text
		t.Parent = gui
	end
	gui.Parent = model.PrimaryPart
end

return VoxelBuilder
