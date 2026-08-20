-- name: \\#ffff00\\Coop\\#00ffff\\ Studio \\#ffffff\\1.0
-- description: Coop-Studio is a mod that attempts to be a Machinima similar to Saturn64. In this mod you can test animations, hide the HUD, freeze the camera, change expressions in HD, enter screenshot mode, and much more! \n\nThis way you can create RENDERS, BLOOPERS, SPRITES, THUMBNAILS and more! \n\nCreated by \\##e18650\\Krofasty\\#ffffff\\\nSpecial Thanks to \\#ff0080\\EmilyEmmi \\#ffffff\\& \\#00ffff\\Wibblus
-- version 1.1

local messages = {
    "Thanks EmilyEmmi",
    "Based on Wibblus",
    "Use Z + R to freeze the camera or write /fzcam",
    "Use L + R to enter screenshot mode or write /sshot",
    "Use Z + Y to select an expression or type /expressions",
    "Type /hud to hide and reactivate the HUD",
    "Use Z + D-PAD DOWN and type /anims to test all animations",
    "Type /commands to show the command menu again",
    "Use X in the menus to change the theme"
}

local current = 1
local timer = 0
local fade = 0
local fading_out = false
tipsEnabled = true

local sndChangeTip = audio_stream_load("sound/change-tip.ogg")

local function toggle_tips(msg)
    tipsEnabled = not tipsEnabled

    if tipsEnabled then
        djui_chat_message_create("Tips on")
    else
        djui_chat_message_create("Tips off")
    end

    return true
end

hook_chat_command("tip", "- Activate or deactivate the tips", toggle_tips)

function on_hud_render()
    if not tipsEnabled then
        return
    end

    timer = timer + 1

    if not fading_out and timer >= 150 then
        fading_out = true
        timer = 0
    end

    if fading_out then
        fade = fade - 50
        if fade <= 0 then
            fade = 0
            fading_out = false
            current = current % #messages + 1
            if sndChangeTip then
                audio_stream_stop(sndChangeTip)
                audio_stream_play(sndChangeTip, false, 1.0)
            end
        end
    else
        if fade < 255 then
            fade = math.min(fade + 50, 255)
        end
    end

    local text = messages[current]

    djui_hud_set_resolution(RESOLUTION_N64)
    djui_hud_set_font(FONT_MENU)

    local scale = 0.15
    local sw = djui_hud_get_screen_width()
    local sh = djui_hud_get_screen_height()
    local tw = djui_hud_measure_text(text) * scale
    local x = (sw - tw) * 0.5
    local y = sh - 28

    djui_hud_set_color(0, 0, 0, math.floor(fade * 0.35))
    djui_hud_print_text(text, x + 1.5, y + 1.6, scale)

    djui_hud_set_color(255, 255, 255, fade)
    djui_hud_print_text(text, x, y, scale)
end

hook_event(HOOK_ON_HUD_RENDER, on_hud_render)