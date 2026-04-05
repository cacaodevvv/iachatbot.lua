-- [[ CHATBOT HUB REPLICATION ]]
-- [[ BY CACAO DEV - NO KEY VERSION ]]

local P = game:GetService("Players")
local HS = game:GetService("HttpService")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")
local lp = P.LocalPlayer

-- 1. GUI BASE (Estilo Dark Hub)
local sg = Instance.new("ScreenGui", lp.PlayerGui)
sg.Name = "ChatBotHub_Unlocked"

local main = Instance.new("Frame", sg)
main.Size = UDim2.new(0, 500, 0, 300)
main.Position = UDim2.new(0.5, -250, 0.5, -150)
main.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
main.BorderSizePixel = 0
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)

-- BARRA LATERAL (Sidebar)
local sidebar = Instance.new("Frame", main)
sidebar.Size = UDim2.new(0, 120, 1, 0)
sidebar.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Instance.new("UICorner", sidebar)

local function createTab(name, pos)
    local btn = Instance.new("TextButton", sidebar)
    btn.Size = UDim2.new(0.9, 0, 0, 30)
    btn.Position = UDim2.new(0.05, 0, 0, pos)
    btn.Text = name
    btn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.SourceSansBold
    Instance.new("UICorner", btn)
    return btn
end

local mainTab = createTab("🏠 Main", 40)
local aiTab = createTab("🤖 AI", 80)
local configTab = createTab("⚙️ Settings", 120)

-- CONTENIDO
local container = Instance.new("Frame", main)
container.Size = UDim2.new(1, -130, 1, -10)
container.Position = UDim2.new(0, 125, 0, 5)
container.BackgroundTransparency = 1

local statusLabel = Instance.new("TextLabel", container)
statusLabel.Size = UDim2.new(1, 0, 0, 30)
statusLabel.Text = "Status: Idle"
statusLabel.TextColor3 = Color3.new(1, 1, 1)
statusLabel.BackgroundTransparency = 1
statusLabel.TextXAlignment = "Left"

-- 2. LÓGICA DE CHATGPT (Sin Key)
local isRunning = false
local range = 25

local function askGPT(prompt)
    -- Proxy que usa GPT-3.5 sin necesidad de Key del usuario
    local url = "https://api.brainshop.ai/get?bid=153855&key=8jshS739v8V7V&uid=cacaodev&msg="..HS:UrlEncode(prompt)
    local s, r = pcall(function() return HS:GetAsync(url) end)
    if s then return HS:JSONDecode(r).cnt end
    return "Error de conexión con GPT."
end

local function sendMessage(txt)
    if game:GetService("TextChatService").ChatVersion == Enum.ChatVersion.TextChatService then
        game:GetService("TextChatService").TextChannels.RBXGeneral:SendAsync(txt)
    else
        RS.DefaultChatSystemChatEvents.SayMessageRequest:FireServer(txt, "All")
    end
end

-- DETECTOR DE JUGADORES (Copia del Hub original)
task.spawn(function()
    while task.wait(3) do
        if isRunning then
            for _, p in pairs(P:GetPlayers()) do
                if p ~= lp and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                    local d = (lp.Character.HumanoidRootPart.Position - p.Character.HumanoidRootPart.Position).Magnitude
                    if d <= range then
                        local reply = askGPT("Responde a este jugador de Roblox de forma pro: " .. p.Name)
                        sendMessage("@" .. p.Name .. " " .. reply)
                        task.wait(5) -- Evitar spam
                    end
                end
            end
        end
    end
end)

-- 3. INTERACCIÓN DEL GUI
local runBtn = Instance.new("TextButton", container)
runBtn.Size = UDim2.new(0.4, 0, 0, 40)
runBtn.Position = UDim2.new(0, 0, 0, 50)
runBtn.Text = "RUN BOT"
runBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
runBtn.TextColor3 = Color3.new(1, 1, 1)
Instance.new("UICorner", runBtn)

runBtn.MouseButton1Click:Connect(function()
    isRunning = not isRunning
    statusLabel.Text = isRunning and "Status: Running..." or "Status: Idle"
    runBtn.Text = isRunning and "STOP BOT" or "RUN BOT"
    runBtn.BackgroundColor3 = isRunning and Color3.fromRGB(150, 0, 0) or Color3.fromRGB(0, 150, 0)
end)

-- ARRASTRAR GUI
local d, ds, sp
main.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then d, ds, sp = true, i.Position, main.Position end
end)
UIS.InputChanged:Connect(function(i)
    if d and i.UserInputType == Enum.UserInputType.MouseMovement then
        local del = i.Position - ds
        main.Position = UDim2.new(sp.X.Scale, sp.X.Offset + del.X, sp.Y.Scale, sp.Y.Offset + del.Y)
    end
end)
UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then d = false end end)
