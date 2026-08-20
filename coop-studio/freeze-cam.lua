local cameraFrozen = false

function set_freeze(state)
    if state then
        camera_freeze()
        cameraFrozen = true
    else
        camera_unfreeze()
        cameraFrozen = false
    end
end

function toggle_freeze()
    set_freeze(not cameraFrozen)
    return true
end

function fzcam_command(msg)
    toggle_freeze()
    return true
end

function check_input(m)
    if m.playerIndex ~= 0 then return end

    local controller = m.controller

    if (controller.buttonDown & Z_TRIG) ~= 0 and (controller.buttonPressed & R_TRIG) ~= 0 then
        toggle_freeze()
    end
end

hook_event(HOOK_BEFORE_MARIO_UPDATE, check_input)
hook_chat_command("fzcam", "- Toggle camera freeze", fzcam_command)