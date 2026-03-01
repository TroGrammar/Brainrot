local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local sharedFolder = ReplicatedStorage:WaitForChild("Shared")
local HazardConfig = require(sharedFolder:WaitForChild("Configs"):WaitForChild("HazardConfig"))
local HazardEvent = require(sharedFolder:WaitForChild("Events"):WaitForChild("HazardEvent"))

local TornadoHazard = {}

local activeEffects = {}

local function createTornadoVisual(position)
	local tornado = Instance.new("Part")
	tornado.Name = "TornadoCore"
	tornado.Size = Vector3.new(10, 60, 10)
	tornado.Position = position + Vector3.new(0, 30, 0)
	tornado.Shape = Enum.PartType.Cylinder
	tornado.Orientation = Vector3.new(0, 0, 90)
	tornado.BrickColor = BrickColor.new("Medium stone grey")
	tornado.Material = Enum.Material.SmoothPlastic
	tornado.Transparency = 0.7
	tornado.Anchored = true
	tornado.CanCollide = false
	tornado.Parent = workspace
	
	-- Swirl particles
	local swirl = Instance.new("ParticleEmitter")
	swirl.Name = "TornadoSwirl"
	swirl.Texture = "rbxassetid://243660364"
	swirl.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(150, 150, 150)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 100, 100)),
	})
	swirl.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 2),
		NumberSequenceKeypoint.new(0.5, 4),
		NumberSequenceKeypoint.new(1, 1),
	})
	swirl.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(1, 1),
	})
	swirl.Lifetime = NumberRange.new(1, 2)
	swirl.Rate = 100
	swirl.Speed = NumberRange.new(10, 30)
	swirl.SpreadAngle = Vector2.new(360, 30)
	swirl.Rotation = NumberRange.new(0, 360)
	swirl.RotSpeed = NumberRange.new(-200, 200)
	swirl.Parent = tornado
	
	-- Debris particles
	local debris = Instance.new("ParticleEmitter")
	debris.Name = "TornadoDebris"
	debris.Texture = "rbxassetid://1084969218"
	debris.Color = ColorSequence.new(Color3.fromRGB(139, 90, 43))
	debris.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(0.5, 1),
		NumberSequenceKeypoint.new(1, 0.5),
	})
	debris.Transparency = NumberSequence.new(0.3)
	debris.Lifetime = NumberRange.new(2, 4)
	debris.Rate = 30
	debris.Speed = NumberRange.new(20, 50)
	debris.SpreadAngle = Vector2.new(360, 60)
	debris.Rotation = NumberRange.new(0, 360)
	debris.RotSpeed = NumberRange.new(-300, 300)
	debris.Parent = tornado
	
	return tornado
end

function TornadoHazard.Start(player, difficulty, traits, gearStats)
	TornadoHazard.Stop(player)
	
	local character = player.Character
	if not character then return end
	
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return end
	
	local settings = HazardConfig.GetHazardSettings("Tornado")
	local pullForce = settings.basePullForce + (settings.pullForcePerDifficulty * difficulty)
	
	-- Apply trait modifiers
	if traits and traits.Heavy then
		pullForce = pullForce * (1 - settings.heavyResistance)
	end
	
	-- Apply gear resistance
	local hazardResistance = gearStats and gearStats.hazardResistance or 0
	local heavyResistance = gearStats and gearStats.heavyResistance or 0
	pullForce = pullForce * (1 - hazardResistance)
	
	if traits and traits.Heavy then
		pullForce = pullForce * (1 - heavyResistance * 0.3)
	end
	
	-- Create tornado at random offset
	local tornadoOffset = Vector3.new(math.random(-20, 20), 0, math.random(-20, 20))
	local tornadoPosition = humanoidRootPart.Position + tornadoOffset
	tornadoPosition = Vector3.new(tornadoPosition.X, 0, tornadoPosition.Z)
	
	local tornadoVisual = createTornadoVisual(tornadoPosition)
	
	-- Pull loop
	local pullLoop = task.spawn(function()
		local time = 0
		while character and character.Parent do
			time = time + 0.05
			
			-- Move tornado slowly
			local newX = tornadoPosition.X + math.sin(time * 0.5) * 10
			local newZ = tornadoPosition.Z + math.cos(time * 0.3) * 10
			tornadoVisual.Position = Vector3.new(newX, 30, newZ)
			
			-- Calculate pull direction
			local tornadoCenter = Vector3.new(newX, humanoidRootPart.Position.Y, newZ)
			local direction = (tornadoCenter - humanoidRootPart.Position)
			local distance = direction.Magnitude
			
			if distance > 3 then
				direction = direction.Unit
				local forceMagnitude = pullForce * (1 - math.min(distance / 50, 1))
				
				-- Apply pull force
				humanoidRootPart.AssemblyLinearVelocity = humanoidRootPart.AssemblyLinearVelocity + 
					direction * forceMagnitude * 0.02
				
				-- Add rotation effect
				local rotationForce = direction:Cross(Vector3.new(0, 1, 0)) * settings.rotationSpeed
				humanoidRootPart.AssemblyLinearVelocity = humanoidRootPart.AssemblyLinearVelocity + 
					rotationForce * 0.1
			end
			
			-- Rotate tornado visual
			tornadoVisual.Orientation = tornadoVisual.Orientation + Vector3.new(0, 5, 0)
			
			task.wait(0.05)
		end
	end)
	
	HazardEvent.FireClient(HazardEvent.EventNames.PlaySound, player, "Tornado")
	
	activeEffects[player] = {
		tornado = tornadoVisual,
		loop = pullLoop,
	}
end

function TornadoHazard.Stop(player)
	local effect = activeEffects[player]
	if effect then
		if effect.loop then
			task.cancel(effect.loop)
		end
		if effect.tornado then
			effect.tornado:Destroy()
		end
		activeEffects[player] = nil
	end
end

return TornadoHazard
