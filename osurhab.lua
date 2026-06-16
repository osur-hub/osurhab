-- Рабочий скрипт для Delta (Toilet Tower Defense Legacy)
-- ВСТАВЛЯТЬ ТОЛЬКО В ИНЖЕКТОР, НА СВОЙ СТРАХ И РИСК!

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

-- ====== 1. ТЕЛЕПОРТ В HARD MODE (через Remote) ======
local function teleportToHard()
    local remote = ReplicatedStorage:FindFirstChild("TeleportToHard") 
        or ReplicatedStorage:FindFirstChild("GameEvents"):FindFirstChild("Teleport")
    if remote and remote:IsA("RemoteEvent") then
        remote:FireServer("Hard")  -- или "HardMode"
        print("[+] Телепорт в Hard отправлен")
    else
        -- Запасной вариант: CFrame (может не сработать)
        local spawn = workspace:FindFirstChild("HardSpawn") 
            or workspace:FindFirstChild("Spawns"):FindFirstChild("Hard")
        if spawn then
            character:SetPrimaryPartCFrame(spawn.CFrame + Vector3.new(0,5,0))
            print("[+] CFrame телепорт (может откатиться)")
        end
    end
end

-- ====== 2. НАЖАТИЕ "АВТО-СКИП" (через поиск кнопки) ======
local function clickAutoSkip()
    for _, gui in pairs(player.PlayerGui:GetChildren()) do
        local btn = gui:FindFirstChild("SkipButton", true)  -- ищем по имени
        if btn and btn:IsA("TextButton") then
            btn:Click()
            print("[+] Авто-скип нажат")
            return
        end
        -- Если не нашли — ищем по тексту
        for _, v in pairs(gui:GetDescendants()) do
            if v:IsA("TextButton") and string.find(v.Text, "Skip") then
                v:Click()
                print("[+] Авто-скип нажат (по тексту)")
                return
            end
        end
    end
    print("[-] Кнопка не найдена")
end

-- ====== 3. ОЖИДАНИЕ СМЕРТИ ======
local function waitForLose()
    print("[*] Ожидание поражения...")
    local humanoid = character:WaitForChild("Humanoid")
    humanoid.Died:Wait()
    print("[!] Персонаж умер")
    task.wait(5) -- ждём респавн
end

-- ====== 4. ОСНОВНОЙ ЦИКЛ ======
while true do
    print("====== НОВАЯ ПОПЫТКА ======")
    
    -- Ждём появления персонажа
    character = player.CharacterAdded:Wait()
    task.wait(2)
    
    -- Шаг 1: Телепорт
    teleportToHard()
    task.wait(1.5)
    
    -- Шаг 2: Авто-скип
    clickAutoSkip()
    
    -- Шаг 3: Ждём смерти
    waitForLose()
    
    -- Небольшая пауза перед рестартом
    task.wait(2)
end
