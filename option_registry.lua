-- option ideas:
-- ✅ + have a better triple jump (nobody likes the special triple jump, but nintendo seems to think it's good, so i'm listing it as a positive)
-- ☑️ + coins are magnetic (coins float towards Mario)
-- + have no speed cap (removes the 48 units per frame speed cap in ACT_WALKING, which is very inconsequential in practice)
-- ✅ + be immune to damaging floors (lava, quicksand, wind)
-- ✅ + have Luigi's back flip (you're sent into ACT_TWIRLING at the peak of a backflip)
-- ✅ + take less damage (m.hurtCounter decrements faster, making you take less damage)
-- ✅ + get all 3 caps (activates once and then goes away. gives the player all 3 caps at the same time)
-- + remove a random negative option (calling the option's on_remove function when doing so)

-- ✅ - you are very sleepy (Mario instantly starts falling asleep in ACT_IDLE)
-- ✅ - your voice is randomly pitched (funny, inconsequential)
-- ❌ - you have no animations (idea straight up stolen from EightSidedSquare's Would You Rather Minecraft mod. Sticks Mario in an CHAR_ANIM_A_POSE)
-- - you can only pick negative options (also stolen from EightSidedSquare but come on it's too good to pass up)
-- ✅ - your health slowly drains (decrements 1 from m.health every frame, just like being underwater. good luck!)
-- - your joystick is inverted (i don't even need the description)
-- - remove a random positive option (calling the option's on_remove function when doing so)
-- ✅ - you sound like Toad (truly the worst punishment. straight up doesn't affect Toad players)

---@param m MarioState
function special_triple_jump_update(m)
    m.specialTripleJump = 1
end

---@param m MarioState
function special_triple_jump_remove(m)
    m.specialTripleJump = 0
end

wyr_register_option("wyr_spec_triple_jump", "have a better triple jump", true, false, special_triple_jump_update, special_triple_jump_remove)

wyr_register_option("wyr_coin_magnet", "coins run away", false, false, nil, nil) -- options like this have their stuff done elsewhere. 

--wyr_register_option("wyr_no_speed_cap", "have no speed cap", true, false, nil, nil) -- such as this one being done in ACT_WALKING's override function. 

wyr_register_option("wyr_damaging_floor_immunity", "be immune to damaging floors", true, false, nil, nil)

function luigi_backflip_update(m)
    if(m.action == ACT_BACKFLIP) then
        if(m.actionTimer == 0) then
            m.vel.y = 82
        end
        m.actionTimer = m.actionTimer + 1
        if(m.vel.y < 0) then
            set_mario_action(m, ACT_TWIRLING, 0)
        end
    end
end

wyr_register_option("wyr_luigi_backflip", "have Luigi's super back flip", true, false, luigi_backflip_update, nil) -- not all options need both functions. on_remove is for cleaning up any option that changes values perminently. 

function less_damage_update(m)
    if(m.hurtCounter > 0) then
        m.hurtCounter = m.hurtCounter - 1
    end
end

wyr_register_option("wyr_less_damage", "take less damage", true, true, less_damage_update, nil) -- finally one that's stackable. 

function caps_update(m)
    m.capTimer = 1800
    m.flags = m.flags | (MARIO_METAL_CAP | MARIO_WING_CAP | MARIO_VANISH_CAP)
    wyr_player_remove_option(m.playerIndex, "wyr_allcap")
end

wyr_register_option("wyr_allcap", "get all 3 caps", true, false, caps_update, nil)

wyr_register_option("wyr_voice_pitch", "your voice is randomly pitched", false, false, nil, nil)

wyr_register_option("wyr_annoying_voice", "you sound like Toad", false, false, nil, nil)

function health_drain_update(m)
    m.health = m.health - 1
end

wyr_register_option("wyr_health_drain", "your health slowly drains", false, true, health_drain_update, nil)

function sleepy_update(m)
    if(m.action == ACT_IDLE) then
        m.actionState = 3 -- makes Mario think he's been through enough animation cycles to start sleeping
    end
end

wyr_register_option("wyr_sleepy", "you are very sleepy", false, false, sleepy_update, nil)