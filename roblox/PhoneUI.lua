
-- SkidBrowser Phone UI
-- Module: PhoneUI.lua

local PhoneUI = {}

function PhoneUI.Create()
    local Players = game:GetService("Players")
    local TweenService = game:GetService("TweenService")

    local player = Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")

    local old = playerGui:FindFirstChild("SkidBrowser")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "SkidBrowser"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.Parent = playerGui

    local function create(class, props, parent)
        local obj = Instance.new(class)
        for k, v in pairs(props) do
            obj[k] = v
        end
        obj.Parent = parent
        return obj
    end

    local phone = create("Frame", {
        Name = "Phone",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(340, 620),
        BackgroundColor3 = Color3.fromRGB(15, 16, 22),
        BorderSizePixel = 0
    }, gui)

    create("UICorner", {
        CornerRadius = UDim.new(0, 30)
    }, phone)

    create("UIStroke", {
        Color = Color3.fromRGB(100, 100, 120),
        Thickness = 2
    }, phone)

    local scale = create("UIScale", {
        Scale = 1
    }, phone)

    local function resize()
        local camera = workspace.CurrentCamera
        if camera then
            local viewport = camera.ViewportSize
            scale.Scale = math.min(
                viewport.X / 380,
                viewport.Y / 680,
                1
            )
        end
    end

    resize()
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)

    local status = create("TextLabel", {
        Size = UDim2.new(1, -40, 0, 35),
        Position = UDim2.fromOffset(20, 8),
        BackgroundTransparency = 1,
        Text = "10:31                         ● ● ●",
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 14,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left
    }, phone)

    local title = create("TextLabel", {
        Position = UDim2.fromOffset(22, 65),
        Size = UDim2.new(1, -44, 0, 45),
        BackgroundTransparency = 1,
        Text = "SkidOS",
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 30,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, phone)

    local subtitle = create("TextLabel", {
        Position = UDim2.fromOffset(23, 108),
        Size = UDim2.new(1, -46, 0, 25),
        BackgroundTransparency = 1,
        Text = "Your browser. Your world.",
        TextColor3 = Color3.fromRGB(155, 155, 175),
        TextSize = 13,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left
    }, phone)

    local apps = create("Frame", {
        Position = UDim2.fromOffset(18, 175),
        Size = UDim2.new(1, -36, 0, 250),
        BackgroundTransparency = 1
    }, phone)

    local grid = create("UIGridLayout", {
        CellSize = UDim2.fromOffset(82, 100),
        CellPadding = UDim2.fromOffset(12, 15),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, apps)

    local function addApp(name, symbol, color, callback)
        local holder = create("Frame", {
            BackgroundTransparency = 1
        }, apps)

        local button = create("TextButton", {
            Size = UDim2.fromOffset(65, 65),
            BackgroundColor3 = color,
            Text = symbol,
            TextSize = 29,
            Font = Enum.Font.GothamBold,
            TextColor3 = Color3.new(1, 1, 1),
            AutoButtonColor = true
        }, holder)

        create("UICorner", {
            CornerRadius = UDim.new(0, 18)
        }, button)

        local label = create("TextLabel", {
            Position = UDim2.fromOffset(0, 69),
            Size = UDim2.fromOffset(65, 23),
            BackgroundTransparency = 1,
            Text = name,
            TextColor3 = Color3.new(1, 1, 1),
            TextSize = 11,
            Font = Enum.Font.GothamMedium
        }, holder)

        button.MouseButton1Click:Connect(callback)
    end

    local browser = create("Frame", {
        Name = "Browser",
        Position = UDim2.fromOffset(8, 45),
        Size = UDim2.new(1, -16, 1, -55),
        BackgroundColor3 = Color3.fromRGB(24, 25, 34),
        Visible = false,
        BorderSizePixel = 0
    }, phone)

    create("UICorner", {
        CornerRadius = UDim.new(0, 20)
    }, browser)

    local browserTitle = create("TextLabel", {
        Position = UDim2.fromOffset(15, 10),
        Size = UDim2.new(1, -30, 0, 35),
        BackgroundTransparency = 1,
        Text = "SkidBrowser",
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 21,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, browser)

    local url = create("TextBox", {
        Position = UDim2.fromOffset(12, 58),
        Size = UDim2.new(1, -24, 0, 42),
        BackgroundColor3 = Color3.fromRGB(40, 42, 55),
        PlaceholderText = "Search or enter URL",
        Text = "",
        TextColor3 = Color3.new(1, 1, 1),
        PlaceholderColor3 = Color3.fromRGB(160, 160, 175),
        TextSize = 14,
        Font = Enum.Font.Gotham,
        ClearTextOnFocus = false
    }, browser)

    create("UICorner", {
        CornerRadius = UDim.new(0, 12)
    }, url)

    local go = create("TextButton", {
        Position = UDim2.fromOffset(12, 110),
        Size = UDim2.new(1, -24, 0, 40),
        BackgroundColor3 = Color3.fromRGB(120, 90, 255),
        Text = "GO",
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 15,
        Font = Enum.Font.GothamBold
    }, browser)

    create("UICorner", {
        CornerRadius = UDim.new(0, 12)
    }, go)

    local content = create("TextLabel", {
        Position = UDim2.fromOffset(12, 165),
        Size = UDim2.new(1, -24, 1, -220),
        BackgroundColor3 = Color3.fromRGB(15, 16, 22),
        Text = "Your webpages will appear here",
        TextColor3 = Color3.fromRGB(190, 190, 205),
        TextSize = 15,
        TextWrapped = true,
        Font = Enum.Font.Gotham,
        TextYAlignment = Enum.TextYAlignment.Top
    }, browser)

    create("UICorner", {
        CornerRadius = UDim.new(0, 12)
    }, content)

    local home = create("TextButton", {
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -10),
        Size = UDim2.fromOffset(90, 5),
        BackgroundColor3 = Color3.fromRGB(220, 220, 230),
        Text = ""
    }, phone)

    create("UICorner", {
        CornerRadius = UDim.new(1, 0)
    }, home)

    local function showHome()
        browser.Visible = false
        apps.Visible = true
        title.Visible = true
        subtitle.Visible = true
    end

    local function openBrowser()
        browser.Visible = true
        apps.Visible = false
        title.Visible = false
        subtitle.Visible = false
    end

    addApp("SkidBrowser", "🌐", Color3.fromRGB(105, 85, 255), openBrowser)
    addApp("Settings", "⚙", Color3.fromRGB(90, 95, 110), function()
        content.Text = "Settings coming soon"
        openBrowser()
    end)
    addApp("Gallery", "▧", Color3.fromRGB(220, 100, 150), function()
        content.Text = "Gallery coming soon"
        openBrowser()
    end)

    home.MouseButton1Click:Connect(showHome)

    return {
        GUI = gui,
        Phone = phone,
        Browser = browser,
        URL = url,
        Go = go,
        Content = content,
        OpenBrowser = openBrowser,
        ShowHome = showHome
    }
end

return PhoneUI

return PhoneUI
