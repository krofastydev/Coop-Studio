-- Modelos
local EXP_1_MARIO = smlua_model_util_get_id("exp1_geo")
local EXP_2_MARIO = smlua_model_util_get_id("exp2_geo")
local EXP_1_LUIGI = smlua_model_util_get_id("exp1_L_geo")
local EXP_2_LUIGI = smlua_model_util_get_id("exp2_L_geo")

-- Logo
local LOGO_TEXTURE = get_texture_info("logo")

-- Estado
local menuActive = false
local closingMenu = false
local cameraFrozen = false

-- Pantalla
local screenwidth = 0
local screenheight = 0

-- Selección
local selectedOption = 1
local savedOption = 1
local movementPending = 0

-- Evita que Mario salte justo al cerrar el menú (se congela unos frames más)
local postCloseGraceFrames = 0
local POST_CLOSE_GRACE = 3

-- Repetición del stick analógico al navegar (para que no salte todo de golpe)
local stickRepeatTimer = 0
local STICK_REPEAT_DELAY = 9

-- Animaciones
local menuAnim = 0
local selectionAnim = 0
local globalAnimTimer = 0
local helpFade = 0
local logoAnim = 0
local lineAnim = 0
local themeAnim = 0
local itemAnimations = {}

-- Cámara
local CAM_DIST = 220
local CAM_HEIGHT = 125
local CAM_FOCUS = 105

local camPos = {
    x = 0,
    y = 0,
    z = 0
}

local camFocus = {
    x = 0,
    y = 0,
    z = 0
}

local camReady = false
local savedFaceAngle = 0

-- FOV suave (evita el salto instantáneo de zoom al abrir el menú)
local camFov = 0

-- Sonidos
local sndMenu = audio_stream_load("sound/menu-expression.ogg")
local sndSelection = audio_stream_load("sound/selection.ogg")
local sndSelected = audio_stream_load("sound/selected.ogg")
local sndNoChar = audio_stream_load("sound/no-charact.ogg")
local sndTheme = audio_stream_load("sound/change-theme.ogg")

-- Sincronización
gPlayerSyncTable[0].selectedEntry = nil
gPlayerSyncTable[0].modelId = nil
gPlayerSyncTable[0].eyeState = nil

-- Temas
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

-- Mario
local expressionsMario = {
    {"DEFAULT", nil, nil},
    {"ANGRY", EXP_1_MARIO, MARIO_EYES_OPEN},
    {"BORED", EXP_2_MARIO, MARIO_EYES_HALF_CLOSED},
    {"SQUINTING", EXP_1_MARIO, MARIO_EYES_DEAD},
    {"CRAZY", EXP_1_MARIO, MARIO_EYES_LOOK_DOWN},
    {"DERP", EXP_1_MARIO, MARIO_EYES_HALF_CLOSED},
    {"HAPPY", EXP_1_MARIO, MARIO_EYES_LOOK_LEFT},
    {"OOO", EXP_1_MARIO, MARIO_EYES_LOOK_RIGHT},
    {"SAD", EXP_1_MARIO, MARIO_EYES_LOOK_UP},
    {"SPY", EXP_2_MARIO, MARIO_EYES_OPEN},
    {"SURPRISE", EXP_2_MARIO, MARIO_EYES_CLOSED},
    {"THINK", EXP_1_MARIO, MARIO_EYES_CLOSED},
    {"SAD 2", EXP_2_MARIO, MARIO_EYES_LOOK_RIGHT},
    {"FIRE", EXP_2_MARIO, MARIO_EYES_LOOK_DOWN},
    {"WTF", EXP_2_MARIO, MARIO_EYES_LOOK_LEFT},
    {"COOL", EXP_2_MARIO, MARIO_EYES_LOOK_UP},
}

-- Luigi
local expressionsLuigi = {
    {"DEFAULT", nil, nil},
    {"ANGRY", EXP_1_LUIGI, MARIO_EYES_OPEN},
    {"BORED", EXP_2_LUIGI, MARIO_EYES_HALF_CLOSED},
    {"SQUINTING", EXP_1_LUIGI, MARIO_EYES_DEAD},
    {"CRAZY", EXP_1_LUIGI, MARIO_EYES_LOOK_DOWN},
    {"DERP", EXP_1_LUIGI, MARIO_EYES_HALF_CLOSED},
    {"HAPPY", EXP_1_LUIGI, MARIO_EYES_LOOK_LEFT},
    {"OOO", EXP_1_LUIGI, MARIO_EYES_LOOK_RIGHT},
    {"SAD", EXP_1_LUIGI, MARIO_EYES_LOOK_UP},
    {"SPY", EXP_2_LUIGI, MARIO_EYES_OPEN},
    {"SURPRISE", EXP_2_LUIGI, MARIO_EYES_CLOSED},
    {"THINK", EXP_1_LUIGI, MARIO_EYES_CLOSED},
    {"SAD 2", EXP_2_LUIGI, MARIO_EYES_LOOK_RIGHT},
    {"FIRE", EXP_2_LUIGI, MARIO_EYES_LOOK_DOWN},
    {"WTF", EXP_1_LUIGI, MARIO_EYES_LOOK_LEFT},
    {"COOL", EXP_2_LUIGI, MARIO_EYES_LOOK_UP},
}

-- Utilidades
local function clamp(value, minValue, maxValue)
    return math.max(minValue, math.min(maxValue, value))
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

    return 1 - math.pow(-2 * t + 2, 3) / 2
end

local function easeOutBack(t)
    local c1 = 1.70158
    local c3 = c1 + 1

    return 1
        + c3 * math.pow(t - 1, 3)
        + c1 * math.pow(t - 1, 2)
end

local function accent()
    local t = THEMES[themeIndex]

    return t[1], t[2], t[3]
end

local function accentName()
    return THEMES[themeIndex][4]
end

-- Personaje
local function getCharacterType()
    local m = gMarioStates[0]

    if m.character then
        if m.character.type == CT_LUIGI then
            return "luigi"
        end

        if m.character.type == CT_MARIO then
            return "mario"
        end
    end

    return "unknown"
end

local function getCharacterName()
    local t = getCharacterType()

    if t == "mario" then
        return "Mario"
    end

    if t == "luigi" then
        return "Luigi"
    end

    return "Unknown"
end

local function getOptions()
    local t = getCharacterType()

    if t == "mario" then
        return expressionsMario
    end

    if t == "luigi" then
        return expressionsLuigi
    end

    return nil
end

-- Cámara
local function updateCamera(m)
    local camAngle = m.faceAngle.y - 0x1500

    local targetFocusX = m.pos.x
    local targetFocusY = m.pos.y + CAM_FOCUS
    local targetFocusZ = m.pos.z

    local targetPosX =
        m.pos.x + sins(camAngle) * CAM_DIST

    local targetPosY =
        m.pos.y + CAM_HEIGHT

    local targetPosZ =
        m.pos.z + coss(camAngle) * CAM_DIST

    if not camReady then
        -- Arranca desde donde estaba la cámara real (no desde el target),
        -- así el primer frame ya entra en el lerp de abajo en vez de saltar.
        camPos.x = gLakituState.pos.x
        camPos.y = gLakituState.pos.y
        camPos.z = gLakituState.pos.z

        camFocus.x = gLakituState.focus.x
        camFocus.y = gLakituState.focus.y
        camFocus.z = gLakituState.focus.z

        camReady = true
    end

    local speed = 0.12

    camPos.x = lerp(camPos.x, targetPosX, speed)
    camPos.y = lerp(camPos.y, targetPosY, speed)
    camPos.z = lerp(camPos.z, targetPosZ, speed)

    camFocus.x = lerp(camFocus.x, targetFocusX, speed)
    camFocus.y = lerp(camFocus.y, targetFocusY, speed)
    camFocus.z = lerp(camFocus.z, targetFocusZ, speed)

    vec3f_set(
        gLakituState.pos,
        camPos.x,
        camPos.y,
        camPos.z
    )

    vec3f_set(
        gLakituState.focus,
        camFocus.x,
        camFocus.y,
        camFocus.z
    )

    -- El FOV también se suaviza en vez de saltar de golpe a 38
    camFov = lerp(camFov, 38, speed)
    set_override_fov(camFov)
end

-- Congela cámara
local function setCameraFreeze(freeze)
    if freeze then
        camera_freeze()
        cameraFrozen = true
    else
        camera_unfreeze()
        set_override_fov(0)
        camReady = false
        camFov = 0
        cameraFrozen = false
    end
end

-- Aplica expresión
local function applySelectedExpression()
    local options = getOptions()

    if not options then
        return
    end

    local exp = options[selectedOption]

    if not exp then
        return
    end

    if exp[2] == nil then
        gPlayerSyncTable[0].selectedEntry = nil
        gPlayerSyncTable[0].modelId = nil
        gPlayerSyncTable[0].eyeState = nil
    else
        gPlayerSyncTable[0].selectedEntry = selectedOption
        gPlayerSyncTable[0].modelId = exp[2]
        gPlayerSyncTable[0].eyeState = exp[3]
    end
end

-- Abre menú
local function openMenu()
    local options = getOptions()

    if not options then
        if sndNoChar then
            audio_stream_stop(sndNoChar)
            audio_stream_play(sndNoChar, false, 1.0)
        end

        djui_chat_message_create(
            "There are \\#ffc900\\no expressions available\\#ffffff\\ for this character."
        )

        return
    end

    menuActive = true
    closingMenu = false

    menuAnim = 0
    selectionAnim = 0
    globalAnimTimer = 0
    helpFade = 0
    logoAnim = 0
    lineAnim = 0
    themeAnim = 0

    for i = 1, #options do
        itemAnimations[i] = 0
    end

    if gPlayerSyncTable[0].selectedEntry then
        selectedOption = gPlayerSyncTable[0].selectedEntry
    else
        selectedOption = 1
    end

    savedOption = selectedOption

    local m = gMarioStates[0]

    savedFaceAngle = m.faceAngle.y

    setCameraFreeze(true)
    applySelectedExpression()

    if sndMenu then
        audio_stream_stop(sndMenu)
        audio_stream_play(sndMenu, false, 1.0)
    end
end

-- Cierra menú
local function closeMenu(apply)
    if closingMenu then
        return
    end

    closingMenu = true
    menuActive = false
    postCloseGraceFrames = POST_CLOSE_GRACE

    if apply then
        applySelectedExpression()
    else
        selectedOption = savedOption
        applySelectedExpression()
    end
end

-- Alternar
local function toggleMenu()
    if menuActive then
        closeMenu(true)
    else
        openMenu()
    end

    return true
end

-- Comando
hook_chat_command(
    "expressions",
    "Open expression menu",
    function(msg)
        toggleMenu()
        return true
    end
)

-- Pausa
hook_event(
    HOOK_ON_PAUSE_EXIT,
    function()
        if menuActive then
            closeMenu(true)
        end
    end
)

-- Controles
hook_event(
    HOOK_BEFORE_MARIO_UPDATE,
    function(m)
        if m.playerIndex ~= 0 then
            return
        end

        local controller = m.controller

        movementPending = 0

        -- Z + Y
        if
            (controller.buttonDown & Z_TRIG) ~= 0
            and
            (controller.buttonPressed & Y_BUTTON) ~= 0
        then
            if menuActive then
                closeMenu(false)
            else
                openMenu()
            end
        end

        if not menuActive then
            -- Sigue congelado unos frames más para que el A de "confirmar"
            -- no se cuele como un salto normal apenas cierra el menú.
            if postCloseGraceFrames > 0 then
                postCloseGraceFrames = postCloseGraceFrames - 1

                m.vel.x = 0
                m.vel.y = 0
                m.vel.z = 0
                m.forwardVel = 0

                if m.action ~= ACT_IDLE then
                    set_mario_action(m, ACT_IDLE, 0)
                end
            end

            return
        end

        -- Congela jugador
        m.vel.x = 0
        m.vel.y = 0
        m.vel.z = 0
        m.forwardVel = 0

        m.controller.stickX = 0
        m.controller.stickY = 0
        m.controller.stickMag = 0

        m.controller.rawStickX = 0
        m.controller.rawStickY = 0

        m.faceAngle.y = savedFaceAngle
        m.faceAngle.x = 0
        m.faceAngle.z = 0

        if m.action ~= ACT_IDLE then
            set_mario_action(m, ACT_IDLE, 0)
        end

        updateCamera(m)

        -- D-Pad
        if (controller.buttonPressed & U_JPAD) ~= 0 then
            movementPending = -1
        elseif (controller.buttonPressed & D_JPAD) ~= 0 then
            movementPending = 1
        end

        -- Stick (con repetición controlada, no cada frame)
        if stickRepeatTimer > 0 then
            stickRepeatTimer = stickRepeatTimer - 1
        end

        if movementPending == 0 then
            local stickY = controller.extStickY / 128

            if math.abs(stickY) > 0.6 then
                if stickRepeatTimer <= 0 then
                    movementPending = (stickY > 0) and -1 or 1
                    stickRepeatTimer = STICK_REPEAT_DELAY
                end
            else
                stickRepeatTimer = 0
            end
        end

        -- Tema
        if (controller.buttonPressed & X_BUTTON) ~= 0 then
            themeIndex = (themeIndex % #THEMES) + 1
            themeAnim = 1

            if sndTheme then
                audio_stream_stop(sndTheme)
                audio_stream_play(sndTheme, false, 1.0)
            end
        end

        -- Aceptar
        if (controller.buttonPressed & A_BUTTON) ~= 0 then
            if sndSelected then
                audio_stream_stop(sndSelected)
                audio_stream_play(sndSelected, false, 1.0)
            end

            -- Evita que este mismo A también dispare un salto al cerrar el menú
            controller.buttonPressed = controller.buttonPressed & ~A_BUTTON
            controller.buttonDown = controller.buttonDown & ~A_BUTTON

            closeMenu(true)
            return
        end

        -- Cancelar
        if (controller.buttonPressed & B_BUTTON) ~= 0 then
            closeMenu(false)
            return
        end

        -- Cambiar expresión
        if movementPending ~= 0 then
            local options = getOptions()

            selectedOption =
                selectedOption + movementPending

            if selectedOption < 1 then
                selectedOption = #options
            elseif selectedOption > #options then
                selectedOption = 1
            end

            applySelectedExpression()

            selectionAnim = 0

            if sndSelection then
                audio_stream_stop(sndSelection)
                audio_stream_play(sndSelection, false, 1.0)
            end
        end
    end
)

-- HUD
hook_event(
    HOOK_ON_HUD_RENDER,
    function()
        if not menuActive and not closingMenu then
            menuAnim = 0
            return
        end

        djui_hud_set_resolution(RESOLUTION_DJUI)

        screenwidth = djui_hud_get_screen_width()
        screenheight = djui_hud_get_screen_height()

        -- Animación
        if menuActive and not closingMenu then
            menuAnim = math.min(menuAnim + 0.075, 1)
            helpFade = math.min(helpFade + 0.055, 1)
            logoAnim = math.min(logoAnim + 0.10, 1)
        elseif closingMenu then
            menuAnim = math.max(menuAnim - 0.10, 0)
            helpFade = math.max(helpFade - 0.10, 0)
            logoAnim = math.max(logoAnim - 0.10, 0)

            if menuAnim == 0 then
                closingMenu = false
                setCameraFreeze(false)
            end
        end

        globalAnimTimer = globalAnimTimer + 1
        selectionAnim = selectionAnim + 0.10
        lineAnim = lineAnim + 0.035
        themeAnim = math.max(themeAnim - 0.035, 0)

        local fade = easeInOutCubic(menuAnim)
        local options = getOptions()

        if not options then
            return
        end

        local ar, ag, ab = accent()

        -- Panel lateral
        local panelWidth = math.min(
            math.max(screenwidth * 0.42, 430),
            570
        )

        local panelX = 0
        local panelY = 0
        local panelHeight = screenheight

        -- Entrada lateral
        local panelOffset =
            (1 - easeOutCubic(menuAnim)) * -panelWidth

        panelX = panelX + panelOffset

        -- Panel principal
        djui_hud_set_color(
            12,
            14,
            19,
            175 * fade
        )

        djui_hud_render_rect(
            panelX,
            panelY,
            panelWidth,
            panelHeight
        )

        -- Línea lateral
        djui_hud_set_color(
            ar,
            ag,
            ab,
            255 * fade
        )

        djui_hud_render_rect(
            panelWidth - 4,
            0,
            4,
            screenheight
        )

        -- Logo
        if LOGO_TEXTURE then
            local logoAnimScale =
                easeOutBack(
                    clamp(logoAnim, 0, 1)
                )

            local logoWidth = 430 * logoAnimScale
            local logoHeight = 210 * logoAnimScale

            local logoX =
                panelX +
                (panelWidth - logoWidth) / 2

            local logoY = 35 +
                (210 - logoHeight) / 2

            -- Solo logo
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
                logoWidth / LOGO_TEXTURE.width,
                logoHeight / LOGO_TEXTURE.height
            )
        end

        -- Título
        djui_hud_set_font(FONT_MENU)

        local title = "EXPRESSIONS"
        local titleScale = 1.25

        local titleWidth =
            djui_hud_measure_text(title) *
            titleScale

        local titleY = 210

        djui_hud_set_color(
            ar,
            ag,
            ab,
            255 * fade
        )

        djui_hud_print_text(
            title,
            panelX +
            (panelWidth - titleWidth) / 2,
            titleY,
            titleScale
        )

        -- Personaje
        djui_hud_set_font(FONT_NORMAL)

        local characterName =
            getCharacterName()

        local characterScale = 2

        local characterWidth =
            djui_hud_measure_text(characterName) *
            characterScale

        local characterY = titleY + 120

        djui_hud_set_color(
            235,
            235,
            240,
            255 * fade
        )

        djui_hud_print_text(
            characterName,
            panelX +
            (panelWidth - characterWidth) / 2,
            characterY,
            characterScale
        )

        -- Separador
        local separatorY = characterY + 80

        djui_hud_set_color(
            ar,
            ag,
            ab,
            180 * fade
        )

        djui_hud_render_rect(
            panelX + 35,
            separatorY,
            panelWidth - 70,
            2
        )

        -- Lista
        local listStartY = separatorY + 25
        local footerSpace = 95

        local availableHeight =
            screenheight -
            listStartY -
            footerSpace

        local itemHeight =
            math.min(
                48,
                availableHeight / #options
            )

        -- Expresiones
        for i = 1, #options do

            local selected =
                i == selectedOption

            if selected then
                itemAnimations[i] =
                    math.min(
                        (itemAnimations[i] or 0) + 0.13,
                        1
                    )
            else
                itemAnimations[i] =
                    math.max(
                        (itemAnimations[i] or 0) - 0.09,
                        0
                    )
            end

            local itemAnim =
                itemAnimations[i] or 0

            local y =
                listStartY +
                (i - 1) * itemHeight

            local entry =
                clamp(
                    (menuAnim - (i - 1) * 0.025) /
                    (1 - (i - 1) * 0.025),
                    0,
                    1
                )

            local entryEase =
                easeOutCubic(entry)

            local x =
                panelX +
                (1 - entryEase) * 35

            local textScale = 1.3

            -- Selección
            if selected then

                local pulse =
                    35 +
                    math.sin(selectionAnim * 2) * 10

                djui_hud_set_color(
                    ar,
                    ag,
                    ab,
                    pulse * fade
                )

                djui_hud_render_rect(
                    x + 25,
                    y,
                    panelWidth - 55,
                    itemHeight + 10
                )

                -- Línea
                djui_hud_set_color(
                    ar,
                    ag,
                    ab,
                    255 * fade
                )

                djui_hud_render_rect(
                    x + 25,
                    y,
                    5,
                    itemHeight + 10
                )

                -- Punto
                local dotSize =
                    5 +
                    math.sin(selectionAnim * 3)

                djui_hud_set_color(
                    255,
                    255,
                    255,
                    255 * fade
                )

                djui_hud_render_rect(
                    x + 45,
                    y +
                    itemHeight / 2 -
                    dotSize / 2,
                    dotSize,
                    dotSize
                )

                -- Nombre grande
                djui_hud_set_color(
                    255,
                    255,
                    255,
                    255 * fade
                )

                djui_hud_print_text(
                    options[i][1],
                    x + 65,
                    y + 8,
                    textScale
                )

            else

                djui_hud_set_color(
                    180,
                    185,
                    195,
                    225 * fade
                )

                djui_hud_print_text(
                    options[i][1],
                    x + 65,
                    y + 8,
                    textScale
                )
            end
        end

        -- Tema
        local themeName =
            accentName()

        local themeScale = 1.6

        local themeWidth =
            djui_hud_measure_text(themeName) *
            themeScale

        local themeY =
            screenheight - 142

        djui_hud_set_color(
            ar,
            ag,
            ab,
            255 * fade
        )

        djui_hud_print_text(
            themeName,
            panelX +
            (panelWidth - themeWidth) / 2,
            themeY,
            themeScale
        )

        -- Controles
        local footer =
            "A SELECT  |  B CANCEL  |  X THEME"

        local footerScale = 1.5

        local footerWidth =
            djui_hud_measure_text(footer) *
            footerScale

        djui_hud_set_color(
            165,
            170,
            180,
            220 * fade * helpFade
        )

        djui_hud_print_text(
            footer,
            panelX +
            (panelWidth - footerWidth) / 2,
            screenheight - 65,
            footerScale
        )

        -- Decoración
        djui_hud_set_color(
            ar,
            ag,
            ab,
            180 * fade
        )

        djui_hud_render_rect(
            panelX + 25,
            25,
            35,
            3
        )

        djui_hud_render_rect(
            panelX + 25,
            25,
            3,
            35
        )
    end
)

-- Mario
hook_event(
    HOOK_MARIO_UPDATE,
    function(m)

        if m.playerIndex ~= 0 then
            return
        end

        -- Ojos
        if gPlayerSyncTable[0].eyeState then
            m.marioBodyState.eyeState =
                gPlayerSyncTable[0].eyeState
        else
            m.marioBodyState.eyeState =
                MARIO_EYES_OPEN
        end

        if not menuActive then
            if postCloseGraceFrames > 0 then
                m.vel.x = 0
                m.vel.y = 0
                m.vel.z = 0
                m.forwardVel = 0
            end

            return
        end

        -- Congela
        m.vel.x = 0
        m.vel.y = 0
        m.vel.z = 0
        m.forwardVel = 0

        -- Dirección
        m.faceAngle.y = savedFaceAngle
        m.faceAngle.x = 0
        m.faceAngle.z = 0

        -- Cabeza
        m.marioBodyState.headAngle.x = 0
        m.marioBodyState.headAngle.y = 0
        m.marioBodyState.headAngle.z = 0

        -- Torso
        m.marioBodyState.torsoAngle.x = 0
        m.marioBodyState.torsoAngle.y = 0
        m.marioBodyState.torsoAngle.z = 0

        -- Idle
        set_mario_animation(
            m,
            MARIO_ANIM_IDLE_HEAD_CENTER
        )

        m.marioObj.header.gfx.animInfo.animFrame = 0
    end
)

-- Modelos
hook_event(
    HOOK_OBJECT_SET_MODEL,
    function(o, id)

        if id ~= 1 and id ~= 0xE3 then
            return
        end

        local playerIndex =
            network_local_index_from_global(
                o.globalPlayerIndex
            )

        if playerIndex < 0
            or playerIndex >= MAX_PLAYERS
        then
            return
        end

        if gPlayerSyncTable[playerIndex].modelId ~= nil then

            obj_set_model_extended(
                o,
                gPlayerSyncTable[playerIndex].modelId
            )
        end
    end
)