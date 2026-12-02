local M = {}

function M.write(scope, message)
    if type(log) ~= "function" then
        error("Factorio log() is unavailable", 2)
    end

    log("[LDA-LIB-AI] " .. scope .. ": " .. message)
end

function M.fail(scope, message, error_level)
    M.write(scope, "error: " .. message)
    error(scope .. ": " .. message, error_level or 2)
end

return M
