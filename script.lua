-- [[ LEADER TOOL - REFRESH & COUNT RESTORED - FIXED ]]

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
local Mouse = LP:GetMouse()

-- تنظيف النسخ السابقة
for _, v in pairs(CoreGui:GetChildren()) do
    if v.Name == "LeaderTool" then v:Destroy() end
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LeaderTool"
ScreenGui.Parent = CoreGui

-- [ وظيفة عرض وحذف معلومات الهدف ]
local function ShowTargetInfo(player)
    local TargetHUD = Instance.new("Frame")
    TargetHUD.Name = "TargetHUD"
    TargetHUD.Size = UDim2.new(0, 250, 0, 70)
    TargetHUD.Position = UDim2.new(0.5, -125, 0, -100)
    TargetHUD.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    TargetHUD.Parent = ScreenGui
    Instance.new("UICorner", TargetHUD)
    local HUDStroke = Instance.new("UIStroke", TargetHUD)
    HUDStroke.Color = Color3.fromRGB(0, 255, 127)
    HUDStroke.Thickness = 2

    local TargetImage = Instance.new("ImageLabel")
    TargetImage.Size = UDim2.new(0, 60, 0, 60)
    TargetImage.Position = UDim2.new(0, 5, 0, 5)
    TargetImage.BackgroundTransparency = 1
    TargetImage.Parent = TargetHUD
    Instance.new("UICorner", TargetImage).CornerRadius = UDim.new(1, 0)
    
    pcall(function()
        local content, isReady = Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
        TargetImage.Image = content
    end)

    local TargetName = Instance.new("TextLabel")
    TargetName.Size = UDim2.new(1, -75, 1, 0)
    TargetName.Position = UDim2.new(0, 70, 0, 0)
    TargetName.BackgroundTransparency = 1
    TargetName.TextColor3 = Color3.fromRGB(255, 255, 255)
    TargetName.Text = player.Name
    TargetName.TextScaled = true
    TargetName.Font = Enum.Font.GothamBold
    TargetName.Parent = TargetHUD

    TargetHUD:TweenPosition(UDim2.new(0.5, -125, 0, 20), "Out", "Back", 0.5, true)
    
    task.delay(4, function()
        if TargetHUD then
            TargetHUD:TweenPosition(UDim2.new(0.5, -125, 0, -100), "In", "Quad", 0.5, true)
            task.wait(0.6)
            TargetHUD:Destroy()
        end
    end)
end

-- نظام السحب
local function MakeDraggable(frame)
    local dragging, dragStart, startPos
    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true dragStart = input.Position startPos = frame.Position
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    frame.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
end

-- الإطار الرئيسي
local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 270, 0, 400)
Main.Position = UDim2.new(0.5, -135, 0.4, 0)
Main.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
Main.Parent = ScreenGui
Instance.new("UICorner", Main)
Instance.new("UIStroke", Main).Color = Color3.fromRGB(0, 255, 127)
MakeDraggable(Main)

local Toggle = Instance.new("TextButton")
Toggle.Size = UDim2.new(0, 50, 0, 50)
Toggle.Position = UDim2.new(0.05, 0, 0.4, 0)
Toggle.BackgroundColor3 = Color3.fromRGB(0, 255, 127)
Toggle.Text = "MENU"
Toggle.Parent = ScreenGui
Instance.new("UICorner", Toggle).CornerRadius = UDim.new(1, 0)
Toggle.MouseButton1Click:Connect(function() Main.Visible = not Main.Visible end)

-- أزرار
local SwitchBtn = Instance.new("TextButton")
SwitchBtn.Size = UDim2.new(0, 70, 0, 30)
SwitchBtn.Position = UDim2.new(0, 10, 0, 10)
SwitchBtn.BackgroundColor3 = Color3.fromRGB(0, 255, 127)
SwitchBtn.Text = "CMD"
SwitchBtn.Parent = Main
Instance.new("UICorner", SwitchBtn)

local RefreshBtn = Instance.new("TextButton")
RefreshBtn.Size = UDim2.new(0, 130, 0, 30)
RefreshBtn.Position = UDim2.new(1, -140, 0, 10)
RefreshBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
RefreshBtn.Text = "تحديث (0)"
RefreshBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
RefreshBtn.Parent = Main
Instance.new("UICorner", RefreshBtn)

local P_Page = Instance.new("Frame")
P_Page.Size = UDim2.new(1, 0, 1, -50)
P_Page.Position = UDim2.new(0, 0, 0, 50)
P_Page.BackgroundTransparency = 1
P_Page.Parent = Main

local C_Page = Instance.new("Frame")
C_Page.Size = UDim2.new(1, 0, 1, -50)
C_Page.Position = UDim2.new(0, 0, 0, 50)
C_Page.BackgroundTransparency = 1
C_Page.Visible = false
C_Page.Parent = Main

-- ESP
local activeDots = {}
local function ClearESP() for _, v in pairs(activeDots) do if v then v:Destroy() end end activeDots = {} end
local function CreateESP()
    ClearESP()
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local bbg = Instance.new("BillboardGui", ScreenGui)
            bbg.Size = UDim2.new(0, 10, 0, 10) bbg.AlwaysOnTop = true bbg.Adornee = p.Character.HumanoidRootPart
            local d = Instance.new("Frame", bbg) d.Size = UDim2.new(1, 0, 1, 0) d.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
            Instance.new("UICorner", d).CornerRadius = UDim.new(1, 0) table.insert(activeDots, bbg)
        end
    end
end

-- أداة الضحية
local GetToolBtn = Instance.new("TextButton")
GetToolBtn.Size = UDim2.new(1, -20, 0, 40)
GetToolBtn.Position = UDim2.new(0, 10, 0, 5)
GetToolBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
GetToolBtn.Text = "إحضار أداة الضحية 🎯"
GetToolBtn.Parent = P_Page
Instance.new("UICorner", GetToolBtn)

local currentTool = nil
GetToolBtn.MouseButton1Click:Connect(function()
    if currentTool then currentTool:Destroy() currentTool = nil ClearESP() GetToolBtn.Text = "إحضار أداة الضحية 🎯"
    else
        GetToolBtn.Text = "إلغاء الأداة ❌"
        currentTool = Instance.new("Tool")
        currentTool.Name = "🎯 اختر الضحية"
        currentTool.RequiresHandle = false
        currentTool.Parent = LP.Backpack
        currentTool.Equipped:Connect(CreateESP)
        currentTool.Unequipped:Connect(ClearESP)
        currentTool.Activated:Connect(function()
            local target = Mouse.Target
            if target and target.Parent then
                local character = target.Parent:IsA("Model") and target.Parent or target.Parent.Parent
                local p = Players:GetPlayerFromCharacter(character)
                if p then
                    local n = string.sub(p.Name, 1, 4)
                    setclipboard(";re "..n.." ;size "..n.." 0.0 ;fire "..n.." ;title "..n.." فحبه ;char "..n.." theye674 ;fly "..n.." 500")
                    local h = Instance.new("Highlight", character) h.FillColor = Color3.fromRGB(255, 255, 255) task.wait(0.2) h:Destroy()
                    ShowTargetInfo(p)
                end
            end
        end)
    end
end)

-- سحب المعلومات
local function AdvancedArabicInfo(p)
    local age = p.AccountAge
    local date = os.date("%Y/%m/%d", os.time() - (age * 86400))
    local platform = UIS:GetLastInputType() == Enum.UserInputType.Touch and "جوال 📱" or "كمبيوتر 💻"
    setclipboard("📊 تقرير: ["..p.Name.."]\n🔹 ID: "..p.UserId.."\n🔹 عمر الحساب: "..age.." يوم\n🔹 تاريخ الإنشاء: "..date.."\n🔹 الجهاز: "..platform)
end

local function DeepArabicScan(p)
    if p.Character and p.Character:FindFirstChild("Humanoid") then
        local hum = p.Character.Humanoid
        local tList = {} for _, v in pairs(p.Backpack:GetChildren()) do table.insert(tList, v.Name) end
        setclipboard("🔍 فحص: ["..p.Name.."]\n⚡ سرعة: "..math.floor(hum.WalkSpeed).."\n❤️ صحة: "..math.floor(hum.Health).."\n🎒 أدوات: "..(table.concat(tList, ", ")))
    end
end

-- القائمة
local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -10, 1, -60)
Scroll.Position = UDim2.new(0, 5, 0, 55)
Scroll.BackgroundTransparency = 1
Scroll.Parent = P_Page
local ListLayout = Instance.new("UIListLayout", Scroll)
ListLayout.Padding = UDim.new(0, 5)

local function Reload()
    for _, v in pairs(Scroll:GetChildren()) do if v:IsA("Frame") then v:Destroy() end end
    local count = 0
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LP then
            count = count + 1
            local Row = Instance.new("Frame")
            Row.Size = UDim2.new(1, 0, 0, 40) Row.BackgroundTransparency = 1 Row.Parent = Scroll
            local NameBtn = Instance.new("TextButton")
            NameBtn.Size = UDim2.new(1, -85, 1, 0) NameBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            NameBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            NameBtn.Text = p.Name NameBtn.TextScaled = true NameBtn.Parent = Row
            Instance.new("UICorner", NameBtn)
            NameBtn.MouseButton1Click:Connect(function() 
                local n = string.sub(p.Name, 1, 4)
                setclipboard(";re "..n.." ;size "..n.." 0.0 ;fire "..n.." ;title "..n.." فحبه ;char "..n.." theye674 ;fly "..n.." 500")
            end)
            local I_Btn = Instance.new("TextButton")
            I_Btn.Size = UDim2.new(0, 35, 1, 0) I_Btn.Position = UDim2.new(1, -80, 0, 0)
            I_Btn.BackgroundColor3 = Color3.fromRGB(0, 150, 255) I_Btn.Text = "i" I_Btn.Parent = Row
            Instance.new("UICorner", I_Btn)
            I_Btn.MouseButton1Click:Connect(function() AdvancedArabicInfo(p) end)
            local H_Btn = Instance.new("TextButton")
            H_Btn.Size = UDim2.new(0, 35, 1, 0) H_Btn.Position = UDim2.new(1, -40, 0, 0)
            H_Btn.BackgroundColor3 = Color3.fromRGB(180, 0, 255) H_Btn.Text = "H" H_Btn.Parent = Row
            Instance.new("UICorner", H_Btn)
            H_Btn.MouseButton1Click:Connect(function() DeepArabicScan(p) end)
        end
    end
    RefreshBtn.Text = "تحديث ("..count..")"
    Scroll.CanvasSize = UDim2.new(0, 0, 0, ListLayout.AbsoluteContentSize.Y)
end

SwitchBtn.MouseButton1Click:Connect(function()
    P_Page.Visible = not P_Page.Visible
    C_Page.Visible = not C_Page.Visible
    SwitchBtn.Text = P_Page.Visible and "CMD" or "BACK"
end)

RefreshBtn.MouseButton1Click:Connect(Reload)
Reload()
