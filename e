--[[
    demonhub | Bubble Gum Simulator
    + RIFTS: 0.1s SCAN + FULL CLEANUP
    + AUTO HATCH OPTIMIZED
    + AUTO HATCH CLOSEST: SPAMS REMOTE + 1s EGG SCAN
    + FULLY OPTIMIZED: task.wait + CACHING + ALL FEATURES
    + MINIGAMES AUTO (Robot Claw, Pet Match, Cart Escape)
    + AUTO REDEEM CODES + AUTO PLAYTIME CLAIM
    by sskint | November 10, 2025
--]]

--// Load Rayfield ---------------------------------------------------------
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

--// Services ---------------------------------------------------------------
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")

--// Remotes ---------------------------------------------------------------
local RemoteEvent = ReplicatedStorage:WaitForChild("Shared")
    :WaitForChild("Framework"):WaitForChild("Network")
    :WaitForChild("Remote"):WaitForChild("RemoteEvent")
local RemoteFunction = ReplicatedStorage:WaitForChild("Shared")
    :WaitForChild("Framework"):WaitForChild("Network")
    :WaitForChild("Remote"):WaitForChild("RemoteFunction")
local SpawnPickups = ReplicatedStorage:WaitForChild("Remotes")
    :WaitForChild("Pickups"):WaitForChild("SpawnPickups")
local CollectPickup = ReplicatedStorage:WaitForChild("Remotes")
    :WaitForChild("Pickups"):WaitForChild("CollectPickup")

--// Rayfield Window -------------------------------------------------------
local Window = Rayfield:CreateWindow({
    Name = "demonhub",
    LoadingTitle = "demonhub",
    LoadingSubtitle = "sskint",
    ConfigurationSaving = { Enabled = true, FolderName = "demonhub" }
})

--// Helper: Fire Touch 10 Times --------------------------------------------
local function fireTouchTenTimes(part)
    if not part or not part:FindFirstChild("UnlockHitbox") then return end
    local hitbox = part.UnlockHitbox
    if not hitbox or not hitbox:FindFirstChild("TouchInterest") then return end
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    for i = 1, 10 do
        firetouchinterest(root, hitbox, 0); task.wait()
        firetouchinterest(root, hitbox, 1); task.wait(0.05)
    end
end

--// UNLOCKS TAB -----------------------------------------------------------
local UnlocksTab = Window:CreateTab("Unlocks")

-- Unlock Overworld
UnlocksTab:CreateButton({
    Name = "Unlock Overworld",
    Callback = function()
        local world = Workspace:FindFirstChild("Worlds") and Workspace.Worlds:FindFirstChild("The Overworld")
        if not world then Rayfield:Notify({Title="Error",Content="Overworld not found!",Duration=3}); return end
        local c = 0
        for _,island in ipairs(world.Islands:GetChildren()) do
            if island:FindFirstChild("Island") then fireTouchTenTimes(island.Island); c+=1 end
        end
        Rayfield:Notify({Title="Unlocked",Content=string.format("Unlocked %d Overworld islands (10x)!",c),Duration=4})
    end
})

-- Unlock Minigame Paradise
UnlocksTab:CreateButton({
    Name = "Unlock Minigame Paradise",
    Callback = function()
        local world = Workspace:FindFirstChild("Worlds") and Workspace.Worlds:FindFirstChild("Minigame Paradise")
        if not world then Rayfield:Notify({Title="Error",Content="Minigame Paradise not found!",Duration=3}); return end
        local c = 0
        for _,island in ipairs(world.Islands:GetChildren()) do fireTouchTenTimes(island); c+=1 end
        Rayfield:Notify({Title="Unlocked",Content=string.format("Unlocked %d Minigame islands (10x)!",c),Duration=4})
    end
})

--// AUTO REDEEM CODES ------------------------------------------------------
local autoRedeemEnabled = false
local codes = {
    "release","lucky","easter","update2","update3","sylentlyssorry","update4","update5","update6","update7",
    "update8","update9","update10","update11","update12","update13","update15","world3","onemorebonus",
    "fishe","fishfix","update16","season6","season7","bugfix","plasma","milestones","retroslop","obby",
    "autumn","superpuff","cornmaze","halloween","maidnert","ripsoulofplant","adminabuse","miniupdate",
    "shutdown","ogbgs","throwback"
}

UnlocksTab:CreateToggle({
    Name = "Auto Redeem All Codes",
    CurrentValue = false,
    Callback = function(v)
        autoRedeemEnabled = v
        if v then
            task.spawn(function()
                for _, code in ipairs(codes) do
                    if not autoRedeemEnabled then break end
                    local success, result = pcall(function()
                        return RemoteFunction:InvokeServer("RedeemCode", code)
                    end)
                    if success then
                        if result == true or (type(result) == "string" and result:find("success")) then
                            print("Redeemed: " .. code)
                        else
                            warn("Failed: " .. code .. " | " .. tostring(result))
                        end
                    else
                        warn("Error redeeming " .. code .. ": " .. tostring(result))
                    end
                    task.wait(1.1) -- Anti-rate limit
                end
                Rayfield:Notify({Title="Codes", Content="Finished redeeming all codes!", Duration=5})
            end)
            Rayfield:Notify({Title="Auto Redeem", Content="Started redeeming " .. #codes .. " codes...", Duration=3})
        end
    end
})

--// AUTO CLAIM PLAYTIME REWARDS --------------------------------------------
local autoPlaytimeEnabled = false
UnlocksTab:CreateToggle({
    Name = "Auto Claim Playtime Rewards",
    CurrentValue = false,
    Callback = function(v)
        autoPlaytimeEnabled = v
        if v then
            task.spawn(function()
                while autoPlaytimeEnabled do
                    pcall(function()
                        RemoteEvent:FireServer("ClaimAllPlaytime")
                    end)
                    task.wait(1)
                end
            end)
            Rayfield:Notify({Title="Playtime", Content="Auto claiming every 1s", Duration=3})
        else
            Rayfield:Notify({Title="Playtime", Content="Stopped", Duration=2})
        end
    end
})

--// AUTOMATION TAB --------------------------------------------------------
local AutoTab = Window:CreateTab("Automation")

local autoBubbleEnabled = false
AutoTab:CreateToggle({
    Name = "Auto Bubble",
    CurrentValue = false,
    Callback = function(v)
        autoBubbleEnabled = v
        if v then task.spawn(function()
            while autoBubbleEnabled do
                RemoteEvent:FireServer("BlowBubble")
                task.wait(0.1)
            end
        end) end
    end
})

--// EGG LIST --------------------------------------------------------------
local eggList = {
    "Food Egg","Super OG Egg","OG Egg","Super Silly Egg","Puppet Egg","100M Egg","200M Egg","500M Egg","Atlantis Egg","Aura Egg","Autumn Egg","Beach Egg","Bee Egg","Brainrot Egg","Bruh Egg",
    "Bunny Egg","Candy Egg","Cartoon Egg","Chance Egg","Classic Egg","Common Egg","Costume Egg","Crystal Egg","Cyber Egg","Dark Egg",
    "Developer Egg","Dreamer Egg","Duality Egg","Easter Egg","Easter2 Egg","Federation Egg","Fossil Egg","Fruit Egg","Game Egg",
    "Hell Egg","Icecream Egg","Iceshard Egg","Icy Egg","Inferno Egg","Infinity Egg","Jester Egg","July4th Egg","Lava Egg","Light Egg",
    "Lunar Egg","Magma Egg","Mining Egg","Mutant Egg","Neon Egg","Nightmare Egg","Pastel Egg","Pirate Egg","Pumpkin Egg","Rainbow Egg",
    "Season 1 Egg","Season 2 Egg","Season 3 Egg","Season 4 Egg","Season 5 Egg","Season 6 Egg","Season 7 Egg","Season 8 Egg","Season 9 Egg",
    "Secret Egg","Series 1 Egg","Series 2 Egg","Shadow Egg","Shop Egg","Showman Egg","Silly Egg","Sinister Egg","Spikey Egg","Spooky Egg",
    "Spotted Egg","Stellaris Egg","Throwback Egg","Underworld Egg","Vine Egg","Void Egg","Voidcrystal Egg"
}
table.sort(eggList)

local eggNamesSet = {}
for _, eggName in ipairs(eggList) do eggNamesSet[eggName] = true end

--// SHARED HATCH AMOUNT ---------------------------------------------------
local hatchAmount = 100


--// AUTO HATCH: MULTI-SELECT ---------------------------------------------
local selectedHatchEggs = {}
local autoHatchEnabled = false

AutoTab:CreateDropdown({
    Name = "Select Eggs to Auto Hatch",
    Options = eggList,
    CurrentOption = {},
    MultipleOptions = true,
    Callback = function(selected)
        selectedHatchEggs = selected
        Rayfield:Notify({Title="Auto Hatch", Content="Selected: "..(#selected>0 and table.concat(selected, ", ") or "None"), Duration=3})
    end
})

AutoTab:CreateToggle({
    Name = "Auto Hatch selected Eggs",
    CurrentValue = false,
    Callback = function(v)
        autoHatchEnabled = v
        if v and #selectedHatchEggs == 0 then
            Rayfield:Notify({Title="Error", Content="Select at least one egg", Duration=3})
            return
        end
        if v then
            task.spawn(function()
                while autoHatchEnabled do
                    for _, egg in ipairs(selectedHatchEggs) do
                        if not autoHatchEnabled then break end
                        RemoteEvent:FireServer("HatchEgg", egg, hatchAmount)
                        task.wait(0.1)
                    end
                    task.wait(0.05)
                end
            end)
            Rayfield:Notify({Title="Auto Hatch ON", Content="Hatching "..#selectedHatchEggs.." eggs x"..hatchAmount, Duration=3})
        end
    end
})

--// AUTO HATCH CLOSEST EGG (SPAM + 1s SCAN) ------------------------------
local autoHatchClosestEnabled = false
local closestEggDistance = 30
local currentClosestEgg = nil
local eggCache = {}

local function refreshEggCache()
    eggCache = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if eggNamesSet[obj.Name] then
            local part = obj:IsA("BasePart") and obj or (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart"))
            if part then
                table.insert(eggCache, { name = obj.Name, position = part.Position })
            end
        end
    end
end

AutoTab:CreateToggle({
    Name = "Auto Hatch Closest Egg",
    CurrentValue = false,
    Callback = function(v)
        autoHatchClosestEnabled = v
        if v then
            refreshEggCache()
            task.spawn(function()
                local scanTimer = 0
                while autoHatchClosestEnabled do
                    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if not root then task.wait(0.5); continue end

                    local playerPos = root.Position
                    local closestName = nil
                    local closestDist = math.huge

                    for _, egg in ipairs(eggCache) do
                        local dist = (playerPos - egg.position).Magnitude
                        if dist < closestDist and dist <= closestEggDistance then
                            closestDist = dist
                            closestName = egg.name
                        end
                    end

                    if closestName and closestName ~= currentClosestEgg then
                        currentClosestEgg = closestName
                        Rayfield:Notify({
                            Title = "Hatching",
                            Content = "" .. closestName .. " x" .. hatchAmount .. " (~" .. math.floor(closestDist) .. " studs)",
                            Duration = 2
                        })
                    end

                    if currentClosestEgg then
                        RemoteEvent:FireServer("HatchEgg", currentClosestEgg, hatchAmount)
                    end

                    scanTimer += 0.05
                    if scanTimer >= 1 then
                        refreshEggCache()
                        scanTimer = 0
                    end

                    task.wait(0.05)
                end
            end)
            Rayfield:Notify({Title="Auto Hatch", Content="Hatching closest egg | Scans every 1s", Duration=3})
        else
            currentClosestEgg = nil
            eggCache = {}
        end
    end
})

AutoTab:CreateSlider({
    Name = "Proximity Distance ",
    Range = {10, 100},
    Increment = 5,
    CurrentValue = closestEggDistance,
    Callback = function(v) closestEggDistance = v end
})



--// AUTO PICKUPS ----------------------------------------------------------
local autoPickupsEnabled = false
local pickupConnection = nil
local pickupQueue = {}
AutoTab:CreateToggle({
    Name = "Auto Pickups",
    CurrentValue = false,
    Callback = function(v)
        autoPickupsEnabled = v
        if v then
            task.spawn(function()
                while autoPickupsEnabled do
                    if #pickupQueue > 0 then
                        for _, id in ipairs(pickupQueue) do
                            CollectPickup:FireServer(id)
                        end
                        pickupQueue = {}
                    end
                    task.wait(0.5)
                end
            end)
            pickupConnection = SpawnPickups.OnClientEvent:Connect(function(d)
                if not autoPickupsEnabled or not d then return end
                for _, p in ipairs(d) do
                    local id = p.Id or p.id
                    if id and type(id) == "string" and #id == 36 then
                        table.insert(pickupQueue, id)
                    end
                end
            end)
            Rayfield:Notify({Title="Auto Pickups",Content="ON",Duration=4})
        else
            if pickupConnection then pickupConnection:Disconnect(); pickupConnection = nil end
            pickupQueue = {}
        end
    end
})
--// RIFT MANAGER SYSTEM (SIMPLIFIED) --------------------------------------
local RiftTab = Window:CreateTab("Rifts")

--// Internal Data
local RiftMemory = {} -- This will now ONLY store the rift instances, no UI
local originalPosition = nil
local returnedToOriginal = false
local autoTPEnabled = false
local returnToPositionEnabled = true
local autoMemoryClearEnabled = false
local luckThreshold = 0
local selectedRiftTypes = {}
local teleportDistanceThreshold = 5

--// Rift Name Map
local RiftNameMap = {
    ["event-1"] = "Pumpkin Egg",
    ["event-2"] = "Costume Egg",
    ["event-3"] = "Sinister Egg",
    ["event-4"] = "Mutant Egg",
    ["event-5"] = "Puppet Egg",
}

--// ⚙️ UI ELEMENTS (Simplified)

-- This is the ONLY label we need, to show the current target.
local CurrentTargetLabel = RiftTab:CreateLabel("Current Target: None")

-- Multi-select dropdown
local RiftSelect = RiftTab:CreateDropdown({
    Name = "Select Rift Types to Prioritize",
    Options = {"Pumpkin Egg", "Costume Egg", "Sinister Egg", "Mutant Egg", "Puppet Egg"},
    CurrentOption = {},
    MultipleOptions = true,
    Callback = function(selected)
        selectedRiftTypes = {}
        for _, riftName in ipairs(selected) do
            for id, name in pairs(RiftNameMap) do
                if name == riftName then
                    selectedRiftTypes[id] = true
                end
            end
        end
    end
})

-- Luck threshold slider
RiftTab:CreateSlider({
    Name = "Luck Threshold",
    Range = {0, 10000},
    Increment = 50,
    Suffix = "x",
    CurrentValue = 0,
    Callback = function(value)
        luckThreshold = value
    end
})

-- Return to original toggle
RiftTab:CreateToggle({
    Name = "Return to Original Position When Auto TP Stops",
    CurrentValue = true,
    Callback = function(v)
        returnToPositionEnabled = v
    end
})


--// Utility Functions (Unchanged)

local function generateRiftID(rift)
    local id = HttpService:GenerateGUID(false)
    rift:SetAttribute("_riftID", id)
    return id
end

local function getLuckFromRift(rift)
    if not rift or not rift.Parent then return 0 end
    local luckObj = rift:FindFirstChild("Display")
        and rift.Display:FindFirstChild("SurfaceGui")
        and rift.Display.SurfaceGui:FindFirstChild("Icon")
        and rift.Display.SurfaceGui.Icon:FindFirstChild("Luck")
    if not luckObj then return 0 end
    if luckObj:IsA("TextLabel") then
        local text = luckObj.Text:gsub("[^%d%.]", "")
        return tonumber(text) or 0
    elseif luckObj:IsA("NumberValue") then
        local v = luckObj.Value
        if typeof(v) == "NumberRange" then return v.Max or v.Min or 0
        else return tonumber(v) or 0 end
    elseif luckObj:IsA("StringValue") then
        local num = tonumber(luckObj.Value)
        if not num and typeof(luckObj.Value) == "NumberRange" then
            return luckObj.Value.Max or luckObj.Value.Min or 0
        end
        return num or 0
    end
    return 0
end

local function getRiftCFrame(rift)
    if not rift or not rift.Parent then return nil end
    local spawn = rift:FindFirstChild("EggPlatformSpawn")
    if not spawn then return nil end
    if spawn:IsA("BasePart") then
        return spawn.CFrame
    elseif spawn:IsA("Model") then
        if spawn.PrimaryPart then return spawn.PrimaryPart.CFrame
        else
            local part = spawn:FindFirstChildWhichIsA("BasePart", true)
            if part then return part.CFrame end
        end
    end
    return nil
end

local function teleportToRift(rift)
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not root then return false end
    local cf = getRiftCFrame(rift)
    if cf then
        root.CFrame = cf + Vector3.new(0, 3, 0)
        return true
    end
    return false
end

local function returnToOriginalPosition()
    if not returnToPositionEnabled then return end
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if root and originalPosition then
        root.CFrame = originalPosition
    end
end


local function removeRiftFromMemory(id)
    -- This function is now EXTREMELY simple. It just removes from the table.
    RiftMemory[id] = nil
end

--// Rift Refresh Logic (Simplified)

local function refreshRifts()
    local folder = Workspace:FindFirstChild("Rendered") and Workspace.Rendered:FindFirstChild("Rifts")
    local seen = {}

    if folder then
        -- Populate 'seen' table with currently visible rifts
        for _, rift in ipairs(folder:GetChildren()) do
            if rift:IsA("Model") then
                local id = rift:GetAttribute("_riftID") or generateRiftID(rift)
                seen[id] = true
                -- local luck = getLuckFromRift(rift) -- Not needed here

                if not RiftMemory[id] then
                    -- New rift found, just add to memory
                    RiftMemory[id] = rift
                end
                -- No 'else' needed. We don't update any UI here.
            end
        end
    else
        -- Folder not found, handle return to original position
        if autoTPEnabled and not returnedToOriginal then
            returnToOriginalPosition()
            returnedToOriginal = true
            Rayfield:Notify({
                Title = "Rift Scanner",
                Content = "Rifts not found, returned to original position.",
                Duration = 3
            })
        end
    end

    -- Cleanup deleted Rifts (This now runs regardless of 'folder' existing)
    for id, rift in pairs(RiftMemory) do
        if not seen[id] or not (rift and rift.Parent) then
            removeRiftFromMemory(id)
        end
    end

    -- Choose best Rift
    local bestRift, bestLuck = nil, -math.huge
    for id, rift in pairs(RiftMemory) do -- RiftMemory is now clean
        if rift and rift.Parent then -- Check validity again just in case
            local internalName = rift.Name
            local luck = getLuckFromRift(rift)
            local allowed = true

            if next(selectedRiftTypes) then -- Check if filters are set
                allowed = selectedRiftTypes[internalName] == true
            end

            if allowed and luck >= luckThreshold and luck > bestLuck then
                bestLuck = luck
                bestRift = rift
            end
        end
    end

    -- Handle auto TP
    if not autoTPEnabled then
        CurrentTargetLabel:Set("Current Target: (Auto TP Disabled)")
        return
    end

    if not bestRift then
        if not returnedToOriginal then
            returnToOriginalPosition()
            returnedToOriginal = true
            Rayfield:Notify({
                Title = "Rift Scanner",
                Content = "No valid rifts left — returned to start.",
                Duration = 3
            })
        end
        CurrentTargetLabel:Set("Current Target: None")
        return
    end

    if returnedToOriginal then
        returnedToOriginal = false
    end

    -- Update the SINGLE label to show what we are targeting
    local name = RiftNameMap[bestRift.Name] or bestRift.Name
    CurrentTargetLabel:Set(("Current Target: %s (%.1fx Luck)"):format(name, bestLuck))

    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if root then
        local cf = getRiftCFrame(bestRift)
        if cf and (root.Position - cf.Position).Magnitude > teleportDistanceThreshold then
            teleportToRift(bestRift)
        end
    end
end


--// Auto TP Toggle
RiftTab:CreateToggle({
    Name = "Auto TP to Filtered Rifts",
    CurrentValue = false,
    Callback = function(v)
        autoTPEnabled = v
        if v then
            local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if root then
                originalPosition = root.CFrame
                returnedToOriginal = false
                Rayfield:Notify({
                    Title = "Rift Scanner",
                    Content = "Saved current position for return.",
                    Duration = 2
                })
            end
        else
            if returnToPositionEnabled then
                returnToOriginalPosition()
                Rayfield:Notify({
                    Title = "Rift Scanner",
                    Content = "Returned to start.",
                    Duration = 2
                })
            end
            returnedToOriginal = false
        end
    end
})

--// 🔁 Fast Scan Loop
task.spawn(function()
    while true do
        pcall(refreshRifts)
        task.wait(0.1)
    end
end)


--// MINIGAMES TAB --------------------------------------------------------
local MiniTab = Window:CreateTab("Minigames")
-- Load Remote paths
local Remote = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Framework"):WaitForChild("Network"):WaitForChild("Remote")
local DiceRemoteEvent = Remote:WaitForChild("RemoteEvent")
local DiceRemoteFunction = Remote:WaitForChild("RemoteFunction")

local loops = { finish = nil, skip = nil, start = nil, fastroll = nil }
local _G_toggles = { finish = false, skip = false, start = false, fastroll = false }
local _G_intervals = { finish = 2, skip = 3, start = 1 }
local _G_selected = { machine = "Robot Claw", difficulty = "Insane" }

local function safeFire(args) pcall(function() DiceRemoteEvent:FireServer(unpack(args)) end) end

-- Loops
local function finishLoop()
    while task.wait(_G_intervals.finish) do if not _G_toggles.finish then break end; DiceRemoteEvent:FireServer("FinishMinigame") end
end
local function skipLoop()
    while task.wait(_G_intervals.skip) do if not _G_toggles.skip then break end; safeFire({"SkipMinigameCooldown", _G_selected.machine}) end
end
local function startLoop()
    while task.wait(_G_intervals.start) do if not _G_toggles.start then break end; safeFire({"StartMinigame", _G_selected.machine, _G_selected.difficulty}) end
end
local function fastRollLoop()
    local L,D=0,0.05
    while task.wait(D) do
        if not _G_toggles.fastroll then break end
        if tick()-L<D then continue end
        L=tick()
        pcall(function() DiceRemoteEvent:FireServer("ClaimTile"); DiceRemoteFunction:InvokeServer() end)
    end
end

-- Dropdowns
MiniTab:CreateDropdown({Name="Select Machine", Options={"Robot Claw","Pet Match","Cart Escape"}, CurrentOption=_G_selected.machine, Callback=function(opt) _G_selected.machine=opt; if _G_toggles.start and loops.start then task.cancel(loops.start); loops.start=task.spawn(startLoop) end end})
MiniTab:CreateDropdown({Name="Select Difficulty", Options={"Easy","Medium","Hard","Insane"}, CurrentOption=_G_selected.difficulty, Callback=function(opt) _G_selected.difficulty=opt; if _G_toggles.start and loops.start then task.cancel(loops.start); loops.start=task.spawn(startLoop) end end})

-- Toggles
MiniTab:CreateToggle({Name="Spam Finish Minigame", CurrentValue=false, Callback=function(s) _G_toggles.finish=s if s then loops.finish=task.spawn(finishLoop) else if loops.finish then task.cancel(loops.finish); loops.finish=nil end end end})
MiniTab:CreateSlider({Name="Finish delay", Range={0.1,3}, Increment=0.1, Suffix="s", CurrentValue=_G_intervals.finish, Callback=function(v) _G_intervals.finish=v; if _G_toggles.finish and loops.finish then task.cancel(loops.finish); loops.finish=task.spawn(finishLoop) end end})

MiniTab:CreateToggle({Name="Auto Skip Cooldown", CurrentValue=false, Callback=function(s) _G_toggles.skip=s if s then loops.skip=task.spawn(skipLoop) else if loops.skip then task.cancel(loops.skip); loops.skip=nil end end end})
MiniTab:CreateSlider({Name="Skip delay", Range={0.1,3}, Increment=0.1, Suffix="s", CurrentValue=_G_intervals.skip, Callback=function(v) _G_intervals.skip=v; if _G_toggles.skip and loops.skip then task.cancel(loops.skip); loops.skip=task.spawn(skipLoop) end end})

MiniTab:CreateToggle({Name="Auto Start Minigame", CurrentValue=false, Callback=function(s) _G_toggles.start=s if s then loops.start=task.spawn(startLoop) else if loops.start then task.cancel(loops.start); loops.start=nil end end end})
MiniTab:CreateSlider({Name="Start delay", Range={0.1,3}, Increment=0.1, Suffix="s", CurrentValue=_G_intervals.start, Callback=function(v) _G_intervals.start=v; if _G_toggles.start and loops.start then task.cancel(loops.start); loops.start=task.spawn(startLoop) end end})

MiniTab:CreateToggle({Name="Fast Roll Dices", CurrentValue=false, Callback=function(s) _G_toggles.fastroll=s if s then loops.fastroll=task.spawn(fastRollLoop) else if loops.fastroll then task.cancel(loops.fastroll); loops.fastroll=nil end end end})

--// WEBHOOK TAB -----------------------------------------------------------
local WebhookTab = Window:CreateTab("Webhook")
local webhookUrl = ""
local webhookEnabled = false
local webhookQueue = {}
local lastSent = 0
local function fixUrl(u) return u:gsub("%s",""):gsub("^https?://discordapp%.com/", "https://discord.com/") end

WebhookTab:CreateInput({ Name = "Discord Webhook URL", PlaceholderText = "https://discord.com/api/webhooks/...", Callback = function(t) webhookUrl = fixUrl(t) end })
WebhookTab:CreateButton({ Name = "Save Webhook URL", Callback = function() webhookUrl = fixUrl(webhookUrl); Rayfield:Notify({Title="Saved", Content="Webhook URL saved!", Duration=2}) end })
WebhookTab:CreateButton({ Name = "Test Webhook", Callback = function()
    if not webhookUrl:match("^https://discord%.com/api/webhooks/") then
        Rayfield:Notify({Title="Error", Content="Invalid URL!", Duration=3}); return
    end
    table.insert(webhookQueue, {type="text", content="Test from demonhub! request() WORKS!"})
    Rayfield:Notify({Title="Test Queued", Content="Sending via request()...", Duration=3})
end })
WebhookTab:CreateToggle({ Name = "Enable Hatch Webhook", CurrentValue = false, Callback = function(v) webhookEnabled = v; Rayfield:Notify({Title="Webhook", Content=v and "ON" or "OFF", Duration=2}) end })

--// WEBHOOK HELPERS -------------------------------------------------------
local function SendMessage(url, msg)
    if not url then return end
    pcall(function()
        request({ Url = url, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = HttpService:JSONEncode({content = msg}) })
    end)
end
local function SendEmbed(url, embed)
    if not url then return end
    pcall(function()
        request({ Url = url, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = HttpService:JSONEncode({embeds = {embed}}) })
    end)
end
task.spawn(function()
    while true do
        if #webhookQueue > 0 and tick() - lastSent >= 1 then
            local item = table.remove(webhookQueue, 1)
            if item.type == "text" then SendMessage(webhookUrl, item.content)
            elseif item.type == "embed" then SendEmbed(webhookUrl, item.embed) end
            lastSent = tick()
        end
        task.wait(1)
    end
end)

--// PET IMAGE URL BUILDER -------------------------------------------------
local function petImageUrl(petName, isShiny, isMythic, isOG)
    local prefix = ""
    if isOG     then prefix = "og_" end
    if isMythic then prefix = prefix .. (prefix ~= "" and "" or "") .. "mythic_" end
    if isShiny  then prefix = prefix .. (prefix ~= "" and "" or "") .. "shiny_" end
    local clean = petName:gsub("%s+", "_"):lower()
    return ("https://content.bgsi.io/%s%s.webp"):format(prefix, clean)
end

--// LEADERSTAT HELPERS ----------------------------------------------------
local function getHatchStat()
    for _, v in ipairs(LocalPlayer.leaderstats:GetChildren()) do
        if v.Name:find("Hatches") then return v end
    end
end
local lastTotalHatches = 0
local function readTotalHatches()
    local stat = getHatchStat()
    if stat and stat:IsA("IntValue") then
        return stat.Value
    end
    return 0
end

--// GET EXIST COUNT FOR SPECIFIC VARIANT ---------------------------------
local function getExistCount(petName, isShiny, isMythic, isOG)
    local variants = {}
    if isOG and isMythic and isShiny then
        table.insert(variants, petName .. " Shiny Mythic OG")
        table.insert(variants, "Shiny Mythic OG " .. petName)
    elseif isOG and isMythic then
        table.insert(variants, petName .. " Mythic OG")
        table.insert(variants, "Mythic OG " .. petName)
    elseif isOG and isShiny then
        table.insert(variants, petName .. " Shiny OG")
        table.insert(variants, "Shiny OG " .. petName)
    elseif isMythic and isShiny then
        table.insert(variants, petName .. " Shiny Mythic")
        table.insert(variants, "Shiny Mythic " .. petName)
    elseif isOG then
        table.insert(variants, petName .. " OG")
        table.insert(variants, "OG " .. petName)
    elseif isMythic then
        table.insert(variants, petName .. " Mythic")
        table.insert(variants, "Mythic " .. petName)
    elseif isShiny then
        table.insert(variants, petName .. " Shiny")
        table.insert(variants, "Shiny " .. petName)
    end
    table.insert(variants, petName) -- fallback to base name
    
    for _, variantName in ipairs(variants) do
        local success, result = pcall(function()
            return RemoteFunction:InvokeServer("GetExisting", variantName)
        end)
        if success and result and result.existCount then
            return result.existCount
        end
    end
    return 0
end

--// INITIALIZE EGG COUNTER (runs IMMEDIATELY on script load) -------------
lastTotalHatches = readTotalHatches()  -- 🔥 CAPTURE STARTING EGG COUNT

--// SEND CURRENT INVENTORY ON LOAD ----------------------------------------
local function sendCurrentInventory()
    if not webhookEnabled then return end
    local embed = {
        title = "demonhub – Inventory Scan",
        description = ("**%s** – Total eggs opened: **%s**"):format(LocalPlayer.Name, tostring(lastTotalHatches)),
        color = 0x00ff00,
        thumbnail = {url = "https://www.roblox.com/headshot-thumbnail/image?userId="..LocalPlayer.UserId.."&width=150&height=150&format=png"}
    }
    table.insert(webhookQueue, {type="embed", embed=embed})
end
task.spawn(sendCurrentInventory)

--// GLOBALS ---------------------------------------------------------------
local totalEggsOpened = readTotalHatches()      -- ← NEW: global counter
local lastTotalHatches = totalEggsOpened       -- keep old name for the rest of the script

-- GLOBALS ---------------------------------------------------------------
local totalEggsOpened = readTotalHatches()      -- global, never resets
local lastTotalHatches = totalEggsOpened   -- keep old name for the rest of the script

-- HATCH LISTENER -------------------------------------------------------
RemoteEvent.OnClientEvent:Connect(function(action, data)
    if action ~= "HatchEgg" then return end
    if not webhookEnabled then return end

    local eggName = "Unknown Egg"
    local hatchedPets = {}

    if typeof(data) == "table" then
        eggName = data.Name or eggName
        for _, pd in ipairs(data.Pets or {}) do
            if not pd.Deleted then
                local p = pd.Pet
                table.insert(hatchedPets, {
                    name   = p.Name or "Unknown",
                    shiny  = p.Shiny  == true,
                    mythic = p.Mythic == true,
                    og     = p.OG     == true,
                })
            end
        end
    end
    if #hatchedPets == 0 then return end

    -- 1. UPDATE GLOBAL COUNTER (never resets)
    local newTotal = readTotalHatches()
    local eggsThisHatch = newTotal - lastTotalHatches
    lastTotalHatches = newTotal
    totalEggsOpened = totalEggsOpened + eggsThisHatch   -- keeps counting forever

    -- 2. SEND EMBED FOR EACH PET
    for _, pet in ipairs(hatchedPets) do
        local existCount = getExistCount(pet.name, pet.shiny, pet.mythic, pet.og)

        -- TYPE STRING – now correctly shows “Shiny Mythic” etc.
        local typeStr = "Normal"
        if pet.shiny and pet.mythic then
            typeStr = "Shiny Mythic"
        elseif pet.shiny then
            typeStr = "Shiny"
        elseif pet.mythic then
            typeStr = "Mythic"
        end

        -- PREFIX EMOJIS
        local prefix = ""
        if pet.shiny  then prefix = prefix .. "Shiny " end
        if pet.mythic then prefix = prefix .. "Mythic " end
        if pet.og     then prefix = prefix .. "OG " end

        local embed = {
            title = "Pet Hatched!",
            color = 0xFF69B4,
            thumbnail = {url = petImageUrl(pet.name, pet.shiny, pet.mythic, pet.og)},
            fields = {
                -- Main announcement
                { name = "‎", value = ("**%s** just hatched a %s**%s**!"):format(LocalPlayer.Name, prefix, pet.name), inline = false },

                -- Exist Count | Total Eggs (global, never resets)
                { name = "Exist Count", value = tostring(existCount), inline = true },
                { name = "Total Eggs",  value = tostring(totalEggsOpened), inline = true },

                -- Spacer
                { name = "‎", value = "‎", inline = false },

                -- Type (Shiny / Mythic / Shiny Mythic)
                { name = "Type", value = typeStr, inline = true },
                { name = "‎", value = "‎", inline = true },

                -- Elapsed eggs (global count since script started)
                { name = "Elapsed Eggs", value = ("**%d** egg%s"):format(totalEggsOpened, totalEggsOpened==1 and "" or "s"), inline = false },
            },
            footer = {text = ("Hatched on %s"):format(os.date("%m/%d/%Y at %H:%M:%S"))}
        }
        table.insert(webhookQueue, {type="embed", embed=embed})
    end
end)

--// PERFORMANCE TAB -------------------------------------------------------
local PerfTab = Window:CreateTab("Performance")

-- === BLACK OVERLAY (Optional) ===
local BlackOverlay = Instance.new("ScreenGui")
BlackOverlay.Name = "NoRenderBlackOverlay"
BlackOverlay.ResetOnSpawn = false
BlackOverlay.DisplayOrder = 1
BlackOverlay.Parent = game:GetService("CoreGui")

local BlackFrame = Instance.new("Frame")
BlackFrame.Size = UDim2.fromScale(1, 1)
BlackFrame.BackgroundColor3 = Color3.new(0, 0, 0)
BlackFrame.BorderSizePixel = 0
BlackFrame.Visible = false
BlackFrame.Parent = BlackOverlay

-- === FORCE RAYFIELD ON TOP ===
task.spawn(function()
    task.wait(1.5)
    local rayGui = game:GetService("CoreGui"):FindFirstChild("Rayfield")
    if rayGui then
        rayGui.DisplayOrder = 9999
        for _, v in rayGui:GetDescendants() do
            if v:IsA("GuiObject") then v.ZIndex = 999 end
        end
    end
end)

-- === NO-RENDER TOGGLE (DEFAULT OFF) ===
local noRenderEnabled = false
local useBlackBorder = true

PerfTab:CreateToggle({
    Name = "No Render Mode",
    Info = "Disables all 3D rendering. Toggle ON to enable.",
    CurrentValue = false,
    Flag = "NoRenderToggle",
    Callback = function(state)
        noRenderEnabled = state
        local RS = game:GetService("RunService")

        if state then
            -- ENABLE NO RENDER
            pcall(function() RS:Set3dRenderingEnabled(false) end)
            if useBlackBorder then
                BlackFrame.Visible = true
            end
            Rayfield:Notify({
                Title = "No Render",
                Content = "3D Disabled" .. (useBlackBorder and " + Black Screen" or ""),
                Duration = 3,
                Image = 4483345998
            })
        else
            -- DISABLE NO RENDER
            pcall(function() RS:Set3dRenderingEnabled(true) end)
            BlackFrame.Visible = false
            Rayfield:Notify({
                Title = "No Render",
                Content = "3D Restored",
                Duration = 2,
                Image = 4483362458
            })
        end
    end
})

-- === BLACK BORDER TOGGLE ===
PerfTab:CreateToggle({
    Name = "Black Screen Overlay",
    Info = "Shows a black screen when No Render is ON (prevents white flash).",
    CurrentValue = true,
    Flag = "BlackBorderToggle",
    Callback = function(state)
        useBlackBorder = state
        if noRenderEnabled then
            BlackFrame.Visible = state
            Rayfield:Notify({
                Title = "Black Overlay",
                Content = state and "Enabled" or "Disabled",
                Duration = 2
            })
        end
    end
})


-- === LOW QUALITY BUTTON ===
PerfTab:CreateButton({
    Name = "Set Low Quality",
    Callback = function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        Rayfield:Notify({Title="Anti-Lag", Content="Graphics set to Low Quality!", Duration=3})
    end
})

PerfTab:CreateToggle({
    Name = "Disable Shadows",
    CurrentValue = false,
    Callback = function(v)
        Lighting.GlobalShadows = not v
        Rayfield:Notify({Title="Shadows", Content=v and "OFF" or "ON", Duration=2})
    end
})

-- === DISABLE TEXTURES ===
PerfTab:CreateButton({
    Name = "Disable Textures & Decals",
    Callback = function()
        local c = 0
        for _, v in ipairs(Workspace:GetDescendants()) do 
            if v:IsA("BasePart") then
                v.Material = Enum.Material.SmoothPlastic
                v.Reflectance = 0
            elseif v:IsA("Decal") or v:IsA("Texture") then 
                v:Destroy()
                c += 1
            end 
        end
        Rayfield:Notify({Title="Textures", Content="Set material to plastic & removed "..c.." decals/textures.", Duration=3})
    end
})

----------------------------------------------------------------------
-- 🧹 FIXED ASSET DELETER (SAFE)
----------------------------------------------------------------------

local function deleteAssets()
    local LocalPlayer = game:GetService("Players").LocalPlayer
    local Players = game:GetService("Players")
    local partsToDelete = {}

    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("BasePart") or v:IsA("Decal") or v:IsA("Texture") or v:IsA("MeshPart") then
            local keep = false

            -- Keep local character
            if LocalPlayer.Character and v:IsDescendantOf(LocalPlayer.Character) then
                keep = true

            -- Keep other players
            else
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character and v:IsDescendantOf(p.Character) then
                        keep = true
                        break
                    end
                end
            end

            -- Keep egg assets (if any)
            if not keep and eggNamesSet then
                local current = v
                while current and current ~= Workspace do
                    if eggNamesSet[current.Name] then
                        keep = true
                        break
                    end
                    current = current.Parent
                end
            end

            if not keep then
                table.insert(partsToDelete, v)
            end
        end
    end

    Rayfield:Notify({Title="Asset Deleter", Content="Deleting " .. #partsToDelete .. " assets...", Duration=3})

    for _, obj in ipairs(partsToDelete) do
        pcall(function()
            if obj and obj.Parent then
                obj:Destroy()
            end
        end)
    end

    Rayfield:Notify({Title="Asset Deleter", Content="Done!", Duration=2})
end

PerfTab:CreateButton({
    Name = "Delete Un-needed Assets",
    Callback = deleteAssets
})

--// LOAD COMPLETE --------------------------------------------------------
if pickupConnection then pickupConnection:Disconnect() end
if antiIdleConnection then antiIdleConnection:Disconnect() end

Rayfield:Notify({ Title = "demonhub LOADED", Content = "demonware", Duration = 6 })
print("demonhub")

