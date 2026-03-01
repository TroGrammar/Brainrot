local TraitConfig = {}

TraitConfig.Traits = {
	Screamer = {
		name = "Screamer",
		description = "Parcel randomly screams, causing small screen shake",
		parcelEffects = { scream = true, shakeIntensity = 0.5 },
		brainrotEffects = { idleScream = true, screamChance = 0.1 },
		rarityWeight = 20,
	},
	Heavy = {
		name = "Heavy",
		description = "Slows player movement while carrying",
		parcelEffects = { speedMultiplier = 0.6 },
		brainrotEffects = { heavyWalk = true },
		rarityWeight = 25,
	},
	Explosive = {
		name = "Explosive",
		description = "Explodes if dropped or hit by hazards",
		parcelEffects = { explosive = true, fuseTime = 3 },
		brainrotEffects = { sparkles = true, dangerAura = true },
		rarityWeight = 10,
	},
	Hyperactive = {
		name = "Hyperactive",
		description = "Parcel jitters and jumps while carried",
		parcelEffects = { jitter = true, jumpChance = 0.05 },
		brainrotEffects = { hyperIdle = true, bouncyMovement = true },
		rarityWeight = 20,
	},
	Parasitic = {
		name = "Parasitic",
		description = "Drains stamina/energy over time",
		parcelEffects = { drainRate = 2 },
		brainrotEffects = { creepyAura = true, parasiteParticles = true },
		rarityWeight = 8,
	},
	Slippery = {
		name = "Slippery",
		description = "Parcel slides around when dropped",
		parcelEffects = { friction = 0.1, slideForce = 10 },
		brainrotEffects = { slipperyWalk = true, iceTrail = true },
		rarityWeight = 15,
	},
	Magnetic = {
		name = "Magnetic",
		description = "Attracts hazards or metal objects",
		parcelEffects = { magnetRadius = 20, attractForce = 5 },
		brainrotEffects = { magneticField = true, metalParticles = true },
		rarityWeight = 12,
	},
	Chaotic = {
		name = "Chaotic",
		description = "Random unpredictable effects",
		parcelEffects = { chaotic = true, effectInterval = 5 },
		brainrotEffects = { glitchEffect = true, randomColors = true },
		rarityWeight = 5,
	},
}

TraitConfig.TraitCountChances = {
	{ count = 1, weight = 70 },
	{ count = 2, weight = 25 },
	{ count = 3, weight = 5 },
}

TraitConfig.TraitOrder = { "Screamer", "Heavy", "Explosive", "Hyperactive", "Parasitic", "Slippery", "Magnetic", "Chaotic" }

return TraitConfig
