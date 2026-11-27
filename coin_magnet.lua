---@param m MarioState
function mario_update(m)
    if(not wyr_player_has_option(m.playerIndex, "wyr_coin_magnet")) then -- skip if the player doesn't have the option
        return
    end
    
    -- we run the loop for these 3 types of objects. No blue coins because there's so many types of them, lol. 
    attract_object(m, id_bhvMovingYellowCoin)
    attract_object(m, id_bhvYellowCoin)
    attract_object(m, id_bhvRedCoin)
end

---@param m MarioState
---@param behavior integer
function attract_object(m, behavior)
    local obj = obj_get_first_with_behavior_id(behavior) -- get the first object for the loop
    local mul = -1 -- this option was originally a coin magnet but come on this is so much funnier. 
    local objectCap = 100 -- limit the amount of objects the loop can attract at once. (anti-lag measure)
    while obj do
        local dist = dist_between_objects(obj, m.marioObj) -- keep track of the distance here
        if(dist < 1000) then -- todo: make 1000 a named constant instead of a magic number

            -- get the offset set up as a vec3, which lets us set the magnitude later
            local offset = {x = (obj.oPosX - m.pos.x), y = (obj.oPosY - m.pos.y), z = (obj.oPosZ - m.pos.z)}

            vec3f_set_magnitude(offset, 1) -- normalize it

            local speed = math.remap(1000, 0, 0, 25, dist) -- set the speed based on distance
            
            -- and finally move the object
            obj.oPosX = obj.oPosX - offset.x * mul * speed
            obj.oPosY = obj.oPosY - offset.y * mul * speed
            obj.oPosZ = obj.oPosZ - offset.z * mul * speed
            objectCap = objectCap - 1
        end
        if(objectCap <= 0) then
            return
        end
        obj = obj_get_next_with_same_behavior_id(obj) -- this will return nil if there's no more objects, which will end the loop
    end
end

hook_event(HOOK_MARIO_UPDATE, mario_update)