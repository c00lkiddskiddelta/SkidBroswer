
local Utils = {}

function Utils.Create(className, properties, parent)
    local object = Instance.new(className)

    for property, value in pairs(properties or {}) do
        object[property] = value
    end

    object.Parent = parent
    return object
end

function Utils.Round(number)
    return math.floor(number + 0.5)
end

function Utils.Trim(value)
    return tostring(value or ""):match("^%s*(.-)%s*$")
end

function Utils.SafeCall(callback, ...)
    local success, result = pcall(callback, ...)
    if not success then
        warn("[SkidBrowser] " .. tostring(result))
        return false, result
    end

    return true, result
end

function Utils.Clamp(value, minimum, maximum)
    return math.max(minimum, math.min(maximum, value))
end

function Utils.DestroyIfExists(parent, name)
    local object = parent:FindFirstChild(name)

    if object then
        object:Destroy()
    end
end

return Utils
