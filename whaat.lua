local Settings = ...
	or { Collisions = false, Simulate_Physics_On_LocalPlayer_Only = false, ForceAllRigs = false, Only_Others = false }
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
			desc.Texture = (desc.Name == "Shirt" and Shirt or desc.Name == "Pants" and Pants or "")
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

	-- added stuff. (Ukiyo)
	Model.ChildAdded:Connect(function(child)
		if child:IsA("Clothing") and NewModel.Parent then
			DressUp(Model, NewModel)
		end
	end)

	for name, part in next, NewParts do
		Weld(part, Parts[name])
		Parts[name].Transparency = 1
	end
	NewParts.BJJ = NewParts.Torso.BUJ.BJJ
	NewParts.BJ = NewParts.Torso.BTJ.BJ
	Protect(NewModel)
	NewModel.Parent = Model
	return NewParts, NewModel
end

local ExtraList = {}
local LocalStyle = Settings.Style == "uncut" and "uncut" or "cut"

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
	local stemColor = skin:Lerp(pink, 0.06)
	local glansColor = skin:Lerp(pink, 0.45)
	local ridgeColor = skin:Lerp(Color3.fromRGB(240, 115, 150), 0.55)
	local podColor = skin:Lerp(Color3.fromRGB(135, 80, 65), 0.14)
	local uncut = LocalStyle == "uncut"

	local model = Instance.new("Model")
	model.Name = "Extra"
	model.Parent = Model

	local half = pelvis.Size * 0.5
	local basePoint = Vector3.new(0, -half.Y * 0.45, -half.Z)

	local stem = makeExtraPart("Stem", Vector3.new(0.17, 0.17, 0.45), stemColor, model)
	local stemJoint = makePartJoint("StemJoint", pelvis, stem)

	local rootBase = makeExtraPart("RootBase", Vector3.new(0.2, 0.2, 0.2), stemColor, model)
	local rootBaseJoint = makePartJoint("RootBaseJoint", stem, rootBase)

	local glans = makeExtraPart("Glans", Vector3.new(0.19, 0.19, 0.16), glansColor, model)
	local glansJoint = makePartJoint("GlansJoint", stem, glans)

	local ridge = makeExtraPart("Ridge", Vector3.new(0.2, 0.2, 0.05), ridgeColor, model)
	local ridgeJoint = makePartJoint("RidgeJoint", stem, ridge)

	local glansTip = makeExtraPart("GlansTip", Vector3.new(0.16, 0.16, 0.1), glansColor, model)
	local glansTipJoint = makePartJoint("GlansTipJoint", stem, glansTip)

	local hood, hoodJoint, hoodTip, hoodTipJoint
	if uncut then
		local hoodColor = skin:Lerp(pink, 0.14)
		hood = makeExtraPart("Hood", Vector3.new(0.2, 0.2, 0.2), hoodColor, model)
		hoodJoint = makePartJoint("HoodJoint", stem, hood)
		hoodTip = makeExtraPart("HoodTip", Vector3.new(0.1, 0.1, 0.1), hoodColor, model)
		hoodTipJoint = makePartJoint("HoodTipJoint", stem, hoodTip)
	end

	local pods = {}
	local podDefs = {
		{ Name = "LeftPod", Offset = Vector3.new(-0.12, -0.25, -0.15) },
		{ Name = "RightPod", Offset = Vector3.new(0.12, -0.25, -0.15) },
	}
	for _, def in ipairs(podDefs) do
		local pod = makeExtraPart(def.Name, Vector3.new(0.3, 0.34, 0.26), podColor, model)
		local joint = makePartJoint(def.Name .. "Joint", pelvis, pod)
		table.insert(pods, { Part = pod, Joint = joint, Offset = basePoint + def.Offset })
	end

	local state = {
		Model = Model,
		ExtraModel = model,
		Pelvis = pelvis,
		Stem = stem,
		StemJoint = stemJoint,
		Hood = hood,
		HoodJoint = hoodJoint,
		HoodTip = hoodTip,
		HoodTipJoint = hoodTipJoint,
		Uncut = uncut,
		Pods = pods,
		Lift = 0,
		LiftTarget = 0,
		PitchSpring = SpringClass.new(0),
		RollSpring = SpringClass.new(0),
		SwaySpring = SpringClass.new(0),
		BounceSpring = SpringClass.new(0),
		WalkPhase = 0,
		LastPos = pelvis.Position,
		LastLocalVel = Vector3.zero,
	}
	state.PitchSpring.Speed = 8
	state.PitchSpring.Damper = 0.22
	state.RollSpring.Speed = 8
	state.RollSpring.Damper = 0.2
	state.SwaySpring.Speed = 7
	state.SwaySpring.Damper = 0.2
	state.BounceSpring.Speed = 10
	state.BounceSpring.Damper = 0.28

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

		state.PitchSpring:TimeSkip(dt)
		state.PitchSpring:Impulse(localDv.Z * 0.11 - localDv.Y * 0.1 - walk * dt * 5)
		state.RollSpring:TimeSkip(dt)
		state.RollSpring:Impulse(-localDv.X * 0.11 + walk * dt * 7)
		state.SwaySpring:TimeSkip(dt)
		state.SwaySpring:Impulse(-localDv.X * 0.13 + walk * dt * 8)
		state.BounceSpring:TimeSkip(dt)
		state.BounceSpring:Impulse(-localDv.Y * 0.13 + walkBounce * dt * 9)

		state.Lift = state.Lift + (state.LiftTarget - state.Lift) * math.min(dt * 9, 1)
		local t = state.Lift
		local s = t * t * (3 - 2 * t)
		local angle = math.rad(-30 + 62 * s)
		local length = 0.42 + 0.63 * s
		local width = 0.17 + 0.12 * s
		local pitch = angle + math.clamp(state.PitchSpring.Position, -0.5, 0.5)
		local roll = math.clamp(state.RollSpring.Position, -0.4, 0.4) * 0.8

		stem.Size = Vector3.new(width, width, length)
		stemJoint.C0 = CFrame.new(basePoint) * CFrame.Angles(pitch, 0, roll) * CFrame.new(0, 0, -length / 2)

		local rootBaseWidth = width * 1.14
		local rootBaseLength = width * 1.25
		rootBase.Size = Vector3.new(rootBaseWidth, rootBaseWidth, rootBaseLength)
		rootBaseJoint.C0 = CFrame.new(0, 0, length / 2 - rootBaseLength * 0.42)

		local glansLength = width * 0.95
		local glansWidth = width * 1.03
		glans.Size = Vector3.new(glansWidth, glansWidth, glansLength)
		glansJoint.C0 = CFrame.new(0, 0, -(length / 2 + glansLength * 0.26))

		local ridgeLength = width * 0.2
		local ridgeWidth = width * 1.16
		ridge.Size = Vector3.new(ridgeWidth, ridgeWidth, ridgeLength)
		ridgeJoint.C0 = CFrame.new(0, 0, -(length / 2 + glansLength * 0.02))

		local glansTipLength = width * 0.55
		local glansTipWidth = width * 0.76
		glansTip.Size = Vector3.new(glansTipWidth, glansTipWidth, glansTipLength)
		glansTipJoint.C0 = CFrame.new(0, 0, -(length / 2 + glansLength * 0.78))

		if state.Uncut then
			local hoodWidth = width * 1.22
			local hoodLength = width * 1.16
			local hoodZ = length / 2 + width * 0.48
			state.Hood.Size = Vector3.new(hoodWidth, hoodWidth, hoodLength)
			state.HoodJoint.C0 = CFrame.new(0, 0, -hoodZ)
			local hoodTipWidth = width * 0.62
			local hoodTipLength = width * 0.6
			state.HoodTip.Size = Vector3.new(hoodTipWidth, hoodTipWidth, hoodTipLength)
			state.HoodTipJoint.C0 = CFrame.new(0, 0, -(hoodZ + hoodLength * 0.45))
		end

		local swayX = math.clamp(state.SwaySpring.Position, -1.2, 1.2) * 0.22
		local bounceY = math.clamp(state.BounceSpring.Position, -1, 1) * 0.18
		local swayAngle = swayX * 1.4
		for _, pod in ipairs(state.Pods) do
			pod.Joint.C0 = CFrame.new(pod.Offset + Vector3.new(swayX, bounceY, 0)) * CFrame.Angles(bounceY * 1.2, 0, swayAngle)
		end
	end
	state.Update(0)
	table.insert(ExtraList, state)
	return state
end

local function RemoveExtra(state)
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

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

while not LocalPlayer do
	Players.ChildAdded:Wait()
	LocalPlayer = Players.LocalPlayer
end

local UserInputService = game:GetService("UserInputService")
local RaiseKey = Enum.KeyCode.G
if Settings.RaiseKey then
	local ok, key = pcall(function()
		return Enum.KeyCode[Settings.RaiseKey]
	end)
	if ok and key then
		RaiseKey = key
	end
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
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

RunService.Heartbeat:Connect(function(dt)
	for i = #ExtraList, 1, -1 do
		local state = ExtraList[i]
		if state.Pelvis.Parent == nil then
			table.remove(ExtraList, i)
		else
			state.Update(dt)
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

	RunService.Stepped:Connect(function(_, deltatime)
		if LocalPlayer and LocalPlayer.Character and workspace.CurrentCamera then
			local Camera = workspace.CurrentCamera
			local HRP = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

			if HRP and (HRP.Position - Camera.CFrame.Position).Magnitude < 50 then
				local CURRY = Torso.Position.Y
				local Calculated = OGY - CURRY
				OGY = CURRY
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
	end)
end

local CharacterRecords = {}
local LocalGender = Settings.Gender == "male" and "male" or "female"

local function UpdateCharacter(Model, ApplyPhysics)
	local record = CharacterRecords[Model]
	if not record then
		return
	end
	if ApplyPhysics ~= nil then
		record.ApplyPhysics = ApplyPhysics
	end
	local wantRig = (not record.IsLocal) or LocalGender == "female"
	local wantExtra = record.IsLocal and LocalGender == "male" and Settings.ShowExtra ~= false

	if wantRig and not record.Rig then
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
			record.Extra:Update(0)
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

local GenderKey = parseKey("GenderKey", Enum.KeyCode.B)
local StyleKey = parseKey("StyleKey", Enum.KeyCode.C)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end
	if input.KeyCode == GenderKey then
		SetGender(LocalGender == "male" and "female" or "male")
	elseif input.KeyCode == StyleKey then
		SetStyle(LocalStyle == "uncut" and "cut" or "uncut")
	end
end)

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
		local isLocal = Players:GetPlayerFromCharacter(instance) == LocalPlayer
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
	end)
end

while game.GameId == 0 do
	task.wait()
end

if game.GameId == 1359573625 then -- dw (Deuces)
	local LiveFolder = workspace:WaitForChild("Live", math.huge)
	LiveFolder.ChildAdded:Connect(VerifyRigAndApply)

	for _, child in ipairs(LiveFolder:GetChildren()) do
		VerifyRigAndApply(child)
	end

	local NPCFolder = workspace:WaitForChild("NPCs", math.huge)
	NPCFolder.ChildAdded:Connect(VerifyRigAndApply)

	for _, child in ipairs(NPCFolder:GetChildren()) do
		VerifyRigAndApply(child, false)
	end
else -- other games (Deuces)
	workspace.DescendantAdded:Connect(VerifyRigAndApply)

	for _, child in ipairs(workspace:GetDescendants()) do
		VerifyRigAndApply(child)
	end
end
