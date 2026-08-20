-- STATE

local panelVisible = true
local panelClosing = false
local panelTimer = 0
local anim = 0
local selectionAnim = 0
local globalAnimTimer = 0
local helpFade = 0
local logoAnim = 0
local lineAnim = 0
local themeAnim = 0
local blinkTimer = 0
local lastSecond = -1
local screenW = 0
local screenH = 0
local initialized = false
local openedByCommand = false


-- THEME

local THEMES = {
    {255, 200, 70, "Golden"},
    {90, 210, 255, "Sky Blue"},
    {255, 100, 150, "Rose"},
    {130, 255, 120, "Mint Green"},
    {255, 150, 50, "Orange"},
    {200, 130, 255, "Purple"},
    {255, 80, 80, "Red"},
    {80, 255, 200, "Aqua"},
    {255, 255, 100, "Lemon"},
    {255, 180, 200, "Pink"},
    {180, 220, 255, "Ice Blue"},
    {150, 255, 150, "Lime"},
    {255, 200, 150, "Peach"},
    {200, 200, 255, "Lavender"},
    {255, 255, 255, "White"},
    {100, 255, 100, "Neon Green"},
}

local themeIndex = 1


-- LOGO

local LOGO_TEXTURE = get_texture_info("logo")


-- SOUNDS

local sndAppear =
    audio_stream_load("sound/aparition-box.ogg")

local sndDisappear =
    audio_stream_load("sound/desaparition-box.ogg")

local sndCountdown =
    audio_stream_load("sound/countdown.ogg")

local sndTheme =
    audio_stream_load("sound/change-theme.ogg")


-- COMMANDS

local commands = {
    {
        "/expressions",
        "Open the expression menu"
    },

    {
        "/fzcam",
        "Freeze or unfreeze the camera"
    },

    {
        "/hud",
        "Toggle HUD visibility"
    },

    {
        "/tip",
        "Toggle tip messages"
    },

    {
        "/commands",
        "Show this panel again"
    },

    {
        "/anims",
        "Test animations"
    },

    {
        "/sshot",
        "Enter screenshot mode"
    },
}


-- UTILITIES

local function clamp(value, minValue, maxValue)
    return math.max(
        minValue,
        math.min(maxValue, value)
    )
end


local function lerp(a, b, t)
    return a + (b - a) * t
end


local function easeOutCubic(t)
    return 1 - math.pow(1 - t, 3)
end


local function easeInOutCubic(t)
    if t < 0.5 then
        return 4 * t * t * t
    end

    return 1 -
        math.pow(-2 * t + 2, 3) / 2
end


local function easeOutBack(t)
    local c1 = 1.70158
    local c3 = c1 + 1

    return 1
        + c3 * math.pow(t - 1, 3)
        + c1 * math.pow(t - 1, 2)
end


-- ACCENT

local function accent()
    local t = THEMES[themeIndex]

    return t[1], t[2], t[3]
end


local function accentName()
    return THEMES[themeIndex][4]
end


-- OPEN PANEL

local function open_panel(fromCommand)

    panelVisible = true
    panelClosing = false

    panelTimer = 0

    anim = 0
    selectionAnim = 0
    globalAnimTimer = 0

    helpFade = 0
    logoAnim = 0
    lineAnim = 0
    themeAnim = 0

    lastSecond = -1

    openedByCommand = fromCommand == true

    if sndAppear then
        audio_stream_stop(sndAppear)

        audio_stream_play(
            sndAppear,
            false,
            1.0
        )
    end
end


-- CLOSE PANEL

local function close_panel()

    if panelClosing then
        return
    end

    panelClosing = true
    panelVisible = false

    if sndDisappear then
        audio_stream_stop(sndDisappear)

        audio_stream_play(
            sndDisappear,
            false,
            1.0
        )
    end
end


-- COMMAND

local function helpbox_command(msg)

    open_panel(true)

    return true
end


-- INPUT

local function check_input(m)

    if m.playerIndex ~= 0 then
        return
    end

    if not panelVisible and not panelClosing then
        return
    end

    local controller = m.controller

    -- CLOSE

    if (controller.buttonPressed & B_BUTTON) ~= 0 then
        close_panel()
    end

    if (controller.buttonPressed & START_BUTTON) ~= 0 then
        close_panel()
    end

    -- CHANGE THEME

    if (controller.buttonPressed & X_BUTTON) ~= 0 then

        themeIndex =
            (themeIndex % #THEMES) + 1

        themeAnim = 1

        if sndTheme then
            audio_stream_stop(sndTheme)

            audio_stream_play(
                sndTheme,
                false,
                1.0
            )
        end
    end
end


-- HUD

local function render_panel()

    -- INITIALIZE

    if not initialized then
        open_panel(false)
        initialized = true
    end


    -- NOT VISIBLE

    if not panelVisible and not panelClosing then
        anim = 0
        return
    end


    -- RESOLUTION

    djui_hud_set_resolution(RESOLUTION_DJUI)

    screenW =
        djui_hud_get_screen_width()

    screenH =
        djui_hud_get_screen_height()


    -- ANIMATION

    if panelVisible and not panelClosing then

        -- Automatic close ONLY for the initial panel.
        -- /commands stays open until B or START.

        if not openedByCommand then

            panelTimer =
                panelTimer + 1

            if panelTimer >= 15 * 30 then
                close_panel()
            end
        end


        anim =
            math.min(
                anim + 0.075,
                1
            )

        helpFade =
            math.min(
                helpFade + 0.055,
                1
            )

        logoAnim =
            math.min(
                logoAnim + 0.10,
                1
            )

    elseif panelClosing then

        anim =
            math.max(
                anim - 0.10,
                0
            )

        helpFade =
            math.max(
                helpFade - 0.10,
                0
            )

        logoAnim =
            math.max(
                logoAnim - 0.10,
                0
            )

        if anim == 0 then

            panelClosing = false
            panelVisible = false
        end
    end


    -- TIMERS

    globalAnimTimer =
        globalAnimTimer + 1

    selectionAnim =
        selectionAnim + 0.10

    lineAnim =
        lineAnim + 0.035

    themeAnim =
        math.max(
            themeAnim - 0.035,
            0
        )

    blinkTimer =
        blinkTimer + 1


    -- FADE

    local fade =
        easeInOutCubic(
            clamp(anim, 0, 1)
        )


    -- THEME

    local ar, ag, ab =
        accent()


    -- TIME

    local secondsLeft

    if openedByCommand then

        secondsLeft = 0

    else

        secondsLeft =
            math.ceil(
                (15 * 30 - panelTimer) / 30
            )

        if secondsLeft < 0 then
            secondsLeft = 0
        end
    end


    -- COUNTDOWN SOUND

    if
        not openedByCommand
        and panelVisible
        and secondsLeft ~= lastSecond
        and secondsLeft < 15
    then

        lastSecond = secondsLeft

        if sndCountdown then

            audio_stream_stop(
                sndCountdown
            )

            audio_stream_play(
                sndCountdown,
                false,
                1.0
            )
        end
    end


    -- PANEL SIZE

    local panelWidth =
        math.min(
            math.max(
                screenW * 0.72,
                850
            ),
            1050
        )

    local panelHeight =
        math.min(
            math.max(
                screenH * 0.82,
                560
            ),
            760
        )


    -- PANEL POSITION

    local panelX =
        (screenW - panelWidth) / 2

    local panelY =
        (screenH - panelHeight) / 2


    -- PANEL ANIMATION

    local panelScale =
        easeOutBack(
            clamp(anim, 0, 1)
        )

    local animatedWidth =
        panelWidth * panelScale

    local animatedHeight =
        panelHeight * panelScale

    local animatedX =
        panelX +
        (panelWidth - animatedWidth) / 2

    local animatedY =
        panelY +
        (panelHeight - animatedHeight) / 2

    panelX = animatedX
    panelY = animatedY


    -- MAIN PANEL

    djui_hud_set_color(
        12,
        14,
        19,
        180 * fade
    )

    djui_hud_render_rect(
        panelX,
        panelY,
        animatedWidth,
        animatedHeight
    )


    -- TOP LINE

    djui_hud_set_color(
        ar,
        ag,
        ab,
        255 * fade
    )

    djui_hud_render_rect(
        panelX,
        panelY,
        animatedWidth,
        5
    )


    -- BOTTOM LINE

    djui_hud_set_color(
        ar,
        ag,
        ab,
        120 * fade
    )

    djui_hud_render_rect(
        panelX,
        panelY + animatedHeight - 3,
        animatedWidth,
        3
    )


    -- LOGO

    if LOGO_TEXTURE then

        local logoAnimScale =
            easeOutBack(
                clamp(
                    logoAnim,
                    0,
                    1
                )
            )

        local logoWidth =
            430 * logoAnimScale

        local logoHeight =
            210 * logoAnimScale

        local logoX =
            panelX +
            (
                animatedWidth -
                logoWidth
            ) / 2

        local logoY =
            panelY +
            30 +
            (
                210 -
                logoHeight
            ) / 2

        djui_hud_set_color(
            255,
            255,
            255,
            255 * fade
        )

        djui_hud_render_texture(
            LOGO_TEXTURE,
            logoX,
            logoY,
            logoWidth /
                LOGO_TEXTURE.width,
            logoHeight /
                LOGO_TEXTURE.height
        )
    end


    -- TITLE

    djui_hud_set_font(
        FONT_MENU
    )

    local title =
        "COMMANDS"

    local titleScale =
        1.25

    local titleWidth =
        djui_hud_measure_text(
            title
        ) * titleScale

    local titleY =
        panelY + 205

    djui_hud_set_color(
        ar,
        ag,
        ab,
        255 * fade
    )

    djui_hud_print_text(
        title,
        panelX +
        (
            animatedWidth -
            titleWidth
        ) / 2,
        titleY,
        titleScale
    )


    -- SUBTITLE

    djui_hud_set_font(
        FONT_NORMAL
    )

    local subtitle =
        "AVAILABLE COMMANDS"

    local subtitleScale =
        1.0

    local subtitleWidth =
        djui_hud_measure_text(
            subtitle
        ) * subtitleScale

    local subtitleY =
        titleY + 75

    djui_hud_set_color(
        190,
        195,
        205,
        230 * fade
    )

    djui_hud_print_text(
        subtitle,
        panelX +
        (
            animatedWidth -
            subtitleWidth
        ) / 2,
        subtitleY,
        subtitleScale
    )


    -- SEPARATOR

    local separatorY =
        subtitleY + 48

    djui_hud_set_color(
        ar,
        ag,
        ab,
        180 * fade
    )

    djui_hud_render_rect(
        panelX + 55,
        separatorY,
        animatedWidth - 110,
        2
    )


    -- THEME POSITION

    -- Reserve space at the bottom so commands
    -- never overlap the theme/footer.

    local themeY =
        panelY +
        animatedHeight -
        126


    -- COMMAND LIST

    local listStartY =
        separatorY + 24

    local listBottomY =
        themeY - 24

    local availableHeight =
        listBottomY -
        listStartY

    local itemHeight =
        math.min(
            48,
            availableHeight / #commands
        )


    -- COMMANDS

    for i = 1, #commands do

        local y =
            listStartY +
            (i - 1) *
            itemHeight


        -- ENTRY ANIMATION

        local delay =
            (i - 1) * 0.035

        local denominator =
            1 - delay

        local entry =
            clamp(
                (
                    anim - delay
                ) / denominator,
                0,
                1
            )

        local entryEase =
            easeOutCubic(entry)


        local x =
            panelX +
            (
                1 - entryEase
            ) * 35

        -- INDICATOR

        djui_hud_set_color(
            ar,
            ag,
            ab,
            255 * fade
        )

        djui_hud_render_rect(
            x + 35,
            y + 8,
            5,
            itemHeight - 12
        )


        -- COMMAND NAME

        local commandScale =
            1.20

        djui_hud_set_color(
            255,
            255,
            255,
            255 * fade
        )

        djui_hud_print_text(
            commands[i][1],
            x + 60,
            y + 5,
            commandScale
        )


        -- DESCRIPTION

        local descriptionScale =
            1.05

        local descriptionX =
            panelX +
            animatedWidth * 0.48

        djui_hud_set_color(
            175,
            180,
            190,
            235 * fade
        )

        djui_hud_print_text(
            commands[i][2],
            descriptionX,
            y + 7,
            descriptionScale
        )
    end


    -- THEME NAME

    local themeName =
        accentName()

    local themeScale =
        1.45

    local themeWidth =
        djui_hud_measure_text(
            themeName
        ) * themeScale

    djui_hud_set_color(
        ar,
        ag,
        ab,
        255 * fade
    )

    djui_hud_print_text(
        themeName,
        panelX +
        (
            animatedWidth -
            themeWidth
        ) / 2,
        themeY,
        themeScale
    )


    -- TIME BAR

    local barWidth =
        animatedWidth - 110

    local barHeight =
        4

    local barX =
        panelX + 55

    local barY =
        panelY +
        animatedHeight -
        70


    -- BAR BACKGROUND

    djui_hud_set_color(
        255,
        255,
        255,
        25 * fade
    )

    djui_hud_render_rect(
        barX,
        barY,
        barWidth,
        barHeight
    )


    -- BAR FILL

    local barFill

    if openedByCommand then

        barFill =
            barWidth

    else

        barFill =
            barWidth *
            (
                secondsLeft / 15
            )
    end


    -- WARNING

    local warning =
        not openedByCommand
        and
        panelTimer >= 10 * 30


    local blinkRed =
        math.floor(
            blinkTimer / 8
        ) % 2 == 0


    if warning then

        if blinkRed then

            djui_hud_set_color(
                255,
                90,
                90,
                240 * fade
            )

        else

            djui_hud_set_color(
                255,
                120,
                120,
                200 * fade
            )
        end

    else

        djui_hud_set_color(
            ar,
            ag,
            ab,
            230 * fade
        )
    end


    djui_hud_render_rect(
        barX,
        barY,
        barFill,
        barHeight
    )


    -- FOOTER

    local footer

    if openedByCommand then

        footer =
            "B / START CLOSE  |  X CHANGE THEME"

    else

        footer =
            secondsLeft ..
            "s  |  B / START CLOSE  |  X CHANGE THEME"
    end


    local footerScale =
        1.15

    local footerWidth =
        djui_hud_measure_text(
            footer
        ) * footerScale

    local footerY =
        panelY +
        animatedHeight -
        47


    if warning and blinkRed then

        djui_hud_set_color(
            255,
            90,
            90,
            255 * fade
        )

    else

        djui_hud_set_color(
            165,
            170,
            180,
            220 *
            fade *
            helpFade
        )
    end


    djui_hud_print_text(
        footer,
        panelX +
        (
            animatedWidth -
            footerWidth
        ) / 2,
        footerY,
        footerScale
    )


    -- TOP LEFT DECORATION

    djui_hud_set_color(
        ar,
        ag,
        ab,
        180 * fade
    )

    djui_hud_render_rect(
        panelX + 30,
        panelY + 25,
        40,
        3
    )

    djui_hud_render_rect(
        panelX + 30,
        panelY + 25,
        3,
        40
    )


    -- TOP RIGHT DECORATION

    djui_hud_render_rect(
        panelX +
        animatedWidth -
        70,
        panelY + 25,
        40,
        3
    )

    djui_hud_render_rect(
        panelX +
        animatedWidth -
        33,
        panelY + 25,
        3,
        40
    )
end


-- HOOKS

hook_event(
    HOOK_BEFORE_MARIO_UPDATE,
    check_input
)

hook_event(
    HOOK_ON_HUD_RENDER,
    render_panel
)


hook_chat_command(
    "commands",
    "Show commands panel again",
    helpbox_command
)