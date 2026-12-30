
local Browser = {}

Browser.BASE_URL = "https://skidbroswer.onrender.com"

function Browser.NormalizeURL(input)
    input = tostring(input or "")
    input = input:gsub("^%s+", ""):gsub("%s+$", "")

    if input == "" then
        return nil
    end

    if not input:match("^https?://") then
        if input:find("%s") or not input:find("%.") then
            return "https://duckduckgo.com/?q=" ..
                game:GetService("HttpService"):UrlEncode(input)
        end

        input = "https://" .. input
    end

    return input
end

function Browser.Fetch(input)
    local url = Browser.NormalizeURL(input)

    if not url then
        return false, "Enter a URL first"
    end

    local requestFunction = request or http_request

    if type(requestFunction) ~= "function" then
        return false, "HTTP request function unavailable"
    end

    local endpoint = Browser.BASE_URL .. "/api/fetch?url=" ..
        game:GetService("HttpService"):UrlEncode(url)

    local success, response = pcall(function()
        return requestFunction({
            Url = endpoint,
            Method = "GET",
            Headers = {
                ["Accept"] = "application/json"
            }
        })
    end)

    if not success then
        return false, tostring(response)
    end

    if not response or response.StatusCode ~= 200 then
        return false, "Website request failed"
    end

    local decodedSuccess, data = pcall(function()
        return game:GetService("HttpService"):JSONDecode(response.Body)
    end)

    if not decodedSuccess then
        return false, "Invalid server response"
    end

    return true, data
end

return Browser
