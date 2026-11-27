-- name: Coop Would You Rather
-- description: pain

local wyrMenuOpen = false

-- setup stolen from Arena
gMarioStateExtras = {}
for i = 0, (MAX_PLAYERS - 1) do
    --local np = gNetworkPlayers[i]

    gMarioStateExtras[i] = {}
    local e = gMarioStateExtras[i]
    e.activeOptions = { }

    local s = gPlayerSyncTable[i]
end

---@param m MarioState
local function before_mario_update(m)
    if(m.playerIndex == 0) then
        if(m.controller.buttonPressed & L_TRIG) ~= 0 then
            wyrMenuOpen = not wyrMenuOpen
        end
    end

    if(wyrMenuOpen) then -- testing the wyr menu
        if(m.controller.buttonPressed & R_TRIG) ~= 0 then
            djui_open_pause_menu()
        end
        disable_all_inputs(m)
        if(m.action == ACT_IDLE) then
            m.actionTimer = 0
        end
    end
    
    local activeOptions = gMarioStateExtras[m.playerIndex].activeOptions
    for i = 1, #activeOptions do
        local option = wyr_get_option(activeOptions[i])
        if(option ~= nil) then
            if(option.on_update ~= nil) then
                option.on_update(m)
            end
        end
    end
end

---@param m MarioState
---@param characterSound integer
---@return integer | nil
function on_character_sound(m, characterSound)
    local character = m.character.type
    if(wyr_player_has_option(m.playerIndex, "wyr_annoying_voice")) then
        character = CT_TOAD
    end
    if(wyr_player_has_option(m.playerIndex, "wyr_voice_pitch")) then
        play_sound_with_freq_scale(gCharacters[character].sounds[characterSound + 1], m.marioObj.header.gfx.cameraToObject, random_float() + 0.5)
        return 0
    else
        return gCharacters[character].sounds[characterSound + 1]
    end
end

hook_event(HOOK_CHARACTER_SOUND, on_character_sound)

function allow_hazard_surface(m, hazardType)
    if(wyr_player_has_option(m.playerIndex, "wyr_damaging_floor_immunity")) then
        return false
    else
        return true
    end
end

hook_event(HOOK_ALLOW_HAZARD_SURFACE, allow_hazard_surface)

function disable_all_inputs(m)
    m.controller.stickMag = 0
    m.controller.stickX = 0
    m.controller.stickY = 0
    m.controller.buttonDown = 0
    m.controller.buttonPressed = 0
    m.controller.buttonReleased = 0
end

hook_event(HOOK_BEFORE_MARIO_UPDATE, before_mario_update)

function cmd_give_option(msg)
    if(msg == "") then
        for i = 1, #optionKeys do
            djui_chat_message_create(optionKeys[i])
        end
        return true
    end
    wyr_player_give_option(0, msg)
    return true
end

hook_chat_command("op_give", "- give the player a wyr option", cmd_give_option)