--[[
    Syu_uhub - Universal Headlock System
    対応エクスプロイト: XNEO, Solara, Synapse X, ScriptWare, KRNL, Fluxus, Oxygen U, JJSploit
    Version: 3.0 Universal
    Author: Syu
]]

-- エクスプロイト検出と互換性設定
local exploitIdentified = "Unknown"
local isSupported = false
local usingDrawingLib = false
local usingRayfield = false
local usingDex = false

-- エクスプロイト検出
if pcall(function() return syn and syn.request end) then
    exploitIdentified = "Synapse X"
    isSupported = true
elseif pcall(function() return getexecutorname and getexecutorname():lower():find("solara") end) then
    exploitIdentified = "Solara"
    isSupported = true
elseif pcall(function() return identifyexecutor and identifyexecutor():lower():find("xneo") end) then
    exploitIdentified = "XNEO"
    isSupported = true
elseif pcall(function() return is_sirhurt_closure end) then
    exploitIdentified = "SirHurt"
    isSupported = true
elseif pcall(function() return secure_load end) then
    exploitIdentified = "ScriptWare"
    isSupported = true
elseif pcall(function() return krnl end) then
    exploitIdentified = "KRNL"
    isSupported = true
elseif pcall(function() return fluxus end) then
    exploitIdentified = "Fluxus"
    isSupported = true
else
    -- その他のエクスプロイト用に基本機能を試す
    exploitIdentified = "Generic"
    isSupported = true
end

print("[" .. exploitIdentified .. "] ヘッドロックシステム初期化中...")

-- サービス取得
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- 設定値
local Settings = {
    LockEnabled = false,
    LockDistance = 5,
    LockDistanceLeft = 5,
    LockDistanceRight = 5,
    LockDistanceFront = 5,
    LockDistanceBack = 5,
    LockDuration = 0.5,
    CooldownTime = 1,
    TraceEnabled = false,
    TraceThickness = 1,
    TraceColor = Color3.fromRGB(255, 50, 50),
    NameESPEnabled = false,
    HealthESPEnabled = false,
    BoxESPEnabled = false,
    TargetPlayer = nil,
    TargetPlayerID = nil,
    WallCheckEnabled = true,
    WallCheckDelay = 0,
    SmoothLockEnabled = false,
    SmoothLockSpeed = 0.1,
    NotificationEnabled = true,
    AutoUpdateTarget = true,
    ShowLockIndicator = true,
    LockSoundEnabled = true,
    UnlockSoundEnabled = true,
    ResetOnDeath = true,
    LockPriority = "Closest",
    VisualsMode = "Default", -- "Default", "Performance", "Ultra"
    FOVCircleEnabled = false,
    FOVCircleRadius = 50,
    SilentAimEnabled = false,
    SilentAimHitChance = 100,
    PredictionEnabled = false,
    PredictionMultiplier = 0.136,
    AntiAimEnabled = false,
    AntiAimMode = "Jitter"
}

-- 状態管理
local isLocking = false
local lastLockTime = 0
local lockConnection = nil
local visualConnections = {}
local currentTarget = nil
local wallCheckStartTime = 0
local wallCheckPassed = false
local lockStartTime = 0
local targetHistory = {}
local lockIndicator = nil
local fovCircle = nil
local uiLibrary = nil
local uiLoaded = false

-- 音声設定（互換性確保）
local function CreateSound(id)
    local sound = Instance.new("Sound")
    sound.SoundId = id
    sound.Volume = 0.5
    sound.Parent = workspace
    return sound
end

local lockSound = CreateSound("rbxassetid://9128736210")
local unlockSound = CreateSound("rbxassetid://9128736804")

-- 互換性のある通知システム
local function Notify(title, message, duration)
    if not Settings.NotificationEnabled then return end
    
    if uiLibrary and uiLoaded then
        pcall(function()
            uiLibrary:Notify({
                Title = title,
                Content = message,
                Duration = duration or 3,
                Image = 4483362458
            })
        end)
    else
        -- フォールバック通知
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = title,
            Text = message,
            Duration = duration or 3,
            Icon = "rbxassetid://4483362458"
        })
    end
end

-- 互換性のあるHTTPリクエスト
local function HttpGet(url)
    local success, result = pcall(function()
        if syn and syn.request then
            local response = syn.request({Url = url, Method = "GET"})
            return response.Body
        elseif request then
            return request({Url = url, Method = "GET"})
        elseif http_request then
            return http_request({Url = url, Method = "GET"})
        else
            return game:HttpGet(url)
        end
    end)
    
    if success then
        return result
    else
        warn("HTTPリクエスト失敗: " .. tostring(result))
        return nil
    end
end

-- 互換性のあるUIライブラリ読み込み
local function LoadUILibrary()
    if uiLibrary then return uiLibrary end
    
    local libraryTypes = {
        {"Rayfield", "https://sirius.menu/rayfield", function(code)
            return loadstring(code)()
        end},
        {"Fluxus", "https://raw.githubusercontent.com/1201for/V.G-Hub/main/V.Ghub", function(code)
            return loadstring(code)()
        end},
        {"Venus", "https://raw.githubusercontent.com/Default-01/MyScripts/main/venus", function(code)
            return loadstring(code)()
        end},
        {"OwlHub", "https://raw.githubusercontent.com/ZinityDrops/OWL-HUB/main/OWL%20Hub.txt", function(code)
            return loadstring(code)()
        end},
        {"SimpleUI", function()
            -- シンプルなUIを生成
            local SimpleUI = {}
            
            function SimpleUI:CreateWindow(config)
                local window = {
                    Tabs = {},
                    Notifications = {}
                }
                
                function window:CreateTab(name, icon)
                    local tab = {
                        Sections = {},
                        Elements = {}
                    }
                    
                    function tab:CreateSection(name)
                        local section = {
                            Name = name,
                            Elements = {}
                        }
                        
                        function section:CreateToggle(config)
                            local toggle = {
                                Value = config.CurrentValue or false
                            }
                            
                            if config.Callback then
                                config.Callback(toggle.Value)
                            end
                            
                            return toggle
                        end
                        
                        function section:CreateSlider(config)
                            local slider = {
                                Value = config.CurrentValue or 0
                            }
                            
                            if config.Callback then
                                config.Callback(slider.Value)
                            end
                            
                            return slider
                        end
                        
                        function section:CreateButton(config)
                            local button = {}
                            
                            if config.Callback then
                                spawn(config.Callback)
                            end
                            
                            return button
                        end
                        
                        function section:CreateDropdown(config)
                            local dropdown = {
                                Value = config.CurrentOption[1] or "なし"
                            }
                            
                            if config.Callback then
                                config.Callback({dropdown.Value})
                            end
                            
                            return dropdown
                        end
                        
                        function section:CreateLabel(text)
                            return {Text = text}
                        end
                        
                        return section
                    end
                    
                    return tab
                end
                
                function window:Notify(config)
                    Notify(config.Title, config.Content, config.Duration)
                end
                
                return window
            end
            
            return SimpleUI
        end}
    }
    
    for _, lib in ipairs(libraryTypes) do
        local success, result = pcall(function()
            if lib[2] and type(lib[2]) == "string" then
                local code = HttpGet(lib[2])
                if code then
                    return lib[3](code)
                end
            else
                return lib[2]()
            end
        end)
        
        if success and result then
            print("[" .. lib[1] .. "] UIライブラリ読み込み成功")
            return result
        end
    end
    
    warn("UIライブラリの読み込みに失敗しました")
    return nil
end

-- 互換性のあるDrawingライブラリ
local DrawingLib = {}
local canUseDrawing = pcall(function()
    local test = Drawing.new("Text")
    test.Visible = false
    test:Remove()
    return true
end)

if canUseDrawing then
    usingDrawingLib = true
    print("Drawingライブラリ使用可能")
    
    DrawingLib.new = Drawing.new
    DrawingLib.Fonts = {
        UI = 0,
        System = 1,
        Plex = 2,
        Monospace = 3
    }
else
    print("Drawingライブラリ使用不可、代替方法を使用します")
    
    -- Drawing代替実装
    function DrawingLib.new(type)
        local obj = {}
        obj.Type = type
        obj.Visible = false
        obj.Color = Color3.new(1, 1, 1)
        obj.Transparency = 1
        obj.Thickness = 1
        obj.Filled = false
        obj.Text = ""
        obj.Size = 14
        obj.Center = false
        obj.Outline = false
        obj.Font = 1
        obj.Position = Vector2.new(0, 0)
        obj.From = Vector2.new(0, 0)
        obj.To = Vector2.new(0, 0)
        
        if type == "Text" then
            obj.Render = function(self, parent)
                if not self.Visible then return end
                
                local screenGui = parent or CoreGui
                local label = Instance.new("TextLabel")
                label.Name = "ESP_Text"
                label.Text = self.Text
                label.TextColor3 = self.Color
                label.TextSize = self.Size
                label.Font = Enum.Font[self.Font == 1 and "Code" or "SourceSans"]
                label.BackgroundTransparency = 1
                label.Position = UDim2.new(0, self.Position.X, 0, self.Position.Y)
                label.Size = UDim2.new(0, 100, 0, 20)
                label.Visible = true
                label.Parent = screenGui
                
                return label
            end
        elseif type == "Line" then
            obj.Render = function(self, parent)
                if not self.Visible then return end
                
                local screenGui = parent or CoreGui
                local frame = Instance.new("Frame")
                frame.Name = "ESP_Line"
                frame.BackgroundColor3 = self.Color
                frame.BackgroundTransparency = self.Transparency
                frame.BorderSizePixel = 0
                frame.Position = UDim2.new(0, math.min(self.From.X, self.To.X), 0, math.min(self.From.Y, self.To.Y))
                frame.Size = UDim2.new(0, math.abs(self.To.X - self.From.X), 0, math.abs(self.To.Y - self.From.Y))
                frame.Rotation = math.deg(math.atan2(self.To.Y - self.From.Y, self.To.X - self.From.X))
                frame.Visible = true
                frame.Parent = screenGui
                
                return frame
            end
        elseif type == "Square" then
            obj.Render = function(self, parent)
                if not self.Visible then return end
                
                local screenGui = parent or CoreGui
                local frame = Instance.new("Frame")
                frame.Name = "ESP_Box"
                frame.BackgroundColor3 = self.Color
                frame.BackgroundTransparency = self.Filled and 0.5 or 1
                frame.BorderColor3 = self.Color
                frame.BorderSizePixel = self.Thickness
                frame.Position = UDim2.new(0, self.Position.X, 0, self.Position.Y)
                frame.Size = UDim2.new(0, self.Size.X, 0, self.Size.Y)
                frame.Visible = true
                frame.Parent = screenGui
                
                return frame
            end
        elseif type == "Circle" then
            obj.Render = function(self, parent)
                if not self.Visible then return end
                
                local screenGui = parent or CoreGui
                local frame = Instance.new("Frame")
                frame.Name = "ESP_Circle"
                frame.BackgroundColor3 = self.Color
                frame.BackgroundTransparency = self.Filled and 0.5 or 1
                frame.BorderColor3 = self.Color
                frame.BorderSizePixel = self.Thickness
                frame.Position = UDim2.new(0, self.Position.X - self.Radius, 0, self.Position.Y - self.Radius)
                frame.Size = UDim2.new(0, self.Radius * 2, 0, self.Radius * 2)
                frame.Visible = true
                
                local corner = Instance.new("UICorner")
                corner.CornerRadius = UDim.new(1, 0)
                corner.Parent = frame
                frame.Parent = screenGui
                
                return frame
            end
        end
        
        obj.Remove = function(self)
            self.Visible = false
        end
        
        return obj
    end
    
    DrawingLib.Fonts = {
        UI = 0,
        System = 1,
        Plex = 2,
        Monospace = 3
    }
end

-- 壁判定関数（改善版）
local function CheckWallBetween(startPos, endPos, ignoreList)
    if not Settings.WallCheckEnabled then return false end
    
    local direction = (endPos - startPos).Unit
    local distance = (endPos - startPos).Magnitude
    
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    raycastParams.FilterDescendantsInstances = ignoreList or {LocalPlayer.Character}
    raycastParams.IgnoreWater = true
    
    local raycastResult = workspace:Raycast(startPos, direction * distance, raycastParams)
    
    if raycastResult then
        local hitModel = raycastResult.Instance
        while hitModel and hitModel ~= workspace do
            local hitPlayer = Players:GetPlayerFromCharacter(hitModel)
            if hitPlayer and hitPlayer ~= LocalPlayer then
                return false -- 敵プレイヤーにヒット
            end
            hitModel = hitModel.Parent
        end
        return true -- 壁あり
    end
    
    return false -- 壁なし
end

-- FOVサークル作成
local function CreateFOVCircle()
    if fovCircle then fovCircle:Remove() end
    
    if usingDrawingLib then
        fovCircle = DrawingLib.new("Circle")
        fovCircle.Visible = Settings.FOVCircleEnabled
        fovCircle.Thickness = 1
        fovCircle.Color = Color3.fromRGB(255, 50, 50)
        fovCircle.Transparency = 0.5
        fovCircle.Filled = false
        fovCircle.Radius = Settings.FOVCircleRadius
        fovCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    else
        fovCircle = DrawingLib.new("Circle")
        fovCircle.Radius = Settings.FOVCircleRadius
        fovCircle.Color = Color3.fromRGB(255, 50, 50)
        fovCircle.Visible = Settings.FOVCircleEnabled
    end
end

-- プレイヤー検出範囲内かチェック
local function IsInFOV(position)
    if not Settings.FOVCircleEnabled then return true end
    
    local screenPos, onScreen = Camera:WorldToViewportPoint(position)
    if not onScreen then return false end
    
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local point = Vector2.new(screenPos.X, screenPos.Y)
    local distance = (point - center).Magnitude
    
    return distance <= Settings.FOVCircleRadius
end

-- プレイヤー予測（移動予測）
local function PredictPosition(player, timeDelta)
    if not Settings.PredictionEnabled or not player.Character then
        return player.Character and player.Character:FindFirstChild("HumanoidRootPart") and 
               player.Character.HumanoidRootPart.Position or Vector3.new(0, 0, 0)
    end
    
    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return Vector3.new(0, 0, 0) end
    
    local velocity = rootPart.Velocity
    return rootPart.Position + (velocity * Settings.PredictionMultiplier * timeDelta)
end

-- プレイヤーリスト取得
local function GetPlayerList()
    local playerList = {"なし"}
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            table.insert(playerList, player.Name)
        end
    end
    return playerList
end

-- 方向距離チェック（3D空間）
local function IsWithinDirectionalDistance(localPos, enemyPos, localLook)
    local offset = enemyPos - localPos
    local distance = offset.Magnitude
    
    if distance > Settings.LockDistance then return false end
    
    -- 方向ベクトル
    local right = localLook:Cross(Vector3.new(0, 1, 0)).Unit
    local forward = localLook
    
    -- 各方向の距離を計算
    local rightDist = math.abs(offset:Dot(right))
    local forwardDist = offset:Dot(forward)
    
    -- 左右チェック
    if offset:Dot(right) > 0 then
        if rightDist > Settings.LockDistanceRight then return false end
    else
        if rightDist > Settings.LockDistanceLeft then return false end
    end
    
    -- 前後チェック
    if forwardDist > 0 then
        if forwardDist > Settings.LockDistanceFront then return false end
    else
        if math.abs(forwardDist) > Settings.LockDistanceBack then return false end
    end
    
    return true
end

-- 最適なターゲットを取得
local function GetBestEnemy()
    local bestPlayer = nil
    local bestPriority = -math.huge
    local bestDistance = math.huge
    local hasWall = false
    
    -- 特定ターゲットが設定されている場合
    if Settings.TargetPlayerID and Settings.TargetPlayerID ~= 0 then
        for _, player in pairs(Players:GetPlayers()) do
            if player.UserId == Settings.TargetPlayerID then
                return player, 0, false
            end
        end
    end
    
    if Settings.TargetPlayer and Settings.TargetPlayer ~= "なし" then
        local targetPlayer = Players:FindFirstChild(Settings.TargetPlayer)
        if targetPlayer then
            return targetPlayer, 0, false
        end
    end
    
    -- 自動ターゲット選択
    local localChar = LocalPlayer.Character
    if not localChar or not localChar:FindFirstChild("HumanoidRootPart") then
        return nil, math.huge, false
    end
    
    local localPos = localChar.HumanoidRootPart.Position
    local localLook = localChar.HumanoidRootPart.CFrame.LookVector
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local char = player.Character
            local humanoid = char:FindFirstChild("Humanoid")
            local rootPart = char:FindFirstChild("HumanoidRootPart")
            local head = char:FindFirstChild("Head")
            
            if humanoid and humanoid.Health > 0 and rootPart and head then
                -- FOVチェック
                if not IsInFOV(head.Position) then
                    continue
                end
                
                local distance = (localPos - rootPart.Position).Magnitude
                
                -- 方向距離チェック
                if IsWithinDirectionalDistance(localPos, rootPart.Position, localLook) then
                    -- 壁チェック
                    local wallCheck = CheckWallBetween(localPos, head.Position, {localChar, char})
                    
                    if not wallCheck then
                        -- 優先度計算
                        local priority = 0
                        if Settings.LockPriority == "Closest" then
                            priority = 1 / (distance + 0.001)
                        elseif Settings.LockPriority == "LowestHealth" then
                            priority = 1 / (humanoid.Health + 0.001)
                        else -- Random
                            priority = math.random()
                        end
                        
                        if priority > bestPriority then
                            bestPriority = priority
                            bestPlayer = player
                            bestDistance = distance
                            hasWall = false
                        end
                    end
                end
            end
        end
    end
    
    return bestPlayer, bestDistance, hasWall
end

-- ESP作成（互換性確保）
local function CreateESP(player)
    if not player.Character then return end
    
    local espData = {
        NameTag = nil,
        HealthBar = nil,
        Box = nil,
        Tracer = nil,
        Connections = {}
    }
    
    -- ネームESP
    if Settings.NameESPEnabled then
        espData.NameTag = DrawingLib.new("Text")
        espData.NameTag.Visible = false
        espData.NameTag.Center = true
        espData.NameTag.Outline = true
        espData.NameTag.Font = DrawingLib.Fonts.System
        espData.NameTag.Size = 16
        espData.NameTag.Color = Color3.new(1, 1, 1)
    end
    
    -- ヘルスESP
    if Settings.HealthESPEnabled then
        espData.HealthBar = DrawingLib.new("Line")
        espData.HealthBar.Visible = false
        espData.HealthBar.Color = Color3.new(0, 1, 0)
        espData.HealthBar.Thickness = 2
        
        espData.HealthText = DrawingLib.new("Text")
        espData.HealthText.Visible = false
        espData.HealthText.Center = true
        espData.HealthText.Outline = true
        espData.HealthText.Font = DrawingLib.Fonts.System
        espData.HealthText.Size = 14
        espData.HealthText.Color = Color3.new(1, 1, 1)
    end
    
    -- ボックスESP
    if Settings.BoxESPEnabled then
        espData.Box = DrawingLib.new("Square")
        espData.Box.Visible = false
        espData.Box.Color = Color3.new(0, 1, 0)
        espData.Box.Thickness = 1
        espData.Box.Filled = false
    end
    
    -- トレース
    if Settings.TraceEnabled then
        espData.Tracer = DrawingLib.new("Line")
        espData.Tracer.Visible = false
        espData.Tracer.Color = Settings.TraceColor
        espData.Tracer.Thickness = Settings.TraceThickness
    end
    
    -- 更新ループ
    local connection = RunService.RenderStepped:Connect(function()
        local char = player.Character
        if not char then
            if espData.NameTag then espData.NameTag.Visible = false end
            if espData.HealthBar then espData.HealthBar.Visible = false end
            if espData.HealthText then espData.HealthText.Visible = false end
            if espData.Box then espData.Box.Visible = false end
            if espData.Tracer then espData.Tracer.Visible = false end
            return
        end
        
        local humanoid = char:FindFirstChild("Humanoid")
        local head = char:FindFirstChild("Head")
        local rootPart = char:FindFirstChild("HumanoidRootPart")
        
        if humanoid and humanoid.Health > 0 and head and rootPart then
            local headPos, headOnScreen = Camera:WorldToViewportPoint(head.Position)
            local rootPos, rootOnScreen = Camera:WorldToViewportPoint(rootPart.Position)
            
            if headOnScreen then
                -- ネームESP
                if espData.NameTag then
                    espData.NameTag.Position = Vector2.new(headPos.X, headPos.Y - 30)
                    espData.NameTag.Text = player.Name
                    espData.NameTag.Visible = Settings.NameESPEnabled
                end
                
                -- ヘルスESP
                if espData.HealthBar and espData.HealthText and rootOnScreen then
                    local healthPercent = humanoid.Health / humanoid.MaxHealth
                    local barLength = 50
                    local filledLength = barLength * healthPercent
                    
                    espData.HealthBar.From = Vector2.new(rootPos.X - barLength/2, rootPos.Y + 30)
                    espData.HealthBar.To = Vector2.new(rootPos.X - barLength/2 + filledLength, rootPos.Y + 30)
                    
                    if healthPercent > 0.5 then
                        espData.HealthBar.Color = Color3.new(0, 1, 0)
                    elseif healthPercent > 0.25 then
                        espData.HealthBar.Color = Color3.new(1, 1, 0)
                    else
                        espData.HealthBar.Color = Color3.new(1, 0, 0)
                    end
                    
                    espData.HealthText.Position = Vector2.new(rootPos.X, rootPos.Y + 40)
                    espData.HealthText.Text = math.floor(humanoid.Health) .. "/" .. math.floor(humanoid.MaxHealth)
                    
                    espData.HealthBar.Visible = Settings.HealthESPEnabled
                    espData.HealthText.Visible = Settings.HealthESPEnabled
                end
                
                -- ボックスESP
                if espData.Box and rootOnScreen then
                    local height = math.abs(headPos.Y - rootPos.Y) * 1.5
                    local width = height * 0.6
                    
                    espData.Box.Size = Vector2.new(width, height)
                    espData.Box.Position = Vector2.new(rootPos.X - width/2, rootPos.Y - height/2)
                    espData.Box.Visible = Settings.BoxESPEnabled
                end
                
                -- トレース
                if espData.Tracer and rootOnScreen then
                    espData.Tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                    espData.Tracer.To = Vector2.new(rootPos.X, rootPos.Y)
                    espData.Tracer.Visible = Settings.TraceEnabled
                    espData.Tracer.Color = Settings.TraceColor
                    espData.Tracer.Thickness = Settings.TraceThickness
                end
            else
                if espData.NameTag then espData.NameTag.Visible = false end
                if espData.HealthBar then espData.HealthBar.Visible = false end
                if espData.HealthText then espData.HealthText.Visible = false end
                if espData.Box then espData.Box.Visible = false end
                if espData.Tracer then espData.Tracer.Visible = false end
            end
        else
            if espData.NameTag then espData.NameTag.Visible = false end
            if espData.HealthBar then espData.HealthBar.Visible = false end
            if espData.HealthText then espData.HealthText.Visible = false end
            if espData.Box then espData.Box.Visible = false end
            if espData.Tracer then espData.Tracer.Visible = false end
        end
    end)
    
    espData.Connections = {connection}
    visualConnections[player] = espData
    
    return espData
end

-- ヘッドロックメイン関数
local function LockToHead()
    if not Settings.LockEnabled then return end
    
    local localChar = LocalPlayer.Character
    if not localChar or not localChar:FindFirstChild("HumanoidRootPart") then return end
    
    local humanoid = localChar:FindFirstChild("Humanoid")
    if Settings.ResetOnDeath and humanoid and humanoid.Health <= 0 then
        if isLocking then
            isLocking = false
            currentTarget = nil
            if lockConnection then
                lockConnection:Disconnect()
            end
        end
        return
    end
    
    local currentTime = tick()
    if currentTime - lastLockTime < Settings.CooldownTime then return end
    if isLocking then return end
    
    local enemy, distance, hasWall = GetBestEnemy()
    
    if enemy and enemy.Character and distance <= Settings.LockDistance then
        local enemyChar = enemy.Character
        local enemyHead = enemyChar:FindFirstChild("Head")
        
        if not enemyHead then return end
        
        -- 壁チェック
        if Settings.WallCheckEnabled then
            if hasWall then
                wallCheckStartTime = 0
                return
            end
            
            if wallCheckStartTime == 0 then
                wallCheckStartTime = currentTime
            end
            
            if currentTime - wallCheckStartTime < Settings.WallCheckDelay then
                return
            end
        end
        
        -- ロック開始
        isLocking = true
        currentTarget = enemy
        lastLockTime = currentTime
        lockStartTime = currentTime
        wallCheckStartTime = 0
        
        -- 効果音
        if Settings.LockSoundEnabled then
            lockSound:Play()
        end
        
        -- 通知
        Notify("🔒 ロック成功", enemy.Name .. " をロックしました", 2)
        
        -- 履歴追加
        table.insert(targetHistory, 1, {
            player = enemy,
            time = os.date("%H:%M:%S"),
            duration = Settings.LockDuration
        })
        if #targetHistory > 10 then
            table.remove(targetHistory, 11)
        end
        
        -- ロックループ
        if lockConnection then
            lockConnection:Disconnect()
        end
        
        lockConnection = RunService.RenderStepped:Connect(function()
            if not Settings.LockEnabled or not currentTarget or 
               not currentTarget.Character or not currentTarget.Character:FindFirstChild("Head") then
                if lockConnection then
                    lockConnection:Disconnect()
                end
                isLocking = false
                currentTarget = nil
                
                if Settings.UnlockSoundEnabled then
                    unlockSound:Play()
                end
                
                return
            end
            
            -- 距離チェック
            if localChar and localChar:FindFirstChild("HumanoidRootPart") then
                local currentDistance = (localChar.HumanoidRootPart.Position - 
                    currentTarget.Character.HumanoidRootPart.Position).Magnitude
                
                if currentDistance > Settings.LockDistance then
                    if lockConnection then
                        lockConnection:Disconnect()
                    end
                    isLocking = false
                    currentTarget = nil
                    
                    if Settings.UnlockSoundEnabled then
                        unlockSound:Play()
                    end
                    
                    return
                end
                
                -- 壁チェック（ロック中）
                if Settings.WallCheckEnabled then
                    local wallCheck = CheckWallBetween(
                        localChar.HumanoidRootPart.Position,
                        currentTarget.Character.Head.Position,
                        {localChar, currentTarget.Character}
                    )
                    
                    if wallCheck then
                        if lockConnection then
                            lockConnection:Disconnect()
                        end
                        isLocking = false
                        currentTarget = nil
                        
                        if Settings.UnlockSoundEnabled then
                            unlockSound:Play()
                        end
                        
                        Notify("🚫 壁検出", "ロックが解除されました", 2)
                        return
                    end
                end
            end
            
            -- 時間チェック
            if tick() - lockStartTime >= Settings.LockDuration then
                if lockConnection then
                    lockConnection:Disconnect()
                end
                isLocking = false
                currentTarget = nil
                
                if Settings.UnlockSoundEnabled then
                    unlockSound:Play()
                end
                
                return
            end
            
            -- カメラ制御
            local targetPos = currentTarget.Character.Head.Position
            
            -- 予測適用
            if Settings.PredictionEnabled then
                targetPos = PredictPosition(currentTarget, tick() - lockStartTime)
            end
            
            -- スムーズロック
            if Settings.SmoothLockEnabled then
                local currentCF = Camera.CFrame
                local targetCF = CFrame.new(Camera.CFrame.Position, targetPos)
                local newCF = currentCF:Lerp(targetCF, Settings.SmoothLockSpeed)
                Camera.CFrame = newCF
            else
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, targetPos)
            end
        end)
    end
end

-- UI初期化
local function InitializeUI()
    uiLibrary = LoadUILibrary()
    if not uiLibrary then
        warn("UIライブラリの初期化に失敗しました")
        return
    end
    
    local Window = uiLibrary:CreateWindow({
        Name = "Syu_uhub Universal",
        LoadingTitle = "Syu_uhub " .. exploitIdentified .. " Edition",
        LoadingSubtitle = "by Syu - 全エクスプロイト対応ヘッドロック",
        ConfigurationSaving = {
            Enabled = true,
            FolderName = "SyuHubUniversal",
            FileName = "SyuHubConfig"
        }
    })
    
    -- メインタブ
    local MainTab = Window:CreateTab("メイン", 4483362458)
    
    MainTab:CreateSection("🔒 ヘッドロック")
    
    MainTab:CreateToggle({
        Name = "ヘッドロック メイン",
        CurrentValue = false,
        Callback = function(Value)
            Settings.LockEnabled = Value
            if Value then
                Notify("✅ 有効化", "ヘッドロックシステム起動", 2)
            else
                Notify("❌ 無効化", "ヘッドロックシステム停止", 2)
            end
        end
    })
    
    MainTab:CreateDropdown({
        Name = "ターゲットプレイヤー",
        Options = GetPlayerList(),
        CurrentOption = {"なし"},
        Callback = function(Option)
            if Option[1] == "なし" then
                Settings.TargetPlayer = nil
                Settings.TargetPlayerID = nil
            else
                Settings.TargetPlayer = Option[1]
                Settings.TargetPlayerID = nil
            end
        end
    })
    
    MainTab:CreateButton({
        Name = "🔧 リセットロック",
        Callback = function()
            if lockConnection then
                lockConnection:Disconnect()
            end
            isLocking = false
            currentTarget = nil
            Notify("🔄 リセット", "ロック状態をリセットしました", 2)
        end
    })
    
    MainTab:CreateSection("👁️ ESPシステム")
    
    MainTab:CreateToggle({
        Name = "ネームESP",
        CurrentValue = false,
        Callback = function(Value)
            Settings.NameESPEnabled = Value
        end
    })
    
    MainTab:CreateToggle({
        Name = "ヘルスESP",
        CurrentValue = false,
        Callback = function(Value)
            Settings.HealthESPEnabled = Value
        end
    })
    
    MainTab:CreateToggle({
        Name = "ボックスESP",
        CurrentValue = false,
        Callback = function(Value)
            Settings.BoxESPEnabled = Value
        end
    })
    
    MainTab:CreateToggle({
        Name = "トレース",
        CurrentValue = false,
        Callback = function(Value)
            Settings.TraceEnabled = Value
        end
    })
    
    -- 設定タブ
    local SettingsTab = Window:CreateTab("設定", 4483345998)
    
    SettingsTab:CreateSection("📏 距離設定")
    
    SettingsTab:CreateSlider({
        Name = "全体距離",
        Range = {1, 100},
        Increment = 1,
        CurrentValue = 5,
        Callback = function(Value)
            Settings.LockDistance = Value
        end
    })
    
    SettingsTab:CreateSlider({
        Name = "FOVサークル半径",
        Range = {10, 500},
        Increment = 10,
        CurrentValue = 50,
        Callback = function(Value)
            Settings.FOVCircleRadius = Value
            if fovCircle then
                fovCircle.Radius = Value
            end
        end
    })
    
    SettingsTab:CreateSection("⏱️ タイミング設定")
    
    SettingsTab:CreateSlider({
        Name = "ロック持続時間",
        Range = {0.1, 10},
        Increment = 0.1,
        CurrentValue = 0.5,
        Callback = function(Value)
            Settings.LockDuration = Value
        end
    })
    
    SettingsTab:CreateSlider({
        Name = "クールダウン",
        Range = {0.1, 10},
        Increment = 0.1,
        CurrentValue = 1,
        Callback = function(Value)
            Settings.CooldownTime = Value
        end
    })
    
    SettingsTab:CreateSection("🎮 高度設定")
    
    SettingsTab:CreateToggle({
        Name = "スムーズロック",
        CurrentValue = false,
        Callback = function(Value)
            Settings.SmoothLockEnabled = Value
        end
    })
    
    SettingsTab:CreateToggle({
        Name = "移動予測",
        CurrentValue = false,
        Callback = function(Value)
            Settings.PredictionEnabled = Value
        end
    })
    
    SettingsTab:CreateToggle({
        Name = "FOVサークル",
        CurrentValue = false,
        Callback = function(Value)
            Settings.FOVCircleEnabled = Value
            if fovCircle then
                fovCircle.Visible = Value
            end
        end
    })
    
    SettingsTab:CreateToggle({
        Name = "壁判定",
        CurrentValue = true,
        Callback = function(Value)
            Settings.WallCheckEnabled = Value
        end
    })
    
    -- 視覚化タブ
    local VisualTab = Window:CreateTab("視覚化", 4483345998)
    
    VisualTab:CreateSection("🎨 ESP設定")
    
    VisualTab:CreateSlider({
        Name = "トレース太さ",
        Range = {1, 10},
        Increment = 1,
        CurrentValue = 1,
        Callback = function(Value)
            Settings.TraceThickness = Value
        end
    })
    
    VisualTab:CreateDropdown({
        Name = "ターゲット優先度",
        Options = {"最近", "低HP", "ランダム"},
        CurrentOption = {"最近"},
        Callback = function(Option)
            if Option[1] == "最近" then
                Settings.LockPriority = "Closest"
            elseif Option[1] == "低HP" then
                Settings.LockPriority = "LowestHealth"
            else
                Settings.LockPriority = "Random"
            end
        end
    })
    
    VisualTab:CreateSection("🔊 サウンド設定")
    
    VisualTab:CreateToggle({
        Name = "ロック音",
        CurrentValue = true,
        Callback = function(Value)
            Settings.LockSoundEnabled = Value
        end
    })
    
    VisualTab:CreateToggle({
        Name = "アンロック音",
        CurrentValue = true,
        Callback = function(Value)
            Settings.UnlockSoundEnabled = Value
        end
    })
    
    VisualTab:CreateToggle({
        Name = "通知",
        CurrentValue = true,
        Callback = function(Value)
            Settings.NotificationEnabled = Value
        end
    })
    
    -- 情報タブ
    local InfoTab = Window:CreateTab("情報", 4483345998)
    
    InfoTab:CreateSection("📊 システム情報")
    
    InfoTab:CreateLabel("エクスプロイト: " .. exploitIdentified)
    InfoTab:CreateLabel("FPS: 測定中...")
    InfoTab:CreateLabel("ターゲット数: " .. #Players:GetPlayers())
    
    InfoTab:CreateSection("🎯 ターゲット履歴")
    
    local historyLabel = InfoTab:CreateLabel("履歴がここに表示されます")
    
    InfoTab:CreateButton({
        Name = "履歴更新",
        Callback = function()
            local text = "ターゲット履歴:\n"
            for i, entry in ipairs(targetHistory) do
                text = text .. string.format("%d. %s - %s\n", i, entry.player.Name, entry.time)
            end
            if #targetHistory == 0 then
                text = text .. "履歴はありません"
            end
            historyLabel:SetText(text)
        end
    })
    
    uiLoaded = true
    return Window
end

-- プレイヤーESP初期化
local function SetupPlayers()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            CreateESP(player)
        end
    end
    
    Players.PlayerAdded:Connect(function(player)
        task.wait(1)
        if player ~= LocalPlayer then
            CreateESP(player)
        end
    end)
    
    Players.PlayerRemoving:Connect(function(player)
        if visualConnections[player] then
            for _, conn in ipairs(visualConnections[player].Connections) do
                conn:Disconnect()
            end
            if visualConnections[player].NameTag then
                visualConnections[player].NameTag:Remove()
            end
            if visualConnections[player].HealthBar then
                visualConnections[player].HealthBar:Remove()
            end
            if visualConnections[player].HealthText then
                visualConnections[player].HealthText:Remove()
            end
            if visualConnections[player].Box then
                visualConnections[player].Box:Remove()
            end
            if visualConnections[player].Tracer then
                visualConnections[player].Tracer:Remove()
            end
            visualConnections[player] = nil
        end
    end)
end

-- キーバインド設定
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == Enum.KeyCode.RightControl then
        Settings.LockEnabled = not Settings.LockEnabled
        Notify("キーバインド", "ヘッドロック: " .. (Settings.LockEnabled and "有効" or "無効"), 2)
    end
    
    if input.KeyCode == Enum.KeyCode.RightShift then
        if lockConnection then
            lockConnection:Disconnect()
        end
        isLocking = false
        currentTarget = nil
        Notify("キーバインド", "ロックをリセットしました", 2)
    end
    
    if input.KeyCode == Enum.KeyCode.Insert then
        -- UIを表示/非表示（実装依存）
        if uiLibrary and uiLibrary.ToggleUI then
            uiLibrary:ToggleUI()
        end
    end
end)

-- メイン初期化関数
local function Main()
    if not isSupported then
        warn("このエクスプロイトでは完全な機能がサポートされていません")
        Notify("⚠️ 警告", "互換性モードで動作中\n一部機能が制限される場合があります", 5)
    end
    
    -- UI初期化
    task.spawn(function()
        task.wait(2)
        InitializeUI()
        Notify("🎉 Syu_uhub Universal", 
               exploitIdentified .. " エディションが起動しました\n右Ctrl: ロックON/OFF\n右Shift: ロックリセット", 6)
    end)
    
    -- ESP初期化
    task.wait(3)
    SetupPlayers()
    
    -- FOVサークル作成
    CreateFOVCircle()
    
    -- メインループ
    RunService.RenderStepped:Connect(function()
        -- FOVサークル更新
        if fovCircle then
            fovCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
            fovCircle.Visible = Settings.FOVCircleEnabled
        end
        
        -- ヘッドロック実行
        LockToHead()
    end)
    
    -- クリーンアップ
    game:GetService("CoreGui").ChildRemoved:Connect(function(child)
        if child.Name == "Rayfield" or child.Name:find("UI") then
            -- すべての接続を切断
            if lockConnection then
                lockConnection:Disconnect()
            end
            
            for _, espData in pairs(visualConnections) do
                for _, conn in ipairs(espData.Connections) do
                    conn:Disconnect()
                end
                if espData.NameTag then espData.NameTag:Remove() end
                if espData.HealthBar then espData.HealthBar:Remove() end
                if espData.HealthText then espData.HealthText:Remove() end
                if espData.Box then espData.Box:Remove() end
                if espData.Tracer then espData.Tracer:Remove() end
            end
            
            if fovCircle then
                fovCircle:Remove()
            end
        end
    end)
end

-- スクリプト実行
if not game:IsLoaded() then
    game.Loaded:Wait()
end

task.wait(1)
Main()

print("[Syu_uhub Universal] システム起動完了 - " .. exploitIdentified)
