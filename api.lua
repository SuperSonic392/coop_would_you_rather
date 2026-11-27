WYR_DEBUG = true

local optionTable = { }
local optionKeyValues = { }
optionKeys = { }

local function create_chat_log(msg)
    if(WYR_DEBUG == false) then
        return
    end
    djui_chat_message_create(msg)
end

---registers a Would You Rather option. 
---@param identifier string
---@param description string
---@param positive boolean
---@param stackable boolean
---@param on_update function | nil
---@param on_remove function | nil
function wyr_register_option(identifier, description, positive, stackable, on_update, on_remove)
    local dataTable = {
        description = description,
        stackable = stackable,
        positive = positive,
        on_update = on_update,
        on_remove = on_remove
    }

    local colorCode = "\\#ff0000\\"
    if(positive) then
        colorCode = "\\#00ff00\\"
    end

    optionTable[identifier] = dataTable
    optionKeyValues[identifier] = #dataTable
    table.insert(optionKeys, identifier)
    log_to_console(colorCode.. "Registered option: " .. description)
end

---gets a random option, either positive or negative. 
---@param positive boolean
function wyr_get_random_option(positive)
    local targetIndex = math.random(1, #optionTable)
    return optionTable[targetIndex], targetIndex
end

---give an option to a player
---@param playerIndex integer
---@param optionIdentifier string
function wyr_player_give_option(playerIndex, optionIdentifier)
    if optionKeyValues[optionIdentifier] ~= nil then
        create_chat_log("Gave option: ".. optionIdentifier .. " to " .. gNetworkPlayers[playerIndex].name)
        table.insert(gMarioStateExtras[playerIndex].activeOptions, optionIdentifier)
        return
    end
    create_chat_log("option ".. optionIdentifier .. " not found. ")
end

---removes an option from a player
---@param playerIndex integer
---@param optionIdentifier string
function wyr_player_remove_option(playerIndex, optionIdentifier)
    if optionKeyValues[optionIdentifier] ~= nil then
        create_chat_log("Removed option: ".. optionIdentifier .. " from " .. gNetworkPlayers[playerIndex].name)
        table.remove(gMarioStateExtras[playerIndex].activeOptions, optionKeys[optionIdentifier])
        return
    end
    create_chat_log("option ".. optionIdentifier .. " not found. ")
end

---returns if a given player has a given option
---@param playerIndex integer
---@param optionIdentifier string
function wyr_player_has_option(playerIndex, optionIdentifier)
    if optionKeyValues[optionIdentifier] ~= nil then
        local activeOptions = gMarioStateExtras[playerIndex].activeOptions
        for i = 1, #activeOptions do
            if(activeOptions[i] == optionIdentifier) then
                return true
            end
        end
        return false
    end
    create_chat_log("option ".. optionIdentifier .. " not found. ")
    return false
end

function wyr_get_option(optionIdentifier)
    return optionTable[optionIdentifier]
end