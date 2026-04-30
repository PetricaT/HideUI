local LAM = LibAddonMenu2
local saveData = {SUBTITLE_SETTING_ENABLED_FOR_NPCS} -- TODO this should be a reference to your actual saved variables table
local panelName = "HideUISettingsPanel" -- TODO the name will be used to create a global variable, pick something unique or you may overwrite an existing variable!
 
local panelData = {
    type = "panel",
    name = "HideUI Settings",
    author = "Ozzymand",
}
local panel = LAM:RegisterAddonPanel(panelName, panelData)
local optionsData = {
    [1] = {
        type = "checkbox",
        name = "NPC Subtitles",
        getFunc = function() return saveData[1] end,
        setFunc = function(value) saveData[1] = value end
    }
}
LAM:RegisterOptionControls(panelName, optionsData)