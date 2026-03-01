local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local sharedFolder = ReplicatedStorage:WaitForChild("Shared")
local HazardConfig = require(sharedFolder:WaitForChild("Configs"):WaitForChild("HazardConfig"))
local HazardEvent = require(sharedFolder:WaitForChild("Events"):WaitForChild("HazardEvent"))

local FallingObjectsHazard = {}

local activeEffects = {}

local function createFallingObject(position, difficulty)
	local object = Instance.new("Part")
	object.Name = "FallingObject"
	object.Size = Vector3.new(2 + difficulty * 0.5, 2 + difficulty * 0.5, 2 + difficulty * 0.5)
	object.Position = position + Vector3.new(0, 50 + difficulty * 10, 0)
	object.BrickColor = BrickColor.new("Dark stone grey")
	object.Material = Enum.Material.Rock
	object.CanCollide = true
	object.Parent = workspace
	
	-- Warning shadow
	local shadow = Instance.new("Part")
	shadow.Name = "FallingShadow"
	shadow.Size = Vector3.new(object.Size.X * 2, 0.1, object.Size.Z * 2)
	shadow.Position = Vector3.new(position.X, position.Y + 0.1, position.Z)
	shadow.BrickColor = BrickColor.new("Really red")
	shadow.Material = Enum.Material.Neon
	shadow.Transparency = 0.5
	shadow.Anchored = true
	shadow.CanCollide = false
	shadow.Parent = workspace
	
	-- Animate shadow warning
	task.spawn(function()
		for i = 1, 10 do
			shadow.Transparency = 0.3 + (i % 2) * 0.4
			task.wait(0.1)
		end
		shadow:Destroy()
	end)
	
	Debris:AddItem(object, 5)
	Debris:AddItem(shadow, 2)
	
	return object
end

function FallingObjectsHazard.Start(player, difficulty, traits, gearStats)
	FallingObjectsHazard.Stop(player)
	
	local character = player.Character
	if not character then return end
	
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return end
	
	local settings = HazardConfig.GetHazardSettings("FallingObjects")
	local spawnRate = settings.baseSpawnRate - (settings.spawnRatePerDifficulty * difficulty)
	spawnRate = math.max(spawnRate, 0.5)
	
	local spawnLoop = task.spawn(function()
		while character and character.Parent do
			-- Spawn falling object near player
			local offset = Vector3.new(
				math.random(-15, 15),
				0,
				math.random(-15, 15)
			)
			local spawnPos = humanoidRootPart.Position + offset
			
			local fallingObject = createFallingObject(spawnPos, difficulty)
			
			-- Check for collision with player
			fallingObject.Touched:Connect(function(hit)
				local hitPlayer = game.Players:GetPlayerFromCharacter(hit.Parent)
				if hitPlayer == player then
					-- Check for explosive trait
					if traits and traits.Explosive then
						-- Create explosion
						local explosion = Instance.new("Explosion")
						explosion.Position = fallingObject.Position
						explosion.BlastRadius = 10
						explosion.BlastPressure = 5000
						explosion.Parent = workspace
						
						HazardEvent.FireClient(HazardEvent.EventNames.HazardEffect, player, "Explosion")
					end
					
					-- Check for screamer trait
					if traits and traits.Screamer then
						HazardEvent.FireClient(HazardEvent.EventNames.PlaySound, player, "Scream")
						HazardEvent.FireClient(HazardEvent.EventNames.CameraShake, player, 0.3, 0.5)
					end
					
					-- Apply damage/knockback (reduced by gear)
					local hazardResistance = gearStats and gearStats.hazardResistance or 0
					local knockback = (1 - hazardResistance) * 500
					
					local direction = (humanoidRootPart.Position - fallingObject.Position).Unit
					humanoidRootPart.AssemblyLinearVelocity = humanoidRootPart.AssemblyLinearVelocity + 
						direction * knockback
					
					fallingObject:Destroy()
				end
			end)
			
			task.wait(spawnRate)
		end
	end)
	
	activeEffects[player] = {
		loop = spawnLoop,
	}
end

function FallingObjectsHazard.Stop(player)
	local effect = activeEffects[player]
	if effect then
		if effect.loop then
			task.cancel(effect.loop)
		end
		activeEffects[player] = nil
	end
end

return FallingObjectsHazard
