--[[ 
  PAINEL INTEGRADO EM LUA (HITBOX, ESP, FLY)
  Comandos: 
  - Clique e arraste o título para mover o painel.
  - Pressione a tecla 'V' para ocultar/mostrar o menu.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- === CONFIGURAÇÃO DA INTERFACE ===
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PainelLua"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 200, 0, 220)
MainFrame.Position = UDim2.new(0.1, 0, 0.4, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true -- Permite arrastar o painel
MainFrame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
Title.Text = "MENU LUA"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.Parent = MainFrame

local Layout = Instance.new("UIListLayout")
Layout.Parent = MainFrame
Layout.Padding = UDim.new(0, 5)
Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
Layout.SortOrder = Enum.SortOrder.LayoutOrder

-- === ESTADOS (FLAGS) ===
local Settings = {
    Fly = false,
    ESP = false,
    Hitbox = false,
    FlySpeed = 50,
    HitboxSize = 15
}

-- === FUNÇÃO PARA CRIAR BOTÕES ===
local function CreateButton(name, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 180, 0, 40)
    btn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    btn.Text = name .. ": OFF"
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.Gotham
    btn.BorderSizePixel = 0
    btn.Parent = MainFrame
    
    btn.MouseButton1Click:Connect(function()
        local state = callback()
        btn.Text = name .. (state and ": ON" or ": OFF")
        btn.BackgroundColor3 = state and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(70, 70, 70)
    end)
end

-- === LÓGICA DAS FERRAMENTAS ===

-- Força para o Voo
local bVelocity = Instance.new("BodyVelocity")
bVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)

RunService.RenderStepped:Connect(function()
    -- 1. Lógica do Voo
    if Settings.Fly and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        bVelocity.Parent = LocalPlayer.Character.HumanoidRootPart
        bVelocity.Velocity = workspace.CurrentCamera.CFrame.LookVector * Settings.FlySpeed
    else
        bVelocity.Parent = nil
    end

    -- 2. Loop para ESP e Hitbox em outros jogadores
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            -- Hitbox
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                if Settings.Hitbox then
                    hrp.Size = Vector3.new(Settings.HitboxSize, Settings.HitboxSize, Settings.HitboxSize)
                    hrp.Transparency = 0.7
                    hrp.CanCollide = false
                else
                    hrp.Size = Vector3.new(2, 2, 1) -- Tamanho padrão
                    hrp.Transparency = 1
                end
            end

            -- ESP
            local highlight = p.Character:FindFirstChild("Highlight")
            if Settings.ESP then
                if not highlight then
                    highlight = Instance.new("Highlight", p.Character)
                    highlight.FillColor = Color3.new(1, 0, 0)
                end
                highlight.Enabled = true
            elseif highlight then
                highlight.Enabled = false
            end
        end
    end
end)

-- === ATIVAÇÃO DOS BOTÕES ===

CreateButton("ESP (Visual)", function()
    Settings.ESP = not Settings.ESP
    return Settings.ESP
end)

CreateButton("Hitbox (Tamanho)", function()
    Settings.Hitbox = not Settings.Hitbox
    return Settings.Hitbox
end)

CreateButton("Voo (Fly)", function()
    Settings.Fly = not Settings.Fly
    return Settings.Fly
end)

-- Tecla V para fechar/abrir o menu
UIS.InputBegan:Connect(function(input, gpe)
    if not gpe and input.KeyCode == Enum.KeyCode.V then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

print("Script carregado com sucesso!")
