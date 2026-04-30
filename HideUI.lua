local active = false 		-- are we currently hidden?
local gui_hidden = false 	-- tracks ESO's own GUI visibility state
local saved = {} 			-- stores setting values before we suppress them

local addon_name = "HideUI"

-- Settings to save/restore before hiding.
local SETTINGS = {
    -- UI layer
    { type = SETTING_TYPE_UI,         setting = UI_SETTING_SHOW_QUEST_BESTOWER_INDICATORS },

    -- In-world glows
    { type = SETTING_TYPE_IN_WORLD,   setting = IN_WORLD_UI_SETTING_TARGET_GLOW_ENABLED },
    { type = SETTING_TYPE_IN_WORLD,   setting = IN_WORLD_UI_SETTING_INTERACTABLE_GLOW_ENABLED },

    -- Friendly NPCs
    { type = SETTING_TYPE_NAMEPLATES, setting = NAMEPLATE_TYPE_FRIENDLY_NPC_NAMEPLATES },
    { type = SETTING_TYPE_NAMEPLATES, setting = NAMEPLATE_TYPE_FRIENDLY_NPC_HEALTHBARS },

    -- Enemy NPCs
    { type = SETTING_TYPE_NAMEPLATES, setting = NAMEPLATE_TYPE_ENEMY_NPC_NAMEPLATES },
    { type = SETTING_TYPE_NAMEPLATES, setting = NAMEPLATE_TYPE_ENEMY_NPC_HEALTHBARS },
	
    -- Neutral NPCs
    { type = SETTING_TYPE_NAMEPLATES, setting = NAMEPLATE_TYPE_NEUTRAL_NPC_NAMEPLATES },
    { type = SETTING_TYPE_NAMEPLATES, setting = NAMEPLATE_TYPE_NEUTRAL_NPC_HEALTHBARS },

	-- Friendly players
    { type = SETTING_TYPE_NAMEPLATES, setting = NAMEPLATE_TYPE_FRIENDLY_PLAYER_NAMEPLATES },
    { type = SETTING_TYPE_NAMEPLATES, setting = NAMEPLATE_TYPE_FRIENDLY_PLAYER_HEALTHBARS },

    -- Enemy players
    { type = SETTING_TYPE_NAMEPLATES, setting = NAMEPLATE_TYPE_ENEMY_PLAYER_NAMEPLATES },
    { type = SETTING_TYPE_NAMEPLATES, setting = NAMEPLATE_TYPE_ENEMY_PLAYER_HEALTHBARS },

    -- Group members
    { type = SETTING_TYPE_NAMEPLATES, setting = NAMEPLATE_TYPE_GROUP_MEMBER_NAMEPLATES },
    { type = SETTING_TYPE_NAMEPLATES, setting = NAMEPLATE_TYPE_GROUP_MEMBER_HEALTHBARS },

    -- Player's own nameplate/healthbar
    { type = SETTING_TYPE_NAMEPLATES, setting = NAMEPLATE_TYPE_PLAYER_NAMEPLATE },
    { type = SETTING_TYPE_NAMEPLATES, setting = NAMEPLATE_TYPE_PLAYER_HEALTHBAR },

    -- Aggregate toggles
    { type = SETTING_TYPE_NAMEPLATES, setting = NAMEPLATE_TYPE_ALL_NAMEPLATES },
    { type = SETTING_TYPE_NAMEPLATES, setting = NAMEPLATE_TYPE_ALL_HEALTHBARS },

    -- Social/role indicators
    { type = SETTING_TYPE_NAMEPLATES, setting = NAMEPLATE_TYPE_ALLIANCE_INDICATORS },
    { type = SETTING_TYPE_NAMEPLATES, setting = NAMEPLATE_TYPE_GROUP_INDICATORS },
    { type = SETTING_TYPE_NAMEPLATES, setting = NAMEPLATE_TYPE_FOLLOWER_INDICATORS },
    { type = SETTING_TYPE_NAMEPLATES, setting = NAMEPLATE_TYPE_RESURRECT_INDICATORS },
    { type = SETTING_TYPE_NAMEPLATES, setting = NAMEPLATE_TYPE_TARGET_MARKERS },

    -- Text decorations on nameplates
    { type = SETTING_TYPE_NAMEPLATES, setting = NAMEPLATE_TYPE_SHOW_PLAYER_TITLES },
    { type = SETTING_TYPE_NAMEPLATES, setting = NAMEPLATE_TYPE_SHOW_PLAYER_GUILDS },

	-- Dialogue subtitles
	{ type = SETTING_TYPE_SUBTITLES, setting = SUBTITLE_SETTING_ENABLED_FOR_NPCS}
}

local function hide()
	-- Save every tracked setting then zero it out
	for i, entry in ipairs(SETTINGS) do
		saved[i] = GetSetting(entry.type, entry.setting)
		SetSetting(entry.type, entry.setting, 0)
	end

	SetFloatingMarkerGlobalAlpha(0)

	-- Hide the in-game GUI if ESO hasn't already done so
	if not gui_hidden then
		ToggleShowIngameGui()
	end
	SetGameCameraUIMode(false)
end

local function show()
	-- Restore every tracked setting
	for i, entry in ipairs(SETTINGS) do
		SetSetting(entry.type, entry.setting, saved[i])
	end
	SetSetting(SETTING_TYPE_NAMEPLATES, 1)
	
	SetFloatingMarkerGlobalAlpha(1)

	-- Restore GUI if we were the ones who hid it
	if gui_hidden then
		ToggleShowIngameGui()
	end
end

-- This function is called by the keybind
function HideUI_Toggle()
	if not active then
		active = true
		hide()
	else
		active = false
		show()
	end
end

-- If ESO shows/hides the GUI independently (e.g. player opens a menu),
-- keep our state flag in sync and push the GUI back to hidden if we own it.
EVENT_MANAGER:RegisterForEvent(addon_name, EVENT_GUI_HIDDEN, function(_, _, hidden)
	gui_hidden = hidden
	if active and not gui_hidden then
		ToggleShowIngameGui()
	end
end)

-- Register the keybind label once the addon loads
EVENT_MANAGER:RegisterForEvent(addon_name, EVENT_ADD_ON_LOADED, function(_, name)
	if name ~= addon_name then
		return
	end
	-- Unregister event after it's been used
	-- Thank you Baertram for pointing this out
	EVENT_MANAGER:UnregisterForEvent(addon_name, EVENT_ADD_ON_LOADED)
	ZO_CreateStringId("SI_BINDING_NAME_HIDEUI_TOGGLE", "Toggle Hide UI")
end)