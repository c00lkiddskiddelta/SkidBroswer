
local Theme = {}

Theme.Colors = {
    Background = Color3.fromRGB(15, 16, 22),
    Surface = Color3.fromRGB(24, 25, 34),
    SurfaceLight = Color3.fromRGB(40, 42, 55),
    Accent = Color3.fromRGB(120, 90, 255),
    Text = Color3.fromRGB(255, 255, 255),
    Muted = Color3.fromRGB(155, 155, 175),
    Border = Color3.fromRGB(100, 100, 120),
    Success = Color3.fromRGB(70, 200, 130),
    Error = Color3.fromRGB(240, 80, 90)
}

Theme.Fonts = {
    Main = Enum.Font.Gotham,
    Medium = Enum.Font.GothamMedium,
    Bold = Enum.Font.GothamBold
}

Theme.Corners = {
    Small = UDim.new(0, 10),
    Medium = UDim.new(0, 16),
    Large = UDim.new(0, 24)
}

Theme.Layout = {
    PhoneWidth = 340,
    PhoneHeight = 620,
    AnimationSpeed = 0.2
}

return Theme
