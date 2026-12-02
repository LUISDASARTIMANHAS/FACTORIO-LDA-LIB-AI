local M = {}
local logger = require("algorithms.logger")

local STORAGE_KEY = "lda_ai_statistics"

local function get_metrics()
    logger.write("runtime.statistics.get_metrics", "started")
    if type(storage) ~= "table" then
        logger.write("runtime.statistics.get_metrics", "completed: runtime unavailable")
        return nil
    end

    local metrics = storage[STORAGE_KEY]
    if metrics == nil then
        metrics = {}
        storage[STORAGE_KEY] = metrics
    elseif type(metrics) ~= "table" then
        logger.fail("runtime.statistics.get_metrics", "statistics storage must be a table", 2)
    end

    logger.write("runtime.statistics.get_metrics", "completed")
    return metrics
end

local function validate_metric(name, amount)
    logger.write("runtime.statistics.validate_metric", "started")
    if type(name) ~= "string" or name == "" or #name > 100
        or not name:match("^[%w_.%-]+$") then
        logger.fail(
            "runtime.statistics.validate_metric",
            "metric names must contain 1-100 letters, digits, dots, underscores or hyphens",
            3
        )
    end

    if amount == nil then
        amount = 1
    end

    if type(amount) ~= "number" or amount ~= amount or amount < 0 or amount == math.huge then
        logger.fail(
            "runtime.statistics.validate_metric",
            "increments must be finite non-negative numbers",
            3
        )
    end

    logger.write("runtime.statistics.validate_metric", "completed")
    return amount
end

function M.increment(name, amount)
    logger.write("runtime.statistics.increment", "started: " .. tostring(name))
    amount = validate_metric(name, amount)
    local metrics = get_metrics()

    if metrics == nil then
        logger.write("runtime.statistics.increment", "completed: runtime unavailable")
        return false
    end

    local current = metrics[name] or 0
    if type(current) ~= "number" or current ~= current or current < 0 or current == math.huge then
        logger.fail(
            "runtime.statistics.increment",
            "stored statistics values must be finite non-negative numbers",
            2
        )
    end

    local updated = current + amount
    if updated == math.huge then
        logger.fail(
            "runtime.statistics.increment",
            "statistics increment exceeds the numeric range",
            2
        )
    end

    metrics[name] = updated
    logger.write("runtime.statistics.increment", "completed: " .. name .. "=" .. updated)
    return true
end

function M.get_snapshot()
    logger.write("runtime.statistics.get_snapshot", "started")
    local metrics = get_metrics()
    local snapshot = {}
    local count = 0

    if metrics then
        for name, value in pairs(metrics) do
            snapshot[name] = value
            count = count + 1
        end
    end

    logger.write("runtime.statistics.get_snapshot", "completed: metrics=" .. count)
    return snapshot
end

return M
