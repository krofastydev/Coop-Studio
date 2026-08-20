local hudEnabled = true

local function toggle_hud(msg)
    hudEnabled = not hudEnabled

    if hudEnabled then
        hud_show()
        djui_chat_message_create("HUD Visible")
    else
        hud_hide()
        djui_chat_message_create("Hidden HUD")
    end

    return true
end

hook_chat_command("hud", "- Hide and unhide the HUD", toggle_hud)