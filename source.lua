--// GXP4 UI Library
--// Rayfield-inspired UI Library
--// Includes: Tabs, Sections, Animated Buttons, Drag, Minimize & Close

local GXP4 = {}
GXP4.__index = GXP4

-- Services
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

-- Window
function GXP4:CreateWindow(title)
    local Player = Players.LocalPlayer

    local Gui = Instance.new("ScreenGui")
    Gui.Name = "GXP4UILibrary"
    Gui.Parent = Player.PlayerGui
    Gui.ResetOnSpawn = false

    -- Main
    local Main = Instance.new("Frame")
    Main.Size = UDim2.new(0, 560, 0, 360)
    Main.Position = UDim2.new(0.5, -280, 0.5, -180)
    Main.BackgroundColor3 = Color3.fromRGB(20,20,20)
    Main.BorderSizePixel = 0
    Main.Parent = Gui
    Instance.new("UICorner", Main).CornerRadius = UDim.new(0,10)

    -- TopBar
    local TopBar = Instance.new("Frame")
    TopBar.Size = UDim2.new(1,0,0,44)
    TopBar.BackgroundColor3 = Color3.fromRGB(25,25,25)
    TopBar.BorderSizePixel = 0
    TopBar.Parent = Main
    Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0,10)

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1,-120,1,0)
    Title.Position = UDim2.new(0,12,0,0)
    Title.Text = title or "GXP4 UI Library"
    Title.TextColor3 = Color3.fromRGB(240,240,240)
    Title.Font = Enum.Font.GothamSemibold
    Title.TextSize = 16
    Title.TextXAlignment = Left
    Title.BackgroundTransparency = 1
    Title.Parent = TopBar

    -- Top Buttons
    local function TopButton(text, color, pos)
        local B = Instance.new("TextButton")
        B.Size = UDim2.new(0,28,0,28)
        B.Position = pos
        B.Text = text
        B.TextColor3 = color
        B.Font = Enum.Font.GothamBold
        B.TextSize = 14
        B.BackgroundColor3 = Color3.fromRGB(30,30,30)
        B.AutoButtonColor = false
        B.Parent = TopBar
        Instance.new("UICorner", B).CornerRadius = UDim.new(1,0)

        B.MouseEnter:Connect(function()
            TweenService:Create(B, TweenInfo.new(0.15), {
                BackgroundColor3 = Color3.fromRGB(40,40,40)
            }):Play()
        end)

        B.MouseLeave:Connect(function()
            TweenService:Create(B, TweenInfo.new(0.15), {
                BackgroundColor3 = Color3.fromRGB(30,30,30)
            }):Play()
        end)

        return B
    end

    local Minimize = TopButton("–", Color3.fromRGB(200,200,200), UDim2.new(1,-72,0.5,-14))
    local Close = TopButton("✕", Color3.fromRGB(220,80,80), UDim2.new(1,-38,0.5,-14))

    -- Sidebar
    local Sidebar = Instance.new("Frame")
    Sidebar.Size = UDim2.new(0,160,1,-44)
    Sidebar.Position = UDim2.new(0,0,0,44)
    Sidebar.BackgroundColor3 = Color3.fromRGB(23,23,23)
    Sidebar.BorderSizePixel = 0
    Sidebar.Parent = Main

    -- Content Holder
    local ContentHolder = Instance.new("Frame")
    ContentHolder.Size = UDim2.new(1,-170,1,-54)
    ContentHolder.Position = UDim2.new(0,170,0,54)
    ContentHolder.BackgroundTransparency = 1
    ContentHolder.Parent = Main

    -- Drag
    local dragging, dragStart, startPos
    TopBar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = i.Position
            startPos = Main.Position
        end
    end)

    UIS.InputChanged:Connect(function(i)
        if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = i.Position - dragStart
            Main.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)

    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)

    -- Minimize
    local minimized = false
    local originalSize = Main.Size

    Minimize.MouseButton1Click:Connect(function()
        minimized = not minimized
        if minimized then
            TweenService:Create(Main, TweenInfo.new(0.25), {
                Size = UDim2.new(0, originalSize.X.Offset, 0, 44)
            }):Play()
            Sidebar.Visible = false
            ContentHolder.Visible = false
        else
            TweenService:Create(Main, TweenInfo.new(0.25), {
                Size = originalSize
            }):Play()
            Sidebar.Visible = true
            ContentHolder.Visible = true
        end
    end)

    -- Close
    Close.MouseButton1Click:Connect(function()
        TweenService:Create(Main, TweenInfo.new(0.25), {BackgroundTransparency = 1}):Play()
        task.wait(0.25)
        Gui:Destroy()
    end)

    local Window = {Tabs = {}}

    -- Tabs
    function Window:CreateTab(name)
        local Tab = {}

        local TabBtn = Instance.new("TextButton")
        TabBtn.Size = UDim2.new(1,-10,0,38)
        TabBtn.Position = UDim2.new(0,5,0,#Window.Tabs * 42 + 6)
        TabBtn.Text = name
        TabBtn.TextColor3 = Color3.fromRGB(220,220,220)
        TabBtn.Font = Enum.Font.Gotham
        TabBtn.TextSize = 14
        TabBtn.BackgroundColor3 = Color3.fromRGB(30,30,30)
        TabBtn.AutoButtonColor = false
        TabBtn.Parent = Sidebar
        Instance.new("UICorner", TabBtn).CornerRadius = UDim.new(0,6)

        local Content = Instance.new("ScrollingFrame")
        Content.Size = UDim2.new(1,0,1,0)
        Content.ScrollBarImageTransparency = 1
        Content.CanvasSize = UDim2.new(0,0,0,0)
        Content.Visible = false
        Content.Parent = ContentHolder

        local Layout = Instance.new("UIListLayout", Content)
        Layout.Padding = UDim.new(0,10)

        Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            Content.CanvasSize = UDim2.new(0,0,0,Layout.AbsoluteContentSize.Y + 10)
        end)

        function Tab:Show()
            for _,v in pairs(ContentHolder:GetChildren()) do
                if v:IsA("ScrollingFrame") then v.Visible = false end
            end
            Content.Visible = true
        end

        TabBtn.MouseButton1Click:Connect(Tab.Show)

        -- Section
        function Tab:CreateSection(title, description)
            local Section = {}

            local Holder = Instance.new("Frame")
            Holder.Size = UDim2.new(1,-10,0,0)
            Holder.BackgroundTransparency = 1
            Holder.Parent = Content

            local Header = Instance.new("Frame")
            Header.Size = UDim2.new(1,0,0,description and 38 or 28)
            Header.BackgroundColor3 = Color3.fromRGB(25,25,25)
            Header.Parent = Holder
            Instance.new("UICorner", Header).CornerRadius = UDim.new(0,6)

            local T = Instance.new("TextLabel")
            T.Size = UDim2.new(1,-10,0,20)
            T.Position = UDim2.new(0,10,0,4)
            T.Text = title
            T.TextColor3 = Color3.fromRGB(200,200,200)
            T.Font = Enum.Font.GothamSemibold
            T.TextSize = 13
            T.TextXAlignment = Left
            T.BackgroundTransparency = 1
            T.Parent = Header

            if description then
                local D = Instance.new("TextLabel")
                D.Size = UDim2.new(1,-10,0,14)
                D.Position = UDim2.new(0,10,0,20)
                D.Text = description
                D.TextColor3 = Color3.fromRGB(140,140,140)
                D.Font = Enum.Font.Gotham
                D.TextSize = 11
                D.TextXAlignment = Left
                D.BackgroundTransparency = 1
                D.Parent = Header
            end

            local Items = Instance.new("Frame")
            Items.Size = UDim2.new(1,0,0,0)
            Items.BackgroundTransparency = 1
            Items.Parent = Holder

            local IL = Instance.new("UIListLayout", Items)
            IL.Padding = UDim.new(0,6)

            IL:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                Items.Size = UDim2.new(1,0,0,IL.AbsoluteContentSize.Y)
                Holder.Size = UDim2.new(1,-10,0,Header.AbsoluteSize.Y + Items.AbsoluteSize.Y + 6)
            end)

            function Section:AddButton(text, callback)
                local B = Instance.new("TextButton")
                B.Size = UDim2.new(1,0,0,38)
                B.Text = text
                B.TextColor3 = Color3.fromRGB(235,235,235)
                B.Font = Enum.Font.GothamSemibold
                B.TextSize = 14
                B.BackgroundColor3 = Color3.fromRGB(30,30,30)
                B.AutoButtonColor = false
                B.Parent = Items
                Instance.new("UICorner", B).CornerRadius = UDim.new(0,6)

                B.MouseEnter:Connect(function()
                    TweenService:Create(B, TweenInfo.new(0.15), {
                        BackgroundColor3 = Color3.fromRGB(38,38,38)
                    }):Play()
                end)

                B.MouseLeave:Connect(function()
                    TweenService:Create(B, TweenInfo.new(0.15), {
                        BackgroundColor3 = Color3.fromRGB(30,30,30)
                    }):Play()
                end)

                B.MouseButton1Click:Connect(function()
                    if callback then callback() end
                end)
            end

            return Section
        end

        table.insert(Window.Tabs, Tab)
        if #Window.Tabs == 1 then Tab:Show() end
        return Tab
    end

    return Window
end

return GXP4
