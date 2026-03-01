local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local sharedFolder = ReplicatedStorage:WaitForChild("Shared")
local HazardConfig = require(sharedFolder:WaitForChild("Configs"):WaitForChild("HazardConfig"))

local WindHazard = {}

local activeWindEffects = {}

function WindHazard.Start(player, difficulty, traits, gearStats)
	WindHazard.Stop(player)
	
	local character = player.Character
	if not character then return end
	
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return end
	
	local settings = HazardConfig.GetHazardSettings("Wind")
	local baseForce = settings.baseForce + (settings.forcePerDifficulty * difficulty)
	
	-- Apply trait modifiers
	if traits and traits.Heavy then
		baseForce = baseForce * settings.heavyMultiplier
	end
	if traits and traits.Hyperactive then
		baseForce = baseForce * 1.2
	end
	
	-- Apply gear resistance
	local hazardResistance = gearStats and gearStats.hazardResistance or 0
	baseForce = baseForce * (1 - hazardResistance)
	
	-- Create wind attachment and force
	local attachment = Instance.new("Attachment")
	attachment.Name = "WindAttachment"
	attachment.Parent = humanoidRootPart
	
	local vectorForce = Instance.new("VectorForce")
	vectorForce.Name = "WindForce"
	vectorForce.Attachment0 = attachment
	vectorForce.Force = Vector3.new(baseForce, 0, 0)
	vectorForce.RelativeTo = Enum.ActuatorRelativeTo.World
	vectorForce.Parent = humanoidRootPart
	
	-- Create wind particles
	local windParticles = Instance.new("ParticleEmitter")
	windParticles.Name = "WindParticles"
	windParticles.Texture = "rbxassetid://243660364"
	windParticles.Color = ColorSequence.new(Color3.fromRGB(200, 220, 255))
	windParticles.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.5, 2),
		NumberSequenceKeypoint.new(1, 0),
	})
	windParticles.Transparency = NumberSequence.new(0.5)
	windParticles.Lifetime = NumberRange.new(0.5, 1)
	windParticles.Rate = 50 * difficulty
	windParticles.Speed = NumberRange.new(20, 40)
	windParticles.SpreadAngle = Vector2.new(10, 10)
	windParticles.Rotation = NumberRange.new(0, 360)
	windParticles.RotSpeed = NumberRange.new(-100, 100)
	windParticles.Parent = humanoidRootPart
	
	-- Oscillate wind direction
	local windLoop = task.spawn(function()
		local time = 0
		while character and character.Parent do
			time = time + settings.interval
			local angle = math.sin(time) * 0.5
			local direction = Vector3.new(
				math.cos(angle) * baseForce,
				0,
				math.sin(angle) * baseForce * 0.3
			)
			vectorForce.Force = direction
			windParticles.EmissionDirection = Enum.NormalId.Left
			task.wait(settings.interval)
		end
	end)
	
	activeWindEffects[player] = {
		attachment = attachment,
		vectorForce = vectorForce,
		particles = windParticles,
		loop = windLoop,
	}
end

function WindHazard.Stop(player)
	local effect = activeWindEffects[player]
	if effect then
		if effect.loop then
			task.cancel(effect.loop)
		end
		if effect.attachment then
			effect.attachment:Destroy()
		end
		if effect.vectorForce then
			effect.vectorForce:Destroy()
		end
		if effect.particles then
			effect.particles:Destroy()
		end
		activeWindEffects[player] = nil
	end
end

return WindHazard
