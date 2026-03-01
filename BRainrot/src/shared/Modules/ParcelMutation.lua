local TraitConfig = require(script.Parent.Parent:WaitForChild("Configs"):WaitForChild("TraitConfig"))

local ParcelMutation = {}

local function rollTraitCount()
	local totalWeight = 0
	for _, data in ipairs(TraitConfig.TraitCountChances) do
		totalWeight = totalWeight + data.weight
	end
	
	local roll = math.random() * totalWeight
	local cumulative = 0
	
	for _, data in ipairs(TraitConfig.TraitCountChances) do
		cumulative = cumulative + data.weight
		if roll <= cumulative then
			return data.count
		end
	end
	
	return 1
end

local function rollSingleTrait(excludeTraits)
	local availableTraits = {}
	local totalWeight = 0
	
	for traitName, traitData in pairs(TraitConfig.Traits) do
		local excluded = false
		for _, excludedName in ipairs(excludeTraits) do
			if excludedName == traitName then
				excluded = true
				break
			end
		end
		
		if not excluded then
			table.insert(availableTraits, { name = traitName, weight = traitData.rarityWeight })
			totalWeight = totalWeight + traitData.rarityWeight
		end
	end
	
	if #availableTraits == 0 then
		return nil
	end
	
	local roll = math.random() * totalWeight
	local cumulative = 0
	
	for _, trait in ipairs(availableTraits) do
		cumulative = cumulative + trait.weight
		if roll <= cumulative then
			return trait.name
		end
	end
	
	return availableTraits[1].name
end

function ParcelMutation.RollTraits(parcelRarity)
	local traitCount = rollTraitCount()
	local traits = {}
	
	for i = 1, traitCount do
		local trait = rollSingleTrait(traits)
		if trait then
			table.insert(traits, trait)
		end
	end
	
	return traits
end

function ParcelMutation.ApplyTraitsToParcelModel(model, traits)
	if not model then return end
	
	local traitsFolder = Instance.new("Folder")
	traitsFolder.Name = "Traits"
	traitsFolder.Parent = model
	
	for _, traitName in ipairs(traits) do
		local traitValue = Instance.new("StringValue")
		traitValue.Name = traitName
		traitValue.Value = traitName
		traitValue.Parent = traitsFolder
	end
	
	local traitsString = table.concat(traits, ",")
	model:SetAttribute("Traits", traitsString)
	model:SetAttribute("TraitCount", #traits)
	
	for _, traitName in ipairs(traits) do
		local traitData = TraitConfig.Traits[traitName]
		if traitData and traitData.parcelEffects then
			if traitData.parcelEffects.jitter then
				model:SetAttribute("Jitter", true)
			end
			if traitData.parcelEffects.explosive then
				model:SetAttribute("Explosive", true)
			end
			if traitData.parcelEffects.speedMultiplier then
				local current = model:GetAttribute("SpeedMultiplier") or 1
				model:SetAttribute("SpeedMultiplier", current * traitData.parcelEffects.speedMultiplier)
			end
		end
	end
end

function ParcelMutation.SerializeTraits(traits)
	if not traits or #traits == 0 then
		return ""
	end
	return table.concat(traits, ",")
end

function ParcelMutation.DeserializeTraits(traitsString)
	if not traitsString or traitsString == "" then
		return {}
	end
	
	local traits = {}
	for trait in string.gmatch(traitsString, "[^,]+") do
		table.insert(traits, trait)
	end
	return traits
end

function ParcelMutation.GetTraitsFromModel(model)
	if not model then return {} end
	
	local traitsString = model:GetAttribute("Traits")
	if traitsString then
		return ParcelMutation.DeserializeTraits(traitsString)
	end
	
	local traitsFolder = model:FindFirstChild("Traits")
	if traitsFolder then
		local traits = {}
		for _, child in ipairs(traitsFolder:GetChildren()) do
			if child:IsA("StringValue") then
				table.insert(traits, child.Value)
			end
		end
		return traits
	end
	
	return {}
end

function ParcelMutation.GetSpeedMultiplier(traits)
	local multiplier = 1
	
	for _, traitName in ipairs(traits) do
		local traitData = TraitConfig.Traits[traitName]
		if traitData and traitData.parcelEffects and traitData.parcelEffects.speedMultiplier then
			multiplier = multiplier * traitData.parcelEffects.speedMultiplier
		end
	end
	
	return multiplier
end

return ParcelMutation
