local Debris = game:GetService("Debris")

local SoundManager = {}

function SoundManager.Play(effectName, origin, color)
	if typeof(origin) ~= "Instance" or not origin:IsA("BasePart") then
		return
	end

	local attachment = Instance.new("Attachment")
	attachment.Parent = origin

	local particles = Instance.new("ParticleEmitter")
	particles.Color = ColorSequence.new(color or Color3.new(1, 1, 1))
	particles.LightEmission = 1
	particles.Rate = 0
	particles.Speed = NumberRange.new(effectName == "BreakCrystal" and 8 or 4)
	particles.Lifetime = NumberRange.new(0.25, 0.5)
	particles.Size = NumberSequence.new(effectName == "BreakCrystal" and 0.7 or 0.35)
	particles.ZOffset = 1
	particles.Parent = attachment
	particles:Emit(effectName == "BreakCrystal" and 24 or 8)

	Debris:AddItem(attachment, 1)
end

return SoundManager
