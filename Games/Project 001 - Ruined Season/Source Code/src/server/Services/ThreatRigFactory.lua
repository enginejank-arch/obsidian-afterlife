--!strict
-- RUINED_SEASON | ThreatRigFactory
-- Procedural R6 greybox rigs for Warden, Bellman and Breaker.
-- These are functional blockout rigs only; replace with approved production
-- meshes, animation rigs, collision tuning and art before RuntimeReady.

local ThreatRigFactory = {}

local RIGS = {
	Warden = {
		Body = Color3.fromRGB(83, 105, 88), Accent = Color3.fromRGB(145, 55, 62),
		Torso = Vector3.new(2.1, 2.7, 1.15), Head = Vector3.new(1.25, 1.2, 1.15),
		Arm = Vector3.new(0.85, 2.5, 0.85), Leg = Vector3.new(0.9, 2.7, 0.9),
		Details = "Antler",
	},
	Bellman = {
		Body = Color3.fromRGB(66, 54, 77), Accent = Color3.fromRGB(190, 151, 93),
		Torso = Vector3.new(2.4, 2.6, 1.2), Head = Vector3.new(1.3, 1.35, 1.2),
		Arm = Vector3.new(0.75, 2.9, 0.75), Leg = Vector3.new(0.9, 2.5, 0.9),
		Details = "Bell",
	},
	Breaker = {
		Body = Color3.fromRGB(91, 91, 94), Accent = Color3.fromRGB(196, 91, 48),
		Torso = Vector3.new(3.2, 3.0, 1.8), Head = Vector3.new(1.5, 1.35, 1.4),
		Arm = Vector3.new(1.25, 2.8, 1.2), Leg = Vector3.new(1.25, 2.6, 1.2),
		Details = "Plate",
	},
}

local function part(model: Model, name: string, size: Vector3, offset: CFrame, color: Color3, material: Enum.Material): Part
	local result = Instance.new("Part")
	result.Name = name
	result.Size = size
	result.CFrame = offset
	result.Color = color
	result.Material = material
	result.Anchored = false
	result.TopSurface = Enum.SurfaceType.Smooth
	result.BottomSurface = Enum.SurfaceType.Smooth
	result.Parent = model
	return result
end

local function joint(parent: Instance, name: string, part0: BasePart, part1: BasePart, c0: CFrame, c1: CFrame)
	local motor = Instance.new("Motor6D")
	motor.Name = name
	motor.Part0 = part0
	motor.Part1 = part1
	motor.C0 = c0
	motor.C1 = c1
	motor.Parent = parent
	return motor
end

local function weld(parent: Instance, part0: BasePart, part1: BasePart)
	local constraint = Instance.new("WeldConstraint")
	constraint.Part0 = part0
	constraint.Part1 = part1
	constraint.Parent = parent
end

local function buildRig(name: string, spec: any): Model
	local model = Instance.new("Model")
	model.Name = name
	model:SetAttribute("RigStatus", "Greybox")
	model:SetAttribute("ProductionArtApproved", false)
	model:SetAttribute("ThreatRole", name)

	local root = part(model, "HumanoidRootPart", Vector3.new(2, 2, 1), CFrame.new(0, 4, 0), spec.Body, Enum.Material.SmoothPlastic)
	root.Transparency = 1
	root.CanCollide = false
	local torso = part(model, "Torso", spec.Torso, CFrame.new(0, 4, 0), spec.Body, Enum.Material.Slate)
	local head = part(model, "Head", spec.Head, CFrame.new(0, 4 + spec.Torso.Y / 2 + spec.Head.Y / 2, 0), spec.Body, Enum.Material.Slate)
	local leftArm = part(model, "Left Arm", spec.Arm, CFrame.new(-spec.Torso.X / 2 - spec.Arm.X / 2, 4, 0), spec.Body, Enum.Material.Slate)
	local rightArm = part(model, "Right Arm", spec.Arm, CFrame.new(spec.Torso.X / 2 + spec.Arm.X / 2, 4, 0), spec.Body, Enum.Material.Slate)
	local leftLeg = part(model, "Left Leg", spec.Leg, CFrame.new(-0.5, 4 - spec.Torso.Y / 2 - spec.Leg.Y / 2, 0), spec.Body, Enum.Material.Slate)
	local rightLeg = part(model, "Right Leg", spec.Leg, CFrame.new(0.5, 4 - spec.Torso.Y / 2 - spec.Leg.Y / 2, 0), spec.Body, Enum.Material.Slate)

	joint(root, "RootJoint", root, torso, CFrame.new(), CFrame.new())
	joint(torso, "Neck", torso, head, CFrame.new(0, spec.Torso.Y / 2, 0), CFrame.new(0, -spec.Head.Y / 2, 0))
	joint(torso, "Left Shoulder", torso, leftArm, CFrame.new(-spec.Torso.X / 2, spec.Torso.Y / 2 - 0.2, 0), CFrame.new(spec.Arm.X / 2, spec.Arm.Y / 2 - 0.2, 0))
	joint(torso, "Right Shoulder", torso, rightArm, CFrame.new(spec.Torso.X / 2, spec.Torso.Y / 2 - 0.2, 0), CFrame.new(-spec.Arm.X / 2, spec.Arm.Y / 2 - 0.2, 0))
	joint(torso, "Left Hip", torso, leftLeg, CFrame.new(-0.5, -spec.Torso.Y / 2, 0), CFrame.new(0, spec.Leg.Y / 2, 0))
	joint(torso, "Right Hip", torso, rightLeg, CFrame.new(0.5, -spec.Torso.Y / 2, 0), CFrame.new(0, spec.Leg.Y / 2, 0))

	if spec.Details == "Antler" then
		for side = -1, 1, 2 do
			local tine = part(model, "Antler_" .. tostring(side), Vector3.new(0.25, 2.2, 0.25), head.CFrame * CFrame.new(side * 0.48, 0.9, 0), spec.Accent, Enum.Material.Wood)
			weld(tine, head, tine)
		end
		local chestMark = part(model, "CrimsonChestMark", Vector3.new(0.3, 1.2, 0.08), torso.CFrame * CFrame.new(0, 0, -spec.Torso.Z / 2), spec.Accent, Enum.Material.Neon)
		weld(chestMark, torso, chestMark)
	elseif spec.Details == "Bell" then
		local bell = part(model, "ResonanceBell", Vector3.new(1.1, 1.3, 1.1), torso.CFrame * CFrame.new(0, 0.2, -spec.Torso.Z / 2 - 0.35), spec.Accent, Enum.Material.Metal)
		bell.Shape = Enum.PartType.Ball
		weld(bell, torso, bell)
		local mask = part(model, "BellmanMask", Vector3.new(1.35, 0.35, 0.18), head.CFrame * CFrame.new(0, 0, -spec.Head.Z / 2), spec.Accent, Enum.Material.Metal)
		weld(mask, head, mask)
	else
		for side = -1, 1, 2 do
			local plate = part(model, "ShoulderPlate_" .. tostring(side), Vector3.new(1.7, 0.8, 1.5), torso.CFrame * CFrame.new(side * (spec.Torso.X / 2 + 0.2), 0.85, 0), spec.Accent, Enum.Material.Metal)
			weld(plate, torso, plate)
		end
	end

	local humanoid = Instance.new("Humanoid")
	humanoid.RigType = Enum.HumanoidRigType.R6
	humanoid.RequiresNeck = true
	humanoid.Parent = model
	model.PrimaryPart = root
	return model
end

function ThreatRigFactory.EnsureTemplates(serverStorage: Instance, folderName: string?): (boolean, string?)
	if typeof(serverStorage) ~= "Instance" then return false, "InvalidServerStorage" end
	local safeFolderName = if typeof(folderName) == "string" and #folderName > 0 and #folderName <= 64 then folderName else "RuinedSeasonThreats"
	local folder = serverStorage:FindFirstChild(safeFolderName)
	if folder == nil then
		folder = Instance.new("Folder")
		folder.Name = safeFolderName
		folder.Parent = serverStorage
	end
	if not folder:IsA("Folder") then return false, "InvalidThreatRigFolder" end
	for name, spec in pairs(RIGS) do
		if folder:FindFirstChild(name) == nil then
			buildRig(name, spec).Parent = folder
		end
	end
	return true, nil
end

return table.freeze(ThreatRigFactory)
