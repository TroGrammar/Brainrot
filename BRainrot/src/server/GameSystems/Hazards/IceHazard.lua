local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local sharedFolder = ReplicatedStorage:WaitForChild("Shared")
local HazardConfig = require(sharedFolder:WaitForChild("Configs"):WaitForChild("HazardConfig"))
local HazardEvent = require(sharedFolder:WaitForChild("Events"):WaitForChild("HazardEvent"))

local IceHazard = {}

local activeIceEffects = {}

function IceHazard.Start(player, difficulty, traits, gearStats)
	IceHazard.Stop(player)
	
	local character = player.Character
	if not character then return end
	
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoidRootPart or not humanoid then return end
	
	local settings = HazardConfig.GetHazardSettings("Ice")
	local slideForce = settings.slideForce * difficulty
	
	-- Apply trait modifiers
	if traits and traits.Hyperactive then
		slideForce = slideForce * settings.hyperactiveMultiplier
	end
	if traits and traits.Heavy then
		slideForce = slideForce * 0.8
	end
	
	-- Apply gear resistance
	local hazardResistance = gearStats and gearStats.hazardResistance or 0
	slideForce = slideForce * (1 - hazardResistance)
	
	-- Create ice particles on ground
	local iceParticles = Instance.new("ParticleEmitter")
	iceParticles.Name = "IceParticles"
	iceParticles.Texture = "rbxassetid://241685484"
	iceParticles.Color = ColorSequence.new(Color3.fromRGB(200, 240, 255))
	iceParticles.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(1, 0),
	})
	iceParticles.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.3),
		NumberSequenceKeypoint.new(1, 1),
	})
	iceParticles.Lifetime = NumberRange.new(0.3, 0.6)
	iceParticles.Rate = 30
	iceParticles.Speed = NumberRange.new(0, 2)
	iceParticles.SpreadAngle = Vector2.new(180, 180)
	iceParticles.EmissionDirection = Enum.NormalId.Bottom
	iceParticles.Parent = humanoidRootPart
	
	-- Sparkle effect
	local sparkles = Instance.new("ParticleEmitter")
	sparkles.Name = "IceSparkles"
	sparkles.Texture = "rbxassetid://243098098"
	sparkles.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
	sparkles.Size = NumberSequence.new(0.3)
	sparkles.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.5, 0.5),
		NumberSequenceKeypoint.new(1, 1),
	})
	sparkles.Lifetime = NumberRange.new(0.5, 1)
	sparkles.Rate = 15
	sparkles.Speed = NumberRange.new(1, 3)
	sparkles.LightEmission = 0.5
	sparkles.Parent = humanoidRootPart
	
	-- Apply sliding force based on movement
	local lastVelocity = Vector3.zero
	local slideLoop = task.spawn(function()
		while character and character.Parent do
			local velocity = humanoidRootPart.AssemblyLinearVelocity
			local horizontalVelocity = Vector3.new(velocity.X, 0, velocity.Z)
			
			if horizontalVelocity.Magnitude > 1 then
				-- Add sliding momentum
				local slideDirection = horizontalVelocity.Unit
				humanoidRootPart.AssemblyLinearVelocity = humanoidRootPart.AssemblyLinearVelocity + 
					slideDirection * slideForce * 0.01
				lastVelocity = horizontalVelocity
			elseif lastVelocity.Magnitude > 0.1 then
				-- Continue sliding when stopped moving
				humanoidRootPart.AssemblyLinearVelocity = humanoidRootPart.AssemblyLinearVelocity + 
					lastVelocity.Unit * slideForce * 0.005
				lastVelocity = lastVelocity * 0.95
			end
			
			task.wait(0.05)
		end
	end)
	
	-- Play ice sound
	HazardEvent.FireClient(HazardEvent.EventNames.PlaySound, player, "Ice")
	
	activeIceEffects[player] = {
		particles = iceParticles,
		sparkles = sparkles,
		loop = slideLoop,
	}
end

function IceHazard.Stop(player)
	local effect = activeIceEffects[player]
	if effect then
		if effect.loop then
			task.cancel(effect.loop)
		end
		if effect.particles then
			effect.particles:Destroy()
		end
		if effect.sparkles then
			effect.sparkles:Destroy()
		end
		activeIceEffects[player] = nil
	end
end

return IceHazard
