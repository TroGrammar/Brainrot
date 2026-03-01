local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local sharedFolder = ReplicatedStorage:WaitForChild("Shared")
local HazardConfig = require(sharedFolder:WaitForChild("Configs"):WaitForChild("HazardConfig"))
local HazardEvent = require(sharedFolder:WaitForChild("Events"):WaitForChild("HazardEvent"))

local ExplosiveBarrelsHazard = {}

local activeEffects = {}

local function createExplosiveBarrel(position, direction, difficulty)
	local barrel = Instance.new("Part")
	barrel.Name = "ExplosiveBarrel"
	barrel.Size = Vector3.new(3, 4, 3)
	barrel.Shape = Enum.PartType.Cylinder
	barrel.Position = position
	barrel.BrickColor = BrickColor.new("Bright red")
	barrel.Material = Enum.Material.Metal
	barrel.CanCollide = true
	barrel.Parent = workspace
	
	-- Barrel markings
	local decal = Instance.new("Decal")
	decal.Texture = "rbxassetid://129733226"
	decal.Face = Enum.NormalId.Front
	decal.Parent = barrel
	
	-- Fire particles
	local fire = Instance.new("ParticleEmitter")
	fire.Name = "BarrelFire"
	fire.Texture = "rbxassetid://243660364"
	fire.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 200, 50)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 100, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 50, 0)),
	})
	fire.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(0.5, 1.5),
		NumberSequenceKeypoint.new(1, 0),
	})
	fire.Transparency = NumberSequence.new(0.3)
	fire.Lifetime = NumberRange.new(0.3, 0.6)
	fire.Rate = 30
	fire.Speed = NumberRange.new(2, 5)
	fire.SpreadAngle = Vector2.new(20, 20)
	fire.EmissionDirection = Enum.NormalId.Top
	fire.Parent = barrel
	
	-- Smoke particles
	local smoke = Instance.new("ParticleEmitter")
	smoke.Name = "BarrelSmoke"
	smoke.Texture = "rbxassetid://243660364"
	smoke.Color = ColorSequence.new(Color3.fromRGB(50, 50, 50))
	smoke.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(1, 3),
	})
	smoke.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(1, 1),
	})
	smoke.Lifetime = NumberRange.new(1, 2)
	smoke.Rate = 10
	smoke.Speed = NumberRange.new(3, 8)
	smoke.Parent = barrel
	
	-- Roll the barrel
	barrel.AssemblyLinearVelocity = direction * (15 + difficulty * 3)
	barrel.AssemblyAngularVelocity = Vector3.new(5, 0, 0)
	
	Debris:AddItem(barrel, 8)
	
	return barrel
end

local function createExplosion(position, radius, player, traits, gearStats)
	local explosion = Instance.new("Explosion")
	explosion.Position = position
	explosion.BlastRadius = radius
	explosion.BlastPressure = 0
	explosion.Parent = workspace
	
	-- Visual explosion effect
	local explosionPart = Instance.new("Part")
	explosionPart.Name = "ExplosionVisual"
	explosionPart.Shape = Enum.PartType.Ball
	explosionPart.Size = Vector3.new(1, 1, 1)
	explosionPart.Position = position
	explosionPart.BrickColor = BrickColor.new("Bright orange")
	explosionPart.Material = Enum.Material.Neon
	explosionPart.Anchored = true
	explosionPart.CanCollide = false
	explosionPart.Parent = workspace
	
	-- Expand explosion
	local tween = TweenService:Create(explosionPart, TweenInfo.new(0.3), {
		Size = Vector3.new(radius * 2, radius * 2, radius * 2),
		Transparency = 1,
	})
	tween:Play()
	tween.Completed:Connect(function()
		explosionPart:Destroy()
	end)
	
	-- Apply knockback to player
	if player and player.Character then
		local hrp = player.Character:FindFirstChild("HumanoidRootPart")
		if hrp then
			local distance = (hrp.Position - position).Magnitude
			if distance < radius then
				local hazardResistance = gearStats and gearStats.hazardResistance or 0
				local settings = HazardConfig.GetHazardSettings("ExplosiveBarrels")
				local knockback = settings.knockbackForce * (1 - distance / radius) * (1 - hazardResistance)
				
				local direction = (hrp.Position - position).Unit
				hrp.AssemblyLinearVelocity = hrp.AssemblyLinearVelocity + direction * knockback
				
				HazardEvent.FireClient(HazardEvent.EventNames.HazardEffect, player, "Explosion")
				HazardEvent.FireClient(HazardEvent.EventNames.CameraShake, player, 0.5, 0.8)
			end
		end
	end
	
	return explosion
end

function ExplosiveBarrelsHazard.Start(player, difficulty, traits, gearStats)
	ExplosiveBarrelsHazard.Stop(player)
	
	local character = player.Character
	if not character then return end
	
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return end
	
	local settings = HazardConfig.GetHazardSettings("ExplosiveBarrels")
	local spawnRate = settings.baseSpawnRate - (settings.spawnRatePerDifficulty * difficulty)
	spawnRate = math.max(spawnRate, 1)
	
	local spawnLoop = task.spawn(function()
		while character and character.Parent do
			-- Spawn barrel from random direction
			local angle = math.random() * math.pi * 2
			local distance = 30
			local offset = Vector3.new(math.cos(angle) * distance, 2, math.sin(angle) * distance)
			local spawnPos = humanoidRootPart.Position + offset
			
			local direction = (humanoidRootPart.Position - spawnPos).Unit
			local barrel = createExplosiveBarrel(spawnPos, direction, difficulty)
			
			local hasExploded = false
			barrel.Touched:Connect(function(hit)
				if hasExploded then return end
				
				local hitPlayer = game.Players:GetPlayerFromCharacter(hit.Parent)
				if hitPlayer == player then
					hasExploded = true
					
					-- Chain reaction for explosive parcels
					if traits and traits.Explosive then
						createExplosion(barrel.Position, settings.explosionRadius * 1.5, player, traits, gearStats)
						task.wait(settings.chainReactDelay)
						createExplosion(humanoidRootPart.Position, settings.explosionRadius, player, traits, gearStats)
					else
						createExplosion(barrel.Position, settings.explosionRadius, player, traits, gearStats)
					end
					
					barrel:Destroy()
				end
			end)
			
			task.wait(spawnRate)
		end
	end)
	
	activeEffects[player] = {
		loop = spawnLoop,
	}
end

function ExplosiveBarrelsHazard.Stop(player)
	local effect = activeEffects[player]
	if effect then
		if effect.loop then
			task.cancel(effect.loop)
		end
		activeEffects[player] = nil
	end
end

return ExplosiveBarrelsHazard
