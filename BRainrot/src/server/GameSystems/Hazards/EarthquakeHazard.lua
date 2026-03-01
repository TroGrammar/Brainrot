local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local sharedFolder = ReplicatedStorage:WaitForChild("Shared")
local HazardConfig = require(sharedFolder:WaitForChild("Configs"):WaitForChild("HazardConfig"))
local HazardEvent = require(sharedFolder:WaitForChild("Events"):WaitForChild("HazardEvent"))

local EarthquakeHazard = {}

local activeEffects = {}

local function createGroundCrack(position)
	local crack = Instance.new("Part")
	crack.Name = "GroundCrack"
	crack.Size = Vector3.new(math.random(5, 15), 0.5, math.random(1, 3))
	crack.Position = position + Vector3.new(0, 0.1, 0)
	crack.BrickColor = BrickColor.new("Really black")
	crack.Material = Enum.Material.Slate
	crack.Anchored = true
	crack.CanCollide = false
	crack.Orientation = Vector3.new(0, math.random(0, 360), 0)
	crack.Parent = workspace
	
	Debris:AddItem(crack, 3)
	
	return crack
end

local function createDustCloud(position)
	local dustPart = Instance.new("Part")
	dustPart.Name = "DustCloud"
	dustPart.Size = Vector3.new(1, 1, 1)
	dustPart.Position = position
	dustPart.Transparency = 1
	dustPart.Anchored = true
	dustPart.CanCollide = false
	dustPart.Parent = workspace
	
	local dust = Instance.new("ParticleEmitter")
	dust.Name = "EarthquakeDust"
	dust.Texture = "rbxassetid://243660364"
	dust.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(139, 119, 101)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 80, 60)),
	})
	dust.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 2),
		NumberSequenceKeypoint.new(0.5, 5),
		NumberSequenceKeypoint.new(1, 8),
	})
	dust.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.3),
		NumberSequenceKeypoint.new(0.5, 0.6),
		NumberSequenceKeypoint.new(1, 1),
	})
	dust.Lifetime = NumberRange.new(1, 2)
	dust.Rate = 50
	dust.Speed = NumberRange.new(5, 15)
	dust.SpreadAngle = Vector2.new(180, 180)
	dust.Parent = dustPart
	
	Debris:AddItem(dustPart, 3)
	
	return dustPart
end

function EarthquakeHazard.Start(player, difficulty, traits, gearStats)
	EarthquakeHazard.Stop(player)
	
	local character = player.Character
	if not character then return end
	
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return end
	
	local settings = HazardConfig.GetHazardSettings("Earthquake")
	local magnitude = settings.baseMagnitude + (settings.magnitudePerDifficulty * difficulty)
	local knockbackInterval = settings.knockbackInterval
	
	-- Apply gear resistance
	local hazardResistance = gearStats and gearStats.hazardResistance or 0
	magnitude = magnitude * (1 - hazardResistance * 0.5)
	
	-- Start camera shake
	HazardEvent.FireClient(HazardEvent.EventNames.CameraShake, player, settings.shakeIntensity * difficulty, 0)
	
	-- Knockback and effects loop
	local effectLoop = task.spawn(function()
		local time = 0
		while character and character.Parent do
			time = time + 0.1
			
			-- Continuous small rumble
			local rumbleOffset = Vector3.new(
				math.random() * 2 - 1,
				0,
				math.random() * 2 - 1
			) * magnitude * 0.1
			
			humanoidRootPart.AssemblyLinearVelocity = humanoidRootPart.AssemblyLinearVelocity + rumbleOffset
			
			-- Periodic strong knockback
			if time >= knockbackInterval then
				time = 0
				
				local knockbackForce = Vector3.new(
					math.random() * 2 - 1,
					0.5,
					math.random() * 2 - 1
				).Unit * magnitude * 100
				
				-- Heavy parcel increases knockback
				if traits and traits.Heavy then
					knockbackForce = knockbackForce * settings.heavyKnockbackMultiplier
					
					-- Heavy resistance reduces this
					local heavyResistance = gearStats and gearStats.heavyResistance or 0
					knockbackForce = knockbackForce * (1 - heavyResistance * 0.5)
				end
				
				humanoidRootPart.AssemblyLinearVelocity = humanoidRootPart.AssemblyLinearVelocity + knockbackForce
				
				-- Create visual effects
				createGroundCrack(humanoidRootPart.Position - Vector3.new(0, 3, 0))
				createDustCloud(humanoidRootPart.Position - Vector3.new(0, 2, 0))
				
				-- Enhanced camera shake
				HazardEvent.FireClient(HazardEvent.EventNames.CameraShake, player, magnitude * 0.3, 0.5)
				HazardEvent.FireClient(HazardEvent.EventNames.PlaySound, player, "Earthquake")
			end
			
			task.wait(0.1)
		end
	end)
	
	activeEffects[player] = {
		loop = effectLoop,
	}
end

function EarthquakeHazard.Stop(player)
	local effect = activeEffects[player]
	if effect then
		if effect.loop then
			task.cancel(effect.loop)
		end
		activeEffects[player] = nil
	end
	
	-- Stop camera shake
	HazardEvent.FireClient(HazardEvent.EventNames.CameraShake, player, 0, 0)
end

return EarthquakeHazard
