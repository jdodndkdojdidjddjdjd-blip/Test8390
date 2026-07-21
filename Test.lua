-- palofsc: Комплексный Fullbright + ESP для точных предметов из гайдов (Flashdrives, Keycard, Cores, Clock Spiders)
-- Работает на стороне клиента (LocalScript).

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Camera = Workspace.CurrentCamera

-- 1. Fullbright (осветление карты для поиска мелких предметов вроде пауков и флешек)
Lighting.Ambient = Color3.fromRGB(255, 255, 255)
Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
Lighting.Brightness = 2
for _, v in pairs(Lighting:GetChildren()) do
    if v:IsA("PostEffect") then
        v.Enabled = false
    end
end

-- 2. Точный список предметов из предоставленных изображений-гайд
local targetItems = {
    -- Флешки и ключ-карта (UTCM & UTTVM)
    ["keycard"] = true,
    ["flashdrive"] = true,
    ["#sdfeo"] = true,
    ["a"] = true,
    ["b"] = true,
    ["c"] = true,
    ["d"] = true,
    ["e"] = true,
    -- Ядра для G-Toilet X18
    ["x18 core"] = true,
    ["green core energy"] = true,
    ["energy core base"] = true,
    ["core"] = true,
    -- Clock Spider для Clock Titan
    ["clock spider"] = true,
    ["spider"] = true
}

local activeEsp = {}

local function createEsp(object)
    if activeEsp[object] then return end

    local text = Drawing.new("Text")
    text.Visible = false
    text.Center = true
    text.Outline = true
    text.Color = Color3.fromRGB(0, 255, 128) -- Зелено-бирюзовый цвет для редких находок
    text.Size = 16

    activeEsp[object] = {
        Object = object,
        Text = text
    }
end

local function removeEsp(object)
    if activeEsp[object] then
        if activeEsp[object].Text then
            activeEsp[object].Text:Remove()
        end
        activeEsp[object] = nil
    end
end

RunService.RenderStepped:Connect(function()
    -- Сканирование Workspace
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") or obj:IsA("Model") then
            local objName = string.lower(obj.Name)
            -- Проверка по точному совпадению или частичному вхождению ключевых элементов
            if targetItems[objName] or string.find(objName, "core") or string.find(objName, "flash") or string.find(objName, "spider") or string.find(objName, "keycard") then
                if not activeEsp[obj] then
                    createEsp(obj)
                end
            end
        end
    end

    -- Обновление позиций на экране
    for obj, data in pairs(activeEsp) do
        if not obj or not obj.Parent then
            removeEsp(obj)
        else
            local primaryPart = obj:IsA("Model") and obj.PrimaryPart or obj
            if primaryPart and primaryPart:IsA("BasePart") then
                local vector, onScreen = Camera:WorldToViewportPoint(primaryPart.Position)
                if onScreen then
                    local distance = (Camera.CFrame.Position - primaryPart.Position).Magnitude
                    data.Text.Visible = true
                    data.Text.Position = Vector2.new(vector.X, vector.Y)
                    data.Text.Text = string.format("[%s]\n[%dm]", obj.Name, math.floor(distance))
                else
                    data.Text.Visible = false
                end
            end
        end
    end
end)
