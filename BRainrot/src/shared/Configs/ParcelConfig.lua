local ParcelConfig = {
	MaxParcels = 25,
	SpawnInterval = 5,
	DespawnTime = 60,
	
	Rarities = {
		Common = {
			spawnWeight = 60,
			valueMultiplier = 1,
			color = Color3.fromRGB(255, 255, 255),
			minDistance = 0,
			maxDistance = 300
		},
		Uncommon = {
			spawnWeight = 25,
			valueMultiplier = 2,
			color = Color3.fromRGB(0, 255, 0),
			minDistance = 200,
			maxDistance = 600
		},
		Rare = {
			spawnWeight = 10,
			valueMultiplier = 4,
			color = Color3.fromRGB(0, 150, 255),
			minDistance = 500,
			maxDistance = 900
		},
		Epic = {
			spawnWeight = 4,
			valueMultiplier = 8,
			color = Color3.fromRGB(255, 0, 255),
			minDistance = 800,
			maxDistance = 1200
		},
		Legendary = {
			spawnWeight = 1,
			valueMultiplier = 15,
			color = Color3.fromRGB(255, 200, 0),
			minDistance = 1100,
			maxDistance = 1500
		}
	},
	
	RarityOrder = {"Common", "Uncommon", "Rare", "Epic", "Legendary"}
}

return ParcelConfig
