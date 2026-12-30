
--[[
    SKIDBROWSER
    Chromium screenshot browser
    Standalone Delta version
]]

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local BASE_URL = "https://skidbroswer.onrender.com"

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local old = PlayerGui:FindFirstChild("SkidBrowser")
if old then old:Destroy() end

local function create(class, properties, parent)
    local object = Instance.new(class)
    for key, value in pairs(properties or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function round(object, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, object)
end

local function trim(value)
    return tostring(value or ""):match("^%s*(.-)%s*$")
end

-- URL HANDLING

local function normalizeURL(input)
    input = trim(input)

    if input == "" then
        return nil
    end

    if not input:match("^https?://") then
        if input:find("%s") or not input:find("%.") then
            return "https://duckduckgo.com/?q="
                .. HttpService:UrlEncode(input)
        end

        input = "https://" .. input
    end

    return input
end

-- PNG SCREENSHOT REQUEST

local function sendRequest(url)
    local requestFunction = request or http_request

    if type(requestFunction) ~= "function" then
        return false, "HTTP requests unavailable"
    end

    local endpoint = BASE_URL .. "/api/screenshot?url="
        .. HttpService:UrlEncode(url)

    local success, response = pcall(function()
        return requestFunction({
            Url = endpoint,
            Method = "GET",
            Headers = {
                ["Accept"] = "image/png"
            }
        })
    end)

    if not success then
        return false, tostring(response)
    end

    local status = response.StatusCode or response.Status

    if status ~= 200 then
        return false, "Server returned HTTP " .. tostring(status)
    end

    local png = response.Body

    if type(png) ~= "string"
        or png:sub(1, 8) ~= "\137PNG\r\n\26\n" then
        return false, "Invalid PNG response"
    end

    return true, png
end

-- GUI

local gui = create("ScreenGui", {
    Name = "SkidBrowser",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 100
}, PlayerGui)

local phone = create("Frame", {
    Name = "Phone",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(340, 620),
    BackgroundColor3 = Color3.fromRGB(15, 16, 22),
    BorderSizePixel = 0
}, gui)

round(phone, 30)

create("UIStroke", {
    Color = Color3.fromRGB(90, 90, 115),
    Thickness = 2
}, phone)

local scale = create("UIScale", {
    Scale = 1
}, phone)

local function resize()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local viewport = camera.ViewportSize

    scale.Scale = math.min(
        viewport.X / 380,
        viewport.Y / 680,
        1
    )
end

resize()

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(resize)

if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
end

-- STATUS BAR

create("TextLabel", {
    Position = UDim2.fromOffset(22, 12),
    Size = UDim2.new(1, -44, 0, 25),
    BackgroundTransparency = 1,
    Text = "SkidOS                         ● ● ●",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 13,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left
}, phone)

-- HOME SCREEN

local homeScreen = create("Frame", {
    Name = "HomeScreen",
    Position = UDim2.fromOffset(0, 48),
    Size = UDim2.new(1, 0, 1, -65),
    BackgroundTransparency = 1
}, phone)

create("TextLabel", {
    Position = UDim2.fromOffset(22, 15),
    Size = UDim2.new(1, -44, 0, 45),
    BackgroundTransparency = 1,
    Text = "SkidOS",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 30,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, homeScreen)

create("TextLabel", {
    Position = UDim2.fromOffset(23, 57),
    Size = UDim2.new(1, -46, 0, 25),
    BackgroundTransparency = 1,
    Text = "Your browser. Your world.",
    TextColor3 = Color3.fromRGB(155, 155, 175),
    TextSize = 13,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left
}, homeScreen)

local browserIcon = create("TextButton", {
    Position = UDim2.fromOffset(24, 115),
    Size = UDim2.fromOffset(68, 68),
    BackgroundColor3 = Color3.fromRGB(110, 85, 255),
    Text = "🌐",
    TextSize = 30,
    Font = Enum.Font.GothamBold,
    TextColor3 = Color3.new(1, 1, 1)
}, homeScreen)

round(browserIcon, 18)

create("TextLabel", {
    Position = UDim2.fromOffset(15, 187),
    Size = UDim2.fromOffset(88, 25),
    BackgroundTransparency = 1,
    Text = "SkidBrowser",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 11,
    Font = Enum.Font.GothamMedium
}, homeScreen)

-- BROWSER WINDOW

local browser = create("Frame", {
    Name = "Browser",
    Position = UDim2.fromOffset(8, 48),
    Size = UDim2.new(1, -16, 1, -65),
    BackgroundColor3 = Color3.fromRGB(24, 25, 34),
    BorderSizePixel = 0,
    Visible = false
}, phone)

round(browser, 20)

create("TextLabel", {
    Position = UDim2.fromOffset(15, 12),
    Size = UDim2.new(1, -30, 0, 32),
    BackgroundTransparency = 1,
    Text = "SkidBrowser",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 21,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, browser)

local back = create("TextButton", {
    Position = UDim2.fromOffset(12, 52),
    Size = UDim2.fromOffset(38, 38),
    BackgroundColor3 = Color3.fromRGB(40, 42, 55),
    Text = "‹",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 26,
    Font = Enum.Font.GothamBold
}, browser)

round(back, 10)

local urlBox = create("TextBox", {
    Position = UDim2.fromOffset(58, 52),
    Size = UDim2.new(1, -122, 0, 38),
    BackgroundColor3 = Color3.fromRGB(40, 42, 55),
    PlaceholderText = "Search or enter URL",
    Text = "",
    TextColor3 = Color3.new(1, 1, 1),
    PlaceholderColor3 = Color3.fromRGB(160, 160, 175),
    TextSize = 13,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false
}, browser)

round(urlBox, 10)

local go = create("TextButton", {
    Position = UDim2.new(1, -58, 0, 52),
    Size = UDim2.fromOffset(46, 38),
    BackgroundColor3 = Color3.fromRGB(120, 90, 255),
    Text = "GO",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 13,
    Font = Enum.Font.GothamBold
}, browser)

round(go, 10)

local page = create("ScrollingFrame", {
    Position = UDim2.fromOffset(12, 102),
    Size = UDim2.new(1, -24, 1, -158),
    BackgroundColor3 = Color3.fromRGB(15, 16, 22),
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, browser)

round(page, 12)

create("UIPadding", {
    PaddingTop = UDim.new(0, 12),
    PaddingBottom = UDim.new(0, 12),
    PaddingLeft = UDim.new(0, 12),
    PaddingRight = UDim.new(0, 12)
}, page)

local pageText = create("TextLabel", {
    Size = UDim2.new(1, -8, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    Text = "Welcome to SkidBrowser",
    TextColor3 = Color3.fromRGB(235, 235, 240),
    TextSize = 15,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    Font = Enum.Font.Gotham
}, page)

-- SCREENSHOT IMAGE

local pageImage = create("ImageLabel", {
    Name = "RenderedPage",
    Position = UDim2.fromOffset(4, 4),
    Size = UDim2.new(1, -8, 0, 400),
    BackgroundTransparency = 1,
    ScaleType = Enum.ScaleType.Fit,
    Visible = false
}, page)

local function readPNGDimension(data, position)
    local a, b, c, d = data:byte(position, position + 3)

    if not a or not b or not c or not d then
        return 0
    end

    return ((a * 256 + b) * 256 + c) * 256 + d
end

local function showMessage(message)
    pageImage.Visible = false
    pageText.Visible = true
    pageText.Text = tostring(message)
    page.CanvasPosition = Vector2.zero
end

local function showScreenshot(png)
    local width = readPNGDimension(png, 17)
    local height = readPNGDimension(png, 21)

    if width <= 0 or height <= 0 then
        return false, "Invalid screenshot dimensions"
    end

    local success, err = pcall(function()
        writefile("SkidBrowserPage.png", png)

        pageImage.Image = getcustomasset("SkidBrowserPage.png")

        local displayWidth = math.max(100, page.AbsoluteSize.X - 32)
        local displayHeight = math.floor(displayWidth * height / width)

        pageImage.Size = UDim2.new(1, -8, 0, displayHeight)
    end)

    if not success then
        return false, tostring(err)
    end

    pageText.Visible = false
    pageImage.Visible = true
    page.CanvasPosition = Vector2.zero

    return true
end

-- NAVIGATION

local loading = false
local history = {}
local historyIndex = 0

local function navigate(input, saveHistory)
    if loading then return end

    local url = normalizeURL(input)

    if not url then
        showMessage("Enter a website or search term")
        return
    end

    loading = true
    urlBox.Text = url
    showMessage("Loading " .. url .. " ...")

    task.spawn(function()
        local success, data = sendRequest(url)

        if success then
            local displayed, imageError = showScreenshot(data)

            if not displayed then
                showMessage("Screenshot error\n\n" .. tostring(imageError))
            end

            if saveHistory then
                for i = #history, historyIndex + 1, -1 do
                    table.remove(history, i)
                end

                table.insert(history, url)
                historyIndex = #history
            end
        else
            showMessage("Unable to load page\n\n" .. tostring(data))
        end

        loading = false
    end)
end

go.MouseButton1Click:Connect(function()
    navigate(urlBox.Text, true)
end)

urlBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        navigate(urlBox.Text, true)
    end
end)

back.MouseButton1Click:Connect(function()
    if historyIndex > 1 and not loading then
        historyIndex -= 1
        navigate(history[historyIndex], false)
    end
end)

-- OPEN AND CLOSE

local function openBrowser()
    homeScreen.Visible = false
    browser.Visible = true
end

local function showHome()
    browser.Visible = false
    homeScreen.Visible = true
end

browserIcon.MouseButton1Click:Connect(openBrowser)

local homeButton = create("TextButton", {
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -7),
    Size = UDim2.fromOffset(90, 5),
    BackgroundColor3 = Color3.fromRGB(220, 220, 230),
    Text = ""
}, phone)

round(homeButton, 10)

homeButton.MouseButton1Click:Connect(showHome)

print("[SkidBrowser] Chromium screenshot version started")
