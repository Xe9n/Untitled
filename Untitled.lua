local P, UIS, RS = game:GetService("Players"), game:GetService("UserInputService"), game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local StarterGui = game:GetService("StarterGui")
local lp = P.LocalPlayer
local mouse = lp:GetMouse()
local char, root, hum

-- System Startup Notifications with Custom Callback Kick Logic
task.spawn(function()
    local bindable = Instance.new("BindableFunction")
    bindable.OnInvoke = function(buttonText)
        if buttonText == "I don't care" then
            lp:Kick("should've have clicked OK")
        end
    end

    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "Info",
            Text = "This is good for horizontal wallhop, it might be bad for vertical.",
            Duration = 99999,
            Button1 = "OK",
            Button2 = "I don't care",
            Callback = bindable
        })
    end)
    task.wait(0.5)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "Credits",
            Text = "Made by Xe9n & AI",
            Duration = 99999,
            Button1 = "OK",
            Button2 = "I don't care",
            Callback = bindable
        })
    end)
end)

local function upChar()
    char = lp.Character or lp.CharacterAdded:Wait()
    root, hum = char:WaitForChild("HumanoidRootPart"), char:WaitForChild("Humanoid")
end
upChar() 
lp.CharacterAdded:Connect(upChar)

-- Default Settings Registry for Master Resets
local DEFAULTS = {
    method = "CAMERA", -- "CAMERA" or "CHARACTER"
    whOn = false, autoWhOn = false, ijOn = false, gfOn = false, legit = true,
    fDeg = 45, fSpd = 0.05, gExt = 2.0, flickDir = "LEFT",
    cDeg = 57, cSpd = 0.2, cGExt = 2.0
}

-- Global State & Settings Register
local state = {
    method = DEFAULTS.method,
    whOn = DEFAULTS.whOn, autoWhOn = DEFAULTS.autoWhOn, ijOn = DEFAULTS.ijOn, 
    gfOn = DEFAULTS.gfOn, legit = DEFAULTS.legit, fDeg = DEFAULTS.fDeg, 
    fSpd = DEFAULTS.fSpd, gExt = DEFAULTS.gExt, flickDir = DEFAULTS.flickDir,
    cDeg = DEFAULTS.cDeg, cSpd = DEFAULTS.cSpd, cGExt = DEFAULTS.cGExt,
    colors = {}
}

local locked = false
local selectionActive = false
local selectedConfigName = ""
local autoLoadConfigName = ""
local activeJumpLock = true

-- Ensure compatibility across various executors supporting filesystem operations
local listfiles = listfiles or syn_io_listfiles or (filesystem and filesystem.list)
local readfile = readfile or (filesystem and filesystem.read)
local writefile = writefile or (filesystem and filesystem.write)
local delfile = delfile or deletefile or (filesystem and filesystem.remove)
local isfolder = isfolder or (filesystem and filesystem.isfolder)
local makefolder = makefolder or (filesystem and filesystem.makefolder)

if makefolder and not isfolder("WallhopEngine") then
    makefolder("WallhopEngine")
end

local sg = Instance.new("ScreenGui", lp:WaitForChild("PlayerGui"))
sg.Name = "WallhopEngine" 
sg.ResetOnSpawn = false

-- Core Frame Window
local mf = Instance.new("Frame", sg)
mf.Size = UDim2.new(0, 460, 0, 440) 
mf.Position = UDim2.new(0.5, -230, 0.3, -220)
mf.BackgroundColor3 = Color3.fromRGB(15, 15, 15) 
mf.Active = true 
mf.ClipsDescendants = true
Instance.new("UICorner", mf).CornerRadius = UDim.new(0, 12)
local st = Instance.new("UIStroke", mf) 
st.Thickness = 1.5 
st.Color = Color3.fromRGB(45, 45, 50)

-- Left Side Container (Main Toggles)
local leftPanel = Instance.new("Frame", mf)
leftPanel.Size = UDim2.new(0, 220, 1, 0) 
leftPanel.BackgroundTransparency = 1

local lk = Instance.new("TextButton", leftPanel) lk.Size = UDim2.new(0, 24, 0, 24) lk.Position = UDim2.new(1, -32, 0, 8)
lk.BackgroundColor3 = Color3.fromRGB(25, 25, 30) lk.Text = "🔓" lk.TextSize = 13 lk.TextColor3 = Color3.fromRGB(200, 200, 200)
Instance.new("UICorner", lk).CornerRadius = UDim.new(0, 4)

local mn = Instance.new("TextButton", leftPanel) mn.Size = UDim2.new(0, 24, 0, 24) mn.Position = UDim2.new(1, -62, 0, 8)
mn.BackgroundColor3 = Color3.fromRGB(25, 25, 30) mn.Text = "➖" mn.TextSize = 11 mn.TextColor3 = Color3.fromRGB(200, 200, 200)

local lbl = Instance.new("TextButton", leftPanel) lbl.Size = UDim2.new(1, -75, 0, 32) lbl.Position = UDim2.new(0, 10, 0, 4)
lbl.BackgroundTransparency = 1 lbl.Text = "Wallhop : OFF" lbl.TextColor3 = Color3.fromRGB(240, 70, 70) lbl.TextSize = 14 lbl.Font = Enum.Font.Arcade

local mc = Instance.new("TextButton", sg) mc.Size = UDim2.new(0, 50, 0, 50) mc.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
mc.Text = "WH: OFF" mc.TextColor3 = Color3.fromRGB(240, 70, 70) mc.Font = Enum.Font.Arcade mc.TextSize = 10 mc.Visible = false mc.Active = true
Instance.new("UICorner", mc).CornerRadius = UDim.new(1, 0)
local mcs = Instance.new("UIStroke", mc) mcs.Thickness = 2 mcs.Color = Color3.fromRGB(240, 70, 70)

-- Method Selector Button Component
local methodBtn = Instance.new("TextButton", leftPanel)
methodBtn.Size = UDim2.new(1, -20, 0, 26) methodBtn.Position = UDim2.new(0, 10, 0, 38)
methodBtn.BackgroundColor3 = Color3.fromRGB(30, 35, 45) methodBtn.Text = "METHOD: CAMERA FLICK" methodBtn.TextColor3 = Color3.fromRGB(120, 180, 240) methodBtn.Font = Enum.Font.Arcade methodBtn.TextSize = 11
Instance.new("UICorner", methodBtn).CornerRadius = UDim.new(0, 6)
local methodStroke = Instance.new("UIStroke", methodBtn) methodStroke.Color = Color3.fromRGB(50, 60, 80)

-- Dynamic Tab Layout Structures
local camTab = Instance.new("Frame", leftPanel) camTab.Size = UDim2.new(1, 0, 1, -70) camTab.Position = UDim2.new(0, 0, 0, 70) camTab.BackgroundTransparency = 1
local charTab = Instance.new("Frame", leftPanel) charTab.Size = UDim2.new(1, 0, 1, -70) charTab.Position = UDim2.new(0, 0, 0, 70) charTab.BackgroundTransparency = 1 charTab.Visible = false

local function makeBtn(parent, y, txt, bg)
    local b = Instance.new("TextButton", parent) 
    b.Size = UDim2.new(1, -20, 0, 26)
    b.Position = UDim2.new(0, 10, 0, y)
    b.BackgroundColor3 = bg 
    b.Text = txt b.TextColor3 = Color3.new(1,1,1) b.TextSize = 11 b.Font = Enum.Font.Arcade
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    Instance.new("UIStroke", b).Color = Color3.fromRGB(55, 55, 60)
    return b
end

-- Camera Tab System Content
local mBtn = makeBtn(camTab, 2, "LEGIT MODE", Color3.fromRGB(25, 25, 25))
local aBtn = makeBtn(camTab, 32, "AUTO WH: OFF", Color3.fromRGB(140, 45, 55))
local iBtn = makeBtn(camTab, 62, "INF JUMP: OFF", Color3.fromRGB(140, 45, 55))
local gBtn = makeBtn(camTab, 92, "GAP FILLER: OFF", Color3.fromRGB(140, 45, 55))
local dBtn = makeBtn(camTab, 122, "FLICK DIR: LEFT", Color3.fromRGB(35, 75, 135))
local cBtn = makeBtn(camTab, 152, "TAP A WALL TO ADD", Color3.fromRGB(35, 35, 40))

-- Character Tab System Content (Legit Mode and Flick Direction buttons removed)
local caBtn = makeBtn(charTab, 2, "AUTO WH: OFF", Color3.fromRGB(140, 45, 55))
local ciBtn = makeBtn(charTab, 32, "INF JUMP: OFF", Color3.fromRGB(140, 45, 55))
local cgBtn = makeBtn(charTab, 62, "GAP FILLER: OFF", Color3.fromRGB(140, 45, 55))
local ccBtn = makeBtn(charTab, 92, "TAP A WALL TO ADD", Color3.fromRGB(35, 35, 40))

-- Recommended Settings Button Component (Repositioned outside tabs, conditionally modified)
local recBtn = Instance.new("TextButton", leftPanel)
recBtn.Size = UDim2.new(1, -20, 0, 28) recBtn.Position = UDim2.new(0, 10, 0, 398)
recBtn.BackgroundColor3 = Color3.fromRGB(35, 100, 140) recBtn.Text = "RECOMMENDED SETTINGS" recBtn.TextColor3 = Color3.new(1, 1, 1) recBtn.Font = Enum.Font.Arcade recBtn.TextSize = 11
Instance.new("UICorner", recBtn).CornerRadius = UDim.new(0, 6)
local recStroke = Instance.new("UIStroke", recBtn) recStroke.Color = Color3.fromRGB(50, 130, 180) recStroke.Thickness = 1

-- UI State Update Visual Synchronizer
local slidersUpdateHooks = {}
local function syncUIElements()
    lbl.Text = "Wallhop : " .. (state.whOn and "ON" or "OFF")
    lbl.TextColor3 = state.whOn and Color3.fromRGB(70, 240, 120) or Color3.fromRGB(240, 70, 70)
    mc.Text = state.whOn and "WH: ON" or "WH: OFF"
    mc.TextColor3 = state.whOn and Color3.fromRGB(70, 240, 120) or Color3.fromRGB(240, 70, 70)
    mcs.Color = state.whOn and Color3.fromRGB(70, 240, 120) or Color3.fromRGB(240, 70, 70)
    
    methodBtn.Text = "METHOD: " .. (state.method == "CAMERA" and "CAMERA FLICK" or "CHARACTER FLICK")
    camTab.Visible = (state.method == "CAMERA")
    charTab.Visible = (state.method == "CHARACTER")
    
    -- Dynamically hide/reveal the recommended settings layout based on selected method
    recBtn.Visible = (state.method == "CAMERA")

    -- Sync Camera UI View
    mBtn.Text = state.legit and "LEGIT MODE" or "BLATANT MODE"
    aBtn.BackgroundColor3 = state.autoWhOn and Color3.fromRGB(40, 110, 75) or Color3.fromRGB(140, 45, 55)
    aBtn.Text = state.autoWhOn and "AUTO WH: ON" or "AUTO WH: OFF"
    iBtn.BackgroundColor3 = state.ijOn and Color3.fromRGB(40, 110, 75) or Color3.fromRGB(140, 45, 55)
    iBtn.Text = state.ijOn and "INF JUMP: ON" or "INF JUMP: OFF"
    gBtn.BackgroundColor3 = state.gfOn and Color3.fromRGB(40, 110, 75) or Color3.fromRGB(140, 45, 55)
    gBtn.Text = state.gfOn and "GAP FILLER: ON" or "GAP FILLER: OFF"
    dBtn.Text = "FLICK DIR: " .. state.flickDir
    dBtn.BackgroundColor3 = state.flickDir == "LEFT" and Color3.fromRGB(35, 75, 135) or Color3.fromRGB(110, 80, 35)
    cBtn.Text = #state.colors > 0 and "LIST LOCKED (" .. #state.colors .. ")" or "TAP A WALL TO ADD"
    cBtn.BackgroundColor3 = #state.colors > 0 and Color3.fromRGB(40, 110, 75) or Color3.fromRGB(35, 35, 40)

    -- Sync Character UI View
    caBtn.BackgroundColor3 = state.autoWhOn and Color3.fromRGB(40, 110, 75) or Color3.fromRGB(140, 45, 55)
    caBtn.Text = state.autoWhOn and "AUTO WH: ON" or "AUTO WH: OFF"
    ciBtn.BackgroundColor3 = state.ijOn and Color3.fromRGB(40, 110, 75) or Color3.fromRGB(140, 45, 55)
    ciBtn.Text = state.ijOn and "INF JUMP: ON" or "INF JUMP: OFF"
    cgBtn.BackgroundColor3 = state.gfOn and Color3.fromRGB(40, 110, 75) or Color3.fromRGB(140, 45, 55)
    cgBtn.Text = state.gfOn and "GAP FILLER: ON" or "GAP FILLER: OFF"
    ccBtn.Text = #state.colors > 0 and "LIST LOCKED (" .. #state.colors .. ")" or "TAP A WALL TO ADD"
    ccBtn.BackgroundColor3 = #state.colors > 0 and Color3.fromRGB(40, 110, 75) or Color3.fromRGB(35, 35, 40)
    
    if slidersUpdateHooks["FLICK DEG:"] then slidersUpdateHooks["FLICK DEG:"](state.fDeg) end
    if slidersUpdateHooks["FLICK SPEED:"] then slidersUpdateHooks["FLICK SPEED:"](state.fSpd) end
    if slidersUpdateHooks["GAP EXPAND:"] then slidersUpdateHooks["GAP EXPAND:"](state.gExt) end
    if slidersUpdateHooks["CHAR DEG:"] then slidersUpdateHooks["CHAR DEG:"](state.cDeg) end
    if slidersUpdateHooks["CHAR SPEED:"] then slidersUpdateHooks["CHAR SPEED:"](state.cSpd) end
    if slidersUpdateHooks["CHAR GAP:"] then slidersUpdateHooks["CHAR GAP:"](state.cGExt) end
end

local function makeSlider(parent, y, name, mnV, mxV, dfV, cb)
    local f = Instance.new("Frame", parent) f.Size = UDim2.new(0, 200, 0, 34) f.Position = UDim2.new(0, 10, 0, y) f.BackgroundTransparency = 1
    local l = Instance.new("TextLabel", f) l.Size = UDim2.new(0.65, 0, 0, 12) l.Text = name l.Font = Enum.Font.Arcade l.TextSize = 10 l.TextColor3 = Color3.fromRGB(180, 180, 190) l.BackgroundTransparency = 1
    local box = Instance.new("TextBox", f) box.Size = UDim2.new(0.3, 0, 0, 12) box.Position = UDim2.new(0.7, 0, 0, 0) box.BackgroundColor3 = Color3.fromRGB(30, 30, 38) box.Text = tostring(dfV) box.Font = Enum.Font.Arcade box.TextSize = 10 box.TextColor3 = Color3.new(1,1,1)
    local bar = Instance.new("Frame", f) bar.Size = UDim2.new(1, 0, 0, 4) bar.Position = UDim2.new(0, 0, 0, 16) bar.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    local fill = Instance.new("Frame", bar) fill.BackgroundColor3 = Color3.fromRGB(40, 110, 75) fill.Size = UDim2.new(0,0,1,0)
    local btn = Instance.new("Frame", bar) btn.Size = UDim2.new(0, 8, 0, 10) btn.BackgroundColor3 = Color3.fromRGB(220, 220, 225)
    
    local function up(v)
        v = math.clamp(v, mnV, mxV) box.Text = string.format("%.2f", v)
        local r = (v - mnV) / (mxV - mnV) fill.Size = UDim2.new(r, 0, 1, 0) btn.Position = UDim2.new(r, -4, 0.5, -5) cb(v)
    end
    local acts = false
    btn.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then acts = true end end)
    UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then acts = false end end)
    UIS.InputChanged:Connect(function(i)
        if acts and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            up(mnV + (math.clamp((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1) * (mxV - mnV)))
        end
    end)
    box.FocusLost:Connect(function() local n = tonumber(box.Text) if n then up(n) end end)
    slidersUpdateHooks[name] = up
    up(dfV)
end

-- Render Slider Inputs for Camera Flick Engine
makeSlider(camTab, 182, "FLICK DEG:", 0, 180, state.fDeg, function(v) state.fDeg = v end)
makeSlider(camTab, 216, "FLICK SPEED:", 0.01, 1.0, state.fSpd, function(v) state.fSpd = v end)
makeSlider(camTab, 250, "GAP EXPAND:", 0.1, 15, state.gExt, function(v) state.gExt = v end)

-- Render Slider Inputs for Character Flick Engine (Shifted up slightly since components were removed)
makeSlider(charTab, 122, "CHAR DEG:", 0, 180, state.cDeg, function(v) state.cDeg = v end)
makeSlider(charTab, 156, "CHAR SPEED:", 0.01, 1.0, state.cSpd, function(v) state.cSpd = v end)
makeSlider(charTab, 190, "CHAR GAP:", 0.1, 15, state.cGExt, function(v) state.cGExt = v end)

local resetBtn = Instance.new("TextButton", leftPanel)
resetBtn.Size = UDim2.new(1, -20, 0, 28) resetBtn.Position = UDim2.new(0, 10, 0, 366)
resetBtn.BackgroundColor3 = Color3.fromRGB(140, 35, 35) resetBtn.Text = "RESET EVERYTHING" resetBtn.TextColor3 = Color3.new(1, 1, 1) resetBtn.Font = Enum.Font.Arcade resetBtn.TextSize = 11
Instance.new("UICorner", resetBtn).CornerRadius = UDim.new(0, 6)
local rstStroke = Instance.new("UIStroke", resetBtn) rstStroke.Color = Color3.fromRGB(180, 50, 50) rstStroke.Thickness = 1

-- Secondary Popup Modal Layout
local recGui = Instance.new("Frame", sg)
recGui.Size = UDim2.new(0, 300, 0, 220) recGui.Position = UDim2.new(0.5, -150, 0.5, -110)
recGui.BackgroundColor3 = Color3.fromRGB(20, 20, 25) recGui.Visible = false recGui.Active = true
Instance.new("UICorner", recGui).CornerRadius = UDim.new(0, 10)
local rgStroke = Instance.new("UIStroke", recGui) rgStroke.Color = Color3.fromRGB(55, 55, 60) rgStroke.Thickness = 1.5

local rgClose = Instance.new("TextButton", recGui)
rgClose.Size = UDim2.new(0, 24, 0, 24) rgClose.Position = UDim2.new(1, -30, 0, 8)
rgClose.BackgroundColor3 = Color3.fromRGB(40, 40, 45) rgClose.Text = "X" rgClose.TextColor3 = Color3.fromRGB(240, 70, 70) rgClose.Font = Enum.Font.Arcade rgClose.TextSize = 12
Instance.new("UICorner", rgClose).CornerRadius = UDim.new(0, 4)

local rgTitle = Instance.new("TextLabel", recGui)
rgTitle.Size = UDim2.new(1, -40, 0, 30) rgTitle.Position = UDim2.new(0, 15, 0, 5)
rgTitle.Text = "RECOMMENDED SETUP" rgTitle.TextColor3 = Color3.fromRGB(220, 220, 225) rgTitle.Font = Enum.Font.Arcade rgTitle.TextSize = 13 rgTitle.BackgroundTransparency = 1 rgTitle.TextXAlignment = Enum.TextXAlignment.Left

local rgInfo = Instance.new("TextLabel", recGui)
rgInfo.Size = UDim2.new(1, -30, 0, 110) rgInfo.Position = UDim2.new(0, 15, 0, 40)
rgInfo.Text = "Mode: Legit\nAuto Wallhop: On\nFlick Degrees: 90\nFlick Speed: 0.01\n\nNote: To use auto wallhop you must select a part to horizontal wallhop in."
rgInfo.TextColor3 = Color3.fromRGB(180, 180, 185) rgInfo.Font = Enum.Font.Arcade rgInfo.TextSize = 11 rgInfo.BackgroundTransparency = 1 rgInfo.TextWrapped = true rgInfo.TextYAlignment = Enum.TextYAlignment.Top rgInfo.TextXAlignment = Enum.TextXAlignment.Left

local rgApply = Instance.new("TextButton", recGui)
rgApply.Size = UDim2.new(1, -30, 0, 32) rgApply.Position = UDim2.new(0, 15, 1, -42)
rgApply.BackgroundColor3 = Color3.fromRGB(40, 110, 75) rgApply.Text = "APPLY FEATURE SET" rgApply.TextColor3 = Color3.new(1,1,1) rgApply.Font = Enum.Font.Arcade rgApply.TextSize = 12
Instance.new("UICorner", rgApply).CornerRadius = UDim.new(0, 6)

recBtn.MouseButton1Click:Connect(function() recGui.Visible = true recGui.Position = UDim2.new(0.5, -150, 0.5, -110) end)
rgClose.MouseButton1Click:Connect(function() recGui.Visible = false end)

local function toggleWH()
    state.whOn = not state.whOn
    syncUIElements()
end
lbl.MouseButton1Click:Connect(toggleWH)

methodBtn.MouseButton1Click:Connect(function()
    state.method = (state.method == "CAMERA" and "CHARACTER" or "CAMERA")
    syncUIElements()
end)

rgApply.MouseButton1Click:Connect(function()
    state.legit = true
    state.autoWhOn = true
    if state.method == "CAMERA" then
        state.fDeg = 90
        state.fSpd = 0.01
    else
        state.cDeg = 90
        state.cSpd = 0.01
    end
    if not state.whOn then toggleWH() end
    syncUIElements()
    recGui.Visible = false
end)

-- Wired triggers helper for Camera Tab
mBtn.MouseButton1Click:Connect(function() state.legit = not state.legit syncUIElements() end)
dBtn.MouseButton1Click:Connect(function()
    state.flickDir = state.flickDir == "LEFT" and "RIGHT" or "LEFT"
    syncUIElements()
end)

local function wireTabTriggers(a, i, g, c)
    a.MouseButton1Click:Connect(function() state.autoWhOn = not state.autoWhOn syncUIElements() end)
    i.MouseButton1Click:Connect(function() state.ijOn = not state.ijOn syncUIElements() end)
    g.MouseButton1Click:Connect(function() state.gfOn = not state.gfOn syncUIElements() end)
    c.MouseButton1Click:Connect(function()
        if selectionActive then return end
        selectionActive = true
        c.Text = "STATUS: SELECTING..."
        c.BackgroundColor3 = Color3.fromRGB(180, 110, 30)
    end)
    c.MouseButton2Click:Connect(function()
        table.clear(state.colors)
        syncUIElements()
    end)
end

wireTabTriggers(aBtn, iBtn, gBtn, cBtn)
wireTabTriggers(caBtn, ciBtn, cgBtn, ccBtn)

lk.MouseButton1Click:Connect(function() locked = not locked lk.Text = locked and "🔒" or "🔓" lk.TextColor3 = locked and Color3.fromRGB(255, 180, 0) or Color3.fromRGB(200, 200, 200) end)

-- Minimize GUI Layout Processing Config
mn.MouseButton1Click:Connect(function() 
    mf.Visible = false 
    mc.Position = UDim2.new(mf.Position.X.Scale, mf.Position.X.Offset + 205, mf.Position.Y.Scale, mf.Position.Y.Offset + 150) 
    mc.Visible = true 
end)

-- ISOLATED LONG PRESS & CLICK HANDLER FOR MINIMIZED MC BUTTON
local holdingMC = false
local mcPressStart = 0
local dragCheckOffset = Vector2.zero

mc.MouseButton1Down:Connect(function()
    holdingMC = true
    mcPressStart = tick()
    dragCheckOffset = Vector2.new(mouse.X, mouse.Y)
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if holdingMC then
            holdingMC = false
            -- If released before 0.4 seconds and didn't drag away, treat as normal tap
            local currentPos = Vector2.new(mouse.X, mouse.Y)
            if (tick() - mcPressStart < 0.4) and (currentPos - dragCheckOffset).Magnitude < 10 then
                toggleWH()
            end
        end
    end
end)

-- Background thread monitoring specifically the isolated MC button hold down
task.spawn(function()
    while true do
        if holdingMC and mc.Visible then
            if (tick() - mcPressStart >= 0.4) then
                holdingMC = false
                mf.Visible = true
                mc.Visible = false
            end
        end
        task.wait()
    end
end)

-- Keybind Fallback: Tap RightControl on PC to instantly reveal menu anytime
UIS.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightControl and not mf.Visible then
        mf.Visible = true
        mc.Visible = false
    end
end)

UIS.InputBegan:Connect(function(input, processed)
    if not selectionActive or processed then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        local targetPart = mouse.Target
        if targetPart and targetPart:IsA("BasePart") then
            local colorHex = targetPart.Color:ToHex()
            if not table.find(state.colors, colorHex) then
                table.insert(state.colors, colorHex)
            end
        end
        selectionActive = false
        syncUIElements()
    end
end)

-- Right Side Container (Config Profile Module Interface)
local rightPanel = Instance.new("Frame", mf)
rightPanel.Size = UDim2.new(0, 240, 1, 0) rightPanel.Position = UDim2.new(0, 220, 0, 0) rightPanel.BackgroundTransparency = 1

local sep = Instance.new("Frame", rightPanel) sep.Size = UDim2.new(0, 1, 1, -20) sep.Position = UDim2.new(0, 0, 0, 10) sep.BackgroundColor3 = Color3.fromRGB(45, 45, 50)

local cTitle = Instance.new("TextLabel", rightPanel) cTitle.Size = UDim2.new(1, -20, 0, 32) cTitle.Position = UDim2.new(0, 15, 0, 4)
cTitle.BackgroundTransparency = 1 cTitle.Text = "CONFIG MANAGER" cTitle.TextColor3 = Color3.fromRGB(180, 180, 190) cTitle.TextSize = 14 cTitle.Font = Enum.Font.Arcade

local searchBar = Instance.new("TextBox", rightPanel) searchBar.Size = UDim2.new(1, -30, 0, 28) searchBar.Position = UDim2.new(0, 15, 0, 36)
searchBar.BackgroundColor3 = Color3.fromRGB(24, 24, 28) searchBar.Text = "" searchBar.PlaceholderText = "Search Config..." searchBar.Font = Enum.Font.Arcade searchBar.TextSize = 11 searchBar.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", searchBar).CornerRadius = UDim.new(0, 5)
local sbStroke = Instance.new("UIStroke", searchBar) sbStroke.Color = Color3.fromRGB(45, 45, 50)

local scrollFrame = Instance.new("ScrollingFrame", rightPanel) scrollFrame.Size = UDim2.new(1, -30, 0, 140) scrollFrame.Position = UDim2.new(0, 15, 0, 72)
scrollFrame.BackgroundTransparency = 1 scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0) scrollFrame.ScrollBarThickness = 3 scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 90)
local listLayout = Instance.new("UIListLayout", scrollFrame) listLayout.Padding = UDim.new(0, 4)

local inputField = Instance.new("TextBox", rightPanel) inputField.Size = UDim2.new(1, -30, 0, 28) inputField.Position = UDim2.new(0, 15, 0, 220)
inputField.BackgroundColor3 = Color3.fromRGB(24, 24, 28) inputField.Text = "" inputField.PlaceholderText = "Config Name..." inputField.Font = Enum.Font.Arcade inputField.TextSize = 11 inputField.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", inputField).CornerRadius = UDim.new(0, 5)
local ifStroke = Instance.new("UIStroke", inputField) ifStroke.Color = Color3.fromRGB(45, 45, 50)

local function makeConfigActionBtn(x, y, w, h, txt, bg)
    local b = Instance.new("TextButton", rightPanel) b.Size = UDim2.new(0, w, 0, h) b.Position = UDim2.new(0, x, 0, y)
    b.BackgroundColor3 = bg b.Text = txt b.TextColor3 = Color3.new(1,1,1) b.TextSize = 11 b.Font = Enum.Font.Arcade
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
    return b
end

local loadBtn = makeConfigActionBtn(15, 256, 48, 30, "LOAD", Color3.fromRGB(35, 75, 135))
local autoLoadBtn = makeConfigActionBtn(67, 256, 48, 30, "A-LD", Color3.fromRGB(40, 40, 45))
local saveBtn = makeConfigActionBtn(125, 256, 100, 30, "SAVE/NEW", Color3.fromRGB(40, 110, 75))
local overBtn = makeConfigActionBtn(15, 294, 100, 30, "OVERWRITE", Color3.fromRGB(110, 80, 35))
local delBtn = makeConfigActionBtn(125, 294, 100, 30, "DELETE", Color3.fromRGB(140, 45, 55))

local alStroke = Instance.new("UIStroke", autoLoadBtn) alStroke.Thickness = 1 alStroke.Color = Color3.fromRGB(55, 55, 60)

local activeConfigButtons = {}

local function loadSystemAutoLoadTarget()
    if not readfile or not isfile("WallhopEngine/autoload_config.txt") then return end
    local success, target = pcall(function() return readfile("WallhopEngine/autoload_config.txt") end)
    if success and target and target ~= "" then
        autoLoadConfigName = target
    end
end
loadSystemAutoLoadTarget()

local function updateAutoLoadButtonVisual()
    if selectedConfigName ~= "" and selectedConfigName == autoLoadConfigName then
        autoLoadBtn.BackgroundColor3 = Color3.fromRGB(40, 110, 75)
        autoLoadBtn.Text = "A-ON"
    else
        autoLoadBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
        autoLoadBtn.Text = "A-LD"
    end
end

local function reloadConfigList()
    for _, item in ipairs(activeConfigButtons) do item:Destroy() end
    table.clear(activeConfigButtons)
    
    if not listfiles then return end
    local query = string.lower(searchBar.Text)
    local success, files = pcall(function() return listfiles("WallhopEngine") end)
    if not success or type(files) ~= "table" then return end
    
    local count = 0
    for _, filePath in ipairs(files) do
        local fileName = string.match(filePath, "([^/\\]+)$") or filePath
        if string.sub(fileName, -5) == ".json" then
            local cleanName = string.sub(fileName, 1, -6)
            if query == "" or string.find(string.lower(cleanName), query, 1, true) then
                count = count + 1
                local item = Instance.new("TextButton", scrollFrame)
                item.Size = UDim2.new(1, -5, 0, 24)
                
                if cleanName == autoLoadConfigName then
                    item.Text = "[A] " .. cleanName
                else
                    item.Text = cleanName
                end
                
                item.Font = Enum.Font.Arcade
                item.TextSize = 11
                item.TextColor3 = (selectedConfigName == cleanName) and Color3.fromRGB(70, 240, 120) or Color3.fromRGB(200, 200, 200)
                item.BackgroundColor3 = (selectedConfigName == cleanName) and Color3.fromRGB(25, 45, 30) or Color3.fromRGB(20, 20, 24)
                Instance.new("UICorner", item).CornerRadius = UDim.new(0, 4)
                local strk = Instance.new("UIStroke", item)
                strk.Thickness = 1
                strk.Color = (selectedConfigName == cleanName) and Color3.fromRGB(60, 150, 90) or Color3.fromRGB(35, 35, 40)
                
                item.MouseButton1Click:Connect(function()
                    selectedConfigName = cleanName
                    inputField.Text = cleanName
                    updateAutoLoadButtonVisual()
                    reloadConfigList()
                end)
                table.insert(activeConfigButtons, item)
            end
        end
    end
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, count * 28)
end

searchBar:GetPropertyChangedSignal("Text"):Connect(reloadConfigList)

local function loadDataFromProfile(profileName)
    if not readfile then return end
    local path = "WallhopEngine/" .. profileName .. ".json"
    if not isfile(path) then return end
    local success, content = pcall(function() return readfile(path) end)
    if success and content then
        local dataSuccess, parsed = pcall(function() return HttpService:JSONDecode(content) end)
        if dataSuccess and type(parsed) == "table" then
            for k, v in pairs(parsed) do state[k] = v end
            syncUIElements()
        end
    end
end

resetBtn.MouseButton1Click:Connect(function()
    for k, v in pairs(DEFAULTS) do state[k] = v end
    table.clear(state.colors)
    selectedConfigName = ""
    inputField.Text = ""
    updateAutoLoadButtonVisual()
    syncUIElements()
    reloadConfigList()
end)

saveBtn.MouseButton1Click:Connect(function()
    local name = inputField.Text:gsub("[%s/\\?%*<>|:\"']", "")
    if name == "" or not writefile then return end
    local dataStr = HttpService:JSONEncode(state)
    writefile("WallhopEngine/" .. name .. ".json", dataStr)
    selectedConfigName = name
    updateAutoLoadButtonVisual()
    reloadConfigList()
end)

loadBtn.MouseButton1Click:Connect(function()
    if selectedConfigName == "" then return end
    loadDataFromProfile(selectedConfigName)
end)

autoLoadBtn.MouseButton1Click:Connect(function()
    if selectedConfigName == "" or not writefile then return end
    if autoLoadConfigName == selectedConfigName then
        autoLoadConfigName = ""
        pcall(function() writefile("WallhopEngine/autoload_config.txt", "") end)
    else
        autoLoadConfigName = selectedConfigName
        pcall(function() writefile("WallhopEngine/autoload_config.txt", selectedConfigName) end)
    end
    updateAutoLoadButtonVisual()
    reloadConfigList()
end)

overBtn.MouseButton1Click:Connect(function()
    if selectedConfigName == "" or not writefile then return end
    local dataStr = HttpService:JSONEncode(state)
    writefile("WallhopEngine/" .. selectedConfigName .. ".json", dataStr)
end)

delBtn.MouseButton1Click:Connect(function()
    if selectedConfigName == "" or not delfile then return end
    pcall(function() delfile("WallhopEngine/" .. selectedConfigName .. ".json") end)
    if autoLoadConfigName == selectedConfigName then
        autoLoadConfigName = ""
        pcall(function() writefile("WallhopEngine/autoload_config.txt", "") end)
    end
    selectedConfigName = ""
    inputField.Text = ""
    updateAutoLoadButtonVisual()
    reloadConfigList()
end)

if autoLoadConfigName ~= "" then
    selectedConfigName = autoLoadConfigName
    inputField.Text = autoLoadConfigName
    loadDataFromProfile(autoLoadConfigName)
    updateAutoLoadButtonVisual()
end

reloadConfigList()

local function dragUI(f, ha)
    local drag, dStart, sPos, dInput = false, nil, nil, nil
    ha.InputBegan:Connect(function(i)
        if (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) and not locked then
            drag, dStart, sPos = true, i.Position, f.Position
            local c; c = i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then drag = false c:Disconnect() end end)
        end
    end)
    ha.InputChanged:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then dInput = i end end)
    UIS.InputChanged:Connect(function(i)
        if drag and not locked and i == dInput then
            local delta = i.Position - dStart
            f.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + delta.X, sPos.Y.Scale, sPos.Y.Offset + delta.Y)
        end
    end)
end
dragUI(mf, mf) dragUI(mc, mc) dragUI(recGui, rgTitle)

-- Global Gap Filler Physical Extension Construct
local plat = Instance.new("Part")
plat.Transparency = 1
plat.Anchored = true
plat.CanCollide = true
plat.Material = Enum.Material.ForceField

local function isValidWallhopStructure(part)
    if not part or not part.CanCollide then return false end
    if #state.colors > 0 then
        local hex = part.Color:ToHex()
        if not table.find(state.colors, hex) then return false end
    end
    return true
end

-- Camera Logic Framework (Original Style)
local function runCameraFlick()
    if not root or not hum then return end
    local cam = workspace.CurrentCamera if not cam then return end
    local oldAutoRotate = hum.AutoRotate
    hum.AutoRotate = false

    local baseDegree = state.fDeg
    if state.flickDir == "RIGHT" then baseDegree = -baseDegree end

    local sCF = cam.CFrame
    local rAng = math.rad(baseDegree)
    local tCF = sCF * CFrame.Angles(0, rAng, 0)
    
    if state.legit then
        local s = tick() 
        while tick() - s < state.fSpd do 
            cam.CFrame = sCF:Lerp(tCF, ((tick() - s)/state.fSpd)*0.7) 
            RS.Heartbeat:Wait() 
        end
        local r = tick() 
        while tick() - r < 0.12 do 
            cam.CFrame = tCF:Lerp(sCF, ((tick() - r)/0.12)*0.9) 
            RS.Heartbeat:Wait() 
        end
        cam.CFrame = sCF
    else 
        cam.CFrame = tCF task.wait(0.04) cam.CFrame = sCF 
    end
    hum.AutoRotate = oldAutoRotate
end

-- CORE PHYSICAL JUMP MECHANICS ENGINE (JumpRequest Logic Integration)
UIS.JumpRequest:Connect(function()
    if not state.whOn then return end
    if not root or not hum then return end
    
    -- Check structure color tracking list if active
    if #state.colors > 0 then
        local rayParams = RaycastParams.new()
        rayParams.FilterDescendantsInstances = {char, plat}
        rayParams.FilterType = Enum.RaycastFilterType.Exclude
        local lookDir = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z).Unit
        local checkRay = workspace:Raycast(root.Position, lookDir * 3.5, rayParams)
        if not checkRay or not isValidWallhopStructure(checkRay.Instance) then return end
    end

    if activeJumpLock then
        activeJumpLock = false
        hum:ChangeState(Enum.HumanoidStateType.Jumping)

        if state.method == "CAMERA" then
            task.spawn(runCameraFlick)
        else
            -- CHARACTER FLICK: Always acts layout-blatant/instant default left offset shift style
            local deg = state.cDeg
            root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(-deg), 0)
            task.wait(state.cSpd)
            root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(deg), 0)
        end
        
        activeJumpLock = true
    end
end)

-- Environment Loop Runner (Infinite Jump, Auto-Wallhop & Gap Filler Processing)
RS.PreSimulation:Connect(function()
    if not hum or not root or not char then return end

    -- Handle Infinite Jump Mechanics Loop
    if hum.Jump and state.ijOn and hum.FloorMaterial == Enum.Material.Air then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
        root.Velocity = Vector3.new(root.Velocity.X * 1.05, 46, root.Velocity.Z)
    end

    -- Handle Auto-Wallhop Logic Trigger Loop
    if state.autoWhOn and hum.FloorMaterial == Enum.Material.Air then
        local rayParams = RaycastParams.new()
        rayParams.FilterDescendantsInstances = {char, plat}
        rayParams.FilterType = Enum.RaycastFilterType.Exclude
        local lookDir = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z).Unit
        local checkRay = workspace:Raycast(root.Position, lookDir * 3.5, rayParams)
        
        if checkRay and isValidWallhopStructure(checkRay.Instance) and math.abs(checkRay.Normal.Y) <= 0.1 then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)

                    root.Velocity = Vector3.new(root.Velocity.X, 48, root.Velocity.Z)

                    task.spawn(runCameraFlick)
        end
    end

    -- Handle Gap Filler Processing Loop
    if state.gfOn then
        local downRp = RaycastParams.new()
        downRp.FilterDescendantsInstances = {char, plat}
        downRp.FilterType = Enum.RaycastFilterType.Exclude
        
        local moveDir = (hum.MoveDirection.Magnitude > 0) and hum.MoveDirection.Unit or root.CFrame.LookVector.Unit
        local floorCheck = workspace:Raycast(root.Position, Vector3.new(0, -6, 0), downRp)
        local edgeCheck = workspace:Raycast(root.Position + (moveDir * 1.2), Vector3.new(0, -6, 0), downRp)
        
        local targetPart = nil
        if floorCheck and isValidWallhopStructure(floorCheck.Instance) then
            targetPart = floorCheck.Instance
        elseif edgeCheck and isValidWallhopStructure(edgeCheck.Instance) then
            targetPart = edgeCheck.Instance
        end
        
        if targetPart then
            local targetSurfaceTopY = targetPart.Position.Y + (targetPart.Size.Y / 2)
            local actualExtension = (state.method == "CAMERA" and state.gExt or state.cGExt)
            local extensionSize = math.clamp(actualExtension * 3, 2, 40)
            
            plat.Size = Vector3.new(extensionSize, 0.4, extensionSize)
            plat.Position = Vector3.new(root.Position.X, targetSurfaceTopY - 0.2, root.Position.Z)
            plat.Parent = workspace
        else
            if plat.Parent then plat.Parent = nil end
        end
    else
        if plat.Parent then plat.Parent = nil end
    end
end)

syncUIElements()
