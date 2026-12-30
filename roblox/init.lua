
local SkidBrowser = {}

local PhoneUI = require(script.Parent.PhoneUI)
local Browser = require(script.Parent.Browser)
local WebRenderer = require(script.Parent.WebRenderer)
local Theme = require(script.Parent.Theme)
local Utils = require(script.Parent.Utils)

function SkidBrowser.Start()
    local ui = PhoneUI.Create()

    ui.Content.Text = "Welcome to SkidBrowser"

    local loading = false

    local function navigate()
        if loading then
            return
        end

        local address = Utils.Trim(ui.URL.Text)

        if address == "" then
            ui.Content.Text = "Enter a website address"
            return
        end

        loading = true
        ui.Content.Text = "Loading..."

        task.spawn(function()
            local success, result = Browser.Fetch(address)

            if success then
                if type(result.html) == "string" then
                    WebRenderer.Render(ui.Content, result.html)
                else
                    ui.Content.Text = "Invalid webpage response"
                end
            else
                ui.Content.Text = "Error: " .. tostring(result)
            end

            loading = false
        end)
    end

    ui.Go.MouseButton1Click:Connect(navigate)

    ui.URL.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            navigate()
        end
    end)

    return ui
end

SkidBrowser.Theme = Theme
SkidBrowser.Utils = Utils

return SkidBrowser
