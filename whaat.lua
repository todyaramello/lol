local Settings = ...
	or { Collisions = false, Simulate_Physics_On_LocalPlayer_Only = false, ForceAllRigs = false, Only_Others = false }

local BBConnections = {}
local function trackConn(conn)
	if conn then
		table.insert(BBConnections, conn)
	end
	return conn
end

warn("[BB] build 2026-12-30-v53 naked-only-mode")
-- ForceAllRigs is basically forcing the changes on all humanoids that it finds

--[[
	Originally Created by:
	'With love and lust from "V" / Ukiyo'

	Re-written & Optimized by:
	Deuces
]]

local function Load(Source, DebugName, ...)
	return loadstring(game:HttpGet(Source, true), DebugName)(...)
end

local SpringClass = Load(
	"https://raw.githubusercontent.com/Quenty/NevermoreEngine/version2/Modules/Shared/Physics/Spring.lua",
	"Spring"
)
local FemaleRig = Load(
	"https://raw.githubusercontent.com/todyaramello/lol/refs/heads/main/FemaleRig.luau",
	"FemaleRig",
	Settings.Collisions
)
local finder, globalcontainer =
	Load("https://raw.githubusercontent.com/gmh5225/SomeHub-/refs/heads/main/UniversalMethodFinder.luau", "UniversalMethodFinder")

finder({
	protgui = '(...):find("protect") and (...):find("gui") and not (...):find("un")',
})

local function RandomString()
	local randomarray = {}
	for i = 1, math.random(10, 20) do
		randomarray[i] = string.char(math.random(32, 126))
	end
	return table.concat(randomarray)
end
local function Protect(instance)
	instance.Name = RandomString()
	for _, desc in ipairs(instance:GetDescendants()) do -- not sure if its worth to protgui (it also works on instances not just guis)  every descendant as in documentation it says it protects "instance and all it's children" not descendants however, but I would assume it does. You could always add it below for extra security and execution-lag :) (Deuces)
		desc.Name = RandomString()
	end

	if globalcontainer.protgui and not (is_sirhurt_closure or (syn and DrawingImmediate)) then --sirhurt is retarded
		globalcontainer.protgui(instance)
	end
end

local function isPoseJoint(d)
	return d:IsA("Motor6D") or d:IsA("Motor") or d:IsA("Weld") or d:IsA("Snap") or d:IsA("ManualWeld")
end

local function Weld(p0, p1)
	local weld = Instance.new("Weld")

	weld.Part0 = p0
	weld.Part1 = p1
	weld.Parent = p0
	return weld
end

local function DressUp(Model, NewModel)
	local Shirt, Pants = Model:FindFirstChildOfClass("Shirt"), Model:FindFirstChildOfClass("Pants")
	Shirt = Shirt and Shirt.ShirtTemplate
	Pants = Pants and Pants.PantsTemplate

	for _, desc in ipairs(NewModel:GetDescendants()) do
		if desc:IsA("Decal") then
			local kind = nil
			if desc.Name == "Shirt" then
				kind = "Shirt"
			elseif desc.Name == "Pants" then
				kind = "Pants"
			end
			if kind then
				desc:SetAttribute("BB_Cloth", kind)
				desc:SetAttribute("BB_Template", (kind == "Shirt" and Shirt or Pants) or "")
			end
			desc.Texture = (kind == "Shirt" and Shirt or kind == "Pants" and Pants or "")
		end
	end
end

local function getBodyProfile(Model)
	local players = game:GetService("Players")
	local player = players:GetPlayerFromCharacter(Model)
	local id = player and player.UserId or 0
	local function hash(n)
		local x = (id * 1103515245 + n * 12345 + 7919) % 2147483647
		x = (x * 1103515245 + 12345) % 2147483647
		x = (x % 100000) / 100000
		return x
	end
	local isFemale = hash(1) > 0.45
	if isFemale then
		return { Female = true, Ass = 0.88 + hash(2) * 0.48, Breast = 0.72 + hash(3) * 0.5, NipRoll = hash(4), NipSide = hash(5) }
	end
	return { Female = false, Ass = 0.72 + hash(2) * 0.16, Breast = 0.28 + hash(3) * 0.16, NipRoll = hash(4), NipSide = hash(5) }
end

local function ApplyBodyProfile(NewParts, Profile)
	local torso = NewParts.Torso
	if not torso then
		return
	end
	local ass = Profile.Ass or 1
	local breast = Profile.Breast or 1
	for _, desc in ipairs(torso:GetDescendants()) do
		if desc:IsA("BasePart") then
			if desc.Name == "BRSTVisual" then
				desc.Size = Vector3.new(desc.Size.X * (0.85 + 0.15 * breast), desc.Size.Y * (0.6 + 0.4 * breast), desc.Size.Z * (0.55 + 0.45 * breast))
			elseif desc.Name == "LeftCHK" or desc.Name == "RightCHK" then
				desc.Size = Vector3.new(desc.Size.X * (0.7 + 0.3 * ass), desc.Size.Y * (0.65 + 0.35 * ass), desc.Size.Z * ass)
			end
		end
	end
end

local NippleRigs = {}

local function setRigShirtState(parts, hasShirt)
	if parts.BRSTVisual then
		parts.BRSTVisual.Transparency = hasShirt and 1 or 0
	end
	if parts.NipParts then
		for _, nip in ipairs(parts.NipParts) do
			nip.Transparency = hasShirt and 1 or 0
		end
	end
end

local function ApplyRig(Model, R6)
	local Parts = {}
	if R6 then
		Parts.Torso = "Torso"
		Parts.RightLeg = "Right Leg"
		Parts.LeftLeg = "Left Leg"
	else
		Parts.Torso = "UpperTorso"
		Parts.RightLeg = "RightUpperLeg"
		Parts.LeftLeg = "LeftUpperLeg"
	end
	Parts.Torso = Model:WaitForChild(Parts.Torso, math.huge)
	Parts.RightLeg = Model:WaitForChild(Parts.RightLeg, math.huge)
	Parts.LeftLeg = Model:WaitForChild(Parts.LeftLeg, math.huge)
	local NewModel = FemaleRig:Clone()
	local NewParts = {
		Torso = NewModel.T.Torso,
		RightLeg = NewModel.R["Right Leg"],
		LeftLeg = NewModel.L["Left Leg"],
	}

	NewParts.Torso.Color = Parts.Torso.Color
	NewParts.Torso.Part.BRSTVisual.Color = Parts.Torso.Color

	NewParts.Torso.Model.RightCHK.Color = Parts.RightLeg.Color

	NewParts.Torso.Model.LeftCHK.Color = Parts.LeftLeg.Color
	if R6 then
		NewParts.RightLeg.Color = Parts.RightLeg.Color
		NewParts.LeftLeg.Color = Parts.LeftLeg.Color
	else
		NewParts.RightLeg = nil
		NewParts.LeftLeg = nil
	end
	DressUp(Model, NewModel)
	local profile = { Breast = 1, Ass = 1 }
	pcall(function()
		profile = getBodyProfile(Model)
		ApplyBodyProfile(NewParts, profile)
	end)
	-- added stuff. (Ukiyo)
	trackConn(Model.ChildAdded:Connect(function(child)
		if Settings.NakedEveryone ~= false and (child:IsA("Shirt") or child:IsA("Pants")) then
			task.defer(function()
				if child and child.Parent then
					child:Destroy()
				end
				if NewParts then
					setRigShirtState(NewParts, false)
				end
			end)
			return
		end
		if child:IsA("Clothing") and NewModel.Parent then
			DressUp(Model, NewModel)
		end
		if child:IsA("Shirt") then
			setRigShirtState(NewParts, true)
		end
	end))

	for name, part in next, NewParts do
		Weld(part, Parts[name])
		Parts[name].Transparency = 1
	end
	NewParts.BJJ = NewParts.Torso.BUJ.BJJ
	NewParts.BJ = NewParts.Torso.BTJ.BJ
	pcall(function()
		NewParts.LeftCHK = NewParts.Torso.Model.LeftCHK
		NewParts.RightCHK = NewParts.Torso.Model.RightCHK
		NewParts.BRSTVisual = NewParts.Torso:FindFirstChild("BRSTVisual", true)
	end)
	pcall(function()
		local brst = NewParts.BRSTVisual
		if brst then
			local base = NewParts.Torso.Color
			local brightness = (base.R + base.G + base.B) / 3
			local nipColor
			if brightness < 0.45 then
				nipColor = base:Lerp(Color3.fromRGB(35, 18, 12), 0.55)
			else
				nipColor = base:Lerp(Color3.fromRGB(215, 105, 120), 0.55)
			end
			local sides = { -1, 1 }
			local nipList = {}
			local breastScale = profile.Breast or 1
			for _, side in ipairs(sides) do
				local nip = Instance.new("Part")
				nip.Name = side == 1 and "NipR" or "NipL"
				nip.Shape = Enum.PartType.Ball
				local s = 0.09 + 0.05 * breastScale
				nip.Size = Vector3.new(s, s, s * 0.75)
				nip.Color = nipColor
				nip.Material = Enum.Material.SmoothPlastic
				nip.Anchored = true
				nip.CanCollide = false
				nip.CanTouch = false
				nip.CanQuery = false
				nip.Massless = true
				local off = CFrame.new(side * brst.Size.X * 0.21, brst.Size.Y * 0.02, brst.Size.Z * 0.5 + 0.02 + 0.015 * breastScale)
				nip.Parent = brst
				nip.CFrame = brst.CFrame * off
				table.insert(nipList, nip)
				table.insert(NippleRigs, {
					Breast = brst,
					Nip = nip,
					Offset = off,
					Size = nip.Size,
					Color = nipColor,
					Shape = Enum.PartType.Ball,
				})
			end
			NewParts.NipParts = nipList
		end
	end)
	pcall(function()
		local hasShirt = Model:FindFirstChildOfClass("Shirt") ~= nil
		setRigShirtState(NewParts, hasShirt)
	end)
	Protect(NewModel)
	NewModel.Parent = Model
	return NewParts, NewModel
end

local ExtraList = {}
local CharacterRecords = {}
local PullAction = nil
local MotionDrive = nil
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
	Players.ChildAdded:Wait()
	LocalPlayer = Players.LocalPlayer
end
local function markLocalCharacter(ch)
	if ch then
		pcall(function()
			ch:SetAttribute("BB_LocalChar", true)
		end)
	end
end
markLocalCharacter(LocalPlayer.Character)
trackConn(LocalPlayer.CharacterAdded:Connect(markLocalCharacter))
local LocalStyle = Settings.Style == "uncut" and "uncut" or "cut"
local LocalPants = Settings.Pants ~= false
local TweenService = game:GetService("TweenService")
local LastPantsTemplate
local LastPantsTint
local PantsColorCache = {}
local Poses = {
	{ Name = "straight", Base = 5, Bend = 0 },
	{ Name = "salute", Base = 35, Bend = 0 },
	{ Name = "up", Base = 80, Bend = 2 },
	{ Name = "bent", Base = 80, Bend = -50 },
}

local function poseParams(name)
	for _, pose in ipairs(Poses) do
		if pose.Name == name then
			return pose.Base, pose.Bend
		end
	end
	return Poses[1].Base, Poses[1].Bend
end

local function nextPoseName(name)
	for i, pose in ipairs(Poses) do
		if pose.Name == name then
			return Poses[i % #Poses + 1].Name
		end
	end
	return Poses[1].Name
end

local LocalPose = Settings.Pose or "straight"

local function getPantsInfo(character)
	local isLocalChar = LocalPlayer ~= nil and character == LocalPlayer.Character
	local pants = character:FindFirstChildOfClass("Pants")
	if pants and pants.PantsTemplate and pants.PantsTemplate ~= "" then
		if isLocalChar then
			LastPantsTemplate = pants.PantsTemplate
			LastPantsTint = pants.Color3
		end
		return pants.PantsTemplate, pants.Color3, pants
	end
	if isLocalChar and LastPantsTemplate then
		return LastPantsTemplate, LastPantsTint, pants
	end
	return nil, nil, pants
end

local function ensurePants(character, template, tint)
	if not template then
		return
	end
	if not character:FindFirstChildOfClass("Pants") then
		local pants = Instance.new("Pants")
		pants.Name = "Pants"
		pants.PantsTemplate = template
		if tint then
			pants.Color3 = tint
		end
		pants.Parent = character
	end
end

local function samplePantsColor(template)
	if not (template and template ~= "") then
		return nil
	end
	local cached = PantsColorCache[template]
	if cached ~= nil then
		if cached == false then
			return nil
		end
		return cached
	end
	local ok, color = pcall(function()
		local assetService = game:GetService("AssetService")
		local image = assetService:CreateEditableImageAsync(Content.fromUri(template))
		local size = image.Size
		local buffer = image:ReadPixelsBuffer(Vector2.zero, size)
		image:Destroy()
		local byteCount = buffer.len(buffer)
		if byteCount ~= size.X * size.Y * 4 then
			return nil
		end
		local r, g, b, count = 0, 0, 0, 0
		for i = 0, byteCount - 4, 4 do
			local red = buffer.readu8(i)
			local green = buffer.readu8(i + 1)
			local blue = buffer.readu8(i + 2)
			local alpha = buffer.readu8(i + 3)
			if alpha > 128 and not (red > 238 and green > 238 and blue > 238) then
				r = r + red * alpha
				g = g + green * alpha
				b = b + blue * alpha
				count = count + alpha
			end
		end
		if count == 0 then
			return nil
		end
		return Color3.fromRGB(r / count, g / count, b / count)
	end)
	if ok and typeof(color) == "Color3" then
		PantsColorCache[template] = color
		return color
	end
	PantsColorCache[template] = false
	return nil
end

local function resolvePantsColor(template, tint)
	local sampled = samplePantsColor(template)
	if sampled and math.max(sampled.R, sampled.G, sampled.B) > 0.12 then
		return sampled
	end
	if Settings.PantsColor then
		return Settings.PantsColor
	end
	if tint and math.max(tint.R, tint.G, tint.B) < 0.97 and math.max(tint.R, tint.G, tint.B) > 0.03 then
		return tint
	end
	return Color3.fromRGB(76, 100, 150)
end

local function makeExtraPart(name, size, color, parent)
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = Enum.PartType.Ball
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = false
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Massless = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function makePartJoint(name, part0, part1)
	local joint = Instance.new("Motor6D")
	joint.Name = name
	joint.Part0 = part0
	joint.Part1 = part1
	joint.Parent = part1
	return joint
end

local function buildFallingPants(character, pelvis, color)
	local pivot = pelvis.CFrame * CFrame.new(0, -pelvis.Size.Y * 0.5, 0)
	local changed = {}
	local function makeArchivable(inst)
		if inst.Archivable == false then
			inst.Archivable = true
			table.insert(changed, inst)
		end
	end
	makeArchivable(character)
	for _, d in ipairs(character:GetDescendants()) do
		makeArchivable(d)
	end
	local ok, clone = pcall(function()
		return character:Clone()
	end)
	if not ok then
		clone = nil
	end
	for _, inst in ipairs(changed) do
		if inst then
			inst.Archivable = false
		end
	end
	if not clone then
		return {}, pivot, nil
	end
	clone.Name = "FallingPants"
	local parts = {}
	local keepParts = {
		["Left Leg"] = true,
		["Right Leg"] = true,
		LeftUpperLeg = true,
		RightUpperLeg = true,
		LeftLowerLeg = true,
		RightLowerLeg = true,
		LeftFoot = true,
		RightFoot = true,
		LeftToeBase = true,
		RightToeBase = true,
	}
	for _, child in ipairs(clone:GetChildren()) do
		local keep = (child:IsA("BasePart") and keepParts[child.Name])
			or child:IsA("Pants")
			or child:IsA("Humanoid")
		if not keep then
			child:Destroy()
		end
	end
	for _, desc in ipairs(clone:GetDescendants()) do
		if desc:IsA("Animator") or desc:IsA("Script") or desc:IsA("LocalScript") then
			desc:Destroy()
		end
	end
	local hasPants = clone:FindFirstChildOfClass("Pants") ~= nil
	local hasMeshLeg = false
	for _, desc in ipairs(clone:GetDescendants()) do
		if desc:IsA("MeshPart") then
			hasMeshLeg = true
		end
	end
	for _, desc in ipairs(clone:GetDescendants()) do
		if desc:IsA("BasePart") then
			for _, child in ipairs(desc:GetChildren()) do
				if
					child:IsA("JointInstance")
					or isPoseJoint(child)
					or child:IsA("Weld")
					or child:IsA("WeldConstraint")
					or child:IsA("Attachment")
					or child:IsA("Constraint")
				then
					child:Destroy()
				end
			end
			desc.Anchored = true
			desc.CanCollide = false
			desc.CanTouch = false
			desc.CanQuery = false
			desc.Massless = true
			pcall(function()
				desc.Size = Vector3.new(desc.Size.X * 1.12 + 0.04, desc.Size.Y * 1.02, desc.Size.Z * 1.12 + 0.04)
			end)
			if not hasPants then
				desc.Color = color
			end
			table.insert(parts, desc)
		end
	end
	if #parts == 0 then
		clone:Destroy()
		return parts, pivot, nil
	end
	clone.Parent = workspace
	if hasMeshLeg then
		pcall(function()
			clone:ScaleTo(1.14)
		end)
	end
	return parts, pivot, clone
end

local function buildFallingShirt(character, color)
	local changed = {}
	local function makeArch(inst)
		if inst.Archivable == false then
			inst.Archivable = true
			table.insert(changed, inst)
		end
	end
	makeArch(character)
	for _, d in ipairs(character:GetDescendants()) do
		makeArch(d)
	end
	local ok, clone = pcall(function()
		return character:Clone()
	end)
	if not ok then
		clone = nil
	end
	for _, inst in ipairs(changed) do
		if inst then
			inst.Archivable = false
		end
	end
	if not clone then
		return {}, nil
	end
	clone.Name = "FallingShirt"
	local keepParts = {
		Torso = true,
		["Left Arm"] = true,
		["Right Arm"] = true,
		UpperTorso = true,
		LowerTorso = true,
		LeftUpperArm = true,
		LeftLowerArm = true,
		LeftHand = true,
		RightUpperArm = true,
		RightLowerArm = true,
		RightHand = true,
	}
	for _, child in ipairs(clone:GetChildren()) do
		local keep = (child:IsA("BasePart") and keepParts[child.Name])
			or child:IsA("Shirt")
			or child:IsA("Humanoid")
		if not keep then
			child:Destroy()
		end
	end
	for _, desc in ipairs(clone:GetDescendants()) do
		if desc:IsA("Animator") or desc:IsA("Script") or desc:IsA("LocalScript") then
			desc:Destroy()
		end
	end
	local hasShirt = clone:FindFirstChildOfClass("Shirt") ~= nil
	local parts = {}
	for _, desc in ipairs(clone:GetDescendants()) do
		if desc:IsA("BasePart") then
			for _, child in ipairs(desc:GetChildren()) do
				if
					child:IsA("JointInstance")
					or isPoseJoint(child)
					or child:IsA("Weld")
					or child:IsA("WeldConstraint")
					or child:IsA("Attachment")
					or child:IsA("Constraint")
				then
					child:Destroy()
				end
			end
			desc.Anchored = true
			desc.CanCollide = false
			desc.CanTouch = false
			desc.CanQuery = false
			desc.Massless = true
			if not hasShirt then
				desc.Color = color
			end
			table.insert(parts, desc)
		end
	end
	if #parts == 0 then
		clone:Destroy()
		return {}, nil
	end
	clone.Parent = workspace
	return parts, clone
end

local function HideRigPants(rig)
	for _, desc in ipairs(rig:GetDescendants()) do
		if desc:IsA("Decal") and desc:GetAttribute("BB_Cloth") == "Pants" then
			desc.Texture = ""
		end
	end
end

local function PullCharacterPants(model, record)
	if record.PantsPulled then
		return
	end
	record.PantsPulled = true
	local template, tint, pantsInstance = getPantsInfo(model)
	if not template then
		template, tint = LastPantsTemplate, LastPantsTint
	end
	local color = resolvePantsColor(template, tint)
	local pelvisPart = model:FindFirstChild("LowerTorso") or model:FindFirstChild("Torso")
	local parts, pivot, clone = {}, nil, nil
	if pelvisPart and pelvisPart:IsA("BasePart") then
		parts, pivot, clone = buildFallingPants(model, pelvisPart, color)
	end
	if pantsInstance and pantsInstance.Parent == model then
		pantsInstance:Destroy()
	end
	if record.Rig then
		HideRigPants(record.Rig)
	end
	if record.Extra then
		record.Extra.PantsOn = false
		for _, part in ipairs(record.Extra.HiddenParts) do
			part.Transparency = 0
		end
	end
	if pivot and #parts > 0 then
		local slidePivot = pivot * CFrame.new(0, -1.4, 0.03) * CFrame.Angles(math.rad(6), 0, math.rad(2))
		local dropPivot = pivot * CFrame.new(0.1, -4.4, -0.16) * CFrame.Angles(math.rad(26), 0, math.rad(8))
		local settlePivot = pivot * CFrame.new(0.11, -4.55, -0.18) * CFrame.Angles(math.rad(32), 0, math.rad(10))
		local tSlide = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tDrop = TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local tSettle = TweenInfo.new(0.22, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
		for _, part in ipairs(parts) do
			local relative = pivot:ToObjectSpace(part.CFrame)
			local slideTween = TweenService:Create(part, tSlide, { CFrame = slidePivot * relative })
			slideTween:Play()
			slideTween.Completed:Connect(function()
				if not part.Parent then
					return
				end
				local dropTween = TweenService:Create(part, tDrop, { CFrame = dropPivot * relative })
				dropTween:Play()
				dropTween.Completed:Connect(function()
					if not part.Parent then
						return
					end
					TweenService:Create(part, tSettle, { CFrame = settlePivot * relative }):Play()
				end)
			end)
		end
		if clone then
			task.delay(1.55, function()
				if clone then
					clone:Destroy()
				end
			end)
		end
	end
end

local function rotBetween(a, b)
	if a.Magnitude < 1e-4 or b.Magnitude < 1e-4 then
		return CFrame.new()
	end
	a = a.Unit
	b = b.Unit
	local d = math.clamp(a:Dot(b), -1, 1)
	if d > 0.99995 then
		return CFrame.new()
	end
	if d < -0.99995 then
		local axis = a:Cross(Vector3.xAxis)
		if axis.Magnitude < 0.01 then
			axis = a:Cross(Vector3.yAxis)
		end
		return CFrame.fromAxisAngle(axis.Unit, math.pi)
	end
	return CFrame.fromAxisAngle(a:Cross(b).Unit, math.acos(d))
end

local function solveArmTo(arm, target)
	local joint = arm.Joint
	local part0 = arm.Part0
	if not (joint and joint.Parent and part0 and part0.Parent) then
		return
	end
	if arm.BaseC0 == nil then
		return
	end
	local S = (part0.CFrame * arm.BaseC0).Position
	local toTarget = target - S
	local elbowJoint = arm.Elbow
	local hasLower = elbowJoint and elbowJoint.Parent and arm.Lower and arm.Lower.Parent
	local aLen = arm.UpperLength
	local bLen = arm.LowerLength
	local maxReach = (aLen + bLen) * 0.97
	if toTarget.Magnitude > maxReach and toTarget.Magnitude > 0.01 then
		target = S + toTarget.Unit * maxReach
		toTarget = target - S
	end
	if toTarget.Magnitude < 0.05 then
		return
	end
	local dir = toTarget.Unit
	local upperDir = dir
	local baseUpperWorld = part0.CFrame * arm.BaseC0 * joint.C1:Inverse()
	if hasLower and bLen > 0.01 then
		local dist = math.clamp(toTarget.Magnitude, math.abs(aLen - bLen) + 0.05, aLen + bLen - 0.05)
		local cosA = math.clamp((aLen * aLen + dist * dist - bLen * bLen) / (2 * aLen * dist), -1, 1)
		local sinA = math.sqrt(math.max(1 - cosA * cosA, 0))
		local pole = part0.CFrame.RightVector * arm.Side - part0.CFrame.UpVector
		pole = pole - dir * pole:Dot(dir)
		if pole.Magnitude < 0.05 then
			pole = Vector3.new(0, -1, 0)
		end
		pole = pole.Unit
		local elbowDir = (dir * cosA + pole * sinA).Unit
		upperDir = elbowDir
	end
	local vUpper
	if hasLower then
		local elbowBaseIdle = (baseUpperWorld * arm.BaseElbowC0).Position
		vUpper = elbowBaseIdle - S
	else
		vUpper = baseUpperWorld.Position - S
	end
	if vUpper.Magnitude < 0.05 then
		vUpper = -baseUpperWorld.UpVector
	end
	if vUpper.Magnitude < 0.05 then
		vUpper = upperDir
	end
	local Ru = rotBetween(vUpper, upperDir)
	local newUpperWorld = CFrame.new(S) * Ru * CFrame.new(-S) * baseUpperWorld
	joint.C0 = part0.CFrame:Inverse() * newUpperWorld * joint.C1
	if hasLower then
		local elbowPivot = (newUpperWorld * arm.BaseElbowC0).Position
		local baseLowerWorld = newUpperWorld * arm.BaseElbowC0 * elbowJoint.C1:Inverse()
		local vLower = baseLowerWorld.Position - elbowPivot
		if vLower.Magnitude < 0.05 then
			vLower = -baseLowerWorld.UpVector
		end
		local lowerDir = target - elbowPivot
		if lowerDir.Magnitude < 0.02 then
			lowerDir = dir
		else
			lowerDir = lowerDir.Unit
		end
		if vLower.Magnitude < 0.05 then
			vLower = lowerDir
		end
		local Rl = rotBetween(vLower, lowerDir)
		local newLowerWorld = CFrame.new(elbowPivot) * Rl * CFrame.new(-elbowPivot) * baseLowerWorld
		elbowJoint.C0 = newUpperWorld:Inverse() * newLowerWorld * elbowJoint.C1
	end
end
local function restoreArms(state)
	for _, arm in ipairs(state.AllArms or state.ArmJoints) do
		if arm.Joint then
			arm.Joint.C0 = arm.BaseC0
		end
		if arm.Elbow and arm.BaseElbowC0 then
			arm.Elbow.C0 = arm.BaseElbowC0
		end
	end
	state.ArmPosed = false
end

local function PullCharacterShirt(model, record)
	if record.ShirtPulled then
		return
	end
	record.ShirtPulled = true
	local shirt = model:FindFirstChildOfClass("Shirt")
	local shirtColor = Color3.fromRGB(70, 90, 140)
	if shirt then
		local sampled = samplePantsColor(shirt.ShirtTemplate)
		if sampled and math.max(sampled.R, sampled.G, sampled.B) > 0.12 then
			shirtColor = sampled
		elseif shirt.Color3 and math.max(shirt.Color3.R, shirt.Color3.G, shirt.Color3.B) < 0.97 then
			shirtColor = shirt.Color3
		end
	end
	local torso = model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
	local pivot = torso and torso.CFrame or CFrame.new(model:GetPivot().Position)
	local parts, clone = buildFallingShirt(model, shirtColor)
	if shirt then
		shirt:Destroy()
	end
	if record.RigParts then
		setRigShirtState(record.RigParts, false)
	end
	if record.Rig then
		for _, desc in ipairs(record.Rig:GetDescendants()) do
			if desc:IsA("Decal") and desc:GetAttribute("BB_Cloth") == "Shirt" then
				desc.Texture = ""
			end
		end
	end
	if #parts > 0 and clone then
		local slidePivot = pivot * CFrame.new(0, -1.3, 0.05) * CFrame.Angles(math.rad(8), 0, math.rad(3))
		local dropPivot = pivot * CFrame.new(0.12, -4.2, -0.22) * CFrame.Angles(math.rad(35), 0, math.rad(12))
		local tSlide = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tDrop = TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		for _, part in ipairs(parts) do
			local relative = pivot:ToObjectSpace(part.CFrame)
			local slideTween = TweenService:Create(part, tSlide, { CFrame = slidePivot * relative })
			slideTween:Play()
			slideTween.Completed:Connect(function()
				if not part.Parent then
					return
				end
				TweenService:Create(part, tDrop, { CFrame = dropPivot * relative }):Play()
			end)
		end
		task.delay(1.3, function()
			if clone then
				clone:Destroy()
			end
		end)
	end
end

local function PullNearestShirt()
	local character = LocalPlayer.Character
	local root = character and (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso"))
	if not root then
		return
	end
	local bestModel, bestRecord, bestDist = nil, nil, 14
	for model, record in pairs(CharacterRecords) do
		if not record.IsLocal and not record.ShirtPulled and model.Parent then
			local part = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
			local humanoid = model:FindFirstChildOfClass("Humanoid")
			if part and humanoid and humanoid.Health > 0 then
				local dist = (part.Position - root.Position).Magnitude
				if dist < bestDist then
					bestModel, bestRecord, bestDist = model, record, dist
				end
			end
		end
	end
	if bestModel and bestRecord then
		PullCharacterShirt(bestModel, bestRecord)
	end
end

local function PullNearestUndress()
	local character = LocalPlayer.Character
	local root = character and (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso"))
	if not root then
		return
	end
	local bestModel, bestRecord, bestDist = nil, nil, 14
	for model, record in pairs(CharacterRecords) do
		if not record.IsLocal and not (record.PantsPulled and record.ShirtPulled) and model.Parent then
			local part = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
			local humanoid = model:FindFirstChildOfClass("Humanoid")
			if part and humanoid and humanoid.Health > 0 then
				local dist = (part.Position - root.Position).Magnitude
				if dist < bestDist then
					bestModel, bestRecord, bestDist = model, record, dist
				end
			end
		end
	end
	if bestModel and bestRecord then
		if not bestRecord.PantsPulled then
			pcall(PullCharacterPants, bestModel, bestRecord)
		end
		if not bestRecord.ShirtPulled then
			pcall(PullCharacterShirt, bestModel, bestRecord)
		end
	end
end

local function PullNearestPants()
	local character = LocalPlayer.Character
	local root = character and (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso"))
	if not root then
		return
	end
	local bestModel, bestRecord, bestDist = nil, nil, 14
	for model, record in pairs(CharacterRecords) do
		if not record.IsLocal and not record.PantsPulled and model.Parent then
			local part = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
			local humanoid = model:FindFirstChildOfClass("Humanoid")
			if part and humanoid and humanoid.Health > 0 then
				local dist = (part.Position - root.Position).Magnitude
				if dist < bestDist then
					bestModel, bestRecord, bestDist = model, record, dist
				end
			end
		end
	end
	if bestModel and bestRecord then
		local localChar = LocalPlayer.Character
		local localRecord = localChar and CharacterRecords[localChar]
		if localRecord and localRecord.Extra and #localRecord.Extra.ArmJoints > 0 then
			PullAction = {
				State = localRecord.Extra,
				Model = bestModel,
				Start = os.clock(),
				ReachTime = 0.35,
				PullTime = 0.5,
				ReturnTime = 0.35,
			}
			PullAction.Duration = PullAction.ReachTime + PullAction.PullTime + PullAction.ReturnTime
		end
		PullCharacterPants(bestModel, bestRecord)
	end
end

local function poseDirectArm(arm, target)
	local torso = arm.Torso
	local upper = arm.Upper
	local lower = arm.Lower
	local hand = arm.Hand
	if not (torso and torso.Parent and upper and upper.Parent) then
		return
	end
	local torsoCF = torso.CFrame
	local S = torsoCF:PointToWorldSpace(arm.ShoulderLocal)
	local toT = target - S
	if toT.Magnitude < 0.05 then
		return
	end
	local dir = toT.Unit
	local right = torsoCF.RightVector * arm.Side
	local function limbCF(center, armDir)
		local x = right - armDir * right:Dot(armDir)
		if x.Magnitude < 0.05 then
			x = armDir:Cross(Vector3.new(0, 1, 0))
		end
		if x.Magnitude < 0.05 then
			x = Vector3.xAxis
		end
		x = x.Unit
		local y = -armDir
		return CFrame.fromMatrix(center, x, y, x:Cross(y))
	end
	local a = arm.ALen or upper.Size.Y or 1
	local b = (arm.Lower and arm.BLen) or 0
	if lower and lower.Parent and b > 0.05 then
		local maxR = a + b - 0.05
		if toT.Magnitude > maxR then
			target = S + dir * maxR
			toT = target - S
		end
		local dist = math.clamp(toT.Magnitude, math.abs(a - b) + 0.05, a + b - 0.05)
		local cosA = math.clamp((a * a + dist * dist - b * b) / (2 * a * dist), -1, 1)
		local sinA = math.sqrt(math.max(1 - cosA * cosA, 0))
		local pole = right - torsoCF.UpVector * 0.7
		pole = pole - dir * pole:Dot(dir)
		if pole.Magnitude < 0.05 then
			pole = Vector3.new(0, -1, 0)
		end
		pole = pole.Unit
		local elbowDir = (dir * cosA + pole * sinA).Unit
		local elbowPos = S + elbowDir * a
		upper.CFrame = limbCF(S + elbowDir * (a * 0.5), elbowDir)
		local lowerDir = target - elbowPos
		if lowerDir.Magnitude < 0.02 then
			lowerDir = dir
		else
			lowerDir = lowerDir.Unit
		end
		lower.CFrame = limbCF(elbowPos + lowerDir * (b * 0.5), lowerDir)
		if hand and hand.Parent then
			hand.CFrame = limbCF(target - lowerDir * 0.08, lowerDir)
		end
	else
		local len = a
		if toT.Magnitude > len * 0.95 then
			target = S + dir * len * 0.95
			dir = (target - S).Unit
		end
		upper.CFrame = limbCF(S + dir * (len * 0.5), dir)
	end
end
local function collectArmJoints(Model)
	local armJoints = {}
	for _, desc in ipairs(Model:GetDescendants()) do
		if isPoseJoint(desc) and desc.Part0 and desc.Part1 then
			local side = nil
			if desc.Name == "Right Shoulder" or desc.Name == "RightShoulder" then
				side = 1
			elseif desc.Name == "Left Shoulder" or desc.Name == "LeftShoulder" then
				side = -1
			end
			if side == nil then
				local p1 = string.lower(desc.Part1.Name)
				if not p1:find("lower") and not p1:find("hand") and (p1:find("arm") or p1:find("shoulder")) then
					if p1:find("right") then
						side = 1
					elseif p1:find("left") then
						side = -1
					end
				end
			end
			if side then
				local upper = desc.Part1
				local entry = {
					Joint = desc,
					BaseC0 = desc.C0,
					Part0 = desc.Part0,
					Side = side,
					Upper = upper,
					UpperLength = upper.Size.Y,
					LowerLength = 0,
				}
				local elbowName = side == 1 and "RightElbow" or "LeftElbow"
				local elbow = upper:FindFirstChild(elbowName)
				if not (elbow and isPoseJoint(elbow)) then
					for _, ch in ipairs(upper:GetChildren()) do
						if isPoseJoint(ch) and ch.Part1 and ch.Part1 ~= upper then
							elbow = ch
							break
						end
					end
				end
				if not (elbow and isPoseJoint(elbow)) then
					for _, ch in ipairs(Model:GetDescendants()) do
						if isPoseJoint(ch) and ch.Part0 == upper and ch.Part1 and ch ~= desc then
							elbow = ch
							break
						end
					end
				end
				if elbow and isPoseJoint(elbow) and elbow.Part1 then
					entry.Elbow = elbow
					entry.BaseElbowC0 = elbow.C0
					entry.Lower = elbow.Part1
					entry.LowerLength = entry.Lower.Size.Y
					local wristName = side == 1 and "RightWrist" or "LeftWrist"
					local wrist = entry.Lower:FindFirstChild(wristName)
					if wrist and isPoseJoint(wrist) and wrist.Part1 then
						entry.LowerLength = entry.LowerLength + wrist.Part1.Size.Y * 0.5
					end
				end
				table.insert(armJoints, entry)
			end
		end
	end
	if #armJoints == 0 then
		local pelvis = Model:FindFirstChild("LowerTorso") or Model:FindFirstChild("UpperTorso") or Model:FindFirstChild("Torso")
		local root = Model:FindFirstChild("HumanoidRootPart") or pelvis
		if pelvis and root then
			local rightVec = root.CFrame.RightVector
			local best = {}
			for _, desc in ipairs(Model:GetDescendants()) do
				if isPoseJoint(desc) and desc.Part0 and desc.Part1 and desc.Part1:IsA("BasePart") then
					local p = desc.Part1
					local rel = p.Position - pelvis.Position
					local lateral = math.abs(rel:Dot(rightVec))
					if lateral > pelvis.Size.X * 0.42 and rel.Y > -pelvis.Size.Y * 0.65 then
						local side = rel:Dot(rightVec) > 0 and 1 or -1
						local score = lateral + rel.Y
						if not best[side] or score > best[side].Score then
							best[side] = { Desc = desc, Side = side, Score = score }
						end
					end
				end
			end
			for _, info in pairs(best) do
				local desc = info.Desc
				local side = info.Side
				local upper = desc.Part1
				local entry = {
					Joint = desc,
					BaseC0 = desc.C0,
					Part0 = desc.Part0,
					Side = side,
					Upper = upper,
					UpperLength = upper.Size.Y,
					LowerLength = 0,
				}
				local elbow
				for _, ch in ipairs(upper:GetChildren()) do
					if isPoseJoint(ch) and ch.Part1 and ch.Part1 ~= upper then
						elbow = ch
						break
					end
				end
				if not elbow then
					for _, ch in ipairs(Model:GetDescendants()) do
						if isPoseJoint(ch) and ch.Part0 == upper and ch.Part1 and ch ~= desc then
							elbow = ch
							break
						end
					end
				end
				if elbow and elbow.Part1 then
					entry.Elbow = elbow
					entry.BaseElbowC0 = elbow.C0
					entry.Lower = elbow.Part1
					entry.LowerLength = entry.Lower.Size.Y
				end
				table.insert(armJoints, entry)
			end
		end
	end
	return armJoints
end

local function refreshStrokeArms(state)
	local arms = collectArmJoints(state.Model)
	if #arms == 0 then
		return
	end
	local rightArm, leftArm
	for _, entry in ipairs(arms) do
		if entry.Side == 1 then
			rightArm = entry
		else
			leftArm = entry
		end
	end
	local chosen = rightArm or leftArm
	state.AllArms = arms
	state.ArmJoints = chosen and { chosen } or {}
end

local function getExtraSizeProfile(model)
	local players = game:GetService("Players")
	local player = players:GetPlayerFromCharacter(model)
	if not player or (LocalPlayer and model == LocalPlayer.Character) then
		return 1, 1
	end
	local id = player.UserId
	local function hash(n)
		local x = (id * 1103515245 + n * 12345 + 7919) % 2147483647
		x = (x * 1103515245 + 12345) % 2147483647
		return (x % 10000) / 10000
	end
	local lenScale = 0.78 + hash(11) * 0.62
	local girthScale = 0.82 + hash(12) * 0.42
	return lenScale, girthScale
end

local function AddExtra(Model)
	if Settings.ShowExtra == false then
		return
	end
	if Model:GetAttribute("BB_Extra") then
		return
	end
	local pelvis = Model:FindFirstChild("LowerTorso") or Model:FindFirstChild("Torso")
	if not (pelvis and pelvis:IsA("BasePart")) then
		return
	end
	Model:SetAttribute("BB_Extra", true)

	local skin = pelvis.Color
	local pink = Color3.fromRGB(255, 130, 170)
	local uncut = LocalStyle == "uncut"
	local hoodColor = skin:Lerp(pink, 0.15)
	local stemColor = skin:Lerp(pink, 0.06)
	local glansColor = uncut and hoodColor or skin:Lerp(pink, 0.45)
	local ridgeColor = uncut and hoodColor or skin:Lerp(Color3.fromRGB(240, 115, 150), 0.55)
	local podColor = skin:Lerp(Color3.fromRGB(135, 80, 65), 0.14)
	local neckColor = uncut and hoodColor or stemColor

	local model = Instance.new("Model")
	model.Name = "Extra"
	model.Parent = Model

	local half = pelvis.Size * 0.5
	local basePoint = Vector3.new(0, -half.Y * 0.55, -half.Z + 0.06)

	local stemA = makeExtraPart("StemA", Vector3.new(0.17, 0.17, 0.24), stemColor, model)
	local stemAJoint = makePartJoint("StemAJoint", pelvis, stemA)

	local stemJoint = makeExtraPart("StemJoint", Vector3.new(0.17, 0.17, 0.17), stemColor, model)
	local stemJointJoint = makePartJoint("StemJointJ", stemA, stemJoint)

	local stemB = makeExtraPart("StemB", Vector3.new(0.16, 0.16, 0.26), stemColor, model)
	local stemBJoint = makePartJoint("StemBJoint", stemA, stemB)

	local rootBase = makeExtraPart("RootBase", Vector3.new(0.19, 0.19, 0.2), stemColor, model)
	local rootBaseJoint = makePartJoint("RootBaseJoint", stemA, rootBase)

	local neck = makeExtraPart("Neck", Vector3.new(0.15, 0.15, 0.1), neckColor, model)
	local neckJoint = makePartJoint("NeckJoint", stemB, neck)

	local glans = makeExtraPart("Glans", Vector3.new(0.19, 0.19, 0.16), glansColor, model)
	local glansJoint = makePartJoint("GlansJoint", stemB, glans)

	local ridge = makeExtraPart("Ridge", Vector3.new(0.21, 0.21, 0.03), ridgeColor, model)
	local ridgeJoint = makePartJoint("RidgeJoint", stemB, ridge)

	local glansTip = makeExtraPart("GlansTip", Vector3.new(0.13, 0.13, 0.1), glansColor, model)
	local glansTipJoint = makePartJoint("GlansTipJoint", stemB, glansTip)

	local hood, hoodJoint, hoodTip, hoodTipJoint, hoodRim, hoodRimJoint
	if uncut then
		hood = makeExtraPart("Hood", Vector3.new(0.21, 0.21, 0.2), hoodColor, model)
		hoodJoint = makePartJoint("HoodJoint", stemB, hood)
		hoodTip = makeExtraPart("HoodTip", Vector3.new(0.15, 0.15, 0.14), hoodColor, model)
		hoodTipJoint = makePartJoint("HoodTipJoint", stemB, hoodTip)
		hoodRim = makeExtraPart("HoodRim", Vector3.new(0.11, 0.11, 0.09), hoodColor, model)
		hoodRimJoint = makePartJoint("HoodRimJoint", stemB, hoodRim)
	end

	local armJoints = {}
	for _, desc in ipairs(Model:GetDescendants()) do
		if isPoseJoint(desc) and desc.Part0 and desc.Part1 then
			local side = nil
			if desc.Name == "Right Shoulder" or desc.Name == "RightShoulder" then
				side = 1
			elseif desc.Name == "Left Shoulder" or desc.Name == "LeftShoulder" then
				side = -1
			end
			if side then
				local upper = desc.Part1
				local entry = {
					Joint = desc,
					BaseC0 = desc.C0,
					Part0 = desc.Part0,
					Side = side,
					Upper = upper,
					UpperLength = upper.Size.Y,
					LowerLength = 0,
				}
				local elbowName = side == 1 and "RightElbow" or "LeftElbow"
				local elbow = upper:FindFirstChild(elbowName)
				if elbow and isPoseJoint(elbow) and elbow.Part1 then
					entry.Elbow = elbow
					entry.BaseElbowC0 = elbow.C0
					entry.Lower = elbow.Part1
					entry.LowerLength = entry.Lower.Size.Y
					local wristName = side == 1 and "RightWrist" or "LeftWrist"
					local wrist = entry.Lower:FindFirstChild(wristName)
					if wrist and isPoseJoint(wrist) and wrist.Part1 then
						entry.LowerLength = entry.LowerLength + wrist.Part1.Size.Y * 0.5
					end
				end
				table.insert(armJoints, entry)
			end
		end
	end

	local rightArm, leftArm
	for _, entry in ipairs(armJoints) do
		if entry.Side == 1 then
			rightArm = entry
		else
			leftArm = entry
		end
	end
	local chosenArm = rightArm or leftArm
	local allArms = armJoints
	armJoints = chosenArm and { chosenArm } or {}

	local directArms = {}
	do
		local torso = Model:FindFirstChild("UpperTorso") or Model:FindFirstChild("Torso")
		if torso and torso:IsA("BasePart") then
			local function buildDirect(side, namesUpper, namesLower, namesHand, full)
				local upper = nil
				for _, nm in ipairs(namesUpper) do
					local p = Model:FindFirstChild(nm)
					if p and p:IsA("BasePart") then
						upper = p
						break
					end
				end
				if upper then
					local lower = nil
					for _, nm in ipairs(namesLower) do
						local p = Model:FindFirstChild(nm)
						if p and p:IsA("BasePart") then
							lower = p
							break
						end
					end
					local hand = nil
					for _, nm in ipairs(namesHand) do
						local p = Model:FindFirstChild(nm)
						if p and p:IsA("BasePart") then
							hand = p
							break
						end
					end
					local baseCF = upper.CFrame
					local shoulder = (baseCF * CFrame.new(0, upper.Size.Y * 0.5, 0)).Position
					local cons = {}
					local function collectCons(p)
						for _, d in ipairs(p:GetDescendants()) do
							if d:IsA("Constraint") or d:IsA("JointInstance") then
								table.insert(cons, { Obj = d, Enabled = d:IsA("Constraint") and d.Enabled or nil })
							end
						end
					end
					collectCons(upper)
					if lower then
						collectCons(lower)
					end
					if hand then
						collectCons(hand)
					end
					local partSet = { [upper] = true }
					if lower then
						partSet[lower] = true
					end
					if hand then
						partSet[hand] = true
					end
					local existing = {}
					for _, c in ipairs(cons) do
						existing[c.Obj] = true
					end
					for _, d in ipairs(Model:GetDescendants()) do
						if d:IsA("Constraint") and not existing[d] then
							local hit = false
							pcall(function()
								if d:IsA("WeldConstraint") then
									hit = partSet[d.Part0] or partSet[d.Part1]
								else
									if d.Attachment0 and partSet[d.Attachment0.Parent] then
										hit = true
									end
									if d.Attachment1 and partSet[d.Attachment1.Parent] then
										hit = true
									end
								end
							end)
							if hit then
								table.insert(cons, { Obj = d, Enabled = d.Enabled })
								existing[d] = true
							end
						end
					end
					table.insert(directArms, {
						Side = side,
						Torso = torso,
						Upper = upper,
						Lower = lower,
						Hand = hand,
						Cons = cons,
						ShoulderLocal = torso.CFrame:PointToObjectSpace(shoulder),
						UpperRel = torso.CFrame:ToObjectSpace(upper.CFrame),
						LowerRel = lower and torso.CFrame:ToObjectSpace(lower.CFrame) or nil,
						HandRel = hand and torso.CFrame:ToObjectSpace(hand.CFrame) or nil,
						ALen = upper.Size.Y,
						BLen = lower and lower.Size.Y or 0,
						Full = full or (lower == nil),
						UpperAnchored = upper.Anchored,
						LowerAnchored = lower and lower.Anchored or nil,
						HandAnchored = hand and hand.Anchored or nil,
					})
				end
			end
			buildDirect(1, { "RightUpperArm" }, { "RightLowerArm" }, { "RightHand" }, false)
			if #directArms == 0 then
				buildDirect(1, { "Right Arm" }, {}, {}, true)
			end
			if #directArms == 0 then
				buildDirect(-1, { "LeftUpperArm" }, { "LeftLowerArm" }, { "LeftHand" }, false)
			end
			if #directArms == 0 then
				buildDirect(-1, { "Left Arm" }, {}, {}, true)
			end
		end
	end

	local pods = {}
	local podDefs = {
		{ Name = "LeftPod", Offset = Vector3.new(-0.145, basePoint.Y - 0.16, -half.Z - 0.01) },
		{ Name = "RightPod", Offset = Vector3.new(0.145, basePoint.Y - 0.16, -half.Z - 0.01) },
	}
	for _, def in ipairs(podDefs) do
		local pod = makeExtraPart(def.Name, Vector3.new(0.28, 0.32, 0.26), podColor, model)
		local joint = makePartJoint(def.Name .. "Joint", pelvis, pod)
		joint.C0 = CFrame.new(def.Offset)
		table.insert(pods, { Part = pod, Joint = joint, Offset = def.Offset })
	end

	local strokeHand = makeExtraPart("StrokeHand", Vector3.new(0.3, 0.3, 0.5), skin:Lerp(pink, 0.12), model)
	local strokeHandJoint = makePartJoint("StrokeHandJoint", stemB, strokeHand)
	strokeHand.Transparency = 1
	local strokeArm = makeExtraPart("StrokeArm", Vector3.new(0.4, 0.4, 1.55), skin:Lerp(pink, 0.06), model)
	local strokeArmJoint = makePartJoint("StrokeArmJoint", stemB, strokeArm)
	strokeArm.Transparency = 1

	local hiddenParts = { stemA, stemJoint, stemB, rootBase, neck, glans, ridge, glansTip, strokeHand, strokeArm }
	if uncut then
		table.insert(hiddenParts, hood)
		table.insert(hiddenParts, hoodTip)
		table.insert(hiddenParts, hoodRim)
	end
	for _, pod in ipairs(pods) do
		table.insert(hiddenParts, pod.Part)
	end

	local sizeLen, sizeGirth = getExtraSizeProfile(Model)
	local state = {
		Model = Model,
		ExtraModel = model,
		LenScale = sizeLen,
		GirthScale = sizeGirth,
		Pelvis = pelvis,
		StemA = stemA,
		StemAJoint = stemAJoint,
		StemJoint = stemJoint,
		StemJointJoint = stemJointJoint,
		StemB = stemB,
		StemBJoint = stemBJoint,
		RootBase = rootBase,
		RootBaseJoint = rootBaseJoint,
		Neck = neck,
		NeckJoint = neckJoint,
		Glans = glans,
		GlansJoint = glansJoint,
		Ridge = ridge,
		RidgeJoint = ridgeJoint,
		GlansTip = glansTip,
		GlansTipJoint = glansTipJoint,
		Hood = hood,
		HoodJoint = hoodJoint,
		HoodTip = hoodTip,
		HoodTipJoint = hoodTipJoint,
		HoodRim = hoodRim,
		HoodRimJoint = hoodRimJoint,
		ArmJoints = armJoints,
		AllArms = allArms,
		DirectArms = directArms,
		DirectPosed = false,
		ArmPosed = false,
		Uncut = uncut,
		PoseBase = poseParams(LocalPose),
		PoseBend = select(2, poseParams(LocalPose)),
		SmoothBase = select(1, poseParams(LocalPose)),
		SmoothBend = select(2, poseParams(LocalPose)),
		Pods = pods,
		StrokeHand = strokeHand,
		StrokeHandJoint = strokeHandJoint,
		StrokeArm = strokeArm,
		StrokeArmJoint = strokeArmJoint,
		Base = basePoint,
		HiddenParts = hiddenParts,
		PantsOn = false,
		Lift = 0,
		LiftTarget = 0,
		Stroking = false,
		StrokePhase = 0,
		PitchSpring = SpringClass.new(0),
		RollSpring = SpringClass.new(0),
		SwaySpring = SpringClass.new(0),
		BounceSpring = SpringClass.new(0),
		WalkPhase = 0,
		LastPos = pelvis.Position,
		LastLocalVel = Vector3.zero,
	}
	state.PitchSpring.Speed = 7
	state.PitchSpring.Damper = 0.16
	state.RollSpring.Speed = 7
	state.RollSpring.Damper = 0.15
	state.SwaySpring.Speed = 6.5
	state.SwaySpring.Damper = 0.16
	state.BounceSpring.Speed = 8
	state.BounceSpring.Damper = 0.18

	if (Model:GetAttribute("BB_LocalChar") == true) or (LocalPlayer and Model == LocalPlayer.Character) then
		if LocalPants then
			local template, tint = getPantsInfo(Model)
			ensurePants(Model, template, tint)
			state.PantsOn = true
			for _, part in ipairs(hiddenParts) do
				part.Transparency = 1
			end
		else
			local pants = Model:FindFirstChildOfClass("Pants")
			if pants then
				getPantsInfo(Model)
				pants:Destroy()
			end
		end
	else
		local hide = Settings.NakedEveryone == false
		state.PantsOn = hide
		for _, part in ipairs(hiddenParts) do
			part.Transparency = hide and 1 or 0
		end
	end

	function state.DropPants()
		if not state.PantsOn then
			return
		end
		state.PantsOn = false
		for _, part in ipairs(state.HiddenParts) do
			part.Transparency = 0
		end
		local pelvisPart = state.Pelvis
		local template, tint, pantsInstance = getPantsInfo(state.Model)
		local color = resolvePantsColor(template, tint)
		local parts, pivot, clone = buildFallingPants(state.Model, pelvisPart, color)
		if pantsInstance and pantsInstance.Parent == state.Model then
			pantsInstance:Destroy()
		end
		local endPivot = pivot * CFrame.new(0.08, -4.5, -0.15) * CFrame.Angles(math.rad(15), 0, math.rad(6))
		local tweenInfo = TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		for _, part in ipairs(parts) do
			local relative = pivot:ToObjectSpace(part.CFrame)
			local target = endPivot * relative
			TweenService:Create(part, tweenInfo, { CFrame = target }):Play()
		end
		if clone then
			task.delay(0.95, function()
				if clone then
					clone:Destroy()
				end
			end)
		end
	end

	function state.Update(dt)
		local pelvisPart = state.Pelvis
		local pos = pelvisPart.Position
		local vel = (pos - state.LastPos) / math.max(dt, 1e-4)
		state.LastPos = pos
		local localVel = pelvisPart.CFrame:VectorToObjectSpace(vel)
		local localDv = localVel - state.LastLocalVel
		state.LastLocalVel = localVel
		if localDv.Magnitude > 60 then
			localDv = localDv.Unit * 60
		end

		local speed = Vector3.new(vel.X, 0, vel.Z).Magnitude
		local speedFactor = math.min(speed / 16, 1)
		state.WalkPhase = state.WalkPhase + dt * (5 + speed * 0.9)
		local walk = math.sin(state.WalkPhase) * speedFactor
		local walkBounce = math.cos(state.WalkPhase * 2.5) * speedFactor

		if state.Stroking then
			state.StrokePhase = state.StrokePhase + dt * 8.5
			state.PitchSpring:Impulse(math.sin(state.StrokePhase) * dt * 5)
			state.BounceSpring:Impulse(math.sin(state.StrokePhase * 2) * dt * 4)
		end

		state.PitchSpring:TimeSkip(dt)
		state.PitchSpring:Impulse(localDv.Z * 0.16 - localDv.Y * 0.14 - walk * dt * 9)
		state.RollSpring:TimeSkip(dt)
		state.RollSpring:Impulse(-localDv.X * 0.16 + walk * dt * 11)
		state.SwaySpring:TimeSkip(dt)
		state.SwaySpring:Impulse(-localDv.X * 0.18 + walk * dt * 12)
		state.BounceSpring:TimeSkip(dt)
		state.BounceSpring:Impulse(-localDv.Y * 0.18 + walkBounce * dt * 12)

		state.Lift = state.Lift + (state.LiftTarget - state.Lift) * math.min(dt * 9, 1)
		state.SmoothBase = state.SmoothBase + (state.PoseBase - state.SmoothBase) * math.min(dt * 6, 1)
		state.SmoothBend = state.SmoothBend + (state.PoseBend - state.SmoothBend) * math.min(dt * 6, 1)
		local t = state.Lift
		local s = t * t * (3 - 2 * t)
		local strokeWave = state.Stroking and math.sin(state.StrokePhase) or 0
		local strokeSway = state.Stroking and math.cos(state.StrokePhase) or 0
		local strokeT = state.Stroking and (0.5 - 0.5 * math.cos(state.StrokePhase)) or 0.5
		local strokePull = state.Stroking and (strokeT - 0.5) * 2 or 0
		local motionActive = (MotionDrive and MotionDrive.State == state) and true or false
		local baseAngle = math.rad(-5 + (state.SmoothBase + 5) * s)
		local bend = motionActive and 0 or math.rad(-50 + (state.SmoothBend + 50) * s)
		local baseLen = (0.42 + 0.63 * s) * (state.LenScale or 1)
		local width = (0.17 + 0.12 * s) * (state.GirthScale or 1) * (1 - 0.07 * strokePull)
		local pitch
		local roll
		if motionActive then
			pitch = baseAngle
			roll = 0
		else
			pitch = baseAngle + math.clamp(state.PitchSpring.Position, -0.5, 0.5) - strokePull * 0.04
			roll = (math.clamp(state.RollSpring.Position, -0.45, 0.45) + strokeSway * 0.07) * 0.8
		end

		local lenA = baseLen * 0.48 * (1 + 0.05 * strokePull)
		local lenB = baseLen * 0.52 * (1 + 0.38 * strokePull)
		local driveThrust = (MotionDrive and MotionDrive.State == state) and MotionDrive.Thrust or 0
		state.StemA.Size = Vector3.new(width, width, lenA)
		state.StemAJoint.C0 = CFrame.new(basePoint + Vector3.new(0, 0, -0.32 * driveThrust))
			* CFrame.Angles(pitch + driveThrust * 0.2, 0, roll)
			* CFrame.new(0, 0, -lenA / 2)

		local widthB = width * 0.95
		local overlap = width * 0.12
		local pivotZ = -(lenA / 2 - overlap)
		state.StemJoint.Size = Vector3.new(width * 0.97, width * 0.97, width * 0.97)
		state.StemJointJoint.C0 = CFrame.new(0, 0, pivotZ)
		state.StemB.Size = Vector3.new(widthB, widthB, lenB)
		state.StemBJoint.C0 = CFrame.new(0, 0, pivotZ) * CFrame.Angles(bend, 0, 0) * CFrame.new(0, 0, -lenB / 2)

		local rootBaseWidth = width * 1.14
		local rootBaseLength = width * 1.2
		state.RootBase.Size = Vector3.new(rootBaseWidth, rootBaseWidth, rootBaseLength)
		state.RootBaseJoint.C0 = CFrame.new(0, 0, lenA / 2 - rootBaseLength * 0.42)

		local front = lenB / 2
		local neckWidth = width * 0.9
		state.Neck.Size = Vector3.new(neckWidth, neckWidth, width * 0.6)
		state.NeckJoint.C0 = CFrame.new(0, 0, -(front - width * 0.08))

		local glansLength = width * 0.95
		local glansWidth = width * 1.04
		state.Glans.Size = Vector3.new(glansWidth, glansWidth, glansLength)
		state.GlansJoint.C0 = CFrame.new(0, 0, -(front + glansLength * 0.26))

		local ridgeLength = width * 0.16
		local ridgeWidth = width * 1.24
		state.Ridge.Size = Vector3.new(ridgeWidth, ridgeWidth, ridgeLength)
		state.RidgeJoint.C0 = CFrame.new(0, 0, -(front + glansLength * 0.02))

		local tipLength = width * 0.6
		local tipWidth = width * 0.72
		state.GlansTip.Size = Vector3.new(tipWidth, tipWidth, tipLength)
		state.GlansTipJoint.C0 = CFrame.new(0, 0, -(front + glansLength * 0.8))

		if state.Uncut then
			local hoodWidth = width * 1.22
			local hoodLength = width * 1.2
			state.Hood.Size = Vector3.new(hoodWidth, hoodWidth, hoodLength)
			state.HoodJoint.C0 = CFrame.new(0, 0, -(front + width * 0.36))

			local hoodTipWidth = width * 0.88
			local hoodTipLength = width * 0.85
			state.HoodTip.Size = Vector3.new(hoodTipWidth, hoodTipWidth, hoodTipLength)
			state.HoodTipJoint.C0 = CFrame.new(0, 0, -(front + width * 0.93))

			local hoodRimWidth = width * 0.62
			local hoodRimLength = width * 0.5
			state.HoodRim.Size = Vector3.new(hoodRimWidth, hoodRimWidth, hoodRimLength)
			state.HoodRimJoint.C0 = CFrame.new(0, 0, -(front + width * 1.18))
		end

		if state.Stroking and #state.ArmJoints == 0 then
			state.ArmRetry = (state.ArmRetry or 0) - dt
			if state.ArmRetry <= 0 then
				state.ArmRetry = 0.4
				pcall(refreshStrokeArms, state)
			end
		end
		local posing = state.Stroking and not state.PantsOn and #state.ArmJoints > 0
		if posing then
			local firstArm = state.ArmJoints[1]
			local hasElbow = firstArm and firstArm.Elbow ~= nil
			local startZ = hasElbow and -(front - lenB * 0.35) or -(front - lenB * 0.12)
			local endZ = -(front + width * 0.9)
			local gripZ = startZ + (endZ - startZ) * strokeT
			local stemBCF = state.StemB.CFrame
			for _, arm in ipairs(state.ArmJoints) do
				local target = (stemBCF * CFrame.new(arm.Side * width * 0.5, 0, gripZ)).Position
				solveArmTo(arm, target)
			end
			state.ArmPosed = true
		elseif state.ArmPosed then
			restoreArms(state)
		end

		if PullAction and PullAction.State == state then
			local action = PullAction
			local targetModel = action.Model
			if not (targetModel and targetModel.Parent) then
				restoreArms(state)
				PullAction = nil
			else
				local elapsed = os.clock() - action.Start
				if elapsed >= action.Duration then
					restoreArms(state)
					PullAction = nil
				else
					local pelvisPart = targetModel:FindFirstChild("LowerTorso")
						or targetModel:FindFirstChild("UpperTorso")
						or targetModel:FindFirstChild("Torso")
					if pelvisPart and pelvisPart:IsA("BasePart") then
						local function smooth(u)
							u = math.clamp(u, 0, 1)
							return u * u * (3 - 2 * u)
						end
						for _, arm in ipairs(state.AllArms or state.ArmJoints) do
							local side = arm.Side
							local legNames = side == 1 and { "RightUpperLeg", "Right Leg" } or { "LeftUpperLeg", "Left Leg" }
							local legPart = targetModel:FindFirstChild(legNames[1]) or targetModel:FindFirstChild(legNames[2])
							local hipPoint = (pelvisPart.CFrame * CFrame.new(side * pelvisPart.Size.X * 0.44, -pelvisPart.Size.Y * 0.3, -pelvisPart.Size.Z * 0.32)).Position
							local lowPoint
							if legPart and legPart:IsA("BasePart") then
								lowPoint = (legPart.CFrame * CFrame.new(side * legPart.Size.X * 0.42, -legPart.Size.Y * 0.34, -legPart.Size.Z * 0.12)).Position
							else
								lowPoint = hipPoint - Vector3.new(0, 1.2, 0)
							end
							local origin = (arm.Part0.CFrame * arm.BaseC0).Position
							local point
							if elapsed < action.ReachTime then
								local a = smooth(elapsed / action.ReachTime)
								point = origin:Lerp(hipPoint, a)
							elseif elapsed < action.ReachTime + action.PullTime then
								local p = smooth((elapsed - action.ReachTime) / action.PullTime)
								point = hipPoint:Lerp(lowPoint, p)
							else
								local r = smooth((elapsed - action.ReachTime - action.PullTime) / action.ReturnTime)
								point = lowPoint:Lerp(origin, r)
							end
							solveArmTo(arm, point)
						end
						state.ArmPosed = true
					end
				end
			end
		end

		local fakeHand = state.StrokeHand
		local fakeArm = state.StrokeArm
		if fakeHand and fakeHand.Parent and state.StrokeHandJoint then
			if state.Stroking and not state.PantsOn and #state.ArmJoints == 0 and #(state.DirectArms or {}) == 0 then
				local sZ = -(front - lenB * 0.35)
				local eZ = -(front + width * 0.9)
				local gZ = sZ + (eZ - sZ) * strokeT
				state.StrokeHandJoint.C0 = CFrame.new(width * 0.34, -0.02, gZ) * CFrame.Angles(math.rad(8), 0, math.rad(15))
				fakeHand.Transparency = 0
				if fakeArm and fakeArm.Parent and state.StrokeArmJoint then
					state.StrokeArmJoint.C0 = CFrame.new(width * 0.55, -0.55, gZ + 0.95)
						* CFrame.Angles(math.rad(-35), 0, math.rad(-18))
					fakeArm.Transparency = 0
				end
			else
				fakeHand.Transparency = 1
				if fakeArm then
					fakeArm.Transparency = 1
				end
			end
		end

		local swayX = math.clamp(state.SwaySpring.Position, -1.4, 1.4) * 0.3
		local bounceY = math.clamp(state.BounceSpring.Position, -1.2, 1.2) * 0.26
		local swayAngle = swayX * 1.5
		for _, pod in ipairs(state.Pods) do
			if motionActive then
				pod.Joint.C0 = CFrame.new(pod.Offset + Vector3.new(driveThrust * 0.05, driveThrust * 0.07, -driveThrust * 0.12))
					* CFrame.Angles(driveThrust * 0.5, 0, driveThrust * 0.18)
			else
				pod.Joint.C0 = CFrame.new(pod.Offset + Vector3.new(swayX, bounceY, 0)) * CFrame.Angles(bounceY * 1.4, 0, swayAngle)
			end
		end

	end
	state.Update(0)
	table.insert(ExtraList, state)
	return state
end

local function RemoveExtra(state)
	if state.ArmPosed then
		for _, arm in ipairs(state.ArmJoints or {}) do
			if arm.Joint then
				arm.Joint.C0 = arm.BaseC0
			end
			if arm.Elbow and arm.BaseElbowC0 then
				arm.Elbow.C0 = arm.BaseElbowC0
			end
		end
		state.ArmPosed = false
	end
	for i = #ExtraList, 1, -1 do
		if ExtraList[i] == state then
			table.remove(ExtraList, i)
		end
	end
	if state.Model then
		state.Model:SetAttribute("BB_Extra", nil)
	end
	if state.ExtraModel then
		state.ExtraModel:Destroy()
	end
end

local NutGravity = 196.2

local function ropeCFrame(pos, dir)
	if dir.Magnitude < 1e-4 then
		dir = Vector3.new(0, 0, 1)
	end
	return CFrame.lookAt(pos, pos + dir.Unit)
end

local function settleDrop(drop, character)
	task.spawn(function()
		local start = os.clock()
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local thickness = math.min(drop.Size.Y, drop.Size.Z)
		while drop.Parent and os.clock() - start < 5 do
			local vel = drop.AssemblyLinearVelocity
			if vel.Magnitude > 2 then
				drop.CFrame = ropeCFrame(drop.Position, vel)
			end
			params.FilterDescendantsInstances = { drop, character }
			local p = drop.Position
			local hit = workspace:Raycast(p, Vector3.new(0, -40, 0), params)
			if hit and (p.Y - hit.Position.Y) <= thickness + 0.3 then
				local slide = Vector3.new(vel.X, 0, vel.Z) * 0.05
				local x = hit.Position.X + slide.X
				local z = hit.Position.Z + slide.Z
				local y = hit.Position.Y + thickness * 0.5 + 0.01
				local hdir = Vector3.new(vel.X, 0, vel.Z)
				if hdir.Magnitude < 0.5 then
					hdir = Vector3.new(drop.CFrame.RightVector.X, 0, drop.CFrame.RightVector.Z)
				end
				drop.Anchored = true
				drop.CFrame = ropeCFrame(Vector3.new(x, y, z), hdir)
				return
			end
			task.wait(0.04)
		end
		if drop and drop.Parent then
			drop:Destroy()
		end
	end)
end

local function Nut(state)
	if not (state and state.ExtraModel) or state.PantsOn then
		return
	end
	local stemB = state.StemB
	if not (stemB and stemB.Parent) then
		return
	end
	local width = stemB.Size.X / 0.95
	local front = stemB.Size.Z / 2
	local origin = (stemB.CFrame * CFrame.new(0, 0, -(front + width * 0.9))).Position
	local dir = ((stemB.CFrame * CFrame.new(0, 0, -1)).Position - stemB.CFrame.Position).Unit
	local horiz = Vector3.new(dir.X, 0, dir.Z)
	if horiz.Magnitude < 0.2 then
		local look = state.Pelvis.CFrame.LookVector
		horiz = Vector3.new(look.X, 0, look.Z)
	end
	horiz = horiz.Unit

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { state.Model }
	local probe = Vector3.new(origin.X + horiz.X * 3, origin.Y + 0.5, origin.Z + horiz.Z * 3)
	local hit = workspace:Raycast(probe, Vector3.new(0, -80, 0), rayParams)
	local floorPos = hit and hit.Position or Vector3.new(probe.X, origin.Y - 4, probe.Z)

	local poolPart = state.PoolPart
	local sameSpot = false
	if state.PoolFloor then
		local dx = state.PoolFloor.X - floorPos.X
		local dz = state.PoolFloor.Z - floorPos.Z
		sameSpot = (dx * dx + dz * dz) < 20
	end
	local poolRadius
	if poolPart and poolPart.Parent and state.PoolFloor and sameSpot then
		poolRadius = math.min((state.PoolRadius or 0.5) + 0.34, 3.6)
		state.PoolRadius = poolRadius
		local newHeight = 0.07 + poolRadius * 0.022
		local newCF = CFrame.new(state.PoolFloor + Vector3.new(0, 0.03 + newHeight * 0.5, 0)) * CFrame.Angles(0, 0, math.rad(90))
		TweenService:Create(poolPart, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = Vector3.new(newHeight, poolRadius * 2, poolRadius * 2),
			CFrame = newCF,
		}):Play()
	else
		poolRadius = 0.55
		state.PoolRadius = poolRadius
		state.PoolFloor = floorPos
		local pool = Instance.new("Part")
		pool.Name = "Pool"
		pool.Shape = Enum.PartType.Cylinder
		local h = 0.07 + poolRadius * 0.022
		pool.Size = Vector3.new(h, poolRadius * 2, poolRadius * 2)
		pool.CFrame = CFrame.new(floorPos + Vector3.new(0, 0.03 + h * 0.5, 0)) * CFrame.Angles(0, 0, math.rad(90))
		pool.Color = Color3.fromRGB(245, 246, 250)
		pool.Material = Enum.Material.SmoothPlastic
		pool.Transparency = 0.05
		pool.Anchored = true
		pool.CanCollide = false
		pool.CanTouch = false
		pool.CanQuery = false
		pool.Parent = workspace
		state.PoolPart = pool
	end

	state.Drops = state.Drops or {}
	local drops = state.Drops
	for i = 1, 18 do
		local streak = Instance.new("Part")
		streak.Name = "Stream"
		streak.Shape = Enum.PartType.Ball
		local thick
		local stretch
		if i <= 4 then
			thick = 0.075 + math.random() * 0.025
			stretch = 1.4 + math.random() * 0.9
		else
			thick = 0.04 + math.random() * 0.045
			stretch = 0.7 + math.random() * 1.1
		end
		streak.Size = Vector3.new(thick, thick, stretch)
		streak.Color = Color3.fromRGB(244, 246, 252)
		streak.Material = Enum.Material.SmoothPlastic
		streak.Transparency = 0.06 + math.random() * 0.1
		streak.CanCollide = false
		streak.CanTouch = false
		streak.CanQuery = false
		streak.Massless = true
		streak.Position = origin
		streak.Parent = workspace
		local speed = 9 + i * 0.7 + math.random() * 4
		local vel = dir * speed
			+ Vector3.new((math.random() - 0.5) * 1.8, 1 + math.random() * 2.5, (math.random() - 0.5) * 1.8)
		streak.CFrame = ropeCFrame(origin, vel)
		streak.AssemblyLinearVelocity = vel
		table.insert(drops, streak)
		if #drops > 220 then
			local old = table.remove(drops, 1)
			if old and old.Parent then
				old:Destroy()
			end
		end
		settleDrop(streak, state.Model)
	end
end

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

while not LocalPlayer do
	Players.ChildAdded:Wait()
	LocalPlayer = Players.LocalPlayer
end

local UserInputService = game:GetService("UserInputService")
local RaiseKey = Enum.KeyCode.G
if typeof(Settings.RaiseKey) == "EnumItem" then
	RaiseKey = Settings.RaiseKey
elseif Settings.RaiseKey then
	local ok, key = pcall(function()
		return Enum.KeyCode[Settings.RaiseKey]
	end)
	if ok and key then
		RaiseKey = key
	end
end

BBConnections[#BBConnections + 1] = UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if Settings and Settings.NakedOnly then
		return
	end
	if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == RaiseKey then
		for _, state in ipairs(ExtraList) do
			if state.Model == LocalPlayer.Character then
				state.LiftTarget = state.LiftTarget == 1 and 0 or 1
			end
		end
	end
end)

BBConnections[#BBConnections + 1] = RunService.Heartbeat:Connect(function(dt)
	local camera = workspace.CurrentCamera
	local cameraPos = camera and camera.CFrame.Position
	local localChar = LocalPlayer.Character
	for i = #ExtraList, 1, -1 do
		local state = ExtraList[i]
		if state.Pelvis.Parent == nil then
			table.remove(ExtraList, i)
		else
			local skip = false
			local acc = (state._dtAcc or 0) + dt
			if state.Model ~= localChar then
				if state.PantsOn then
					skip = true
					acc = 0
				elseif cameraPos and (state.Pelvis.Position - cameraPos).Magnitude > 120 then
					skip = true
					acc = 0
				else
					state._frameParity = not state._frameParity
					if state._frameParity then
						skip = true
					end
				end
			end
			if not skip then
				state._dtAcc = 0
				state.Update(acc > 0 and acc or dt)
			else
				state._dtAcc = acc
			end
		end
	end
end)

local function JigglePhysics(NewParts) -- I've no idea what is happening here (Deuces)
	local Torso = NewParts.Torso

	local A = NewParts.BJ
	local SJ = NewParts.BJJ

	local OGC0 = SJ.C0
	local OGC02 = A.C0
	local OGY = Torso.Position.Y

	local BRSTSpring = SpringClass.new()
	BRSTSpring.Target = 5
	BRSTSpring.Speed = 10
	BRSTSpring.Damper = 0.2

	local BTTSpring = SpringClass.new()
	BTTSpring.Target = 3
	BTTSpring.Speed = 10
	BTTSpring.Damper = 0.1

	trackConn(RunService.Stepped:Connect(function(_, deltatime)
		if LocalPlayer and LocalPlayer.Character and workspace.CurrentCamera then
			local Camera = workspace.CurrentCamera
			local HRP = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

			if HRP and (HRP.Position - Camera.CFrame.Position).Magnitude < 50 then
				local CURRY = Torso.Position.Y
				local Calculated = OGY - CURRY
				OGY = CURRY
				local extra = NewParts.MotionJiggle or 0
				if extra > 0 then
					Calculated = Calculated + extra * math.sin(os.clock() * 26)
				end
				BRSTSpring:TimeSkip(deltatime)
				BRSTSpring:Impulse(Calculated)

				BTTSpring:TimeSkip(deltatime)
				BTTSpring:Impulse(Calculated)

				SJ.C0 = OGC0
					* CFrame.new(0, -0.02 * (BRSTSpring.Velocity / 10), 0)
					* CFrame.Angles(-10 * math.rad(BRSTSpring.Velocity), 0, 0)
				A.C0 = OGC02
					* CFrame.new(0, -0.05 * (BTTSpring.Velocity / 10), 0)
					* CFrame.Angles(2 * math.rad(BTTSpring.Velocity), 0, 0)
			end
		end
	end))
end

local LocalGender = Settings.Gender == "male" and "male" or "female"

local function guessGender(model)
	local players = game:GetService("Players")
	local player = players:GetPlayerFromCharacter(model)
	if Settings.PlayerGenders and player then
		local ov = Settings.PlayerGenders[player.UserId]
			or Settings.PlayerGenders[tostring(player.UserId)]
			or Settings.PlayerGenders[player.Name]
		if ov then
			local s = string.lower(tostring(ov))
			if s == "male" or s == "m" or s == "boy" or s == "man" then
				return "male"
			elseif s == "female" or s == "f" or s == "girl" or s == "woman" then
				return "female"
			end
		end
	end
	local score = 0
	if model then
		for _, d in ipairs(model:GetDescendants()) do
			local nm = string.lower(d.Name)
			if
				nm:find("skirt")
				or nm:find("dress")
				or nm:find("bikini")
				or nm:find("panties")
				or nm:find("thong")
				or nm:find("leotard")
				or nm:find("swimsuit")
				or nm:find("heels")
				or nm:find("bride")
				or nm:find("female")
				or nm:find("woman")
			then
				score = score + 2
			elseif nm:find("beard") or nm:find("mustache") or nm:find("male") then
				score = score - 2
			end
		end
		local hum = model:FindFirstChildOfClass("Humanoid")
		if hum then
			local function safeNum(obj, names)
				if not obj then
					return nil
				end
				for _, nm in ipairs(names) do
					local ok, val = pcall(function()
						return obj[nm]
					end)
					if ok and type(val) == "number" then
						return val
					end
				end
				return nil
			end
			local ok, desc = pcall(function()
				return hum:GetAppliedDescription()
			end)
			local src = (ok and desc) or hum
			local w = safeNum(src, { "BodyWidthScale", "WidthScale" })
			local depth = safeNum(src, { "BodyDepthScale", "DepthScale" })
			local bt = safeNum(src, { "BodyTypeScale" })
			if w and depth then
				local avg = (w + depth) * 0.5
				if avg <= 0.92 then
					score = score + 1
				elseif avg >= 1.04 then
					score = score - 1
				end
			end
			if bt and bt >= 0.45 then
				score = score + 1
			end
		end
	end
	if score ~= 0 then
		return score > 0 and "female" or "male"
	end
	local id = player and player.UserId or 0
	local h = (id * 2654435761) % 1000 / 1000
	return h > 0.5 and "female" or "male"
end

local function UpdateCharacter(Model, ApplyPhysics)
	local record = CharacterRecords[Model]
	if not record then
		return
	end
	if ApplyPhysics ~= nil then
		record.ApplyPhysics = ApplyPhysics
	end
	if not record.IsLocal and not record.Gender then
		record.Gender = guessGender(Model)
	end
	local otherMale = (not record.IsLocal) and record.Gender == "male"
	local wantRig = ((not record.IsLocal) and not otherMale) or (record.IsLocal and LocalGender == "female")
	local wantExtra = Settings.ShowExtra ~= false and ((record.IsLocal and LocalGender == "male") or otherMale)

	if wantRig and not record.Rig then
		if not record.IsLocal then
			local template, tint = getPantsInfo(Model)
			if not template then
				template, tint = LastPantsTemplate, LastPantsTint
			end
			local waited = 0
			while not template and waited < 6 do
				task.wait(0.25)
				waited = waited + 0.25
				template, tint = getPantsInfo(Model)
				if not template then
					template, tint = LastPantsTemplate, LastPantsTint
				end
			end
			ensurePants(Model, template, tint)
		end
		local NewParts, NewModel = ApplyRig(Model, record.R6)
		record.Rig = NewModel
		record.RigParts = NewParts
		if record.ApplyPhysics then
			JigglePhysics(NewParts)
		end
	elseif not wantRig and record.Rig then
		record.Rig:Destroy()
		record.Rig = nil
		record.RigParts = nil
		for _, hidden in ipairs(record.Hidden) do
			hidden.Part.Transparency = hidden.Transparency
		end
	end

	if not record.IsLocal and Settings.NakedEveryone ~= false then
		if not record.PantsPulled then
			pcall(PullCharacterPants, Model, record)
		end
		if not record.ShirtPulled then
			pcall(PullCharacterShirt, Model, record)
		end
	end

	if wantExtra then
		if not record.Extra then
			record.Extra = AddExtra(Model)
		end
	elseif record.Extra then
		RemoveExtra(record.Extra)
		record.Extra = nil
	end
end

local function SetGender(gender)
	LocalGender = gender == "male" and "male" or "female"
	if Settings then
		Settings.Gender = LocalGender
	end
	local character = LocalPlayer.Character
	if character and CharacterRecords[character] then
		UpdateCharacter(character)
	end
end

local function SetStyle(style)
	LocalStyle = style == "uncut" and "uncut" or "cut"
	if Settings then
		Settings.Style = LocalStyle
	end
	local character = LocalPlayer.Character
	local record = character and CharacterRecords[character]
	if record and record.Extra then
		local old = record.Extra
		local lift = old.Lift
		local liftTarget = old.LiftTarget
		RemoveExtra(old)
		record.Extra = nil
		UpdateCharacter(character)
		if record.Extra then
			record.Extra.Lift = lift
			record.Extra.LiftTarget = liftTarget
			record.Extra.Update(0)
		end
	end
end

local function parseKey(name, default)
	if Settings[name] then
		local ok, key = pcall(function()
			return Enum.KeyCode[Settings[name]]
		end)
		if ok and key then
			return key
		end
	end
	return default
end

local function SetPants(on)
	LocalPants = on
	if Settings then
		Settings.Pants = on
	end
	local character = LocalPlayer.Character
	local record = character and CharacterRecords[character]
	if not (record and record.Extra) then
		return
	end
	if on then
		local old = record.Extra
		local lift = old.Lift
		local liftTarget = old.LiftTarget
		RemoveExtra(old)
		record.Extra = nil
		UpdateCharacter(character)
		if record.Extra then
			record.Extra.Lift = lift
			record.Extra.LiftTarget = liftTarget
			record.Extra.Update(0)
		end
	else
		record.Extra:DropPants()
	end
end

local function ToggleStroke()
	local character = LocalPlayer.Character
	local record = character and CharacterRecords[character]
	if not (record and record.Extra) then
		return
	end
	local extra = record.Extra
	extra.Stroking = not extra.Stroking
	extra.StrokePhase = 0
	if extra.Stroking then
		extra.LiftTarget = 1
		pcall(refreshStrokeArms, extra)
		local first = extra.ArmJoints and extra.ArmJoints[1]
		local totalM6 = 0
		local m6names = {}
		if #(extra.AllArms or {}) == 0 and extra.Model then
			for _, d in ipairs(extra.Model:GetDescendants()) do
				if isPoseJoint(d) then
					totalM6 = totalM6 + 1
					if #m6names < 10 then
						table.insert(m6names, tostring(d.Name) .. "->" .. tostring(d.Part0 and d.Part0.Name) .. "/" .. tostring(d.Part1 and d.Part1.Name))
					end
				end
			end
		end
		warn(
			"[BB] stroke arms="
				.. tostring(#(extra.AllArms or {}))
				.. " chosen="
				.. tostring(first and (first.Joint and first.Joint.Name or "?") or "none")
				.. " part="
				.. tostring(first and first.Joint and first.Joint.Part1 and first.Joint.Part1.Name or "?")
				.. " elbow="
				.. tostring(first and first.Elbow and first.Elbow.Name or "none")
				.. " m6="
				.. tostring(totalM6)
				.. " list="
				.. table.concat(m6names, ";")
		)
		if extra.PantsOn then
			pcall(function()
				extra:DropPants()
			end)
		end
	else
		extra.LiftTarget = 0
	end
end

local function SetPose(name)
	LocalPose = name
	if Settings then
		Settings.Pose = name
	end
	local base, bend = poseParams(name)
	for _, state in ipairs(ExtraList) do
		state.PoseBase = base
		state.PoseBend = bend
	end
end

local GenderKey = parseKey("GenderKey", Enum.KeyCode.B)
local StyleKey = parseKey("StyleKey", Enum.KeyCode.C)
local PantsKey = parseKey("PantsKey", Enum.KeyCode.P)
local StrokeKey = parseKey("StrokeKey", Enum.KeyCode.J)
local PoseKey = parseKey("PoseKey", Enum.KeyCode.H)
local NutKey = parseKey("NutKey", Enum.KeyCode.N)
local PullKey = parseKey("PullKey", Enum.KeyCode.E)
local MissionaryKey = parseKey("MissionaryKey", Enum.KeyCode.F)
local BlowjobKey = parseKey("BlowjobKey", Enum.KeyCode.T)
local RideKey = parseKey("RideKey", Enum.KeyCode.R)
local MissionaryPosKey = parseKey("MissionaryPosKey", Enum.KeyCode.M)
local StandingKey = parseKey("StandingKey", Enum.KeyCode.X)
local ShirtKey = parseKey("ShirtKey", Enum.KeyCode.Q)

local ActiveMotion = nil
local JointNames = {
	"LeftHip",
	"RightHip",
	"LeftKnee",
	"RightKnee",
	"LeftShoulder",
	"RightShoulder",
	"LeftElbow",
	"RightElbow",
	"Neck",
	"Left Hip",
	"Right Hip",
	"Left Shoulder",
	"Right Shoulder",
}

local function captureJoints(model)
	local map = {}
	for _, name in ipairs(JointNames) do
		if not map[name] then
			for _, d in ipairs(model:GetDescendants()) do
				if isPoseJoint(d) and d.Name == name then
					map[name] = { Joint = d, C0 = d.C0 }
					break
				end
			end
		end
	end
	return map
end

local function makeArmEntries(model)
	local entries = {}
	for _, desc in ipairs(model:GetDescendants()) do
		if isPoseJoint(desc) and desc.Part0 and desc.Part1 then
			local side = nil
			if desc.Name == "Right Shoulder" or desc.Name == "RightShoulder" then
				side = 1
			elseif desc.Name == "Left Shoulder" or desc.Name == "LeftShoulder" then
				side = -1
			end
			if side then
				local upper = desc.Part1
				local entry = {
					Joint = desc,
					BaseC0 = desc.C0,
					Part0 = desc.Part0,
					Side = side,
					Upper = upper,
					UpperLength = upper.Size.Y,
					LowerLength = 0,
				}
				local elbowName = side == 1 and "RightElbow" or "LeftElbow"
				local elbow = upper:FindFirstChild(elbowName)
				if elbow and isPoseJoint(elbow) and elbow.Part1 then
					entry.Elbow = elbow
					entry.BaseElbowC0 = elbow.C0
					entry.Lower = elbow.Part1
					entry.LowerLength = entry.Lower.Size.Y
					local wristName = side == 1 and "RightWrist" or "LeftWrist"
					local wrist = entry.Lower:FindFirstChild(wristName)
					if wrist and isPoseJoint(wrist) and wrist.Part1 then
						entry.LowerLength = entry.LowerLength + wrist.Part1.Size.Y * 0.5
					end
				end
				table.insert(entries, entry)
			end
		end
	end
	return entries
end

local function setJoint(map, name, offset)
	local entry = map[name]
	if entry and entry.Joint and entry.Joint.Parent then
		entry.Joint.C0 = entry.C0 * offset
	end
end

local function restoreJoints(map)
	for _, entry in pairs(map) do
		if entry.Joint and entry.Joint.Parent then
			entry.Joint.C0 = entry.C0
		end
	end
end

local function collectPartState(model, state)
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and not state[d] then
			state[d] = { Anchored = d.Anchored, CanCollide = d.CanCollide }
		end
	end
end

local function restorePartState(state)
	for part, info in pairs(state) do
		if part and part.Parent then
			part.Anchored = info.Anchored
			part.CanCollide = info.CanCollide
		end
	end
end

local function StopMotion()
	local m = ActiveMotion
	if not m then
		return
	end
	ActiveMotion = nil
	MotionDrive = nil
	restoreJoints(m.TargetJoints)
	restoreJoints(m.LocalJoints)
	if m.TargetArms then
		for _, arm in ipairs(m.TargetArms) do
			if arm.Joint and arm.Joint.Parent then
				arm.Joint.C0 = arm.BaseC0
			end
			if arm.Elbow and arm.BaseElbowC0 and arm.Elbow.Parent then
				arm.Elbow.C0 = arm.BaseElbowC0
			end
		end
	end
	if m.LocalHumanoid then
		m.LocalHumanoid.WalkSpeed = m.OldWalkSpeed or 16
		m.LocalHumanoid.JumpPower = m.OldJumpPower or 50
	end
	if m.TargetRecord and m.TargetRecord.RigParts then
		m.TargetRecord.RigParts.MotionJiggle = 0
	end
	if m.LocalRecord and m.LocalRecord.RigParts then
		m.LocalRecord.RigParts.MotionJiggle = 0
	end
	if m.Extra then
		m.Extra.LiftTarget = m.OldLiftTarget or 0
		for _, arm in ipairs(m.Extra.AllArms or m.Extra.ArmJoints) do
			if arm.Joint then
				arm.Joint.C0 = arm.BaseC0
			end
			if arm.Elbow and arm.BaseElbowC0 then
				arm.Elbow.C0 = arm.BaseElbowC0
			end
		end
		m.Extra.ArmPosed = false
	end
	if m.OriginalTargetCFrame and m.TargetHRP and m.TargetHRP.Parent then
		m.TargetHRP.CFrame = m.OriginalTargetCFrame
	end
	if m.OriginalLocalCFrame and m.LocalRoot and m.LocalRoot.Parent then
		m.LocalRoot.CFrame = m.OriginalLocalCFrame
	end
	for _, info in ipairs({ m.TargetAnimator, m.LocalAnimator }) do
		if info and info.Anim and info.Parent then
			pcall(function()
				info.Anim.Parent = info.Parent
			end)
		end
	end
	if m.FX then
		for _, fx in ipairs(m.FX) do
			if fx then
				fx:Destroy()
			end
		end
	end
	restorePartState(m.LocalParts)
	restorePartState(m.TargetParts)
end

local function StartMotion(kind, targetModel, targetRecord)
	StopMotion()
	local localChar = LocalPlayer.Character
	local localRoot = localChar and (localChar:FindFirstChild("HumanoidRootPart") or localChar:FindFirstChild("UpperTorso") or localChar:FindFirstChild("Torso"))
	local localHum = localChar and localChar:FindFirstChildOfClass("Humanoid")
	local targetHRP = targetModel and targetModel:FindFirstChild("HumanoidRootPart")
	if not (localRoot and localHum and targetHRP) then
		return
	end
	local diff = targetHRP.Position - localRoot.Position
	local H = Vector3.new(diff.X, 0, diff.Z)
	if H.Magnitude < 0.2 then
		local look = localRoot.CFrame.LookVector
		H = Vector3.new(look.X, 0, look.Z)
	end
	H = H.Unit
	local floorY = localRoot.Position.Y - 3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { localChar, targetModel }
	local hit = workspace:Raycast(localRoot.Position, Vector3.new(0, -40, 0), params)
	if hit then
		floorY = hit.Position.Y
	end
	local anchor = Vector3.new(localRoot.Position.X, floorY, localRoot.Position.Z)
	local localRecord = CharacterRecords[localChar]
	local extra = localRecord and localRecord.Extra
	local targetHumForAnim = targetModel:FindFirstChildOfClass("Humanoid")
	local localAnim = localHum:FindFirstChildOfClass("Animator")
	local targetAnim = targetHumForAnim and targetHumForAnim:FindFirstChildOfClass("Animator")
	local localParts = {}
	local targetParts = {}
	collectPartState(localChar, localParts)
	collectPartState(targetModel, targetParts)
	for part in pairs(localParts) do
		if part.Parent then
			part.CanCollide = false
		end
	end
	for part in pairs(targetParts) do
		if part.Parent then
			part.CanCollide = false
		end
	end
	local buttLocal = Vector3.new(0, -0.1, 0.5)
	local shaftReach = 1.52
	local shaftDrop = 0.46
	if targetRecord and targetRecord.RigParts then
		local rp = targetRecord.RigParts
		if rp.LeftCHK and rp.RightCHK and rp.LeftCHK.Parent and rp.RightCHK.Parent then
			local bw = (rp.LeftCHK.Position + rp.RightCHK.Position) * 0.5
			buttLocal = targetHRP.CFrame:PointToObjectSpace(bw)
		end
	else
		local pel = targetModel:FindFirstChild("LowerTorso") or targetModel:FindFirstChild("UpperTorso") or targetModel:FindFirstChild("Torso")
		if pel and pel:IsA("BasePart") then
			local bw = (pel.CFrame * CFrame.new(0, -pel.Size.Y * 0.18, pel.Size.Z * 0.5)).Position
			buttLocal = targetHRP.CFrame:PointToObjectSpace(bw)
		end
	end
	local pelvisLocal = Vector3.zero
	local pelvisSize = Vector3.new(2, 2, 1)
	if extra and extra.Pelvis then
		local pel = extra.Pelvis
		pelvisLocal = localRoot.CFrame:PointToObjectSpace(pel.Position)
		pelvisSize = pel.Size
		shaftReach = (pel.Size.Z * 0.5 - 0.06) + 1.05 + math.abs(pelvisLocal.Z)
		shaftDrop = pel.Size.Y * 0.55
	end
	local localHeadPart = localChar:FindFirstChild("Head")
	local localHeadLocal = Vector3.new(0, 1.2, 0)
	if localHeadPart and localHeadPart:IsA("BasePart") then
		localHeadLocal = localRoot.CFrame:PointToObjectSpace(localHeadPart.Position)
	end
	local headLocal = Vector3.new(0, 1.5, 0)
	local headSize = Vector3.new(1.4, 1.4, 1.4)
	local tHead = targetModel:FindFirstChild("Head")
	if tHead and tHead:IsA("BasePart") then
		headLocal = targetHRP.CFrame:PointToObjectSpace(tHead.Position)
		headSize = tHead.Size
	end
	local motion = {
		Kind = kind,
		Model = targetModel,
		TargetHRP = targetHRP,
		ButtLocal = buttLocal,
		ShaftReach = shaftReach,
		ShaftDrop = shaftDrop,
		PelvisLocal = pelvisLocal,
		PelvisSize = pelvisSize,
		HeadLocal = headLocal,
		HeadSize = headSize,
		LocalHeadLocal = localHeadLocal,
		LocalRoot = localRoot,
		LocalHumanoid = localHum,
		OldWalkSpeed = localHum.WalkSpeed,
		OldJumpPower = localHum.JumpPower,
		Extra = extra,
		OldLiftTarget = extra and extra.LiftTarget or 0,
		H = H,
		Anchor = anchor,
		FloorY = floorY,
		T0 = os.clock(),
		Variant = kind == "blowjob" and 1 or 0,
		TargetJoints = captureJoints(targetModel),
		LocalJoints = captureJoints(localChar),
		TargetArms = makeArmEntries(targetModel),
		LocalParts = localParts,
		TargetParts = targetParts,
		OriginalTargetCFrame = targetHRP.CFrame,
		OriginalLocalCFrame = localRoot.CFrame,
		TargetRecord = targetRecord,
		LocalRecord = localRecord,
		TargetR6 = targetRecord and targetRecord.R6 or false,
		StandHeight = localRoot.Position.Y - floorY,
		LocalAnimator = localAnim and { Anim = localAnim, Parent = localAnim.Parent } or nil,
		TargetAnimator = targetAnim and { Anim = targetAnim, Parent = targetAnim.Parent } or nil,
	}
	ActiveMotion = motion
	pcall(function()
		local lighting = game:GetService("Lighting")
		local cc = Instance.new("ColorCorrectionEffect")
		cc.Name = "BBFX"
		cc.Saturation = 0.18
		cc.Contrast = 0.1
		cc.Brightness = 0.02
		cc.TintColor = Color3.fromRGB(255, 244, 246)
		cc.Parent = lighting
		local blur = Instance.new("BlurEffect")
		blur.Name = "BBFX"
		blur.Size = 1.6
		blur.Parent = lighting
		motion.FX = { cc, blur }
	end)
	if localAnim then
		pcall(function()
			localAnim.Parent = nil
		end)
	end
	if targetAnim then
		pcall(function()
			targetAnim.Parent = nil
		end)
	end
	localRoot.Anchored = true
	targetHRP.Anchored = true
	localHum.WalkSpeed = 0
	localHum.JumpPower = 0
	if extra then
		if extra.PantsOn then
			pcall(function()
				extra:DropPants()
			end)
		end
		extra.LiftTarget = 1
		MotionDrive = { State = extra, Thrust = 0 }
	end
	if targetRecord and not targetRecord.PantsPulled then
		pcall(function()
			PullCharacterPants(targetModel, targetRecord)
		end)
	end
	if targetRecord and targetRecord.RigParts then
		targetRecord.RigParts.MotionJiggle = 0.055
	end
	if localRecord and localRecord.RigParts then
		localRecord.RigParts.MotionJiggle = 0.035
	end
end

local function ToggleMotion(kind)
	if ActiveMotion and ActiveMotion.Kind == kind then
		StopMotion()
		return
	end
	local character = LocalPlayer.Character
	local root = character and (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso"))
	if not root then
		return
	end
	local bestModel, bestRecord, bestDist = nil, nil, 9
	for model, record in pairs(CharacterRecords) do
		if not record.IsLocal and model.Parent then
			local humanoid = model:FindFirstChildOfClass("Humanoid")
			local hrp = model:FindFirstChild("HumanoidRootPart")
			if humanoid and humanoid.Health > 0 and hrp then
				local dist = (hrp.Position - root.Position).Magnitude
				if dist < bestDist then
					bestModel, bestRecord, bestDist = model, record, dist
				end
			end
		end
	end
	if bestModel and bestRecord then
		StartMotion(kind, bestModel, bestRecord)
	end
end

local function spawnNutSplat(target, worldPos, record, origin, forcedPart)
	local best, bestDist = forcedPart, math.huge
	if not best then
		for _, d in ipairs(target:GetDescendants()) do
			if
				d:IsA("BasePart")
				and d.Name ~= "HumanoidRootPart"
				and d.Name ~= "NutMark"
				and d.Name ~= "Stream"
				and d.Transparency < 0.95
				and math.min(d.Size.X, d.Size.Y, d.Size.Z) > 0.08
			then
				local dist = (d.Position - worldPos).Magnitude
				if dist < bestDist then
					best, bestDist = d, dist
				end
			end
		end
	end
	if not best then
		return
	end
	local dir = (origin or worldPos) - best.Position
	if dir.Magnitude < 0.01 then
		dir = worldPos - best.Position
	end
	if dir.Magnitude < 0.01 then
		dir = Vector3.new(0, 1, 0)
	end
	dir = dir.Unit
	local hx, hy, hz = best.Size.X * 0.5, best.Size.Y * 0.5, best.Size.Z * 0.5
	local support = math.sqrt((dir.X * hx) ^ 2 + (dir.Y * hy) ^ 2 + (dir.Z * hz) ^ 2)
	local surfacePos = best.Position + dir * (support * 0.9)
	local splat = Instance.new("Part")
	splat.Name = "NutMark"
	splat.Shape = Enum.PartType.Ball
	splat.Size = Vector3.new(0.22 + math.random() * 0.24, 0.22 + math.random() * 0.24, 0.07 + math.random() * 0.05)
	splat.Color = Color3.fromRGB(246, 247, 252)
	splat.Material = Enum.Material.SmoothPlastic
	splat.Transparency = 0.02
	splat.CanCollide = false
	splat.CanTouch = false
	splat.CanQuery = false
	splat.Massless = true
	splat.Anchored = false
	splat.Parent = best
	splat.CFrame = CFrame.lookAt(surfacePos, surfacePos + dir)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = splat
	weld.Part1 = best
	weld.Parent = splat
	if record then
		record.NutMarks = record.NutMarks or {}
		table.insert(record.NutMarks, splat)
		if #record.NutMarks > 60 then
			local old = table.remove(record.NutMarks, 1)
			if old then
				old:Destroy()
			end
		end
	end
end

local function NutOnTarget(state, motion)
	local stemB = state and state.StemB
	if not (stemB and stemB.Parent) then
		return
	end
	local target = motion.Model
	if not (target and target.Parent) then
		return
	end
	local head = target:FindFirstChild("Head")
	local body = target:FindFirstChild("UpperTorso") or target:FindFirstChild("LowerTorso") or target:FindFirstChild("Torso")
	local aimPoint
	if motion.Kind == "doggy" or motion.Kind == "standing" then
		aimPoint = motion.TargetHRP.CFrame * ((motion.ButtLocal or Vector3.new(0, -0.1, 0.5)) + Vector3.new(0, 0.12, 0))
	elseif motion.Kind == "blowjob" or motion.Kind == "riding" then
		aimPoint = (head or body or target).Position
	else
		aimPoint = (body or head or target).Position
	end
	if not aimPoint then
		return
	end
	local origin = stemB.CFrame.Position
	if (aimPoint - origin).Magnitude < 0.05 then
		return
	end
	local dir = (aimPoint - origin).Unit
	local record = motion.TargetRecord
	for i = 1, 10 do
		local streak = Instance.new("Part")
		streak.Name = "Stream"
		streak.Shape = Enum.PartType.Ball
		local thick = 0.045 + math.random() * 0.035
		streak.Size = Vector3.new(thick, thick, 0.35 + math.random() * 0.45)
		streak.Color = Color3.fromRGB(246, 247, 252)
		streak.Material = Enum.Material.SmoothPlastic
		streak.Transparency = 0.05
		streak.CanCollide = false
		streak.CanTouch = false
		streak.CanQuery = false
		streak.Massless = true
		streak.Anchored = true
		streak.CFrame = ropeCFrame(origin, dir)
		streak.Parent = workspace
		local targetPoint = aimPoint + Vector3.new((math.random() - 0.5) * 0.28, (math.random() - 0.5) * 0.22, (math.random() - 0.5) * 0.28)
		local startPos = origin
		task.spawn(function()
			local start = os.clock()
			while streak.Parent and os.clock() - start < 2 do
				local alpha = math.clamp((os.clock() - start) / 0.16, 0, 1)
				local pos = startPos:Lerp(targetPoint, alpha)
				streak.CFrame = ropeCFrame(pos, targetPoint - startPos)
				if alpha >= 1 then
					break
				end
				RunService.Heartbeat:Wait()
			end
			if streak.Parent then
				spawnNutSplat(target, targetPoint, record, origin)
				streak:Destroy()
			end
		end)
	end
end

local function NutOnOther(state, target, record)
	local stemB = state and state.StemB
	if not (stemB and stemB.Parent) then
		return
	end
	local origin = stemB.CFrame.Position
	local best, bestDist = nil, math.huge
	for _, d in ipairs(target:GetDescendants()) do
		if
			d:IsA("BasePart")
			and d.Name ~= "HumanoidRootPart"
			and d.Name ~= "NutMark"
			and d.Name ~= "Stream"
			and d.Transparency < 0.95
			and math.min(d.Size.X, d.Size.Y, d.Size.Z) > 0.08
		then
			local dist = (d.Position - origin).Magnitude - math.max(d.Size.X, d.Size.Y, d.Size.Z) * 0.5
			if dist < bestDist then
				best, bestDist = d, dist
			end
		end
	end
	if not best then
		return
	end
	local toMe = origin - best.Position
	if toMe.Magnitude < 0.01 then
		toMe = Vector3.new(0, 1, 0)
	end
	toMe = toMe.Unit
	local tangent1 = toMe:Cross(Vector3.new(0, 1, 0))
	if tangent1.Magnitude < 0.1 then
		tangent1 = toMe:Cross(Vector3.new(1, 0, 0))
	end
	tangent1 = tangent1.Unit
	local tangent2 = toMe:Cross(tangent1).Unit
	local span = math.max(best.Size.X, best.Size.Y, best.Size.Z) * 0.32
	for i = 1, 14 do
		local lateral = tangent1 * ((math.random() - 0.5) * 2 * span) + tangent2 * ((math.random() - 0.5) * 2 * span)
		local targetPoint = best.Position + toMe * 0.05 + lateral
		if (targetPoint - origin).Magnitude < 0.25 then
			targetPoint = targetPoint + Vector3.new(0, 0.5, 0)
		end
		local streak = Instance.new("Part")
		streak.Name = "Stream"
		streak.Shape = Enum.PartType.Ball
		local thick = 0.045 + math.random() * 0.035
		streak.Size = Vector3.new(thick, thick, 0.35 + math.random() * 0.45)
		streak.Color = Color3.fromRGB(246, 247, 252)
		streak.Material = Enum.Material.SmoothPlastic
		streak.Transparency = 0.05
		streak.CanCollide = false
		streak.CanTouch = false
		streak.CanQuery = false
		streak.Massless = true
		streak.Anchored = true
		streak.CFrame = ropeCFrame(origin, targetPoint - origin)
		streak.Parent = workspace
		local startPos = origin
		task.spawn(function()
			local start = os.clock()
			while streak.Parent and os.clock() - start < 2 do
				local alpha = math.clamp((os.clock() - start) / 0.16, 0, 1)
				local pos = startPos:Lerp(targetPoint, alpha)
				streak.CFrame = ropeCFrame(pos, targetPoint - startPos)
				if alpha >= 1 then
					break
				end
				RunService.Heartbeat:Wait()
			end
			if streak.Parent then
				spawnNutSplat(target, targetPoint, record, origin, best)
				streak:Destroy()
			end
		end)
	end
end

local VoiceCache = {}
local function playVoiceSound()
	local ids = Settings.VoiceIds
	if type(ids) == "table" and #ids > 0 then
		local id = ids[math.random(1, #ids)]
		local clean = tostring(id):gsub("%D", "")
		if clean ~= "" then
			local s = Instance.new("Sound")
			s.SoundId = "rbxassetid://" .. clean
			s.Volume = 0.85
			s.Parent = workspace
			s:Play()
			task.delay(8, function()
				if s then
					s:Destroy()
				end
			end)
			return true
		end
	end
	local url = Settings.VoiceUrl
	if type(url) == "string" and url ~= "" and writefile and getcustomasset then
		local asset = VoiceCache[url]
		if not asset then
			local ok, data = pcall(function()
				return game:HttpGet(url)
			end)
			if ok and data then
				local ext = url:match("%.([%w]+)$") or "mp3"
				local path = "bb_voice." .. ext
				local wrote = pcall(writefile, path, data)
				if wrote then
					local ok2, res = pcall(getcustomasset, path)
					if ok2 and res then
						asset = res
						VoiceCache[url] = res
					end
				end
			end
		end
		if asset then
			local s = Instance.new("Sound")
			s.SoundId = asset
			s.Volume = 0.85
			s.Parent = workspace
			s:Play()
			task.delay(8, function()
				if s then
					s:Destroy()
				end
			end)
			return true
		end
	end
	return false
end

local function alignR6Legs(m, pitchAngle, extraAngle)
	if not m.TargetR6 then
		return
	end
	local axis = m.H:Cross(Vector3.new(0, 1, 0))
	if axis.Magnitude < 0.01 then
		axis = Vector3.xAxis
	end
	axis = axis.Unit
	local rot = CFrame.fromAxisAngle(axis, -pitchAngle + (extraAngle or 0))
	for _, name in ipairs({ "Left Hip", "Right Hip" }) do
		local entry = m.TargetJoints[name]
		if entry and entry.Joint and entry.Joint.Parent then
			local joint = entry.Joint
			local p0 = joint.Part0
			if p0 and p0.Parent then
				local baseWorld = p0.CFrame * entry.C0 * joint.C1:Inverse()
				local pivot = (p0.CFrame * entry.C0).Position
				local rotatedWorld = CFrame.new(pivot) * rot * CFrame.new(-pivot) * baseWorld
				joint.C0 = p0.CFrame:Inverse() * rotatedWorld * joint.C1
			end
		end
	end
end

local function findLimb(model, names)
	for _, name in ipairs(names) do
		local part = model:FindFirstChild(name)
		if part and part:IsA("BasePart") then
			return part
		end
	end
	return nil
end

RunService:BindToRenderStep("BBMotion", Enum.RenderPriority.Last.Value, function(dt)
	local m = ActiveMotion
	if not m then
		return
	end
	local target = m.Model
	local localChar = LocalPlayer.Character
	if not (target and target.Parent and localChar and localChar.Parent and m.LocalRoot.Parent and m.TargetHRP.Parent) then
		StopMotion()
		return
	end
	local targetHum = target:FindFirstChildOfClass("Humanoid")
	if not targetHum or targetHum.Health <= 0 then
		StopMotion()
		return
	end
	local t = os.clock() - m.T0
	local H = m.H
	local anchor = m.Anchor
	local floorY = m.FloorY
	local side = Vector3.new(-H.Z, 0, H.X)
	local up = Vector3.new(0, 1, 0)

	if Settings.SexSounds ~= false then
		if not m.NextVoice then
			m.NextVoice = os.clock() + 0.5
		end
		if os.clock() >= m.NextVoice then
			playVoiceSound()
			m.NextVoice = os.clock() + 0.85 + math.random() * 0.6
		end
	end

	local armNames = {
		LeftUpperArm = true,
		LeftLowerArm = true,
		LeftHand = true,
		RightUpperArm = true,
		RightLowerArm = true,
		RightHand = true,
		["Left Arm"] = true,
		["Right Arm"] = true,
	}
	for _, d in ipairs(localChar:GetDescendants()) do
		if d:IsA("BasePart") and armNames[d.Name] then
			pcall(function()
				d.LocalTransparencyModifier = 0
			end)
		end
	end
	if m.Extra and m.Extra.ExtraModel then
		for _, d in ipairs(m.Extra.ExtraModel:GetDescendants()) do
			if d:IsA("BasePart") then
				pcall(function()
					d.LocalTransparencyModifier = 0
				end)
			end
		end
	end

	if m.Kind == "doggy" then
		local thrust = math.sin(t * 5.2)
		if MotionDrive then
			MotionDrive.Thrust = thrust * 1.15
		end
		local standH = m.StandHeight or 3.0
		local localPos = anchor + H * (-0.04 + 0.1 * thrust) + Vector3.new(0, standH, 0)
		local rootCF = CFrame.lookAt(localPos, localPos + H)
		m.LocalRoot.CFrame = rootCF
		local pLoc = m.PelvisLocal or Vector3.zero
		local pSize = m.PelvisSize or Vector3.new(2, 2, 1)
		local tipLocal = pLoc + Vector3.new(0, -pSize.Y * 0.55, -(pSize.Z * 0.5 - 0.06) - 1.05)
		local tipWorld = localPos + rootCF:VectorToWorldSpace(tipLocal)
		local desiredButt = tipWorld - H * 0.26
		local targetPitch = -0.92 + thrust * 0.03
		local rotCF = CFrame.lookAt(Vector3.zero, H) * CFrame.Angles(targetPitch, 0, 0)
		local baseCF = CFrame.new(anchor + H * 1.7 + Vector3.new(0, 2.1, 0)) * rotCF
		local delta = desiredButt - (baseCF * (m.ButtLocal or Vector3.new(0, -0.1, 0.5)))
		local aligned = CFrame.new(baseCF.Position + delta) * rotCF
		local rock = H * (0.09 * thrust) + Vector3.new(0, 0.035 * math.sin(t * 10.4), 0)
		m.TargetHRP.CFrame = CFrame.new(aligned.Position + rock) * (aligned - aligned.Position)
		alignR6Legs(m, targetPitch)

		setJoint(m.TargetJoints, "LeftHip", CFrame.Angles(1.0, 0, -0.28))
		setJoint(m.TargetJoints, "RightHip", CFrame.Angles(1.0, 0, 0.28))
		setJoint(m.TargetJoints, "Left Hip", CFrame.Angles(1.0, 0, -0.28))
		setJoint(m.TargetJoints, "Right Hip", CFrame.Angles(1.0, 0, 0.28))
		setJoint(m.TargetJoints, "LeftKnee", CFrame.Angles(-0.5, 0, 0))
		setJoint(m.TargetJoints, "RightKnee", CFrame.Angles(-0.5, 0, 0))
		setJoint(m.TargetJoints, "LeftShoulder", CFrame.Angles(0.95, 0, -0.15))
		setJoint(m.TargetJoints, "RightShoulder", CFrame.Angles(0.95, 0, 0.15))
		setJoint(m.TargetJoints, "Left Shoulder", CFrame.Angles(0.95, 0, -0.15))
		setJoint(m.TargetJoints, "Right Shoulder", CFrame.Angles(0.95, 0, 0.15))
		setJoint(m.TargetJoints, "LeftElbow", CFrame.Angles(-0.35, 0, 0))
		setJoint(m.TargetJoints, "RightElbow", CFrame.Angles(-0.35, 0, 0))
		setJoint(m.TargetJoints, "Neck", CFrame.Angles(-0.3 + thrust * 0.04, 0, 0))

		if m.Extra then
			m.Extra.ArmPosed = true
			for _, arm in ipairs(m.Extra.AllArms or m.Extra.ArmJoints) do
				local buttPoint = m.TargetHRP.CFrame * ((m.ButtLocal or Vector3.new(0, -0.1, 0.5)) + Vector3.new(arm.Side * 0.32, 0.05, 0.04))
				solveArmTo(arm, buttPoint)
			end
		end
	elseif m.Kind == "blowjob" then
		local bob = math.sin(t * 6.4)
		local suck = 0.5 - 0.5 * math.cos(t * 6.4)
		if MotionDrive then
			MotionDrive.Thrust = bob * 0.35
		end
		local standH = m.StandHeight or 3.0
		local localPos = anchor + H * 0.12 + Vector3.new(0, standH + bob * 0.02, 0)
		local rootCF = CFrame.lookAt(localPos, localPos + H)
		m.LocalRoot.CFrame = rootCF
		local pelvisLocal = m.PelvisLocal or Vector3.zero
		local pelvisSize = m.PelvisSize or Vector3.new(2, 2, 1)
		local baseOffset = pelvisLocal + Vector3.new(0, -pelvisSize.Y * 0.55, -(pelvisSize.Z * 0.5 - 0.06))
		local baseWorld = localPos + rootCF:VectorToWorldSpace(baseOffset)
		local tipWorld = baseWorld + H * 1.05
		local pitchVal = (m.TargetR6 and 0.15 or 0.55) + bob * 0.04
		local targetRot = CFrame.lookAt(Vector3.zero, -H) * CFrame.Angles(-pitchVal, 0, 0)
		local headWorldOffset = targetRot:VectorToWorldSpace(m.HeadLocal or Vector3.new(0, 1.5, 0))
		local headSize = m.HeadSize or Vector3.new(1.4, 1.4, 1.4)
		local mouthLocal = Vector3.new(0, -headSize.Y * 0.16, -(headSize.Z * 0.36 + 0.02))
		local mouthWorldOffset = targetRot:VectorToWorldSpace(mouthLocal)
		local desiredMouth = tipWorld + H * (0.12 - 0.38 * suck)
		local targetPos = desiredMouth - (headWorldOffset + mouthWorldOffset)
		m.TargetHRP.CFrame = CFrame.new(targetPos) * targetRot
		alignR6Legs(m, -pitchVal, math.pi / 2 - 0.28)

		setJoint(m.TargetJoints, "LeftHip", CFrame.Angles(1.35, 0, -0.15))
		setJoint(m.TargetJoints, "RightHip", CFrame.Angles(1.35, 0, 0.15))
		setJoint(m.TargetJoints, "Left Hip", CFrame.Angles(1.35, 0, -0.15))
		setJoint(m.TargetJoints, "Right Hip", CFrame.Angles(1.35, 0, 0.15))
		setJoint(m.TargetJoints, "LeftKnee", CFrame.Angles(-1.55, 0, 0))
		setJoint(m.TargetJoints, "RightKnee", CFrame.Angles(-1.55, 0, 0))
		setJoint(m.TargetJoints, "LeftShoulder", CFrame.Angles(1.35, 0, -0.18))
		setJoint(m.TargetJoints, "RightShoulder", CFrame.Angles(1.35, 0, 0.18))
		setJoint(m.TargetJoints, "Left Shoulder", CFrame.Angles(1.35, 0, -0.18))
		setJoint(m.TargetJoints, "Right Shoulder", CFrame.Angles(1.35, 0, 0.18))
		setJoint(m.TargetJoints, "LeftElbow", CFrame.Angles(-0.6, 0, 0))
		setJoint(m.TargetJoints, "RightElbow", CFrame.Angles(-0.6, 0, 0))
		setJoint(m.TargetJoints, "Neck", CFrame.Angles(0.12 + bob * 0.16, 0, 0))

		if m.Extra then
			m.Extra.ArmPosed = true
			local head = target:FindFirstChild("Head")
			for _, arm in ipairs(m.Extra.AllArms or m.Extra.ArmJoints) do
				if head and head:IsA("BasePart") then
					local point = head.Position + Vector3.new(0, 0.14, 0) + arm.Part0.CFrame.RightVector * arm.Side * 0.26
					solveArmTo(arm, point)
				end
			end
		end
	elseif m.Kind == "riding" then
		local bounce = math.sin(t * 5.2)
		if MotionDrive then
			MotionDrive.Thrust = -bounce * 1.1
		end
		local localPos = anchor + H * 0.15 + Vector3.new(0, 0.55, 0)
		local yAxis = -H
		local zAxis = Vector3.new(0, -1, 0)
		local xAxis = yAxis:Cross(zAxis).Unit
		m.LocalRoot.CFrame = CFrame.fromMatrix(localPos, xAxis, yAxis, zAxis)
		local neckEntry = m.LocalJoints and m.LocalJoints["Neck"]
		if neckEntry and neckEntry.Joint and neckEntry.Joint.Parent and neckEntry.Joint.Part0 and neckEntry.Joint.Part0.Parent then
			local joint = neckEntry.Joint
			local p0 = joint.Part0
			local baseWorld = p0.CFrame * neckEntry.C0 * joint.C1:Inverse()
			local desired = CFrame.lookAt(baseWorld.Position, baseWorld.Position + H)
			joint.C0 = p0.CFrame:Inverse() * desired * joint.C1
		end
		local shaftPos = anchor + H * 0.67
		local baseY = anchor.Y + 0.94
		if m.Extra and m.Extra.StemA and m.Extra.StemA.Parent then
			local stem = m.Extra.StemA
			local basePart = stem.CFrame * CFrame.new(0, 0, stem.Size.Z * 0.5)
			shaftPos = Vector3.new(basePart.X, anchor.Y, basePart.Z)
			baseY = basePart.Y
		end
		local targetPos = Vector3.new(shaftPos.X, baseY + 0.62 + 0.22 * bounce, shaftPos.Z)
		m.TargetHRP.CFrame = CFrame.lookAt(targetPos, targetPos - H) * CFrame.Angles(-0.22, 0, 0)

		setJoint(m.TargetJoints, "LeftHip", CFrame.Angles(1.15, 0, -0.75))
		setJoint(m.TargetJoints, "RightHip", CFrame.Angles(1.15, 0, 0.75))
		setJoint(m.TargetJoints, "Left Hip", CFrame.Angles(1.15, 0, -0.75))
		setJoint(m.TargetJoints, "Right Hip", CFrame.Angles(1.15, 0, 0.75))
		setJoint(m.TargetJoints, "LeftKnee", CFrame.Angles(-1.45, 0, 0))
		setJoint(m.TargetJoints, "RightKnee", CFrame.Angles(-1.45, 0, 0))
		setJoint(m.TargetJoints, "Neck", CFrame.Angles(0.25, 0, 0))

		setJoint(m.LocalJoints, "LeftHip", CFrame.Angles(-0.15, 0, -0.25))
		setJoint(m.LocalJoints, "RightHip", CFrame.Angles(-0.15, 0, 0.25))
		setJoint(m.LocalJoints, "Left Hip", CFrame.Angles(-0.15, 0, -0.25))
		setJoint(m.LocalJoints, "Right Hip", CFrame.Angles(-0.15, 0, 0.25))
		setJoint(m.LocalJoints, "LeftKnee", CFrame.Angles(-0.35, 0, 0))
		setJoint(m.LocalJoints, "RightKnee", CFrame.Angles(-0.35, 0, 0))

		local chest = findLimb(localChar, { "UpperTorso", "Torso" })
		for _, arm in ipairs(m.TargetArms or {}) do
			if chest then
				local p = chest.CFrame * CFrame.new(arm.Side * chest.Size.X * 0.32, chest.Size.Y * 0.2, -chest.Size.Z * 0.48)
				solveArmTo(arm, p.Position)
			end
		end
		if m.Extra then
			m.Extra.ArmPosed = true
			for _, arm in ipairs(m.Extra.AllArms or m.Extra.ArmJoints) do
				local point = (m.TargetHRP.CFrame * CFrame.new(arm.Side * 0.48, -0.05, 0.1)).Position
				solveArmTo(arm, point)
			end
		end
	elseif m.Kind == "missionary" then
		local thrust = math.sin(t * 4.8)
		if MotionDrive then
			MotionDrive.Thrust = thrust * 1.1
		end
		local targetPos = anchor + H * 1.62 + Vector3.new(0, 0.55, 0)
		local yAxis = H
		local zAxis = Vector3.new(0, -1, 0)
		local xAxis = yAxis:Cross(zAxis).Unit
		m.TargetHRP.CFrame = CFrame.fromMatrix(targetPos, xAxis, yAxis, zAxis)
		local localPos = anchor + H * (0.48 + 0.14 * thrust) + Vector3.new(0, 1.55, 0)
		m.LocalRoot.CFrame = CFrame.lookAt(localPos, localPos + H) * CFrame.Angles(-0.55 + thrust * 0.04, 0, 0)

		setJoint(m.TargetJoints, "LeftHip", CFrame.Angles(0.55, 0, -0.62))
		setJoint(m.TargetJoints, "RightHip", CFrame.Angles(0.55, 0, 0.62))
		setJoint(m.TargetJoints, "Left Hip", CFrame.Angles(0.55, 0, -0.62))
		setJoint(m.TargetJoints, "Right Hip", CFrame.Angles(0.55, 0, 0.62))
		setJoint(m.TargetJoints, "LeftKnee", CFrame.Angles(-1.05, 0, 0))
		setJoint(m.TargetJoints, "RightKnee", CFrame.Angles(-1.05, 0, 0))
		setJoint(m.TargetJoints, "LeftShoulder", CFrame.Angles(0.35, 0, -0.95))
		setJoint(m.TargetJoints, "RightShoulder", CFrame.Angles(0.35, 0, 0.95))
		setJoint(m.TargetJoints, "Left Shoulder", CFrame.Angles(0.35, 0, -0.95))
		setJoint(m.TargetJoints, "Right Shoulder", CFrame.Angles(0.35, 0, 0.95))
		setJoint(m.TargetJoints, "Neck", CFrame.Angles(0.15 + thrust * 0.04, 0, 0))

		setJoint(m.LocalJoints, "LeftHip", CFrame.Angles(1.28, 0, -0.14))
		setJoint(m.LocalJoints, "RightHip", CFrame.Angles(1.28, 0, 0.14))
		setJoint(m.LocalJoints, "Left Hip", CFrame.Angles(1.28, 0, -0.14))
		setJoint(m.LocalJoints, "Right Hip", CFrame.Angles(1.28, 0, 0.14))
		setJoint(m.LocalJoints, "LeftKnee", CFrame.Angles(-1.5, 0, 0))
		setJoint(m.LocalJoints, "RightKnee", CFrame.Angles(-1.5, 0, 0))

		if m.Extra then
			m.Extra.ArmPosed = true
			for _, arm in ipairs(m.Extra.AllArms or m.Extra.ArmJoints) do
				local point = (m.TargetHRP.CFrame * CFrame.new(arm.Side * 0.48, 0.1, 0)).Position
				solveArmTo(arm, point)
			end
		end
	elseif m.Kind == "standing" then
		local thrust = math.sin(t * 5.2)
		if MotionDrive then
			MotionDrive.Thrust = thrust * 1.15
		end
		local standH = m.StandHeight or 3.0
		local localPos = anchor + H * (0.06 + 0.1 * thrust) + Vector3.new(0, standH, 0)
		local rootCF = CFrame.lookAt(localPos, localPos + H)
		m.LocalRoot.CFrame = rootCF
		local pLoc = m.PelvisLocal or Vector3.zero
		local pSize = m.PelvisSize or Vector3.new(2, 2, 1)
		local tipLocal = pLoc + Vector3.new(0, -pSize.Y * 0.55, -(pSize.Z * 0.5 - 0.06) - 1.05)
		local tipWorld = localPos + rootCF:VectorToWorldSpace(tipLocal)
		local desiredButt = tipWorld - H * 0.22
		local targetPitch = -1.05 + thrust * 0.03
		local rotCF = CFrame.lookAt(Vector3.zero, H) * CFrame.Angles(targetPitch, 0, 0)
		local baseCF = CFrame.new(anchor + H * 1.3 + Vector3.new(0, 2.2, 0)) * rotCF
		local delta = desiredButt - (baseCF * (m.ButtLocal or Vector3.new(0, -0.1, 0.5)))
		local aligned = CFrame.new(baseCF.Position + delta) * rotCF
		local rock = H * (0.09 * thrust) + Vector3.new(0, 0.03 * math.sin(t * 10.4), 0)
		m.TargetHRP.CFrame = CFrame.new(aligned.Position + rock) * (aligned - aligned.Position)
		alignR6Legs(m, targetPitch)

		setJoint(m.TargetJoints, "LeftHip", CFrame.Angles(1.05, 0, -0.22))
		setJoint(m.TargetJoints, "RightHip", CFrame.Angles(1.05, 0, 0.22))
		setJoint(m.TargetJoints, "Left Hip", CFrame.Angles(1.05, 0, -0.22))
		setJoint(m.TargetJoints, "Right Hip", CFrame.Angles(1.05, 0, 0.22))
		setJoint(m.TargetJoints, "LeftKnee", CFrame.Angles(-0.25, 0, 0))
		setJoint(m.TargetJoints, "RightKnee", CFrame.Angles(-0.25, 0, 0))
		setJoint(m.TargetJoints, "LeftShoulder", CFrame.Angles(0.6, 0, -0.2))
		setJoint(m.TargetJoints, "RightShoulder", CFrame.Angles(0.6, 0, 0.2))
		setJoint(m.TargetJoints, "Left Shoulder", CFrame.Angles(0.6, 0, -0.2))
		setJoint(m.TargetJoints, "Right Shoulder", CFrame.Angles(0.6, 0, 0.2))
		setJoint(m.TargetJoints, "LeftElbow", CFrame.Angles(-0.4, 0, 0))
		setJoint(m.TargetJoints, "RightElbow", CFrame.Angles(-0.4, 0, 0))
		setJoint(m.TargetJoints, "Neck", CFrame.Angles(-0.2, 0, 0))

		setJoint(m.LocalJoints, "LeftHip", CFrame.Angles(0.12, 0, -0.06))
		setJoint(m.LocalJoints, "RightHip", CFrame.Angles(0.12, 0, 0.06))
		setJoint(m.LocalJoints, "Left Hip", CFrame.Angles(0.12, 0, -0.06))
		setJoint(m.LocalJoints, "Right Hip", CFrame.Angles(0.12, 0, 0.06))
		setJoint(m.LocalJoints, "LeftKnee", CFrame.Angles(-0.24, 0, 0))
		setJoint(m.LocalJoints, "RightKnee", CFrame.Angles(-0.24, 0, 0))

		if m.Extra then
			m.Extra.ArmPosed = true
			for _, arm in ipairs(m.Extra.AllArms or m.Extra.ArmJoints) do
				local buttPoint = m.TargetHRP.CFrame * ((m.ButtLocal or Vector3.new(0, -0.1, 0.5)) + Vector3.new(arm.Side * 0.32, 0.05, 0.04))
				solveArmTo(arm, buttPoint)
			end
		end
	end

end)

BBConnections[#BBConnections + 1] = UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if Settings and Settings.NakedOnly then
		return
	end
	if input.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end
	if input.KeyCode == GenderKey then
		SetGender(LocalGender == "male" and "female" or "male")
	elseif input.KeyCode == StyleKey then
		SetStyle(LocalStyle == "uncut" and "cut" or "uncut")
	elseif input.KeyCode == PantsKey then
		SetPants(not LocalPants)
	elseif input.KeyCode == StrokeKey then
		ToggleStroke()
	elseif input.KeyCode == PoseKey then
		SetPose(nextPoseName(LocalPose))
	elseif input.KeyCode == NutKey then
		local character = LocalPlayer.Character
		local record = character and CharacterRecords[character]
		if record and record.Extra then
			if ActiveMotion and ActiveMotion.Model and ActiveMotion.Model.Parent then
				NutOnTarget(record.Extra, ActiveMotion)
			else
				local char = LocalPlayer.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				local bestModel, bestRecord, bestDist = nil, nil, 12
				if root then
					for model, rec in pairs(CharacterRecords) do
						if not rec.IsLocal and model.Parent then
							local h = model:FindFirstChildOfClass("Humanoid")
							local hrp = model:FindFirstChild("HumanoidRootPart")
							if h and h.Health > 0 and hrp then
								local dist = (hrp.Position - root.Position).Magnitude
								if dist < bestDist then
									bestModel, bestRecord, bestDist = model, rec, dist
								end
							end
						end
					end
				end
				if bestModel then
					NutOnOther(record.Extra, bestModel, bestRecord)
				else
					Nut(record.Extra)
				end
			end
		end
	elseif input.KeyCode == PullKey then
		PullNearestUndress()
	elseif input.KeyCode == ShirtKey then
		PullNearestShirt()
	elseif input.KeyCode == MissionaryKey then
		ToggleMotion("doggy")
	elseif input.KeyCode == BlowjobKey then
		ToggleMotion("blowjob")
	elseif input.KeyCode == RideKey then
		ToggleMotion("riding")
	elseif input.KeyCode == MissionaryPosKey then
		ToggleMotion("missionary")
	elseif input.KeyCode == StandingKey then
		ToggleMotion("standing")
	end
end)

RunService:BindToRenderStep("BBFirstPerson", Enum.RenderPriority.Last.Value, function()
	local character = LocalPlayer.Character
	local record = character and CharacterRecords[character]
	if record and record.Extra and record.Extra.ExtraModel then
		for _, d in ipairs(record.Extra.ExtraModel:GetDescendants()) do
			if d:IsA("BasePart") then
				d.LocalTransparencyModifier = 0
			end
		end
		local extra = record.Extra
		if extra.Stroking and #extra.ArmJoints == 0 and (not extra.SecondTry or os.clock() - extra.SecondTry > 0.5) then
			extra.SecondTry = os.clock()
			pcall(refreshStrokeArms, extra)
		end
		local showArms = extra.Stroking or (ActiveMotion ~= nil)
		if showArms and character then
			for _, d in ipairs(character:GetDescendants()) do
				if
					d:IsA("BasePart")
					and (
						d.Name == "LeftUpperArm"
						or d.Name == "LeftLowerArm"
						or d.Name == "LeftHand"
						or d.Name == "RightUpperArm"
						or d.Name == "RightLowerArm"
						or d.Name == "RightHand"
						or d.Name == "Left Arm"
						or d.Name == "Right Arm"
					)
				then
					d.LocalTransparencyModifier = 0
				end
			end
		end
		if
			extra.Stroking
			and not extra.PantsOn
			and extra.StemB
			and #extra.ArmJoints == 0
			and extra.DirectArms
			and #extra.DirectArms > 0
		then
			local stemB = extra.StemB
			local width = stemB.Size.X / 0.95
			local front = stemB.Size.Z / 2
			local lenB = stemB.Size.Z
			local strokeT = 0.5 - 0.5 * math.cos(extra.StrokePhase)
			local startZ = -(front - lenB * 0.35)
			local endZ = -(front + width * 0.9)
			local gripZ = startZ + (endZ - startZ) * strokeT
			local stemBCF = stemB.CFrame
			for _, arm in ipairs(extra.DirectArms) do
				if arm.Cons then
					for _, c in ipairs(arm.Cons) do
						if c.Obj and c.Obj.Parent and c.Obj:IsA("Constraint") then
							pcall(function()
								c.Obj.Enabled = false
							end)
						end
					end
				end
				if arm.Upper then
					arm.Upper.Anchored = true
				end
				if arm.Lower then
					arm.Lower.Anchored = true
				end
				if arm.Hand then
					arm.Hand.Anchored = true
				end
				local target = (stemBCF * CFrame.new(arm.Side * width * 0.55, 0, gripZ)).Position
				poseDirectArm(arm, target)
			end
			extra.DirectPosed = true
		elseif extra.DirectPosed and extra.DirectArms then
			for _, arm in ipairs(extra.DirectArms) do
				if arm.Torso and arm.Torso.Parent then
					local torsoCF = arm.Torso.CFrame
					if arm.Upper and arm.Upper.Parent then
						arm.Upper.CFrame = torsoCF * arm.UpperRel
					end
					if arm.Lower and arm.Lower.Parent and arm.LowerRel then
						arm.Lower.CFrame = torsoCF * arm.LowerRel
					end
					if arm.Hand and arm.Hand.Parent and arm.HandRel then
						arm.Hand.CFrame = torsoCF * arm.HandRel
					end
				end
				if arm.Upper and arm.Upper.Parent then
					arm.Upper.Anchored = arm.UpperAnchored or false
				end
				if arm.Lower and arm.Lower.Parent then
					arm.Lower.Anchored = arm.LowerAnchored or false
				end
				if arm.Hand and arm.Hand.Parent then
					arm.Hand.Anchored = arm.HandAnchored or false
				end
				if arm.Cons then
					for _, c in ipairs(arm.Cons) do
						if c.Obj and c.Obj.Parent and c.Obj:IsA("Constraint") and c.Enabled ~= nil then
							pcall(function()
								c.Obj.Enabled = c.Enabled
							end)
						end
					end
				end
			end
			extra.DirectPosed = false
		end
		if extra.Stroking and not extra.PantsOn and extra.StemB and #extra.ArmJoints > 0 then
			local stemB = extra.StemB
			local width = stemB.Size.X / 0.95
			local front = stemB.Size.Z / 2
			local lenB = stemB.Size.Z
			local strokeT = 0.5 - 0.5 * math.cos(extra.StrokePhase)
			local firstArm = extra.ArmJoints[1]
			local hasElbow = firstArm and firstArm.Elbow ~= nil
			local startZ = hasElbow and -(front - lenB * 0.35) or -(front - lenB * 0.12)
			local endZ = -(front + width * 0.9)
			local gripZ = startZ + (endZ - startZ) * strokeT
			local stemBCF = stemB.CFrame
			for _, arm in ipairs(extra.ArmJoints) do
				local target = (stemBCF * CFrame.new(arm.Side * width * 0.5, 0, gripZ)).Position
				solveArmTo(arm, target)
			end
		end
	end
	for _, n in ipairs(NippleRigs) do
		local brst = n.Breast
		if brst and brst.Parent then
			if not n.Nip or not n.Nip.Parent then
				local nip = Instance.new("Part")
				nip.Name = "Nip"
				nip.Shape = n.Shape or Enum.PartType.Ball
				nip.Size = n.Size or Vector3.new(0.12, 0.12, 0.09)
				nip.Color = n.Color or Color3.fromRGB(200, 120, 130)
				nip.Material = Enum.Material.SmoothPlastic
				nip.Anchored = true
				nip.CanCollide = false
				nip.CanTouch = false
				nip.CanQuery = false
				nip.Massless = true
				nip.Parent = brst
				n.Nip = nip
			end
			n.Nip.CFrame = brst.CFrame * n.Offset
			n.Nip.Transparency = brst.Transparency >= 0.95 and 1 or 0
			n.Nip.LocalTransparencyModifier = 0
		end
	end
end)

local function wordMatch(s, w)
	if w:find(" ", 1, true) then
		return s:find(w, 1, true) ~= nil
	end
	return s:find("%f[%a]" .. w .. "%f[%A]") ~= nil
end

local function classifyGenderNames(names)
	local score = 0
	local femaleStrong = {
		"woman", "women", "female", "lady", "girl", "princess", "queen", "bride", "maid", "madam",
		"beautiful hair", "girl hair", "ponytail", "pigtails", "twin tails", "twintails", "braid", "braids",
		"dress", "skirt", "bikini", "swimsuit", "leotard", "blouse", "gown", "corset", "camisole",
		"crop top", "tank top", "tube top", "high heels", "heels", "stilettos", "lipstick", "eyelashes",
		"eyeliner", "eyeshadow", "makeup", "tiara", "cat ears", "bunny ears", "choker",
	}
	local femaleWeak = {
		"long hair", "wavy", "curly", "bob", "bun", "ruffle", "frill", "lace", "ribbon", "bow", "curvy", "slim",
	}
	local maleStrong = {
		"man face", "man", "men", "male", "boy", "guy", "dude", "gentleman", "king", "prince", "groom",
		"beard", "mustache", "moustache", "goatee", "stubble", "sideburns", "buzz cut", "mohawk",
		"bacon hair", "pal hair", "tuxedo", "tux", "suit", "blazer", "jersey", "muscle", "muscular",
		"buff", "six pack", "biceps", "durag", "baseball cap",
	}
	local maleWeak = {
		"short hair", "spiky", "fade", "hoodie", "sweatshirt", "tracksuit", "skater",
	}
	for _, nm in ipairs(names) do
		local s = string.lower(tostring(nm))
		local matched = false
		for _, w in ipairs(femaleStrong) do
			if wordMatch(s, w) then
				score = score + 3
				matched = true
				break
			end
		end
		if not matched then
			for _, w in ipairs(femaleWeak) do
				if wordMatch(s, w) then
					score = score + 1
					matched = true
					break
				end
			end
		end
		if not matched then
			for _, w in ipairs(maleStrong) do
				if wordMatch(s, w) then
					score = score - 3
					matched = true
					break
				end
			end
		end
		if not matched then
			for _, w in ipairs(maleWeak) do
				if wordMatch(s, w) then
					score = score - 1
					break
				end
			end
		end
	end
	return score
end

local GenderAsyncCache = {}
local AssetNameCache = {}

local function VerifyRigAndApply(instance, ApplyPhysics)
	task.spawn(function()
		if not instance:IsA("Model") then
			return
		end
		if CharacterRecords[instance] or instance:GetAttribute("BB_Processed") then
			return
		end
		local Player
		if Settings.Only_Others then
			Player = Players:GetPlayerFromCharacter(instance)
			if Player == LocalPlayer then
				return
			end
		end
		if ApplyPhysics == nil then
			ApplyPhysics = true
		end
		task.delay(30, task.cancel, coroutine.running()) -- time out the whole thing after 30 seconds (Deuces)
		local Humanoid
		repeat
			Humanoid = instance:FindFirstChildWhichIsA("Humanoid")
			if not Humanoid then
				task.wait()
			end
		until Humanoid

		if not Settings.ForceAllRigs and instance:FindFirstChild("CustomRig") then -- maybe use findfirstdescendant instead just to be sure? (Deuces)
			return
		end -- we dont need floating tiddies again (Ukiyo)
		if CharacterRecords[instance] then
			return
		end
		local isLocal = instance:GetAttribute("BB_LocalChar") == true
			or instance == LocalPlayer.Character
			or Players:GetPlayerFromCharacter(instance) == LocalPlayer
		local R6 = Humanoid.RigType == Enum.HumanoidRigType.R6
		local names = R6 and { "Torso", "Right Leg", "Left Leg" } or { "UpperTorso", "RightUpperLeg", "LeftUpperLeg" }
		local hidden = {}
		for _, name in ipairs(names) do
			local part = instance:WaitForChild(name, 10)
			if part and part:IsA("BasePart") then
				table.insert(hidden, { Part = part, Transparency = part.Transparency })
			end
		end
		instance:SetAttribute("BB_Processed", true)
		local record = {
			Model = instance,
			IsLocal = isLocal,
			R6 = R6,
			Gender = (not isLocal) and guessGender(instance) or nil,
			Hidden = hidden,
			ApplyPhysics = ApplyPhysics,
		}
		CharacterRecords[instance] = record
		if ApplyPhysics and Settings.Simulate_Physics_On_LocalPlayer_Only then
			if not Player then
				Player = Players:GetPlayerFromCharacter(instance)
			end
			if not Player or Player ~= LocalPlayer then
				record.ApplyPhysics = false
			end
		end
		UpdateCharacter(instance)
		if not isLocal and Settings.NakedEveryone ~= false then
			BBConnections[#BBConnections + 1] = instance.ChildAdded:Connect(function(child)
				if child:IsA("Shirt") or child:IsA("Pants") then
					task.defer(function()
						if child and child.Parent then
							child:Destroy()
						end
						if child and child:IsA("Shirt") and record.Rig then
							for _, desc in ipairs(record.Rig:GetDescendants()) do
								if desc:IsA("Decal") and desc:GetAttribute("BB_Cloth") == "Shirt" then
									desc.Texture = ""
								end
							end
						end
						if record.RigParts then
							setRigShirtState(record.RigParts, false)
						end
						if record.Extra then
							record.Extra.PantsOn = false
							for _, part in ipairs(record.Extra.HiddenParts) do
								part.Transparency = 0
							end
						end
					end)
				end
			end)
		end
		if not isLocal then
			local plr = Players:GetPlayerFromCharacter(instance)
			if plr then
				task.spawn(function()
					local cached = GenderAsyncCache[plr.UserId]
					if cached ~= nil then
						if cached ~= false and CharacterRecords[instance] == record and instance.Parent and record.Gender ~= cached then
							record.Gender = cached
							UpdateCharacter(instance)
						end
						return
					end
					local names = {}
					local ok, body = pcall(function()
						return game:HttpGet("https://avatar.roblox.com/v1/users/" .. tostring(plr.UserId) .. "/avatar", true)
					end)
					if ok and type(body) == "string" then
						for nm in body:gmatch('"name":"([^"]+)"') do
							table.insert(names, nm)
						end
					end
					local sc = classifyGenderNames(names)
					if sc == 0 then
						local ids = {}
						local seen = {}
						local hum = instance:FindFirstChildOfClass("Humanoid")
						if hum then
							local okd, desc = pcall(function()
								return hum:GetAppliedDescription()
							end)
							if okd and desc then
								local props = {
									"HairAccessory", "FaceAccessory", "NeckAccessory", "ShoulderAccessory",
									"FrontAccessory", "BackAccessory", "WaistAccessory", "HatAccessory",
									"DressSkirtAccessory", "ShirtAccessory", "PantsAccessory", "JacketAccessory",
									"SweaterAccessory", "ShortsAccessory", "EyebrowAccessory", "EyelashAccessory",
									"MoodAccessory", "Face", "Shirt", "Pants", "GraphicTShirt", "TShirtAccessory",
								}
								for _, prop in ipairs(props) do
									local okp, val = pcall(function()
										return desc[prop]
									end)
									if okp and val ~= nil then
										for num in tostring(val):gmatch("%d+") do
											local n = tonumber(num)
											if n and n > 0 and not seen[n] and #ids < 8 then
												seen[n] = true
												table.insert(ids, n)
											end
										end
									end
								end
							end
						end
						local extraNames = {}
						for _, id in ipairs(ids) do
							local cachedNames = AssetNameCache[id]
							if cachedNames == nil then
								local okd2, details = pcall(function()
									return game:HttpGet("https://economy.roblox.com/v1/assets/" .. tostring(id) .. "/details", true)
								end)
								cachedNames = {}
								if okd2 and type(details) == "string" then
									for nm in details:gmatch('"Name":"([^"]+)"') do
										table.insert(cachedNames, nm)
									end
								end
								AssetNameCache[id] = cachedNames
							end
							for _, nm in ipairs(cachedNames) do
								table.insert(extraNames, nm)
							end
						end
						sc = classifyGenderNames(extraNames)
					end
					GenderAsyncCache[plr.UserId] = sc ~= 0 and (sc > 0 and "female" or "male") or false
					if sc ~= 0 and CharacterRecords[instance] == record and instance.Parent then
						local ng = sc > 0 and "female" or "male"
						if record.Gender ~= ng then
							record.Gender = ng
							UpdateCharacter(instance)
						end
					end
				end)
			end
		end
	end)
end

while game.GameId == 0 do
	task.wait()
end

if game.GameId == 1359573625 then -- dw (Deuces)
	local LiveFolder = workspace:WaitForChild("Live", math.huge)
	BBConnections[#BBConnections + 1] = LiveFolder.ChildAdded:Connect(VerifyRigAndApply)

	for _, child in ipairs(LiveFolder:GetChildren()) do
		VerifyRigAndApply(child)
	end

	local NPCFolder = workspace:WaitForChild("NPCs", math.huge)
	BBConnections[#BBConnections + 1] = NPCFolder.ChildAdded:Connect(VerifyRigAndApply)

	for _, child in ipairs(NPCFolder:GetChildren()) do
		VerifyRigAndApply(child, false)
	end
else -- other games (Deuces)
	BBConnections[#BBConnections + 1] = workspace.DescendantAdded:Connect(VerifyRigAndApply)

	for _, child in ipairs(workspace:GetDescendants()) do
		VerifyRigAndApply(child)
	end
end

local function BBSetKey(name, key)
	local k
	if typeof(key) == "EnumItem" then
		k = key
	elseif type(key) == "string" then
		local ok, res = pcall(function()
			return Enum.KeyCode[key]
		end)
		if ok then
			k = res
		end
	end
	if not k then
		return
	end
	if name == "RaiseKey" then
		RaiseKey = k
	elseif name == "GenderKey" then
		GenderKey = k
	elseif name == "StyleKey" then
		StyleKey = k
	elseif name == "PantsKey" then
		PantsKey = k
	elseif name == "StrokeKey" then
		StrokeKey = k
	elseif name == "PoseKey" then
		PoseKey = k
	elseif name == "NutKey" then
		NutKey = k
	elseif name == "PullKey" then
		PullKey = k
	elseif name == "ShirtKey" then
		ShirtKey = k
	elseif name == "MissionaryKey" then
		MissionaryKey = k
	elseif name == "BlowjobKey" then
		BlowjobKey = k
	elseif name == "RideKey" then
		RideKey = k
	elseif name == "MissionaryPosKey" then
		MissionaryPosKey = k
	elseif name == "StandingKey" then
		StandingKey = k
	end
	if Settings then
		Settings[name] = k.Name
	end
end

local function BBUnload()
	pcall(function()
		if ActiveMotion then
			StopMotion()
		end
	end)
	for model, record in pairs(CharacterRecords) do
		if record.Extra then
			pcall(RemoveExtra, record.Extra)
			record.Extra = nil
		end
		if record.Rig then
			pcall(function()
				record.Rig:Destroy()
			end)
			record.Rig = nil
			record.RigParts = nil
		end
		for _, hidden in ipairs(record.Hidden or {}) do
			if hidden.Part and hidden.Part.Parent then
				hidden.Part.Transparency = hidden.Transparency
			end
		end
	end
	for i = #ExtraList, 1, -1 do
		pcall(RemoveExtra, ExtraList[i])
	end
	table.clear(CharacterRecords)
	for _, c in ipairs(BBConnections) do
		pcall(function()
			c:Disconnect()
		end)
	end
	table.clear(BBConnections)
	pcall(function()
		RunService:UnbindFromRenderStep("BBMotion")
	end)
	pcall(function()
		RunService:UnbindFromRenderStep("BBFirstPerson")
	end)
	for _, n in ipairs(NippleRigs) do
		if n.Nip then
			pcall(function()
				n.Nip:Destroy()
			end)
		end
	end
	table.clear(NippleRigs)
end

return {
	SetKey = BBSetKey,
	SetGender = SetGender,
	SetStyle = SetStyle,
	SetPose = SetPose,
	SetPants = SetPants,
	ToggleStroke = ToggleStroke,
	Unload = BBUnload,
	Settings = Settings,
	Refresh = function()
		for model in pairs(CharacterRecords) do
			if model.Parent then
				pcall(UpdateCharacter, model)
			end
		end
	end,
}
