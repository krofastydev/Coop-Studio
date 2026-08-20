local sndNextAnim = audio_stream_load("sound/next-animation.ogg")
local sndStopAnim = audio_stream_load("sound/stop-anim.ogg")
local sndChangeHand = audio_stream_load("sound/change-hand.ogg")
local sndTheme = audio_stream_load("sound/change-theme.ogg")

local init = false

local uiPhase = 0
local uiTimer = 0
local uiAnimTimer = 0
local themeAnimTimer = 0

local UI_IN_TIME = 22
local UI_OUT_TIME = 18
local CHANGE_TIME = 14

local tipsWasOn = false

local themeIndex = 1

local THEMES = {
    {
        name = "GOLDEN",
        panel = {45, 32, 8, 225},
        accent = {255, 190, 35, 255},
        title = {255, 220, 90, 255},
        text = {255, 240, 175, 235}
    },
    {
        name = "EMERALD",
        panel = {10, 35, 15, 225},
        accent = {30, 200, 80, 255},
        title = {90, 255, 130, 255},
        text = {180, 255, 195, 235}
    },
    {
        name = "OCEAN",
        panel = {8, 28, 45, 225},
        accent = {35, 150, 255, 255},
        title = {100, 200, 255, 255},
        text = {180, 225, 255, 235}
    },
    {
        name = "RUBY",
        panel = {45, 10, 15, 225},
        accent = {235, 45, 70, 255},
        title = {255, 100, 120, 255},
        text = {255, 190, 195, 235}
    },
    {
        name = "AMETHYST",
        panel = {28, 10, 45, 225},
        accent = {170, 70, 255, 255},
        title = {215, 140, 255, 255},
        text = {235, 205, 255, 235}
    },
    {
        name = "CYAN",
        panel = {5, 35, 40, 225},
        accent = {30, 220, 220, 255},
        title = {100, 255, 255, 255},
        text = {185, 255, 255, 235}
    },
    {
        name = "SUNSET",
        panel = {50, 20, 8, 225},
        accent = {255, 105, 35, 255},
        title = {255, 175, 80, 255},
        text = {255, 220, 170, 235}
    },
    {
        name = "ROSE",
        panel = {45, 10, 30, 225},
        accent = {255, 70, 150, 255},
        title = {255, 130, 190, 255},
        text = {255, 200, 225, 235}
    },
    {
        name = "MIDNIGHT",
        panel = {12, 15, 28, 230},
        accent = {75, 95, 190, 255},
        title = {150, 170, 255, 255},
        text = {210, 215, 255, 235}
    },
    {
        name = "ARCTIC",
        panel = {15, 35, 50, 225},
        accent = {100, 210, 255, 255},
        title = {180, 235, 255, 255},
        text = {220, 245, 255, 235}
    },
    {
        name = "FOREST",
        panel = {12, 30, 20, 225},
        accent = {80, 160, 70, 255},
        title = {150, 230, 120, 255},
        text = {205, 245, 180, 235}
    },
    {
        name = "LAVA",
        panel = {50, 15, 5, 225},
        accent = {255, 70, 15, 255},
        title = {255, 140, 45, 255},
        text = {255, 205, 130, 235}
    },
    {
        name = "VIOLET",
        panel = {30, 12, 45, 225},
        accent = {125, 65, 210, 255},
        title = {185, 135, 255, 255},
        text = {225, 205, 255, 235}
    },
    {
        name = "MONO",
        panel = {25, 25, 25, 225},
        accent = {170, 170, 170, 255},
        title = {240, 240, 240, 255},
        text = {205, 205, 205, 235}
    },
    {
        name = "NEON",
        panel = {15, 5, 30, 230},
        accent = {255, 40, 220, 255},
        title = {255, 100, 240, 255},
        text = {235, 200, 255, 235}
    },
    {
        name = "GALAXY",
        panel = {18, 10, 40, 230},
        accent = {80, 100, 255, 230},
        title = {180, 150, 255, 255},
        text = {220, 210, 255, 235}
    }
}

local ANIM_NAMES = {
    [0x00]="ANIM_SLOW_LEDGE_GRAB",
    [0x01]="ANIM_FALL_OVER_BACKWARDS",
    [0x02]="ANIM_BACKWARD_AIR_KB",
    [0x03]="ANIM_DYING_ON_BACK",
    [0x04]="ANIM_BACKFLIP",
    [0x05]="ANIM_CLIMB_UP_POLE",
    [0x06]="ANIM_GRAB_POLE_SHORT",
    [0x07]="ANIM_GRAB_POLE_SWING_PART1",
    [0x08]="ANIM_GRAB_POLE_SWING_PART2",
    [0x09]="ANIM_HANDSTAND_IDLE",
    [0x0A]="ANIM_HANDSTAND_JUMP",
    [0x0B]="ANIM_START_HANDSTAND",
    [0x0C]="ANIM_RETURN_FROM_HANDSTAND",
    [0x0D]="ANIM_IDLE_ON_POLE",
    [0x0E]="ANIM_A_POSE",
    [0x0F]="ANIM_SKID_ON_GROUND",
    [0x10]="ANIM_STOP_SKID",
    [0x11]="ANIM_CROUCH_FROM_FAST_LONGJUMP",
    [0x12]="ANIM_CROUCH_FROM_SLOW_LONGJUMP",
    [0x13]="ANIM_FAST_LONGJUMP",
    [0x14]="ANIM_SLOW_LONGJUMP",
    [0x15]="ANIM_AIRBORNE_ON_STOMACH",
    [0x16]="ANIM_WALK_WITH_LIGHT_OBJ",
    [0x17]="ANIM_RUN_WITH_LIGHT_OBJ",
    [0x18]="ANIM_SLOW_WALK_WITH_LIGHT_OBJ",
    [0x19]="ANIM_SHIVERING_WARMING_HAND",
    [0x1A]="ANIM_SHIVERING_RETURN_TO_IDLE",
    [0x1B]="ANIM_SHIVERING",
    [0x1C]="ANIM_CLIMB_DOWN_LEDGE",
    [0x1D]="ANIM_CREDITS_WAVING",
    [0x1E]="ANIM_CREDITS_LOOK_UP",
    [0x1F]="ANIM_CREDITS_RETURN_FROM_LOOK_UP",
    [0x20]="ANIM_CREDITS_RAISE_HAND",
    [0x21]="ANIM_CREDITS_LOWER_HAND",
    [0x22]="ANIM_CREDITS_TAKE_OFF_CAP",
    [0x23]="ANIM_CREDITS_START_WALK_LOOK_UP",
    [0x24]="ANIM_CREDITS_LOOK_BACK_THEN_RUN",
    [0x25]="ANIM_FINAL_BOWSER_RAISE_HAND_SPIN",
    [0x26]="ANIM_FINAL_BOWSER_WING_CAP_TAKE_OFF",
    [0x27]="ANIM_CREDITS_PEACE_SIGN",
    [0x28]="ANIM_STAND_UP_FROM_LAVA_BOOST",
    [0x29]="ANIM_FIRE_LAVA_BURN",
    [0x2A]="ANIM_WING_CAP_FLY",
    [0x2B]="ANIM_HANG_ON_OWL",
    [0x2C]="ANIM_LAND_ON_STOMACH",
    [0x2D]="ANIM_AIR_FORWARD_KB",
    [0x2E]="ANIM_DYING_ON_STOMACH",
    [0x2F]="ANIM_SUFFOCATING",
    [0x30]="ANIM_COUGHING",
    [0x31]="ANIM_THROW_CATCH_KEY",
    [0x32]="ANIM_DYING_FALL_OVER",
    [0x33]="ANIM_IDLE_ON_LEDGE",
    [0x34]="ANIM_FAST_LEDGE_GRAB",
    [0x35]="ANIM_HANG_ON_CEILING",
    [0x36]="ANIM_PUT_CAP_ON",
    [0x37]="ANIM_TAKE_CAP_OFF_THEN_ON",
    [0x38]="ANIM_QUICKLY_PUT_CAP_ON",
    [0x39]="ANIM_HEAD_STUCK_IN_GROUND",
    [0x3A]="ANIM_GROUND_POUND_LANDING",
    [0x3B]="ANIM_TRIPLE_JUMP_GROUND_POUND",
    [0x3C]="ANIM_START_GROUND_POUND",
    [0x3D]="ANIM_GROUND_POUND",
    [0x3E]="ANIM_BOTTOM_STUCK_IN_GROUND",
    [0x3F]="ANIM_IDLE_WITH_LIGHT_OBJ",
    [0x40]="ANIM_JUMP_LAND_WITH_LIGHT_OBJ",
    [0x41]="ANIM_JUMP_WITH_LIGHT_OBJ",
    [0x42]="ANIM_FALL_LAND_WITH_LIGHT_OBJ",
    [0x43]="ANIM_FALL_WITH_LIGHT_OBJ",
    [0x44]="ANIM_FALL_FROM_SLIDING_WITH_LIGHT_OBJ",
    [0x45]="ANIM_SLIDING_ON_BOTTOM_WITH_LIGHT_OBJ",
    [0x46]="ANIM_STAND_UP_FROM_SLIDING_WITH_LIGHT_OBJ",
    [0x47]="ANIM_RIDING_SHELL",
    [0x48]="ANIM_WALKING",
    [0x49]="ANIM_FORWARD_FLIP",
    [0x4A]="ANIM_JUMP_RIDING_SHELL",
    [0x4B]="ANIM_LAND_FROM_DOUBLE_JUMP",
    [0x4C]="ANIM_DOUBLE_JUMP_FALL",
    [0x4D]="ANIM_SINGLE_JUMP",
    [0x4E]="ANIM_LAND_FROM_SINGLE_JUMP",
    [0x4F]="ANIM_AIR_KICK",
    [0x50]="ANIM_DOUBLE_JUMP_RISE",
    [0x51]="ANIM_START_FORWARD_SPINNING",
    [0x52]="ANIM_THROW_LIGHT_OBJECT",
    [0x53]="ANIM_FALL_FROM_SLIDE_KICK",
    [0x54]="ANIM_BEND_KNESS_RIDING_SHELL",
    [0x55]="ANIM_LEGS_STUCK_IN_GROUND",
    [0x56]="ANIM_GENERAL_FALL",
    [0x57]="ANIM_GENERAL_LAND",
    [0x58]="ANIM_BEING_GRABBED",
    [0x59]="ANIM_GRAB_HEAVY_OBJECT",
    [0x5A]="ANIM_SLOW_LAND_FROM_DIVE",
    [0x5B]="ANIM_FLY_FROM_CANNON",
    [0x5C]="ANIM_MOVE_ON_WIRE_NET_RIGHT",
    [0x5D]="ANIM_MOVE_ON_WIRE_NET_LEFT",
    [0x5E]="ANIM_MISSING_CAP",
    [0x5F]="ANIM_PULL_DOOR_WALK_IN",
    [0x60]="ANIM_PUSH_DOOR_WALK_IN",
    [0x61]="ANIM_UNLOCK_DOOR",
    [0x62]="ANIM_START_REACH_POCKET",
    [0x63]="ANIM_REACH_POCKET",
    [0x64]="ANIM_STOP_REACH_POCKET",
    [0x65]="ANIM_GROUND_THROW",
    [0x66]="ANIM_GROUND_KICK",
    [0x67]="ANIM_FIRST_PUNCH",
    [0x68]="ANIM_SECOND_PUNCH",
    [0x69]="ANIM_FIRST_PUNCH_FAST",
    [0x6A]="ANIM_SECOND_PUNCH_FAST",
    [0x6B]="ANIM_PICK_UP_LIGHT_OBJ",
    [0x6C]="ANIM_PUSHING",
    [0x6D]="ANIM_START_RIDING_SHELL",
    [0x6E]="ANIM_PLACE_LIGHT_OBJ",
    [0x6F]="ANIM_FORWARD_SPINNING",
    [0x70]="ANIM_BACKWARD_SPINNING",
    [0x71]="ANIM_BREAKDANCE",
    [0x72]="ANIM_RUNNING",
    [0x73]="ANIM_RUNNING_UNUSED",
    [0x74]="ANIM_SOFT_BACK_KB",
    [0x75]="ANIM_SOFT_FRONT_KB",
    [0x76]="ANIM_DYING_IN_QUICKSAND",
    [0x77]="ANIM_IDLE_IN_QUICKSAND",
    [0x78]="ANIM_MOVE_IN_QUICKSAND",
    [0x79]="ANIM_ELECTROCUTION",
    [0x7A]="ANIM_SHOCKED",
    [0x7B]="ANIM_BACKWARD_KB",
    [0x7C]="ANIM_FORWARD_KB",
    [0x7D]="ANIM_IDLE_HEAVY_OBJ",
    [0x7E]="ANIM_STAND_AGAINST_WALL",
    [0x7F]="ANIM_SIDESTEP_LEFT",
    [0x80]="ANIM_SIDESTEP_RIGHT",
    [0x81]="ANIM_START_SLEEP_IDLE",
    [0x82]="ANIM_START_SLEEP_SCRATCH",
    [0x83]="ANIM_START_SLEEP_YAWN",
    [0x84]="ANIM_START_SLEEP_SITTING",
    [0x85]="ANIM_SLEEP_IDLE",
    [0x86]="ANIM_SLEEP_START_LYING",
    [0x87]="ANIM_SLEEP_LYING",
    [0x88]="ANIM_DIVE",
    [0x89]="ANIM_SLIDE_DIVE",
    [0x8A]="ANIM_GROUND_BONK",
    [0x8B]="ANIM_STOP_SLIDE_LIGHT_OBJ",
    [0x8C]="ANIM_SLIDE_KICK",
    [0x8D]="ANIM_CROUCH_FROM_SLIDE_KICK",
    [0x8E]="ANIM_SLIDE_MOTIONLESS",
    [0x8F]="ANIM_STOP_SLIDE",
    [0x90]="ANIM_FALL_FROM_SLIDE",
    [0x91]="ANIM_SLIDE",
    [0x92]="ANIM_TIPTOE",
    [0x93]="ANIM_TWIRL_LAND",
    [0x94]="ANIM_TWIRL",
    [0x95]="ANIM_START_TWIRL",
    [0x96]="ANIM_STOP_CROUCHING",
    [0x97]="ANIM_START_CROUCHING",
    [0x98]="ANIM_CROUCHING",
    [0x99]="ANIM_CRAWLING",
    [0x9A]="ANIM_STOP_CRAWLING",
    [0x9B]="ANIM_START_CRAWLING",
    [0x9C]="ANIM_SUMMON_STAR",
    [0x9D]="ANIM_RETURN_STAR_APPROACH_DOOR",
    [0x9E]="ANIM_BACKWARDS_WATER_KB",
    [0x9F]="ANIM_SWIM_WITH_OBJ_PART1",
    [0xA0]="ANIM_SWIM_WITH_OBJ_PART2",
    [0xA1]="ANIM_FLUTTERKICK_WITH_OBJ",
    [0xA2]="ANIM_WATER_ACTION_END_WITH_OBJ",
    [0xA3]="ANIM_STOP_GRAB_OBJ_WATER",
    [0xA4]="ANIM_WATER_IDLE_WITH_OBJ",
    [0xA5]="ANIM_DROWNING_PART1",
    [0xA6]="ANIM_DROWNING_PART2",
    [0xA7]="ANIM_WATER_DYING",
    [0xA8]="ANIM_WATER_FORWARD_KB",
    [0xA9]="ANIM_FALL_FROM_WATER",
    [0xAA]="ANIM_SWIM_PART1",
    [0xAB]="ANIM_SWIM_PART2",
    [0xAC]="ANIM_FLUTTERKICK",
    [0xAD]="ANIM_WATER_ACTION_END",
    [0xAE]="ANIM_WATER_PICK_UP_OBJ",
    [0xAF]="ANIM_WATER_GRAB_OBJ_PART2",
    [0xB0]="ANIM_WATER_GRAB_OBJ_PART1",
    [0xB1]="ANIM_WATER_THROW_OBJ",
    [0xB2]="ANIM_WATER_IDLE",
    [0xB3]="ANIM_WATER_STAR_DANCE",
    [0xB4]="ANIM_RETURN_FROM_WATER_STAR_DANCE",
    [0xB5]="ANIM_GRAB_BOWSER",
    [0xB6]="ANIM_SWINGING_BOWSER",
    [0xB7]="ANIM_RELEASE_BOWSER",
    [0xB8]="ANIM_HOLDING_BOWSER",
    [0xB9]="ANIM_HEAVY_THROW",
    [0xBA]="ANIM_WALK_PANTING",
    [0xBB]="ANIM_WALK_WITH_HEAVY_OBJ",
    [0xBC]="ANIM_TURNING_PART1",
    [0xBD]="ANIM_TURNING_PART2",
    [0xBE]="ANIM_SLIDEFLIP_LAND",
    [0xBF]="ANIM_SLIDEFLIP",
    [0xC0]="ANIM_TRIPLE_JUMP_LAND",
    [0xC1]="ANIM_TRIPLE_JUMP",
    [0xC2]="ANIM_FIRST_PERSON",
    [0xC3]="ANIM_IDLE_HEAD_LEFT",
    [0xC4]="ANIM_IDLE_HEAD_RIGHT",
    [0xC5]="ANIM_IDLE_HEAD_CENTER",
    [0xC6]="ANIM_HANDSTAND_LEFT",
    [0xC7]="ANIM_HANDSTAND_RIGHT",
    [0xC8]="ANIM_WAKE_FROM_SLEEP",
    [0xC9]="ANIM_WAKE_FROM_LYING",
    [0xCA]="ANIM_START_TIPTOE",
    [0xCB]="ANIM_SLIDEJUMP",
    [0xCC]="ANIM_START_WALLKICK",
    [0xCD]="ANIM_STAR_DANCE",
    [0xCE]="ANIM_RETURN_FROM_STAR_DANCE",
    [0xCF]="ANIM_FORWARD_SPINNING_FLIP",
    [0xD0]="ANIM_TRIPLE_JUMP_FLY"
}

local HAND_NAMES = {
    [MARIO_HAND_FISTS] = "FISTS",
    [MARIO_HAND_OPEN] = "OPEN",
    [MARIO_HAND_PEACE_SIGN] = "PEACE",
    [MARIO_HAND_HOLDING_CAP] = "CAP",
    [MARIO_HAND_HOLDING_WING_CAP] = "WING CAP",
    [MARIO_HAND_RIGHT_OPEN] = "RIGHT OPEN"
}

local EYE_NAMES = {
    [MARIO_EYES_OPEN] = "OPEN",
    [MARIO_EYES_HALF_CLOSED] = "HALF",
    [MARIO_EYES_CLOSED] = "CLOSED",
    [MARIO_EYES_LOOK_LEFT] = "LOOK LEFT",
    [MARIO_EYES_LOOK_RIGHT] = "LOOK RIGHT",
    [MARIO_EYES_LOOK_UP] = "LOOK UP",
    [MARIO_EYES_LOOK_DOWN] = "LOOK DOWN",
    [MARIO_EYES_DEAD] = "DEAD"
}

local function wrap(n, add, mx, mn)
    n = n + add

    if n > mx then
        return mn + (n - mx - 1)
    end

    if n < mn then
        return mx + (n - mn + 1)
    end

    return n
end

local HEX = "0123456789ABCDEF"

local function to_hex(num)
    if num == 0 then
        return "0"
    end

    local r = ""

    while num > 0 do
        local n = num % 16

        r = string.sub(
            HEX,
            n + 1,
            n + 1
        ) .. r

        num = math.floor(num / 16)
    end

    return r
end

local function play_snd(snd)
    if snd then
        audio_stream_stop(snd)
        audio_stream_play(
            snd,
            false,
            1.0
        )
    end
end

local function clamp(v, a, b)
    if v < a then
        return a
    end

    if v > b then
        return b
    end

    return v
end

local function ease_out_cubic(t)
    t = clamp(t, 0, 1)
    return 1 - (1 - t) * (1 - t) * (1 - t)
end

local function ease_out_back(t)
    t = clamp(t, 0, 1)

    local c1 = 1.70158
    local c3 = c1 + 1

    return 1 +
        c3 * (t - 1) ^ 3 +
        c1 * (t - 1) ^ 2
end

local function ease_in_cubic(t)
    t = clamp(t, 0, 1)
    return t * t * t
end

local VEC3F_ZERO = {
    x = 0,
    y = 0,
    z = 0
}

ACT_ANIM_TEST = allocate_mario_action(
    ACT_GROUP_CUTSCENE |
    ACT_FLAG_STATIONARY |
    ACT_FLAG_INTANGIBLE
)

local function enter_anim_test(id)
    local s = gPlayerSyncTable[0]

    local animId = tonumber(id)

    if animId == nil then
        animId = 0x0E
    end

    animId = clamp(
        math.floor(animId),
        0,
        CHAR_ANIM_MAX - 1
    )

    s.testAnim = animId
    s.testAnimFrame = -1
    s.testAnimHeight = 0
    s.testAnimHand = MARIO_HAND_FISTS
    s.testAnimEye = MARIO_EYES_OPEN

    set_mario_action(
        gMarioStates[0],
        ACT_ANIM_TEST,
        0
    )

    uiPhase = 1
    uiTimer = 0
    uiAnimTimer = 0
    themeAnimTimer = 0

    play_sound(
        SOUND_MENU_MESSAGE_APPEAR,
        VEC3F_ZERO
    )

    tipsWasOn = tipsEnabled == true
    tipsEnabled = false

    return true
end

local function exit_anim_test(m)
    if uiPhase == 2 then
        return
    end

    uiPhase = 2
    uiTimer = 0

    play_snd(sndStopAnim)
end

hook_event(
    HOOK_ON_SYNC_VALID,
    function()
        if init then
            return
        end

        local s = gPlayerSyncTable[0]

        s.testAnim = s.testAnim or 0x0E
        s.testAnimFrame = s.testAnimFrame or -1
        s.testAnimHeight = s.testAnimHeight or 0
        s.testAnimHand = s.testAnimHand or MARIO_HAND_FISTS
        s.testAnimEye = s.testAnimEye or MARIO_EYES_OPEN

        init = true
    end
)

hook_event(
    HOOK_BEFORE_MARIO_UPDATE,
    function(m)
        if m.playerIndex ~= 0 then
            return
        end

        if m.action ~= ACT_ANIM_TEST then
            if m.controller.buttonDown &
                (D_JPAD | Z_TRIG) ==
                (D_JPAD | Z_TRIG) then

                enter_anim_test()
            end

            return
        end

        if uiPhase == 1 then
            uiTimer = uiTimer + 1

            if uiTimer >= UI_IN_TIME then
                uiTimer = UI_IN_TIME
                uiPhase = 0
            end
        end

        if uiPhase == 2 then
            uiTimer = uiTimer + 1

            if uiTimer >= UI_OUT_TIME then
                uiTimer = UI_OUT_TIME

                set_mario_action(
                    m,
                    ACT_IDLE,
                    0
                )

                if tipsWasOn then
                    tipsEnabled = true
                end

                return
            end
        end

        local bp = m.controller.buttonPressed

        local ai =
            m.marioObj.header.gfx.animInfo

        local s =
            gPlayerSyncTable[0]

        if bp & START_BUTTON ~= 0 then
            m.controller.buttonPressed = 0
            exit_anim_test(m)
            return
        end

        if bp & B_BUTTON ~= 0 then
            s.testAnimFrame =
                s.testAnimFrame < 0
                and ai.animFrame
                or -1

            play_snd(sndStopAnim)
            uiAnimTimer = CHANGE_TIME
        end

        if bp & Z_TRIG ~= 0 then
            s.testAnimHeight =
                wrap(
                    s.testAnimHeight,
                    50,
                    149,
                    0
                )

            uiAnimTimer = CHANGE_TIME
        end

        if bp & (L_TRIG | Y_BUTTON) ~= 0 then
            s.testAnimHand =
                wrap(
                    s.testAnimHand,
                    1,
                    MARIO_HAND_RIGHT_OPEN,
                    MARIO_HAND_FISTS
                )

            play_snd(sndChangeHand)
            uiAnimTimer = CHANGE_TIME
        end

        if bp & (R_TRIG | X_BUTTON) ~= 0 then
            s.testAnimEye =
                wrap(
                    s.testAnimEye,
                    1,
                    MARIO_EYES_DEAD,
                    MARIO_EYES_OPEN
                )

            play_snd(sndChangeHand)
            uiAnimTimer = CHANGE_TIME
        end

        if bp &
            (U_JPAD |
             D_JPAD |
             R_JPAD |
             L_JPAD) ~= 0 then

            local f = s.testAnimFrame

            if bp & U_JPAD ~= 0 then
                themeIndex =
                    wrap(
                        themeIndex,
                        1,
                        #THEMES,
                        1
                    )

                play_snd(sndTheme)
                themeAnimTimer = CHANGE_TIME

            elseif bp & D_JPAD ~= 0 then
                themeIndex =
                    wrap(
                        themeIndex,
                        -1,
                        #THEMES,
                        1
                    )

                play_snd(sndTheme)
                themeAnimTimer = CHANGE_TIME

            elseif f >= 0 then
                if bp & R_JPAD ~= 0 then
                    f =
                        wrap(
                            f,
                            1,
                            ai.curAnim.loopEnd - 1,
                            0
                        )

                elseif bp & L_JPAD ~= 0 then
                    f =
                        wrap(
                            f,
                            -1,
                            ai.curAnim.loopEnd - 1,
                            0
                        )
                end

            else
                if bp & R_JPAD ~= 0 then
                    s.testAnim =
                        wrap(
                            s.testAnim,
                            1,
                            CHAR_ANIM_MAX - 1,
                            0
                        )

                elseif bp & L_JPAD ~= 0 then
                    s.testAnim =
                        wrap(
                            s.testAnim,
                            -1,
                            CHAR_ANIM_MAX - 1,
                            0
                        )
                end

                f = min(f, 0)

                play_snd(sndNextAnim)
                uiAnimTimer = CHANGE_TIME
            end

            s.testAnimFrame = f
        end

        m.controller.buttonPressed =
            bp & A_BUTTON
    end
)

hook_mario_action(
    ACT_ANIM_TEST,
    function(m)
        local s =
            gPlayerSyncTable[m.playerIndex]

        mario_set_forward_vel(m, 0)

        if m.controller.stickMag > 0.5 then
            m.faceAngle.y = m.intendedYaw
        end

        if m.controller.buttonPressed &
            A_BUTTON ~= 0 then

            set_anim_to_frame(
                m,
                m.marioObj.header.gfx.animInfo.curAnim.startFrame
            )

            s.testAnimFrame =
                min(
                    s.testAnimFrame,
                    0
                )
        end

        m.marioObj.header.gfx.angle.y =
            m.faceAngle.y

        m.marioObj.header.gfx.angle.x = 0
        m.marioObj.header.gfx.angle.z = 0

        m.marioObj.header.gfx.pos.y =
            m.pos.y + s.testAnimHeight

        m.marioBodyState.eyeState =
            s.testAnimEye

        m.marioBodyState.handState =
            s.testAnimHand

        set_character_animation(
            m,
            s.testAnim
        )

        if s.testAnimFrame >= 0 then
            set_anim_to_frame(
                m,
                s.testAnimFrame
            )
        end
    end
)

hook_event(
    HOOK_ON_HUD_RENDER,
    function()
        local m = gMarioStates[0]

        if m.action ~= ACT_ANIM_TEST then
            return
        end

        local s =
            gPlayerSyncTable[0]

        local ai =
            m.marioObj.header.gfx.animInfo

        local sw =
            djui_hud_get_screen_width()

        local sh =
            djui_hud_get_screen_height()

        local PAD = 14

        djui_hud_set_resolution(
            RESOLUTION_DJUI
        )

        local progress = 1
        local offsetX = 0
        local alpha = 255

        if uiPhase == 1 then
            local t =
                uiTimer / UI_IN_TIME

            local e =
                ease_out_back(t)

            offsetX =
                -180 * (1 - e)

            alpha =
                math.floor(
                    255 * ease_out_cubic(t)
                )

        elseif uiPhase == 2 then
            local t =
                uiTimer / UI_OUT_TIME

            local e =
                ease_in_cubic(t)

            offsetX =
                180 * e

            alpha =
                math.floor(
                    255 * (1 - e)
                )
        end

        if uiAnimTimer > 0 then
            uiAnimTimer =
                uiAnimTimer - 1
        end

        local changePulse = 0

        if uiAnimTimer > 0 then
            local t =
                uiAnimTimer / CHANGE_TIME

            changePulse =
                math.sin(t * math.pi)
        end

        if themeAnimTimer > 0 then
            themeAnimTimer =
                themeAnimTimer - 1
        end

        local themePulse = 0

        if themeAnimTimer > 0 then
            local t =
                themeAnimTimer / CHANGE_TIME

            themePulse =
                math.sin(t * math.pi)
        end

        local theme =
            THEMES[themeIndex]

        local panelBg =
            theme.panel

        local accentBar =
            theme.accent

        local titleCol =
            theme.title

        local textCol =
            theme.text

        local animName =
            ANIM_NAMES[s.testAnim]
            or "UNKNOWN ANIMATION"

        local isPaused =
            s.testAnimFrame >= 0

        local function setPanel(x, y, w, h)
            local a =
                math.floor(
                    panelBg[4] *
                    (alpha / 255)
                )

            djui_hud_set_color(
                panelBg[1],
                panelBg[2],
                panelBg[3],
                a
            )

            djui_hud_render_rect(
                x + offsetX,
                y,
                w,
                h
            )

            local accentAlpha =
                math.floor(
                    accentBar[4] *
                    (alpha / 255)
                )

            djui_hud_set_color(
                accentBar[1],
                accentBar[2],
                accentBar[3],
                accentAlpha
            )

            djui_hud_render_rect(
                x + offsetX,
                y,
                w,
                4
            )

            if changePulse > 0 then
                djui_hud_set_color(
                    255,
                    255,
                    255,
                    math.floor(
                        80 * changePulse
                    )
                )

                djui_hud_render_rect(
                    x + offsetX,
                    y,
                    w * changePulse,
                    4
                )
            end

            if themePulse > 0 then
                djui_hud_set_color(
                    accentBar[1],
                    accentBar[2],
                    accentBar[3],
                    math.floor(
                        35 * themePulse
                    )
                )

                djui_hud_render_rect(
                    x + offsetX,
                    y,
                    w,
                    h
                )
            end
        end

        local LH = 46
        local INNER = 16

        local topW = 865

        local topH =
            INNER +
            LH +
            10 +
            LH +
            10 +
            LH +
            INNER

        setPanel(
            PAD,
            PAD,
            topW,
            topH
        )

        local tx =
            PAD + 16 + offsetX

        local ty =
            PAD + INNER

        djui_hud_set_font(
            FONT_MENU
        )

        djui_hud_set_color(
            titleCol[1],
            titleCol[2],
            titleCol[3],
            math.floor(
                titleCol[4] *
                alpha / 255
            )
        )

        djui_hud_print_text(
            "0x" ..
            to_hex(s.testAnim),
            tx,
            ty,
            1.1
        )

        ty =
            ty + LH + 10

        djui_hud_set_font(
            FONT_NORMAL
        )

        djui_hud_set_color(
            textCol[1],
            textCol[2],
            textCol[3],
            math.floor(
                textCol[4] *
                alpha / 255
            )
        )

        djui_hud_print_text(
            animName,
            tx,
            ty,
            2.0
        )

        ty =
            ty + LH + 10

        djui_hud_set_font(
            FONT_MENU
        )

        if isPaused then
            djui_hud_set_color(
                255,
                220,
                60,
                alpha
            )
        else
            djui_hud_set_color(
                titleCol[1],
                titleCol[2],
                titleCol[3],
                math.floor(
                    180 *
                    alpha / 255
                )
            )
        end

        djui_hud_print_text(
            "FRAME " ..
            ai.animFrame ..
            " / " ..
            (ai.curAnim.loopEnd - 1),
            tx,
            ty,
            0.9
        )

        local stW = 400

        local stH =
            INNER +
            LH +
            14 +
            LH +
            INNER

        local stX =
            sw - stW - PAD

        setPanel(
            stX,
            PAD,
            stW,
            stH
        )

        local labelX =
            stX + 16 + offsetX

        local valueX =
            stX + 130 + offsetX

        local ry1 =
            PAD + INNER

        local ry2 =
            ry1 + LH + 14

        djui_hud_set_font(
            FONT_MENU
        )

        djui_hud_set_color(
            titleCol[1],
            titleCol[2],
            titleCol[3],
            math.floor(
                titleCol[4] *
                alpha / 255
            )
        )

        djui_hud_print_text(
            "HAND",
            labelX,
            ry1,
            0.7
        )

        djui_hud_print_text(
            "EYE",
            labelX,
            ry2,
            0.7
        )

        djui_hud_set_font(
            FONT_NORMAL
        )

        djui_hud_set_color(
            textCol[1],
            textCol[2],
            textCol[3],
            math.floor(
                textCol[4] *
                alpha / 255
            )
        )

        djui_hud_print_text(
            HAND_NAMES[s.testAnimHand] or "UNKNOWN",
            valueX,
            ry1,
            1.3
        )

        djui_hud_print_text(
            EYE_NAMES[s.testAnimEye] or "UNKNOWN",
            valueX,
            ry2,
            1.3
        )

        djui_hud_set_font(
            FONT_MENU
        )

        local themeText =
            theme.name

        local themeScale = 0.55

        local themeWidth =
            djui_hud_measure_text(
                themeText
            ) * themeScale

        local themeX =
            stX +
            (stW - themeWidth) / 1.1 +
            offsetX

        djui_hud_set_color(
            accentBar[1],
            accentBar[2],
            accentBar[3],
            math.floor(
                accentBar[4] *
                alpha / 255
            )
        )

        djui_hud_print_text(
            themeText,
            themeX,
            PAD + 8,
            themeScale
        )

        local controls = {
            {"DP L/R", "Change anim"},
            {"DP U/D", "Change theme"},
            {"A", "Restart"},
            {"B", isPaused and "Resume" or "Pause"},
            {"Z", "Height"},
            {"L / Y", "Hand state"},
            {"R / X", "Eye state"},
            {"L-STK", "Rotate"},
            {"START", "Exit"}
        }

        local cols = 3
        local colW = 370
        local rowH = 38

        local rows =
            math.ceil(
                #controls / cols
            )

        local panW =
            colW * cols + 32

        local panH =
            rows * rowH + 32

        local botX =
            (sw - panW) / 2

        local botY =
            sh - panH - PAD

        setPanel(
            botX,
            botY,
            panW,
            panH
        )

        for i, e in ipairs(controls) do
            local col =
                (i - 1) % cols

            local row =
                math.floor(
                    (i - 1) / cols
                )

            local delay =
                row * 2

            local controlProgress = 1

            if uiPhase == 1 then
                controlProgress =
                    clamp(
                        (
                            uiTimer -
                            delay
                        ) / 12,
                        0,
                        1
                    )

            elseif uiPhase == 2 then
                controlProgress =
                    clamp(
                        1 -
                        (
                            uiTimer -
                            delay
                        ) / 10,
                        0,
                        1
                    )
            end

            local controlEase =
                ease_out_cubic(
                    controlProgress
                )

            local cx =
                botX +
                16 +
                col * colW +
                offsetX +
                (
                    -35 *
                    (1 - controlEase)
                )

            local cy =
                botY +
                16 +
                row * rowH

            local controlAlpha =
                math.floor(
                    alpha *
                    controlProgress
                )

            djui_hud_set_font(
                FONT_MENU
            )

            djui_hud_set_color(
                titleCol[1],
                titleCol[2],
                titleCol[3],
                math.floor(
                    titleCol[4] *
                    controlAlpha /
                    255
                )
            )

            djui_hud_print_text(
                e[1],
                cx,
                cy,
                0.82
            )

            djui_hud_set_font(
                FONT_NORMAL
            )

            djui_hud_set_color(
                textCol[1],
                textCol[2],
                textCol[3],
                math.floor(
                    225 *
                    controlAlpha /
                    255
                )
            )

            djui_hud_print_text(
                e[2],
                cx + 170,
                cy,
                1.3
            )
        end

        if themePulse > 0 then
            local pulseAlpha =
                math.floor(
                    90 *
                    themePulse *
                    alpha / 255
                )

            djui_hud_set_color(
                accentBar[1],
                accentBar[2],
                accentBar[3],
                pulseAlpha
            )

            djui_hud_render_rect(
                0,
                0,
                sw,
                3
            )

            djui_hud_render_rect(
                0,
                sh - 3,
                sw,
                3
            )
        end
    end
)

hook_chat_command(
    "anims",
    "- Enable animation testing",
    function(msg)
        return enter_anim_test(msg)
    end
)