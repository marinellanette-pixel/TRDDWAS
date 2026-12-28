local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
if not player then
	pcall(function()
		Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	end)
	player = Players.LocalPlayer
end

local isDestroyed = false

-- Cleanup hooks
local setAutoWinObbyStateFn = nil
local clearObbyDetectorsFn = nil
local setDetector4StateFn = nil
local setAutoCollectGemsStateFn = nil
local setShapeDetectorStateFn = nil
local setAutoGuessShapesStateFn = nil
local setNearbyHighlightStateFn = nil
local setAllPlayersHighlightStateFn = nil
local setAllDetectorsHighlightStateFn = nil
local setRemoveTeleportBackStateFn = nil
local setDodgeballGodmodeStateFn = nil
local setRedlineImmuneStateFn = nil
local clearTeamerHighlightsFn = nil
local setEspBagStateFn = nil
local setEspSafetyStatueStateFn = nil
local windowRef = nil

local VISUAL_CONTAINER_NAME = "R3nardRayfieldGen2Visuals"
local visualFolder = nil

local function ensureVisualFolder()
	if isDestroyed then return nil end
	if visualFolder and visualFolder.Parent then
		return visualFolder
	end
	local pg = player and player:FindFirstChildOfClass("PlayerGui")
	if pg then
		local existing = pg:FindFirstChild(VISUAL_CONTAINER_NAME)
		if existing then
			visualFolder = existing
			return visualFolder
		end
		local folder = Instance.new("Folder")
		folder.Name = VISUAL_CONTAINER_NAME
		folder.Parent = pg
		visualFolder = folder
		return visualFolder
	end
	return Workspace
end

local function wipeOldVisualFolders()
	for _, container in ipairs({Workspace, player and player:FindFirstChildOfClass("PlayerGui")}) do
		if container then
			pcall(function()
				for _, oldName in ipairs({"R3nardWindUiVisuals", "R3nardRayfieldVisuals", VISUAL_CONTAINER_NAME}) do
					local old = container:FindFirstChild(oldName)
					if old then old:Destroy() end
				end
			end)
		end
	end
	visualFolder = nil
end

local function destroyAll()
	if isDestroyed then return end
	isDestroyed = true
	pcall(function()
		if setAutoGuessShapesStateFn then setAutoGuessShapesStateFn(false) end
		if setShapeDetectorStateFn then setShapeDetectorStateFn(false) end
		if setEspBagStateFn then setEspBagStateFn(false) end
		if setEspSafetyStatueStateFn then setEspSafetyStatueStateFn(false) end
		if setAutoWinObbyStateFn then setAutoWinObbyStateFn(false) end
		if clearTeamerHighlightsFn then clearTeamerHighlightsFn() end
		if setRemoveTeleportBackStateFn then setRemoveTeleportBackStateFn(false) end
		if setDodgeballGodmodeStateFn then setDodgeballGodmodeStateFn(false) end
		if setRedlineImmuneStateFn then setRedlineImmuneStateFn(false) end
		if setNearbyHighlightStateFn then setNearbyHighlightStateFn(false) end
		if setAllPlayersHighlightStateFn then setAllPlayersHighlightStateFn(false) end
		if setAllDetectorsHighlightStateFn then setAllDetectorsHighlightStateFn(false) end
		if setDetector4StateFn then setDetector4StateFn(false) end
		if setAutoCollectGemsStateFn then setAutoCollectGemsStateFn(false) end
		if clearObbyDetectorsFn then clearObbyDetectorsFn() end
	end)
	wipeOldVisualFolders()
	pcall(function()
		if windowRef and type(windowRef.Unload) == "function" then
			windowRef:Unload()
		end
	end)
end

pcall(function()
	local env = (type(getgenv) == "function" and getgenv()) or shared
	if env then
		if type(env.__R3NARD_HUB_CLEANUP) == "function" then
			env.__R3NARD_HUB_CLEANUP()
		end
		env.__R3NARD_HUB_CLEANUP = destroyAll
	end
end)

wipeOldVisualFolders()

local okLoad, Rayfield = pcall(function()
	return loadstring(game:HttpGet("https://sirius.menu/gen2"))()
end)
if not okLoad or not Rayfield then
	warn("[R3NARD HUB] Failed to load Rayfield Gen2")
	return
end

local function notify(title, content, duration)
	if isDestroyed then return end
	pcall(function()
		if windowRef and type(windowRef.Notify) == "function" then
			windowRef:Notify({
				title = tostring(title or "R3NARD HUB"),
				content = tostring(content or ""),
				duration = duration or 3
			})
		elseif type(Rayfield.Notify) == "function" then
			Rayfield:Notify({
				title = tostring(title or "R3NARD HUB"),
				content = tostring(content or ""),
				duration = duration or 3
			})
		end
	end)
end

local Window = Rayfield:CreateWindow({
	name = "R3NARD HUB",
	subtitle = "Rayfield Gen2 • Ember",
	theme = "ember",
	showName = "R3NARD HUB",
	configuration = {
		autoSave = false,
		autoLoad = false,
		fileName = "R3NARD_HUB"
	}
})
windowRef = Window

if type(Window.ChangeTheme) == "function" then
	pcall(function()
		Window:ChangeTheme("ember")
	end)
end

-- ============================================================================
-- SHARED HELPERS & FEATURE LOGIC
-- ============================================================================

local BLUE_HIGHLIGHT = Color3.fromRGB(0, 145, 255)
local BLUE_OUTLINE = Color3.fromRGB(90, 200, 255)

local TEAM_PALETTES = {
	{fill = Color3.fromRGB(255, 65, 65), outline = Color3.fromRGB(255, 155, 155)},
	{fill = Color3.fromRGB(45, 215, 115), outline = Color3.fromRGB(150, 255, 190)},
	{fill = Color3.fromRGB(255, 195, 30), outline = Color3.fromRGB(255, 235, 130)},
	{fill = Color3.fromRGB(185, 85, 255), outline = Color3.fromRGB(225, 175, 255)},
	{fill = Color3.fromRGB(0, 215, 235), outline = Color3.fromRGB(145, 245, 255)},
	{fill = Color3.fromRGB(255, 110, 185), outline = Color3.fromRGB(255, 190, 225)}
}

local SHAPE_GUESS_PALETTES = {
	{fill = Color3.fromRGB(255, 70, 70), outline = Color3.fromRGB(255, 165, 165)},
	{fill = Color3.fromRGB(40, 215, 120), outline = Color3.fromRGB(155, 255, 195)},
	{fill = Color3.fromRGB(255, 190, 35), outline = Color3.fromRGB(255, 235, 135)},
	{fill = Color3.fromRGB(175, 85, 255), outline = Color3.fromRGB(220, 175, 255)},
	{fill = Color3.fromRGB(0, 205, 245), outline = Color3.fromRGB(150, 245, 255)},
	{fill = Color3.fromRGB(255, 105, 180), outline = Color3.fromRGB(255, 185, 225)},
	{fill = Color3.fromRGB(255, 125, 25), outline = Color3.fromRGB(255, 200, 125)},
	{fill = Color3.fromRGB(120, 220, 55), outline = Color3.fromRGB(195, 255, 145)}
}

local customLuaSource = ""

local function runCustomLuaSnippet(sourceCode)
	if isDestroyed then return end
	local code = tostring(sourceCode or "")
	if code:match("^%s*$") then
		notify("Scripting", "Enter Lua code first", 2.5)
		return
	end
	if type(loadstring) ~= "function" then
		notify("Scripting", "loadstring is unavailable in this environment", 3)
		return
	end
	local compiled, compileErr = loadstring(code)
	if not compiled then
		warn("[R3NARD HUB Scripting] Syntax error: " .. tostring(compileErr))
		notify("Scripting Error", tostring(compileErr), 4)
		return
	end
	task.spawn(function()
		if isDestroyed then return end
		local okRun, runErr = pcall(compiled)
		if not okRun then
			warn("[R3NARD HUB Scripting] Runtime error: " .. tostring(runErr))
			notify("Scripting Runtime Error", tostring(runErr), 4)
		else
			notify("Scripting", "Executed Lua snippet", 2)
		end
	end)
end

local function getReferencePosition()
	local char = player and player.Character
	local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))
	if root and root:IsA("BasePart") then
		return root.Position
	end
	if Workspace.CurrentCamera then
		return Workspace.CurrentCamera.CFrame.Position
	end
	return Vector3.zero
end

local function getTorsoCenterCFrame()
	local char = player and player.Character
	if not char then return nil end
	local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
	return (torso and torso:IsA("BasePart")) and torso.CFrame or nil
end

local function getPlayerCurrentSpeed()
	local char = player and player.Character
	if not char then return 0 end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		local ok, ws = pcall(function() return hum.WalkSpeed end)
		if ok and type(ws) == "number" then
			return ws
		end
	end
	local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	if root and root:IsA("BasePart") then
		return root.AssemblyLinearVelocity.Magnitude
	end
	return 0
end

local SHRINK_PART_SIZE = Vector3.new(0.001, 0.001, 0.001)

local function isOwnCharacterDescendant(inst)
	local char = player and player.Character
	return char and inst and inst:IsDescendantOf(char)
end

local function getObjectPosition(obj)
	if not obj or not obj.Parent then return nil end
	if obj:IsA("BasePart") then
		return obj.Position
	elseif obj:IsA("Model") then
		local ok, cf = pcall(function() return obj:GetPivot() end)
		if ok and cf then return cf.Position end
		local okBox, boxCf = pcall(function() return obj:GetBoundingBox() end)
		if okBox and boxCf then return boxCf.Position end
	end
	return nil
end

local function getObjectBounds(obj)
	if not obj or not obj.Parent then return nil, nil end
	if obj:IsA("BasePart") then
		return obj.CFrame, obj.Size
	elseif obj:IsA("Model") then
		local okBox, boxCf, boxSz = pcall(function() return obj:GetBoundingBox() end)
		if okBox and boxCf and boxSz then
			return boxCf, boxSz
		end
		local okPiv, piv = pcall(function() return obj:GetPivot() end)
		if okPiv and piv then
			return piv, Vector3.new(4, 4, 4)
		end
	else
		local partChild = obj:FindFirstChildWhichIsA("BasePart", true)
		if partChild then
			return partChild.CFrame, partChild.Size
		end
	end
	return nil, nil
end

local function findTargetsByScriptName(scriptName)
	local targets = {}
	local seen = {}
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc.Name == scriptName and not isOwnCharacterDescendant(desc) then
			local parent = desc.Parent
			if parent and not isOwnCharacterDescendant(parent) then
				if parent:IsA("BasePart") or parent:IsA("Model") then
					if not seen[parent] then
						seen[parent] = true
						table.insert(targets, parent)
					end
				else
					local partAncestor = parent:FindFirstAncestorWhichIsA("BasePart")
					local modelAncestor = parent:FindFirstAncestorWhichIsA("Model")
					local chosen = partAncestor or modelAncestor
					if chosen and not isOwnCharacterDescendant(chosen) and not seen[chosen] then
						seen[chosen] = true
						table.insert(targets, chosen)
					end
				end
			end
		end
	end
	return targets
end

local function bringTargetToTorsoShrunk(target, torsoCf)
	if not target or not target.Parent or not torsoCf then return false end
	local moved = false
	pcall(function()
		if target:IsA("BasePart") then
			target.Anchored = false
			target.CanCollide = false
			target.AssemblyLinearVelocity = Vector3.zero
			target.AssemblyAngularVelocity = Vector3.zero
			target.Size = SHRINK_PART_SIZE
			target.CFrame = torsoCf
			moved = true
		elseif target:IsA("Model") then
			for _, p in ipairs(target:GetDescendants()) do
				if p:IsA("BasePart") then
					p.Anchored = false
					p.CanCollide = false
					p.AssemblyLinearVelocity = Vector3.zero
					p.AssemblyAngularVelocity = Vector3.zero
					p.Size = SHRINK_PART_SIZE
				end
			end
			target:PivotTo(torsoCf)
			moved = true
		end
	end)
	return moved
end

local function collectByScriptName(scriptName, labelText)
	if isDestroyed then return end
	local torsoCf = getTorsoCenterCFrame()
	if not torsoCf then
		notify("R3NARD HUB", "Character torso not found", 2.5)
		return
	end
	local targets = findTargetsByScriptName(scriptName)
	local count = 0
	for _, target in ipairs(targets) do
		if bringTargetToTorsoShrunk(target, torsoCf) then
			count += 1
		end
	end
	if count > 0 then
		notify("R3NARD HUB", "Moved " .. tostring(count) .. " " .. labelText, 2.5)
	else
		notify("R3NARD HUB", "No " .. labelText .. " (" .. scriptName .. ") found", 2.5)
	end
end

-- Bag & Safety Statue ESP
local espBagEnabled = false
local espBagEntries = {}
local espBagWatchConn = nil

local espStatueEnabled = false
local espStatueEntries = {}
local espStatueWatchConn = nil

local function getAdorneeTagOffset(adornee)
	if not adornee or not adornee.Parent then return 2 end
	if adornee:IsA("BasePart") then
		return (adornee.Size.Y * 0.5) + 1.35
	elseif adornee:IsA("Model") then
		local okBox, _, boxSz = pcall(function() return adornee:GetBoundingBox() end)
		if okBox and boxSz then
			return (boxSz.Y * 0.5) + 1.35
		end
	end
	return 2.2
end

local function createEspHighlight(adornee, fillColor, outlineColor, nameStr)
	local hl = Instance.new("Highlight")
	hl.Name = nameStr
	hl.Adornee = adornee
	hl.FillColor = fillColor
	hl.OutlineColor = outlineColor
	hl.FillTransparency = 0.4
	hl.OutlineTransparency = 0
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.Parent = ensureVisualFolder()
	return hl
end

local function createEspNameTag(adornee, outlineColor, yOffset, tagName)
	local bb = Instance.new("BillboardGui")
	bb.Name = tagName
	bb.Adornee = adornee
	bb.Size = UDim2.new(0, 160, 0, 24)
	bb.StudsOffset = Vector3.new(0, yOffset, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 400
	bb.Parent = ensureVisualFolder()

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = tostring(adornee.Name)
	lbl.TextColor3 = outlineColor
	lbl.TextStrokeColor3 = Color3.fromRGB(66, 26, 8)
	lbl.TextStrokeTransparency = 0.12
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 12
	lbl.Parent = bb
	return bb
end

local function resolveScriptHighlightAdornee(scriptInst)
	if not scriptInst or not scriptInst.Parent or isOwnCharacterDescendant(scriptInst) then return nil end
	local parent = scriptInst.Parent
	if parent:IsA("BasePart") or parent:IsA("Model") then
		return parent
	end
	return parent:FindFirstAncestorWhichIsA("BasePart") or parent:FindFirstAncestorWhichIsA("Model")
end

local function clearEspBucket(entriesMap, connRefSetter)
	if connRefSetter then connRefSetter() end
	for adornee, entry in pairs(entriesMap) do
		if entry then
			if entry.highlight and entry.highlight.Parent then pcall(function() entry.highlight:Destroy() end) end
			if entry.billboard and entry.billboard.Parent then pcall(function() entry.billboard:Destroy() end) end
		end
		entriesMap[adornee] = nil
	end
end

local function refreshScriptEsp(scriptName, entriesMap, fillColor, outlineColor, hlName, tagName)
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc.Name == scriptName then
			local adornee = resolveScriptHighlightAdornee(desc)
			if adornee and adornee.Parent and not entriesMap[adornee] then
				pcall(function()
					local yOff = getAdorneeTagOffset(adornee)
					local hl = createEspHighlight(adornee, fillColor, outlineColor, hlName)
					local bb = createEspNameTag(adornee, outlineColor, yOff, tagName)
					entriesMap[adornee] = {
						highlight = hl,
						billboard = bb
					}
				end)
			end
		end
	end
end

local function setEspBagState(state)
	espBagEnabled = state and true or false
	clearEspBucket(espBagEntries, function()
		if espBagWatchConn then
			pcall(function() espBagWatchConn:Disconnect() end)
			espBagWatchConn = nil
		end
	end)
	if not espBagEnabled or isDestroyed then return end

	refreshScriptEsp("BagScript", espBagEntries, BLUE_HIGHLIGHT, BLUE_OUTLINE, "R3nardBagEsp", "R3nardBagTag")

	espBagWatchConn = Workspace.DescendantAdded:Connect(function(desc)
		if not espBagEnabled or isDestroyed then return end
		if desc.Name == "BagScript" or (desc.Parent and desc.Parent.Name == "BagScript") then
			refreshScriptEsp("BagScript", espBagEntries, BLUE_HIGHLIGHT, BLUE_OUTLINE, "R3nardBagEsp", "R3nardBagTag")
		end
	end)
end
setEspBagStateFn = setEspBagState

local function setEspSafetyStatueState(state)
	espStatueEnabled = state and true or false
	clearEspBucket(espStatueEntries, function()
		if espStatueWatchConn then
			pcall(function() espStatueWatchConn:Disconnect() end)
			espStatueWatchConn = nil
		end
	end)
	if not espStatueEnabled or isDestroyed then return end

	refreshScriptEsp("StatueScript", espStatueEntries, BLUE_HIGHLIGHT, BLUE_OUTLINE, "R3nardStatueEsp", "R3nardStatueTag")

	espStatueWatchConn = Workspace.DescendantAdded:Connect(function(desc)
		if not espStatueEnabled or isDestroyed then return end
		if desc.Name == "StatueScript" or (desc.Parent and desc.Parent.Name == "StatueScript") then
			refreshScriptEsp("StatueScript", espStatueEntries, BLUE_HIGHLIGHT, BLUE_OUTLINE, "R3nardStatueEsp", "R3nardStatueTag")
		end
	end)
end
setEspSafetyStatueStateFn = setEspSafetyStatueState

-- Check Teamers
local teamerHighlights = {}
local teamerHeadTags = {}
local teamerCharConns = {}

local function clearTeamerHighlights()
	for _, conn in ipairs(teamerCharConns) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(teamerCharConns)
	for plr, hl in pairs(teamerHighlights) do
		if hl and hl.Parent then pcall(function() hl:Destroy() end) end
		teamerHighlights[plr] = nil
	end
	for plr, bb in pairs(teamerHeadTags) do
		if bb and bb.Parent then pcall(function() bb:Destroy() end) end
		teamerHeadTags[plr] = nil
	end
end
clearTeamerHighlightsFn = clearTeamerHighlights

local function createTeamerHeadTag(char, palette, groupIdx)
	local head = char:FindFirstChild("Head")
	local adornee = (head and head:IsA("BasePart")) and head or char:FindFirstChildWhichIsA("BasePart")
	if not adornee then return nil end
	local yOffset = (adornee.Name == "Head") and ((adornee.Size.Y * 0.5) + 1.15) or 3.2

	local bb = Instance.new("BillboardGui")
	bb.Name = "R3nardTeamerHeadTag_" .. tostring(groupIdx)
	bb.Adornee = adornee
	bb.Size = UDim2.new(0, 96, 0, 22)
	bb.StudsOffset = Vector3.new(0, yOffset, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 300
	bb.Parent = ensureVisualFolder()

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = "TEAMER"
	lbl.TextColor3 = palette.outline
	lbl.TextStrokeColor3 = Color3.fromRGB(66, 26, 8)
	lbl.TextStrokeTransparency = 0.1
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextSize = 13
	lbl.Parent = bb
	return bb
end

local function applyTeamerGroupHighlights(groupedPlayers)
	clearTeamerHighlights()
	if isDestroyed then return end

	for groupIdx, groupList in ipairs(groupedPlayers) do
		local palette = TEAM_PALETTES[((groupIdx - 1) % #TEAM_PALETTES) + 1]
		for _, plr in ipairs(groupList) do
			if plr and plr.Parent then
				local function attachHighlight(char)
					if isDestroyed or not char then return end
					if teamerHighlights[plr] and teamerHighlights[plr].Parent then teamerHighlights[plr]:Destroy() end
					if teamerHeadTags[plr] and teamerHeadTags[plr].Parent then teamerHeadTags[plr]:Destroy() end
					pcall(function()
						local hl = Instance.new("Highlight")
						hl.Name = "R3nardTeamerHighlight_" .. tostring(groupIdx)
						hl.Adornee = char
						hl.FillColor = palette.fill
						hl.OutlineColor = palette.outline
						hl.FillTransparency = 0.42
						hl.OutlineTransparency = 0
						hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
						hl.Parent = ensureVisualFolder()
						teamerHighlights[plr] = hl

						local tag = createTeamerHeadTag(char, palette, groupIdx)
						if tag then teamerHeadTags[plr] = tag end
					end)
				end

				if plr.Character then attachHighlight(plr.Character) end
				table.insert(teamerCharConns, plr.CharacterAdded:Connect(attachHighlight))
			end
		end
	end
end

local function isFriendsWith(plrA, plrB)
	if not plrA or not plrB or plrA == plrB then return false end
	local ok, res = pcall(function() return plrA:IsFriendsWith(plrB.UserId) end)
	return ok and res == true
end

local function checkTeamers()
	if isDestroyed then return end
	local roster = Players:GetPlayers()
	local n = #roster
	notify("R3NARD HUB", "Checking " .. tostring(n) .. " players...", 2)

	task.spawn(function()
		if isDestroyed then return end
		local adj = {}
		for i = 1, n do adj[i] = {} end
		for i = 1, n do
			for j = i + 1, n do
				if isFriendsWith(roster[i], roster[j]) then
					table.insert(adj[i], j)
					table.insert(adj[j], i)
				end
			end
		end

		local visited, alerts, groupedPlayers = {}, {}, {}
		for i = 1, n do
			if not visited[i] then
				local queue = {i}
				visited[i] = true
				local groupIndices = {}
				local head = 1
				while head <= #queue do
					local curr = queue[head]
					head += 1
					table.insert(groupIndices, curr)
					for _, nxt in ipairs(adj[curr]) do
						if not visited[nxt] then
							visited[nxt] = true
							table.insert(queue, nxt)
						end
					end
				end
				if #groupIndices >= 2 then
					table.sort(groupIndices)
					local groupNames, groupPlrs = {}, {}
					for _, idx in ipairs(groupIndices) do
						local p = roster[idx]
						if p then
							table.insert(groupNames, p.Name)
							table.insert(groupPlrs, p)
						end
					end
					if #groupNames >= 2 then
						local line = table.concat(groupNames, " & ") .. " are teaming!"
						table.insert(alerts, line)
						table.insert(groupedPlayers, groupPlrs)
					end
				end
			end
		end

		if isDestroyed then return end
		applyTeamerGroupHighlights(groupedPlayers)
		if #alerts > 0 then
			notify("Teamers Detected", alerts[1], 3.5)
		else
			notify("R3NARD HUB", "No friend teams found (" .. tostring(n) .. " checked)", 2.5)
		end
	end)
end

-- ObbyDetector (TouchInterest parts inside Build inside Challange/Challenge, excluding "Part"), WinObby, Auto WinObby (Speed 0 -> >0, return 0.25s, repeat on speed 0)
local OBBY_DETECTOR_NAME = "ObbyDetector_Cube"
local DETECTOR4_NAME = "Detector4_Cube"
local SHAPE_DETECTOR_NAME = "ShapeDetector"
local GEM_DETECTOR_NAME = "GemDetector_Cube"
local TARGET_NAMES = {FinishPad = true, Pad = true, Finish = true}
local CHALLENGE_FOLDER_NAMES = {challange = true, challenge = true, challanges = true, challenges = true}
local BUILD_FOLDER_NAMES = {build = true}

local EXTRA_DETECTOR_CFRAMES = {
	CFrame.new(57.32, 15.00, -35.67),
	CFrame.new(107.59, 12.48, -103.67),
	CFrame.new(104.95, 84.06, -34.15),
	CFrame.new(108.00, 12.48, -102.91),
	CFrame.new(80.44, 89.21, -12.04),
	CFrame.new(164.33, 15.30, -75.14),
	CFrame.new(116.37, 15.38, -23.22),
	CFrame.new(600.62, 6.29, 210.73),
	CFrame.new(171.72, 29.32, -15.13),
	CFrame.new(133.01, 45.31, -83.57)
}
local EXTRA_DETECTOR_SIZE = Vector3.new(8, 8, 8)
local activeObbyDetectors = {}

local function isDetectorPartName(name)
	return name == OBBY_DETECTOR_NAME
		or name == DETECTOR4_NAME
		or name == SHAPE_DETECTOR_NAME
		or name == GEM_DETECTOR_NAME
end

local function isObbyExcludedName(inst)
	if not inst then return true end
	if inst.Name == "Part" then return true end
	local parent = inst.Parent
	if parent and parent ~= Workspace and parent.Name == "Part" then
		return true
	end
	return false
end

local function isInsideBuildInsideChallenge(inst)
	if not inst then return false end
	local foundBuild = false
	local foundChallenge = false
	local curr = inst.Parent
	while curr and curr ~= Workspace do
		local lowerName = string.lower(tostring(curr.Name))
		if not foundBuild and BUILD_FOLDER_NAMES[lowerName] then
			foundBuild = true
		elseif foundBuild and CHALLENGE_FOLDER_NAMES[lowerName] then
			foundChallenge = true
			break
		end
		curr = curr.Parent
	end
	return foundBuild and foundChallenge
end

local function hasTouchInterest(part)
	if not part or not part:IsA("BasePart") then return false end
	if part:FindFirstChildWhichIsA("TouchTransmitter", true) ~= nil then
		return true
	end
	return false
end

local function findChallengeBuildTouchParts()
	local results = {}
	local seen = {}
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("BasePart") and not isOwnCharacterDescendant(desc) and not isDetectorPartName(desc.Name) and not isObbyExcludedName(desc) then
			if not seen[desc] and isInsideBuildInsideChallenge(desc) and hasTouchInterest(desc) then
				seen[desc] = true
				table.insert(results, desc)
			end
		end
	end
	return results
end

local function clearObbyDetectors()
	for _, det in ipairs(activeObbyDetectors) do
		if det and det.Parent then pcall(function() det:Destroy() end) end
	end
	table.clear(activeObbyDetectors)
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Name == OBBY_DETECTOR_NAME then
			pcall(function() desc:Destroy() end)
		end
	end
end
clearObbyDetectorsFn = clearObbyDetectors

local function spawnInvisibleDetectorCube(cf, sz, cubeName, listRef)
	if not cf or not sz then return nil end
	local safeSz = Vector3.new(math.max(sz.X, 1), math.max(sz.Y, 1), math.max(sz.Z, 1))
	local cube = Instance.new("Part")
	cube.Name = cubeName or OBBY_DETECTOR_NAME
	cube.Size = safeSz
	cube.CFrame = cf
	cube.Anchored = true
	cube.CanCollide = false
	cube.CanTouch = false
	cube.CanQuery = false
	cube.Massless = true
	cube.Transparency = 1
	cube.Parent = Workspace
	if listRef then table.insert(listRef, cube) end
	return cube
end

local function applyObbyDetectors()
	clearObbyDetectors()
	pcall(function()
		for _, part in ipairs(findChallengeBuildTouchParts()) do
			local cf, sz = getObjectBounds(part)
			spawnInvisibleDetectorCube(cf, sz, OBBY_DETECTOR_NAME, activeObbyDetectors)
		end
		for _, obj in ipairs(Workspace:GetDescendants()) do
			if TARGET_NAMES[obj.Name] and not isDetectorPartName(obj.Name) and not isObbyExcludedName(obj) then
				local cf, sz = getObjectBounds(obj)
				spawnInvisibleDetectorCube(cf, sz, OBBY_DETECTOR_NAME, activeObbyDetectors)
			end
		end
		for _, cf in ipairs(EXTRA_DETECTOR_CFRAMES) do
			spawnInvisibleDetectorCube(cf, EXTRA_DETECTOR_SIZE, OBBY_DETECTOR_NAME, activeObbyDetectors)
		end
	end)
end

local RETURN_DELAY = 0.5
local AUTO_OBBY_RETURN_DELAY = 0.25
local MAX_BRING_PART_AXIS = 45
local MAX_BRING_PART_VOLUME = 35000

local function restorePartSnapshot(part, snap)
	if not part or not part.Parent or not snap then return end
	pcall(function()
		part.Size = snap.Size
		part.CFrame = snap.CFrame
		part.Anchored = snap.Anchored
		part.CanCollide = snap.CanCollide
		part.AssemblyLinearVelocity = Vector3.zero
		part.AssemblyAngularVelocity = Vector3.zero
	end)
end

local function isTooLargeToBring(part)
	if not part or not part:IsA("BasePart") then return true end
	local sz = part.Size
	if math.max(sz.X, sz.Y, sz.Z) > MAX_BRING_PART_AXIS then
		return true
	end
	if (sz.X * sz.Y * sz.Z) > MAX_BRING_PART_VOLUME then
		return true
	end
	return false
end

local function isProtectedBringTarget(part)
	if not part or not part:IsA("BasePart") then return true end
	if isDetectorPartName(part.Name) or TARGET_NAMES[part.Name] or isObbyExcludedName(part) then return true end
	if isTooLargeToBring(part) then return true end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character and part:IsDescendantOf(plr.Character) then return true end
	end
	return false
end

local function isPartInsideDetectorBox(part, det)
	if not part or not det or not part.Parent or not det.Parent then return false end
	local rel = det.CFrame:PointToObjectSpace(part.Position)
	local halfDet = det.Size * 0.5
	local halfPart = part.Size * 0.5
	return math.abs(rel.X) <= (halfDet.X + halfPart.X)
		and math.abs(rel.Y) <= (halfDet.Y + halfPart.Y)
		and math.abs(rel.Z) <= (halfDet.Z + halfPart.Z)
end

local function winObby(returnAfterDelay, holdDuration)
	local movedEntries = {}
	pcall(function()
		local torsoCf = getTorsoCenterCFrame()
		if not torsoCf then return end

		local moved = {}
		local detectors = {}
		for _, obj in ipairs(Workspace:GetDescendants()) do
			if obj:IsA("BasePart") and obj.Name == OBBY_DETECTOR_NAME then
				table.insert(detectors, obj)
			end
		end

		if #detectors > 0 then
			for _, desc in ipairs(Workspace:GetDescendants()) do
				if desc:IsA("BasePart") and not moved[desc] and not isProtectedBringTarget(desc) then
					for _, det in ipairs(detectors) do
						if isPartInsideDetectorBox(desc, det) then
							moved[desc] = true
							local snap = {
								CFrame = desc.CFrame,
								Size = desc.Size,
								Anchored = desc.Anchored,
								CanCollide = desc.CanCollide
							}
							pcall(function()
								desc.Anchored = false
								desc.CanCollide = false
								desc.AssemblyLinearVelocity = Vector3.zero
								desc.AssemblyAngularVelocity = Vector3.zero
								desc.Size = SHRINK_PART_SIZE
								desc.CFrame = torsoCf
							end)
							if returnAfterDelay then
								table.insert(movedEntries, {part = desc, snap = snap})
							end
							break
						end
					end
				end
			end
		end

		for _, part in ipairs(findChallengeBuildTouchParts()) do
			if not moved[part] and not isProtectedBringTarget(part) then
				moved[part] = true
				local snap = {
					CFrame = part.CFrame,
					Size = part.Size,
					Anchored = part.Anchored,
					CanCollide = part.CanCollide
				}
				pcall(function()
					part.Anchored = false
					part.CanCollide = false
					part.AssemblyLinearVelocity = Vector3.zero
					part.AssemblyAngularVelocity = Vector3.zero
					part.Size = SHRINK_PART_SIZE
					part.CFrame = torsoCf
				end)
				if returnAfterDelay then
					table.insert(movedEntries, {part = part, snap = snap})
				end
			end
		end
	end)

	local waitTime = holdDuration or RETURN_DELAY
	if returnAfterDelay and #movedEntries > 0 then
		task.delay(waitTime, function()
			if isDestroyed then return end
			for _, entry in ipairs(movedEntries) do
				restorePartSnapshot(entry.part, entry.snap)
			end
		end)
	end
end

-- Auto WinObby (Triggers when speed changes from 0 to > 0, returns after 0.25s, repeats once speed returns to 0)
local autoWinObbyEnabled = false
local autoWinObbyLoopTask = nil

local function stopAutoWinObbyCycle()
	autoWinObbyEnabled = false
	if autoWinObbyLoopTask then
		pcall(function() task.cancel(autoWinObbyLoopTask) end)
		autoWinObbyLoopTask = nil
	end
end

local function setAutoWinObbyState(state)
	stopAutoWinObbyCycle()
	if not state or isDestroyed then return end
	autoWinObbyEnabled = true
	autoWinObbyLoopTask = task.spawn(function()
		local prevSpeed = getPlayerCurrentSpeed()
		local armedFromZero = (prevSpeed <= 0.01)

		while autoWinObbyEnabled and not isDestroyed do
			local currSpeed = getPlayerCurrentSpeed()
			if currSpeed <= 0.01 then
				armedFromZero = true
			elseif armedFromZero and currSpeed > 0.01 then
				armedFromZero = false
				winObby(true, AUTO_OBBY_RETURN_DELAY)
				task.wait(AUTO_OBBY_RETURN_DELAY + 0.05)
			end
			task.wait(0.05)
		end
	end)
end
setAutoWinObbyStateFn = setAutoWinObbyState

-- Dodgeball Godmode (Prevents sphere objects or BaseParts from reducing health & keeps health full)
local dodgeballGodmodeEnabled = false
local dodgeballGodmodeTask = nil
local dodgeballHumConn = nil
local dodgeballCharConn = nil
local dodgeballTouchConn = nil
local dodgeballDisabledTransmitters = {}
local dodgeballSavedCanTouch = {}

local function isDodgeballDamageSource(inst)
	if not inst or not inst.Parent or isOwnCharacterDescendant(inst) then return false end
	if isDetectorPartName(inst.Name) then return false end
	if inst:IsA("BasePart") then
		if inst:IsA("Part") and inst.Shape == Enum.PartType.Ball then
			return true
		end
		local lowerName = string.lower(tostring(inst.Name))
		if lowerName:find("ball") or lowerName:find("sphere") or lowerName:find("dodge") or lowerName:find("projectile") or lowerName:find("orb") then
			return true
		end
		return true
	end
	return false
end

local function keepHumanoidHealthFull(char)
	if not dodgeballGodmodeEnabled or isDestroyed or not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		pcall(function()
			if hum.MaxHealth <= 0 then
				hum.MaxHealth = 100
			end
			if hum.Health < hum.MaxHealth then
				hum.Health = hum.MaxHealth
			end
		end)
	end
end

local function neutralizeDamageTouchOnPart(part)
	if not dodgeballGodmodeEnabled or isDestroyed then return end
	if not isDodgeballDamageSource(part) then return end
	pcall(function()
		for _, child in ipairs(part:GetChildren()) do
			if child:IsA("TouchTransmitter") and not dodgeballDisabledTransmitters[child] then
				dodgeballDisabledTransmitters[child] = part
				child.Parent = nil
			end
		end
	end)
end

local function restoreDodgeballNeutralizedParts()
	for transmitter, parentPart in pairs(dodgeballDisabledTransmitters) do
		if transmitter and parentPart and parentPart.Parent then
			pcall(function() transmitter.Parent = parentPart end)
		end
		dodgeballDisabledTransmitters[transmitter] = nil
	end
	for part, prevCanTouch in pairs(dodgeballSavedCanTouch) do
		if part and part.Parent then
			pcall(function() part.CanTouch = prevCanTouch end)
		end
		dodgeballSavedCanTouch[part] = nil
	end
end

local function bindDodgeballHumanoid(char)
	if dodgeballHumConn then
		pcall(function() dodgeballHumConn:Disconnect() end)
		dodgeballHumConn = nil
	end
	if not dodgeballGodmodeEnabled or isDestroyed or not char then return end
	keepHumanoidHealthFull(char)
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		dodgeballHumConn = hum.HealthChanged:Connect(function(newHealth)
			if not dodgeballGodmodeEnabled or isDestroyed then return end
			local maxHp = hum.MaxHealth > 0 and hum.MaxHealth or 100
			if newHealth < maxHp then
				pcall(function()
					hum.MaxHealth = maxHp
					hum.Health = maxHp
				end)
			end
		end)
	end
end

local function setDodgeballGodmodeState(state)
	dodgeballGodmodeEnabled = state and true or false
	if dodgeballGodmodeTask then
		pcall(function() task.cancel(dodgeballGodmodeTask) end)
		dodgeballGodmodeTask = nil
	end
	if dodgeballHumConn then
		pcall(function() dodgeballHumConn:Disconnect() end)
		dodgeballHumConn = nil
	end
	if dodgeballCharConn then
		pcall(function() dodgeballCharConn:Disconnect() end)
		dodgeballCharConn = nil
	end
	if dodgeballTouchConn then
		pcall(function() dodgeballTouchConn:Disconnect() end)
		dodgeballTouchConn = nil
	end

	if not dodgeballGodmodeEnabled or isDestroyed then
		restoreDodgeballNeutralizedParts()
		return
	end

	if player and player.Character then
		bindDodgeballHumanoid(player.Character)
	end
	dodgeballCharConn = player.CharacterAdded:Connect(function(char)
		if dodgeballGodmodeEnabled and not isDestroyed then
			bindDodgeballHumanoid(char)
		end
	end)

	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("BasePart") then
			neutralizeDamageTouchOnPart(desc)
		end
	end
	dodgeballTouchConn = Workspace.DescendantAdded:Connect(function(desc)
		if not dodgeballGodmodeEnabled or isDestroyed then return end
		if desc:IsA("BasePart") then
			neutralizeDamageTouchOnPart(desc)
		elseif desc:IsA("TouchTransmitter") and desc.Parent and desc.Parent:IsA("BasePart") then
			neutralizeDamageTouchOnPart(desc.Parent)
		end
	end)

	dodgeballGodmodeTask = task.spawn(function()
		while dodgeballGodmodeEnabled and not isDestroyed do
			if player and player.Character then
				keepHumanoidHealthFull(player.Character)
			end
			task.wait(0.05)
		end
	end)
end
setDodgeballGodmodeStateFn = setDodgeballGodmodeState

-- Redline Immune (Prevents objects from teleporting the player)
local redlineImmuneEnabled = false
local redlineImmuneTask = nil
local redlineTouchConn = nil
local redlineSavedTransmitters = {}
local redlineSavedCanTouch = {}
local lastSafeRootCFrame = nil

local function isTeleportOrRedlineObject(inst)
	if not inst or isOwnCharacterDescendant(inst) then return false end
	local curr = inst
	while curr and curr ~= Workspace do
		local lowerName = string.lower(tostring(curr.Name))
		if lowerName:find("redline") or lowerName:find("teleport") or lowerName:find("tp") or lowerName:find("killbrick") or lowerName:find("void") then
			return true
		end
		curr = curr.Parent
	end
	return false
end

local function blockTeleportPart(part)
	if not redlineImmuneEnabled or isDestroyed then return end
	if not part or not part:IsA("BasePart") or isOwnCharacterDescendant(part) then return end
	if not isTeleportOrRedlineObject(part) then return end
	pcall(function()
		if redlineSavedCanTouch[part] == nil then
			redlineSavedCanTouch[part] = part.CanTouch
		end
		part.CanTouch = false
		for _, child in ipairs(part:GetChildren()) do
			if child:IsA("TouchTransmitter") and not redlineSavedTransmitters[child] then
				redlineSavedTransmitters[child] = part
				child.Parent = nil
			end
		end
	end)
end

local function restoreRedlineBlockedParts()
	for transmitter, parentPart in pairs(redlineSavedTransmitters) do
		if transmitter and parentPart and parentPart.Parent then
			pcall(function() transmitter.Parent = parentPart end)
		end
		redlineSavedTransmitters[transmitter] = nil
	end
	for part, prevCanTouch in pairs(redlineSavedCanTouch) do
		if part and part.Parent then
			pcall(function() part.CanTouch = prevCanTouch end)
		end
		redlineSavedCanTouch[part] = nil
	end
end

local function getCharacterRootPart()
	local char = player and player.Character
	if not char then return nil end
	local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	return (root and root:IsA("BasePart")) and root or nil
end

local function setRedlineImmuneState(state)
	redlineImmuneEnabled = state and true or false
	if redlineImmuneTask then
		pcall(function() task.cancel(redlineImmuneTask) end)
		redlineImmuneTask = nil
	end
	if redlineTouchConn then
		pcall(function() redlineTouchConn:Disconnect() end)
		redlineTouchConn = nil
	end
	lastSafeRootCFrame = nil

	if not redlineImmuneEnabled or isDestroyed then
		restoreRedlineBlockedParts()
		return
	end

	local initRoot = getCharacterRootPart()
	if initRoot then
		lastSafeRootCFrame = initRoot.CFrame
	end

	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("BasePart") then
			blockTeleportPart(desc)
		end
	end
	redlineTouchConn = Workspace.DescendantAdded:Connect(function(desc)
		if not redlineImmuneEnabled or isDestroyed then return end
		if desc:IsA("BasePart") then
			blockTeleportPart(desc)
		elseif desc:IsA("TouchTransmitter") and desc.Parent and desc.Parent:IsA("BasePart") then
			blockTeleportPart(desc.Parent)
		end
	end)

	redlineImmuneTask = task.spawn(function()
		while redlineImmuneEnabled and not isDestroyed do
			local root = getCharacterRootPart()
			if root then
				local currCf = root.CFrame
				if lastSafeRootCFrame then
					local jumpDist = (currCf.Position - lastSafeRootCFrame.Position).Magnitude
					local speed = getPlayerCurrentSpeed()
					local maxNormalStep = math.max(8, (speed * 0.12) + 4)
					if jumpDist > maxNormalStep then
						pcall(function()
							root.AssemblyLinearVelocity = Vector3.zero
							root.AssemblyAngularVelocity = Vector3.zero
							root.CFrame = lastSafeRootCFrame
						end)
					else
						lastSafeRootCFrame = currCf
					end
				else
					lastSafeRootCFrame = currCf
				end
			end
			task.wait(0.05)
		end
	end)
end
setRedlineImmuneStateFn = setRedlineImmuneState

-- Detector4 ("Finish" invisible cubes + SpawnBlock to Detector4)
local detector4Enabled = false
local activeDetector4Cubes = {}
local detector4Tagged = {}
local detector4WatchConn = nil

local function clearDetector4()
	if detector4WatchConn then
		pcall(function() detector4WatchConn:Disconnect() end)
		detector4WatchConn = nil
	end
	for _, cube in ipairs(activeDetector4Cubes) do
		if cube and cube.Parent then pcall(function() cube:Destroy() end) end
	end
	table.clear(activeDetector4Cubes)
	table.clear(detector4Tagged)
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Name == DETECTOR4_NAME then
			pcall(function() desc:Destroy() end)
		end
	end
end

local function addDetector4ForFinishObject(obj)
	if not detector4Enabled or isDestroyed or not obj or not obj.Parent then return end
	if obj.Name ~= "Finish" or detector4Tagged[obj] then return end

	if obj:IsA("BasePart") then
		detector4Tagged[obj] = true
		spawnInvisibleDetectorCube(obj.CFrame, obj.Size, DETECTOR4_NAME, activeDetector4Cubes)
	elseif obj:IsA("Model") then
		detector4Tagged[obj] = true
		local cf, sz = getObjectBounds(obj)
		spawnInvisibleDetectorCube(cf, sz, DETECTOR4_NAME, activeDetector4Cubes)
	end
end

local function setDetector4State(state)
	detector4Enabled = state and true or false
	clearDetector4()
	if not detector4Enabled or isDestroyed then return end

	pcall(function()
		for _, desc in ipairs(Workspace:GetDescendants()) do
			if desc.Name == "Finish" then
				addDetector4ForFinishObject(desc)
			end
		end
		detector4WatchConn = Workspace.DescendantAdded:Connect(function(desc)
			if detector4Enabled and not isDestroyed and desc.Name == "Finish" then
				addDetector4ForFinishObject(desc)
			end
		end)
	end)
end
setDetector4StateFn = setDetector4State

local function getNearestFinishTargetCFrame(fromPos)
	local bestCf = nil
	local bestDist = math.huge

	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc.Name == "Finish" or desc.Name == DETECTOR4_NAME then
			local pos = getObjectPosition(desc)
			if pos then
				local dist = (pos - fromPos).Magnitude
				if dist < bestDist then
					bestDist = dist
					if desc:IsA("BasePart") then
						bestCf = desc.CFrame + Vector3.new(0, (desc.Size.Y * 0.5) + 1.5, 0)
					elseif desc:IsA("Model") then
						local ok, piv = pcall(function() return desc:GetPivot() end)
						bestCf = (ok and piv or CFrame.new(pos)) + Vector3.new(0, 2, 0)
					end
				end
			end
		end
	end

	return bestCf
end

local function moveObjectToCFrame(obj, targetCf)
	if not obj or not obj.Parent or not targetCf then return false end
	local moved = false
	pcall(function()
		if obj:IsA("BasePart") then
			obj.Anchored = false
			obj.AssemblyLinearVelocity = Vector3.zero
			obj.AssemblyAngularVelocity = Vector3.zero
			obj.CFrame = targetCf
			moved = true
		elseif obj:IsA("Model") then
			for _, p in ipairs(obj:GetDescendants()) do
				if p:IsA("BasePart") then
					p.Anchored = false
					p.AssemblyLinearVelocity = Vector3.zero
					p.AssemblyAngularVelocity = Vector3.zero
				end
			end
			obj:PivotTo(targetCf)
			moved = true
		else
			local primaryPart = obj:FindFirstChildWhichIsA("BasePart", true)
			if primaryPart then
				primaryPart.Anchored = false
				primaryPart.AssemblyLinearVelocity = Vector3.zero
				primaryPart.AssemblyAngularVelocity = Vector3.zero
				primaryPart.CFrame = targetCf
				moved = true
			end
		end
	end)
	return moved
end

local function spawnBlockToDetector4()
	if isDestroyed then return end
	local origin = getReferencePosition()
	local nearestBlock = nil
	local bestBlockDist = math.huge

	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc.Name == "Block" then
			local pos = getObjectPosition(desc)
			if pos then
				local d = (pos - origin).Magnitude
				if d < bestBlockDist then
					bestBlockDist = d
					nearestBlock = desc
				end
			end
		end
	end

	if not nearestBlock then
		notify("R3NARD HUB", "No 'Block' found", 2.5)
		return
	end

	local targetCf = getNearestFinishTargetCFrame(origin)
	if not targetCf then
		notify("R3NARD HUB", "No 'Finish' found", 2.5)
		return
	end

	if moveObjectToCFrame(nearestBlock, targetCf) then
		notify("R3NARD HUB", "Moved nearest Block to Finish", 2.5)
	else
		notify("R3NARD HUB", "Could not move Block", 2.5)
	end
end

-- ShapeDetector (Invisible cubes on 1..16) + Auto GuessShapes (Streak/Row Decal-Image Match)
local SHAPE_OBJECT_NAMES = {
	["1"] = true, ["2"] = true, ["3"] = true, ["4"] = true,
	["5"] = true, ["6"] = true, ["7"] = true, ["8"] = true,
	["9"] = true, ["10"] = true, ["11"] = true, ["12"] = true,
	["13"] = true, ["14"] = true, ["15"] = true, ["16"] = true
}

local shapeDetectorEnabled = false
local activeShapeDetectorCubes = {}
local shapeDetectorTagged = {}
local shapeDetectorWatchConn = nil

local autoGuessShapesEnabled = false
local autoTapDelay = 0.25
local autoGuessShapesTask = nil
local shapeGuessHighlights = {}
local decalColorByKey = {}
local nextShapePaletteIndex = 1
local recentStreakKey = nil
local recentStreakCount = 0

local function clearShapeDetectorCubes()
	if shapeDetectorWatchConn then
		pcall(function() shapeDetectorWatchConn:Disconnect() end)
		shapeDetectorWatchConn = nil
	end
	for _, cube in ipairs(activeShapeDetectorCubes) do
		if cube and cube.Parent then pcall(function() cube:Destroy() end) end
	end
	table.clear(activeShapeDetectorCubes)
	table.clear(shapeDetectorTagged)
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Name == SHAPE_DETECTOR_NAME then
			pcall(function() desc:Destroy() end)
		end
	end
end

local function isShapeTargetCandidate(obj)
	if not obj or not obj.Parent or isOwnCharacterDescendant(obj) then return false end
	if obj.Name == SHAPE_DETECTOR_NAME then return false end
	if not SHAPE_OBJECT_NAMES[obj.Name] then return false end
	return obj:IsA("BasePart") or obj:IsA("Model")
end

local function attachShapeDetectorCube(obj)
	if isDestroyed or not obj or not obj.Parent then return end
	if not isShapeTargetCandidate(obj) or shapeDetectorTagged[obj] then return end
	local cf, sz = getObjectBounds(obj)
	if cf and sz then
		shapeDetectorTagged[obj] = true
		spawnInvisibleDetectorCube(cf, sz, SHAPE_DETECTOR_NAME, activeShapeDetectorCubes)
	end
end

local function ensureShapeDetectorsPopulated()
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if isShapeTargetCandidate(desc) then
			attachShapeDetectorCube(desc)
		end
	end
end

local function setShapeDetectorState(state)
	shapeDetectorEnabled = state and true or false
	clearShapeDetectorCubes()
	if not shapeDetectorEnabled or isDestroyed then return end
	ensureShapeDetectorsPopulated()
	shapeDetectorWatchConn = Workspace.DescendantAdded:Connect(function(desc)
		if not shapeDetectorEnabled or isDestroyed then return end
		if SHAPE_OBJECT_NAMES[desc.Name] then
			attachShapeDetectorCube(desc)
		elseif desc.Parent and SHAPE_OBJECT_NAMES[desc.Parent.Name] then
			attachShapeDetectorCube(desc.Parent)
		end
	end)
end
setShapeDetectorStateFn = setShapeDetectorState

local function clearShapeGuessHighlights()
	for adornee, hl in pairs(shapeGuessHighlights) do
		if hl and hl.Parent then pcall(function() hl:Destroy() end) end
		shapeGuessHighlights[adornee] = nil
	end
end

local function getShapeDecalOrImageKey(adornee)
	if not adornee or not adornee.Parent then return nil end
	local keys = {}
	for _, desc in ipairs(adornee:GetDescendants()) do
		if desc:IsA("Decal") or desc:IsA("Texture") then
			local tex = tostring(desc.Texture or "")
			if tex ~= "" then
				table.insert(keys, "tex:" .. tex)
			else
				table.insert(keys, "name:" .. tostring(desc.Name))
			end
		elseif desc:IsA("ImageLabel") or desc:IsA("ImageButton") then
			local img = tostring(desc.Image or "")
			if img ~= "" then
				table.insert(keys, "img:" .. img)
			end
		end
	end
	if #keys == 0 then
		return "slot:" .. tostring(adornee.Name)
	end
	table.sort(keys)
	return table.concat(keys, "|")
end

local function getPaletteForShapeKey(key)
	if not key then
		local pal = SHAPE_GUESS_PALETTES[((nextShapePaletteIndex - 1) % #SHAPE_GUESS_PALETTES) + 1]
		nextShapePaletteIndex += 1
		return pal
	end
	if not decalColorByKey[key] then
		local pal = SHAPE_GUESS_PALETTES[((nextShapePaletteIndex - 1) % #SHAPE_GUESS_PALETTES) + 1]
		nextShapePaletteIndex += 1
		decalColorByKey[key] = pal
	end
	return decalColorByKey[key]
end

local function applyShapeGuessHighlight(adornee, key)
	if not adornee or not adornee.Parent then return end
	local palette = getPaletteForShapeKey(key)
	local hl = shapeGuessHighlights[adornee]
	if not hl or not hl.Parent then
		hl = Instance.new("Highlight")
		hl.Name = "R3nardShapeGuessEsp"
		hl.Adornee = adornee
		hl.FillTransparency = 0.36
		hl.OutlineTransparency = 0
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Parent = ensureVisualFolder()
		shapeGuessHighlights[adornee] = hl
	end
	hl.FillColor = palette.fill
	hl.OutlineColor = palette.outline
end

local function triggerTapOnShapeTarget(adornee)
	if not adornee or not adornee.Parent then return end
	pcall(function()
		for _, desc in ipairs(adornee:GetDescendants()) do
			if desc:IsA("ClickDetector") and type(fireclickdetector) == "function" then
				pcall(fireclickdetector, desc)
			elseif desc:IsA("ProximityPrompt") then
				if type(fireproximityprompt) == "function" then
					pcall(fireproximityprompt, desc)
				else
					pcall(function() desc:InputHoldBegin() end)
				end
			end
		end
	end)

	local char = player and player.Character
	local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))
	if root and root:IsA("BasePart") then
		local part = adornee:IsA("BasePart") and adornee or adornee:FindFirstChildWhichIsA("BasePart", true)
		if part and type(firetouchinterest) == "function" then
			pcall(function()
				firetouchinterest(root, part, 0)
				task.wait(0.03)
				firetouchinterest(root, part, 1)
			end)
		end
	end
end

local function gatherShapeDetectorCandidates()
	local origin = getReferencePosition()
	local detectors = {}
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Name == SHAPE_DETECTOR_NAME then
			table.insert(detectors, desc)
		end
	end

	local keyCounts = {}
	local candidates = {}

	for _, desc in ipairs(Workspace:GetDescendants()) do
		if isShapeTargetCandidate(desc) then
			local insideDetector = (#detectors == 0)
			if not insideDetector then
				local pos = getObjectPosition(desc)
				if pos then
					for _, det in ipairs(detectors) do
						local rel = det.CFrame:PointToObjectSpace(pos)
						local halfDet = (det.Size * 0.5) + Vector3.new(2, 2, 2)
						if math.abs(rel.X) <= halfDet.X and math.abs(rel.Y) <= halfDet.Y and math.abs(rel.Z) <= halfDet.Z then
							insideDetector = true
							break
						end
					end
				end
			end

			if insideDetector then
				local pos = getObjectPosition(desc)
				if pos then
					local key = getShapeDecalOrImageKey(desc) or ("slot:" .. tostring(desc.Name))
					keyCounts[key] = (keyCounts[key] or 0) + 1
					table.insert(candidates, {
						adornee = desc,
						key = key,
						dist = (pos - origin).Magnitude
					})
				end
			end
		end
	end

	for _, item in ipairs(candidates) do
		local rowScore = keyCounts[item.key] or 1
		local streakBonus = (recentStreakKey == item.key and recentStreakCount >= 1) and (recentStreakCount * 10) or 0
		item.priority = (rowScore * 5) + streakBonus
	end

	table.sort(candidates, function(a, b)
		if a.priority ~= b.priority then
			return a.priority > b.priority
		end
		return a.dist < b.dist
	end)

	return candidates
end

local function setAutoGuessShapesState(state)
	autoGuessShapesEnabled = state and true or false
	if autoGuessShapesTask then
		pcall(function() task.cancel(autoGuessShapesTask) end)
		autoGuessShapesTask = nil
	end
	if not autoGuessShapesEnabled or isDestroyed then
		clearShapeGuessHighlights()
		return
	end

	if not shapeDetectorEnabled then
		setShapeDetectorState(true)
	end

	autoGuessShapesTask = task.spawn(function()
		while autoGuessShapesEnabled and not isDestroyed do
			ensureShapeDetectorsPopulated()
			local candidates = gatherShapeDetectorCandidates()
			if #candidates > 0 then
				clearShapeGuessHighlights()
				for _, item in ipairs(candidates) do
					if not autoGuessShapesEnabled or isDestroyed then break end
					if item.adornee and item.adornee.Parent then
						if recentStreakKey == item.key then
							recentStreakCount += 1
						else
							recentStreakKey = item.key
							recentStreakCount = 1
						end
						triggerTapOnShapeTarget(item.adornee)
						applyShapeGuessHighlight(item.adornee, item.key)
					end
					task.wait(math.max(0.02, autoTapDelay))
				end
			else
				task.wait(0.25)
			end
		end
	end)
end
setAutoGuessShapesStateFn = setAutoGuessShapesState

-- Auto CollectGems (Adds invisible cube detector at "Hit" objects/BaseParts and grabs all objects/BaseParts inside the detector)
local autoCollectGemsEnabled = false
local autoCollectGemsTask = nil
local gemDetectorWatchConn = nil
local activeGemDetectorCubes = {}
local gemDetectorTagged = {}

local function clearGemDetectors()
	if gemDetectorWatchConn then
		pcall(function() gemDetectorWatchConn:Disconnect() end)
		gemDetectorWatchConn = nil
	end
	for _, cube in ipairs(activeGemDetectorCubes) do
		if cube and cube.Parent then
			pcall(function() cube:Destroy() end)
		end
	end
	table.clear(activeGemDetectorCubes)
	table.clear(gemDetectorTagged)
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Name == GEM_DETECTOR_NAME then
			pcall(function() desc:Destroy() end)
		end
	end
end

local function attachGemDetectorAtHit(hitInst)
	if not autoCollectGemsEnabled or isDestroyed or not hitInst or not hitInst.Parent then return end
	if hitInst.Name ~= "Hit" or isOwnCharacterDescendant(hitInst) or gemDetectorTagged[hitInst] then return end
	if hitInst.Name == GEM_DETECTOR_NAME then return end

	local cf, sz = getObjectBounds(hitInst)
	if cf and sz then
		gemDetectorTagged[hitInst] = true
		local expandedSz = sz + Vector3.new(4, 4, 4)
		spawnInvisibleDetectorCube(cf, expandedSz, GEM_DETECTOR_NAME, activeGemDetectorCubes)
	end
end

local function ensureGemDetectorsPopulated()
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc.Name == "Hit" then
			attachGemDetectorAtHit(desc)
		end
	end
end

local function isObjectInsideAnyGemDetector(obj, detectors)
	if not obj or not obj.Parent or #detectors == 0 then return false end
	local pos = getObjectPosition(obj)
	if not pos then return false end
	local halfObj = Vector3.new(1, 1, 1)
	if obj:IsA("BasePart") then
		halfObj = obj.Size * 0.5
	elseif obj:IsA("Model") then
		local _, boxSz = getObjectBounds(obj)
		if boxSz then
			halfObj = boxSz * 0.5
		end
	end

	for _, det in ipairs(detectors) do
		if det and det.Parent then
			local rel = det.CFrame:PointToObjectSpace(pos)
			local halfDet = det.Size * 0.5
			if math.abs(rel.X) <= (halfDet.X + halfObj.X)
				and math.abs(rel.Y) <= (halfDet.Y + halfObj.Y)
				and math.abs(rel.Z) <= (halfDet.Z + halfObj.Z) then
				return true
			end
		end
	end
	return false
end

local function findGemTargetsInsideDetectors()
	local targets = {}
	local seen = {}
	local detectors = {}

	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Name == GEM_DETECTOR_NAME then
			table.insert(detectors, desc)
		end
	end

	if #detectors == 0 then
		return targets
	end

	for _, desc in ipairs(Workspace:GetDescendants()) do
		if not isOwnCharacterDescendant(desc) and desc.Name ~= GEM_DETECTOR_NAME then
			if desc:IsA("BasePart") or desc:IsA("Model") then
				if not seen[desc] and isObjectInsideAnyGemDetector(desc, detectors) then
					seen[desc] = true
					table.insert(targets, desc)
				end
			end
		end
	end

	return targets
end

local function moveHitTargetToTorso(obj, torsoCf)
	if not obj or not obj.Parent or not torsoCf then return false end
	local moved = false
	pcall(function()
		if obj:IsA("BasePart") then
			obj.Anchored = false
			obj.CanCollide = false
			obj.AssemblyLinearVelocity = Vector3.zero
			obj.AssemblyAngularVelocity = Vector3.zero
			obj.CFrame = torsoCf
			moved = true
		elseif obj:IsA("Model") then
			for _, p in ipairs(obj:GetDescendants()) do
				if p:IsA("BasePart") then
					p.Anchored = false
					p.CanCollide = false
					p.AssemblyLinearVelocity = Vector3.zero
					p.AssemblyAngularVelocity = Vector3.zero
				end
			end
			obj:PivotTo(torsoCf)
			moved = true
		end
	end)
	return moved
end

local function runAutoCollectGemsTick(lastStatusState)
	ensureGemDetectorsPopulated()
	local targets = findGemTargetsInsideDetectors()
	if #targets == 0 then
		if lastStatusState ~= "waiting" then
			notify("Auto CollectGems", "Waiting for gems to spawn…", 2.5)
		end
		return "waiting"
	end

	if lastStatusState ~= "spawning" then
		notify("Auto CollectGems", "Gems are spawning! Auto Collecting them", 2.5)
	end

	local torsoCf = getTorsoCenterCFrame()
	if torsoCf then
		for _, target in ipairs(targets) do
			if not autoCollectGemsEnabled or isDestroyed then break end
			moveHitTargetToTorso(target, torsoCf)
		end
	end
	return "spawning"
end

local function setAutoCollectGemsState(state)
	autoCollectGemsEnabled = state and true or false
	if autoCollectGemsTask then
		pcall(function() task.cancel(autoCollectGemsTask) end)
		autoCollectGemsTask = nil
	end
	clearGemDetectors()
	if not autoCollectGemsEnabled or isDestroyed then return end

	ensureGemDetectorsPopulated()
	gemDetectorWatchConn = Workspace.DescendantAdded:Connect(function(desc)
		if not autoCollectGemsEnabled or isDestroyed then return end
		if desc.Name == "Hit" then
			attachGemDetectorAtHit(desc)
		elseif desc.Parent and desc.Parent.Name == "Hit" then
			attachGemDetectorAtHit(desc.Parent)
		end
	end)

	autoCollectGemsTask = task.spawn(function()
		local lastStatusState = nil
		while autoCollectGemsEnabled and not isDestroyed do
			lastStatusState = runAutoCollectGemsTick(lastStatusState)
			task.wait(0.15)
		end
	end)
end
setAutoCollectGemsStateFn = setAutoCollectGemsState

-- Remove TeleportBack Objects
local removeTeleportBackEnabled = false
local savedCanTouch = {}
local removedTouchTransmitters = {}
local touchWatchConn = nil

local function shouldIgnoreForTouchBlock(part)
	if not part or not part:IsA("BasePart") then return true end
	if isDetectorPartName(part.Name) then return true end
	local char = player and player.Character
	if char and part:IsDescendantOf(char) then return true end
	return false
end

local function disablePartTouch(part)
	if shouldIgnoreForTouchBlock(part) then return end
	pcall(function()
		if savedCanTouch[part] == nil then savedCanTouch[part] = part.CanTouch end
		part.CanTouch = false
		for _, child in ipairs(part:GetChildren()) do
			if child:IsA("TouchTransmitter") then
				removedTouchTransmitters[child] = part
				child.Parent = nil
			end
		end
	end)
end

local function restorePartTouches()
	for transmitter, parentPart in pairs(removedTouchTransmitters) do
		if transmitter and parentPart and parentPart.Parent then
			pcall(function() transmitter.Parent = parentPart end)
		end
		removedTouchTransmitters[transmitter] = nil
	end
	for part, prevCanTouch in pairs(savedCanTouch) do
		if part and part.Parent then
			pcall(function() part.CanTouch = prevCanTouch end)
		end
		savedCanTouch[part] = nil
	end
end

local function setRemoveTeleportBackState(state)
	removeTeleportBackEnabled = state and true or false
	if touchWatchConn then
		pcall(function() touchWatchConn:Disconnect() end)
		touchWatchConn = nil
	end
	if not removeTeleportBackEnabled then
		restorePartTouches()
		return
	end
	pcall(function()
		for _, desc in ipairs(Workspace:GetDescendants()) do
			if desc:IsA("BasePart") then
				disablePartTouch(desc)
			elseif desc:IsA("TouchTransmitter") and desc.Parent and desc.Parent:IsA("BasePart") then
				disablePartTouch(desc.Parent)
			end
		end
	end)
	touchWatchConn = Workspace.DescendantAdded:Connect(function(desc)
		if not removeTeleportBackEnabled then return end
		if desc:IsA("BasePart") then
			disablePartTouch(desc)
		elseif desc:IsA("TouchTransmitter") and desc.Parent and desc.Parent:IsA("BasePart") then
			disablePartTouch(desc.Parent)
		end
	end)
end
setRemoveTeleportBackStateFn = setRemoveTeleportBackState

-- Highlighter
local MAX_NEARBY_PARTS = 198
local nearbyHighlightEnabled = false
local nearbyVisuals = {}
local nearbyTask = nil
local allPlayersHighlightEnabled = false
local playerHighlights = {}
local playerConnections = {}
local allDetectorsHighlightEnabled = false
local detectorHighlights = {}
local detectorConn = nil

local function createBlueHighlight(adornee)
	local hl = Instance.new("Highlight")
	hl.Name = "R3nardBlueHighlight"
	hl.Adornee = adornee
	hl.FillColor = BLUE_HIGHLIGHT
	hl.OutlineColor = BLUE_OUTLINE
	hl.FillTransparency = 0.45
	hl.OutlineTransparency = 0
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.Parent = ensureVisualFolder()
	return hl
end

local function clearNearbyHighlights()
	for _, item in ipairs(nearbyVisuals) do
		if item and item.Parent then pcall(function() item:Destroy() end) end
	end
	table.clear(nearbyVisuals)
end

local function refreshNearbyParts()
	clearNearbyHighlights()
	if not nearbyHighlightEnabled or isDestroyed then return end
	pcall(function()
		local origin = getReferencePosition()
		local char = player and player.Character

		local candidates = {}
		for _, desc in ipairs(Workspace:GetDescendants()) do
			if desc:IsA("BasePart") and not isDetectorPartName(desc.Name) and (not char or not desc:IsDescendantOf(char)) then
				table.insert(candidates, {part = desc, dist = (desc.Position - origin).Magnitude})
			end
		end
		table.sort(candidates, function(a, b) return a.dist < b.dist end)

		for i = 1, math.min(#candidates, MAX_NEARBY_PARTS) do
			local part = candidates[i].part
			if part and part.Parent then
				pcall(function()
					table.insert(nearbyVisuals, createBlueHighlight(part))
					local bb = Instance.new("BillboardGui")
					bb.Name = "R3nardPartNameTag"
					bb.Adornee = part
					bb.Size = UDim2.new(0, 140, 0, 24)
					bb.StudsOffset = Vector3.new(0, (part.Size.Y * 0.5) + 1.2, 0)
					bb.AlwaysOnTop = true
					bb.MaxDistance = 250
					bb.Parent = ensureVisualFolder()

					local lbl = Instance.new("TextLabel")
					lbl.Size = UDim2.new(1, 0, 1, 0)
					lbl.BackgroundTransparency = 1
					lbl.Text = part.Name
					lbl.TextColor3 = BLUE_OUTLINE
					lbl.TextStrokeColor3 = Color3.fromRGB(66, 26, 8)
					lbl.TextStrokeTransparency = 0.2
					lbl.Font = Enum.Font.GothamBold
					lbl.TextSize = 13
					lbl.Parent = bb
					table.insert(nearbyVisuals, bb)
				end)
			end
		end
	end)
end

local function setNearbyHighlightState(state)
	nearbyHighlightEnabled = state and true or false
	if nearbyTask then
		pcall(function() task.cancel(nearbyTask) end)
		nearbyTask = nil
	end
	if not nearbyHighlightEnabled then
		clearNearbyHighlights()
		return
	end
	refreshNearbyParts()
	nearbyTask = task.spawn(function()
		while nearbyHighlightEnabled and not isDestroyed do
			task.wait(1)
			if nearbyHighlightEnabled and not isDestroyed then
				refreshNearbyParts()
			end
		end
	end)
end
setNearbyHighlightStateFn = setNearbyHighlightState

local function clearPlayerHighlights()
	for _, c in ipairs(playerConnections) do
		pcall(function() c:Disconnect() end)
	end
	table.clear(playerConnections)
	for plr, hl in pairs(playerHighlights) do
		if hl and hl.Parent then pcall(function() hl:Destroy() end) end
		playerHighlights[plr] = nil
	end
end

local function setAllPlayersHighlightState(state)
	allPlayersHighlightEnabled = state and true or false
	clearPlayerHighlights()
	if not allPlayersHighlightEnabled or isDestroyed then return end
	local function attach(plr)
		if plr == player then return end
		local function onChar(char)
			if not allPlayersHighlightEnabled or isDestroyed or not char then return end
			if playerHighlights[plr] and playerHighlights[plr].Parent then playerHighlights[plr]:Destroy() end
			pcall(function() playerHighlights[plr] = createBlueHighlight(char) end)
		end
		if plr.Character then onChar(plr.Character) end
		table.insert(playerConnections, plr.CharacterAdded:Connect(onChar))
	end
	for _, plr in ipairs(Players:GetPlayers()) do attach(plr) end
	table.insert(playerConnections, Players.PlayerAdded:Connect(attach))
end
setAllPlayersHighlightStateFn = setAllPlayersHighlightState

local function clearDetectorHighlights()
	if detectorConn then
		pcall(function() detectorConn:Disconnect() end)
		detectorConn = nil
	end
	for part, hl in pairs(detectorHighlights) do
		if hl and hl.Parent then pcall(function() hl:Destroy() end) end
		detectorHighlights[part] = nil
	end
end

local function setAllDetectorsHighlightState(state)
	allDetectorsHighlightEnabled = state and true or false
	clearDetectorHighlights()
	if not allDetectorsHighlightEnabled or isDestroyed then return end
	local function attach(obj)
		if allDetectorsHighlightEnabled and not isDestroyed and obj:IsA("BasePart") and isDetectorPartName(obj.Name) and not detectorHighlights[obj] then
			pcall(function() detectorHighlights[obj] = createBlueHighlight(obj) end)
		end
	end
	for _, desc in ipairs(Workspace:GetDescendants()) do attach(desc) end
	detectorConn = Workspace.DescendantAdded:Connect(attach)
end
setAllDetectorsHighlightStateFn = setAllDetectorsHighlightState

-- ============================================================================
-- RAYFIELD GEN2 TABS, SECTIONS & CONTROLS
-- ============================================================================

local MainTab = Window:CreateTab({name = "Main", icon = "home"})
MainTab:CreateSection({name = "Main"})
MainTab:CreateButton({
	name = "Check Teamers",
	callback = function()
		checkTeamers()
	end
})

MainTab:CreateSection({name = "Scripting"})
MainTab:CreateInput({
	name = "Lua Script",
	placeholder = "print('hello from R3NARD HUB')",
	flag = "R3nardLuaScriptInput",
	callback = function(text)
		customLuaSource = tostring(text or "")
	end
})
MainTab:CreateButton({
	name = "Run Lua",
	callback = function()
		runCustomLuaSnippet(customLuaSource)
	end
})

MainTab:CreateSection({name = "Bag and Safety Statue"})
MainTab:CreateButton({
	name = "Get Bag",
	callback = function()
		collectByScriptName("BagScript", "Bag")
	end
})
MainTab:CreateButton({
	name = "Get Safety Statue",
	callback = function()
		collectByScriptName("StatueScript", "Safety Statue")
	end
})
MainTab:CreateToggle({
	name = "ESP bag",
	value = false,
	ignoreConfig = true,
	callback = function(enabled)
		setEspBagState(enabled)
	end
})
MainTab:CreateToggle({
	name = "ESP SafetyStatue",
	value = false,
	ignoreConfig = true,
	callback = function(enabled)
		setEspSafetyStatueState(enabled)
	end
})

local ChallangesTab = Window:CreateTab({name = "Challanges", icon = "swords"})
ChallangesTab:CreateSection({name = "Challanges"})
ChallangesTab:CreateToggle({
	name = "ObbyDetector",
	value = false,
	ignoreConfig = true,
	callback = function(enabled)
		if enabled then applyObbyDetectors() else clearObbyDetectors() end
	end
})
ChallangesTab:CreateButton({
	name = "WinObby",
	callback = function()
		winObby(false)
	end
})
ChallangesTab:CreateToggle({
	name = "Auto WinObby",
	value = false,
	ignoreConfig = true,
	callback = function(enabled)
		setAutoWinObbyState(enabled)
	end
})
ChallangesTab:CreateToggle({
	name = "Remove TeleportBack Objects",
	value = false,
	ignoreConfig = true,
	callback = function(enabled)
		setRemoveTeleportBackState(enabled)
	end
})

ChallangesTab:CreateSection({name = "Other challanges"})
ChallangesTab:CreateToggle({
	name = "Detector4",
	value = false,
	ignoreConfig = true,
	callback = function(enabled)
		setDetector4State(enabled)
	end
})
ChallangesTab:CreateButton({
	name = "SpawnBlock to Detector4",
	callback = function()
		spawnBlockToDetector4()
	end
})
ChallangesTab:CreateToggle({
	name = "ShapeDetector",
	value = false,
	ignoreConfig = true,
	callback = function(enabled)
		setShapeDetectorState(enabled)
	end
})
ChallangesTab:CreateToggle({
	name = "Auto GuessShapes",
	value = false,
	ignoreConfig = true,
	callback = function(enabled)
		setAutoGuessShapesState(enabled)
	end
})
ChallangesTab:CreateSlider({
	name = "AutoTap Delay",
	range = {0.05, 2.00},
	increment = 0.05,
	suffix = "s",
	value = autoTapDelay,
	flag = "R3nardAutoTapDelaySlider",
	callback = function(val)
		autoTapDelay = val
	end
})

ChallangesTab:CreateSection({name = "Dodgeball"})
ChallangesTab:CreateToggle({
	name = "Dodgeball Godmode",
	value = false,
	ignoreConfig = true,
	callback = function(enabled)
		setDodgeballGodmodeState(enabled)
	end
})
ChallangesTab:CreateToggle({
	name = "Redline Immune",
	value = false,
	ignoreConfig = true,
	callback = function(enabled)
		setRedlineImmuneState(enabled)
	end
})

ChallangesTab:CreateSection({name = "Gems"})
ChallangesTab:CreateToggle({
	name = "Auto CollectGems",
	value = false,
	ignoreConfig = true,
	callback = function(enabled)
		setAutoCollectGemsState(enabled)
	end
})

local HighlighterTab = Window:CreateTab({name = "Highlighter", icon = "eye"})
HighlighterTab:CreateSection({name = "Highlighter"})
HighlighterTab:CreateToggle({
	name = "Highlight Nearby Parts (198) + Name",
	value = false,
	ignoreConfig = true,
	callback = function(enabled)
		setNearbyHighlightState(enabled)
	end
})
HighlighterTab:CreateToggle({
	name = "Highlight All Players",
	value = false,
	ignoreConfig = true,
	callback = function(enabled)
		setAllPlayersHighlightState(enabled)
	end
})
HighlighterTab:CreateToggle({
	name = "Highlight All Detectors",
	value = false,
	ignoreConfig = true,
	callback = function(enabled)
		setAllDetectorsHighlightState(enabled)
	end
})

-- Enforce all toggles start OFF on load
pcall(function()
	setEspBagState(false)
	setEspSafetyStatueState(false)
	clearObbyDetectors()
	setAutoWinObbyState(false)
	setRemoveTeleportBackState(false)
	setDetector4State(false)
	setShapeDetectorState(false)
	setAutoGuessShapesState(false)
	setDodgeballGodmodeState(false)
	setRedlineImmuneState(false)
	setAutoCollectGemsState(false)
	setNearbyHighlightState(false)
	setAllPlayersHighlightState(false)
	setAllDetectorsHighlightState(false)
end)
