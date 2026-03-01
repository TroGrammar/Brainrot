local BrainrotCatalog = require(script.Parent.Parent:WaitForChild("Configs"):WaitForChild("BrainrotCatalog"))
local TraitConfig = require(script.Parent.Parent:WaitForChild("Configs"):WaitForChild("TraitConfig"))

local BrainrotSystem = {}

local function rollRarity()
	local totalWeight = 0
	for _, weight in pairs(BrainrotCatalog.RarityWeights) do
		totalWeight = totalWeight + weight
	end
	
	local roll = math.random() * totalWeight
	local cumulative = 0
	
	for _, rarityName in ipairs(BrainrotCatalog.RarityOrder) do
		local weight = BrainrotCatalog.RarityWeights[rarityName]
		cumulative = cumulative + weight
		if roll <= cumulative then
			return rarityName
		end
	end
	
	return "Common"
end

function BrainrotSystem.RollBrainrot(parcelRarity)
	local rarity = rollRarity()
	
	local brainrotsOfRarity = BrainrotCatalog.GetBrainrotsByRarity(rarity)
	
	if #brainrotsOfRarity == 0 then
		brainrotsOfRarity = BrainrotCatalog.GetBrainrotsByRarity("Common")
	end
	
	local index = math.random(1, #brainrotsOfRarity)
	local selectedBrainrot = brainrotsOfRarity[index]
	
	local brainrotData = {
		name = selectedBrainrot.name,
		rarity = selectedBrainrot.rarity,
		basePersonality = selectedBrainrot.basePersonality,
		baseIncome = selectedBrainrot.baseIncome,
		description = selectedBrainrot.description,
		traits = {},
		obtainedAt = os.time(),
	}
	
	return brainrotData
end

function BrainrotSystem.ApplyTraitsToBrainrot(brainrotData, traits)
	if not brainrotData then return brainrotData end
	if not traits then traits = {} end
	
	brainrotData.traits = {}
	for _, traitName in ipairs(traits) do
		table.insert(brainrotData.traits, traitName)
	end
	
	brainrotData.cosmeticEffects = {}
	for _, traitName in ipairs(traits) do
		local traitData = TraitConfig.Traits[traitName]
		if traitData and traitData.brainrotEffects then
			for effectName, effectValue in pairs(traitData.brainrotEffects) do
				brainrotData.cosmeticEffects[effectName] = effectValue
			end
		end
	end
	
	return brainrotData
end

function BrainrotSystem.CreateBrainrotInstance(brainrotData)
	local model = Instance.new("Model")
	model.Name = brainrotData.name
	
	local rarityColor = BrainrotCatalog.RarityColors[brainrotData.rarity] or Color3.fromRGB(255, 255, 255)
	
	-- Create body cylinder (standing upright)
	-- Cylinder default axis is X, rotate to make it vertical
	local cylinder = Instance.new("Part")
	cylinder.Name = "Body"
	cylinder.Shape = Enum.PartType.Cylinder
	cylinder.Size = Vector3.new(4, 2.5, 2.5) -- Height 4, diameter 2.5
	cylinder.Anchored = true
	cylinder.CanCollide = false
	cylinder.Color = rarityColor
	cylinder.Material = Enum.Material.SmoothPlastic
	cylinder.Parent = model
	
	-- Create head on top of cylinder
	local head = Instance.new("Part")
	head.Name = "Head"
	head.Shape = Enum.PartType.Ball
	head.Size = Vector3.new(2, 2, 2)
	head.Anchored = true
	head.CanCollide = false
	head.Color = rarityColor
	head.Material = Enum.Material.SmoothPlastic
	head.Parent = model
	
	-- Name label above head
	local nameLabel = Instance.new("BillboardGui")
	nameLabel.Name = "NameLabel"
	nameLabel.Size = UDim2.new(6, 0, 1, 0)
	nameLabel.StudsOffset = Vector3.new(0, 1.5, 0)
	nameLabel.Adornee = head
	nameLabel.MaxDistance = 50
	nameLabel.Parent = model
	
	local textLabel = Instance.new("TextLabel")
	textLabel.Size = UDim2.new(1, 0, 1, 0)
	textLabel.BackgroundTransparency = 1
	textLabel.Text = brainrotData.name
	textLabel.TextColor3 = rarityColor
	textLabel.TextScaled = true
	textLabel.Font = Enum.Font.GothamBold
	textLabel.Parent = nameLabel
	
	-- Rarity label below name
	local rarityGui = Instance.new("BillboardGui")
	rarityGui.Name = "RarityLabel"
	rarityGui.Size = UDim2.new(4, 0, 0.6, 0)
	rarityGui.StudsOffset = Vector3.new(0, 0.8, 0)
	rarityGui.Adornee = head
	rarityGui.MaxDistance = 50
	rarityGui.Parent = model
	
	local rarityText = Instance.new("TextLabel")
	rarityText.Size = UDim2.new(1, 0, 1, 0)
	rarityText.BackgroundTransparency = 1
	rarityText.Text = brainrotData.rarity
	rarityText.TextColor3 = rarityColor
	rarityText.TextScaled = true
	rarityText.Font = Enum.Font.Gotham
	rarityText.Parent = rarityGui
	
	model:SetAttribute("Rarity", brainrotData.rarity)
	model:SetAttribute("BasePersonality", brainrotData.basePersonality or "")
	model:SetAttribute("ObtainedAt", brainrotData.obtainedAt or 0)
	
	if brainrotData.traits and #brainrotData.traits > 0 then
		model:SetAttribute("Traits", table.concat(brainrotData.traits, ","))
	end
	
	model.PrimaryPart = cylinder
	
	return model
end

-- Position a brainrot model at a specific ground position
function BrainrotSystem.PositionBrainrot(model, groundPosition)
	local cylinder = model:FindFirstChild("Body")
	local head = model:FindFirstChild("Head")
	
	if cylinder then
		-- Cylinder stands upright: rotate 90 on Z, center 2 studs above ground
		cylinder.CFrame = CFrame.new(groundPosition.X, groundPosition.Y + 2, groundPosition.Z) * CFrame.Angles(0, 0, math.rad(90))
	end
	
	if head then
		-- Head sits on top of cylinder (4 studs tall + 1 stud gap)
		head.CFrame = CFrame.new(groundPosition.X, groundPosition.Y + 5, groundPosition.Z)
	end
end

return BrainrotSystem
