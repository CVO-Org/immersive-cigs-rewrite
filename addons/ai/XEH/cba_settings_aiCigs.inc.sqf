
// Common Settings

[
    QSET(aiCigs_enable),                    //    _setting     - Unique setting name. Matches resulting variable name <STRING>
    "CHECKBOX",                                //    _settingType - Type of setting. Can be "CHECKBOX", "EDITBOX", "LIST", "SLIDER", "COLOR" or "TIME" <STRING>
    SETLSTRING(aiCigs_enable),
                                            //    _title       - Display name or display name + tooltip (optional, default: same as setting name) <STRING, ARRAY>
    [LSTRING(set_mainCat_ai), LSTRING(set_subCat_aiCigs)],            //    _category    - Category for the settings menu + optional sub-category <STRING, ARRAY>
    true,                                    //    _valueInfo   - Extra properties of the setting depending of _settingType. See examples below <ANY>
    1,                                        //    _isGlobal    - 1: all clients share the same setting, 2: setting can't be overwritten (optional, default: 0) <NUMBER>
    {},                                        //    _script      - Script to execute when setting is changed. (optional) <CODE>
    true                                    //    _needRestart - Setting will be marked as needing mission restart after being changed. (optional, default false) <BOOL>
] call CBA_fnc_addSetting;

[
    QSET(aiCigs_chance),                    //    _setting     - Unique setting name. Matches resulting variable name <STRING>
    "SLIDER",                                //    _settingType - Type of setting. Can be "CHECKBOX", "EDITBOX", "LIST", "SLIDER", "COLOR" or "TIME" <STRING>
    SETLSTRING(aiCigs_chance),
                                            //    _title       - Display name or display name + tooltip (optional, default: same as setting name) <STRING, ARRAY>
    [LSTRING(set_mainCat_ai), LSTRING(set_subCat_aiCigs)],                //    _category    - Category for the settings menu + optional sub-category <STRING, ARRAY>
    [0,1,0.33,0, true],                        //    _valueInfo   - Extra properties of the setting depending of _settingType. See examples below <ANY>
    1,                                        //    _isGlobal    - 1: all clients share the same setting, 2: setting can't be overwritten (optional, default: 0) <NUMBER>
    {},                                        //    _script      - Script to execute when setting is changed. (optional) <CODE>
    false                                    //    _needRestart - Setting will be marked as needing mission restart after being changed. (optional, default false) <BOOL>
] call CBA_fnc_addSetting;

[
    QSET(aiCigs_delay),                    //    _setting     - Unique setting name. Matches resulting variable name <STRING>
    "SLIDER",                                //    _settingType - Type of setting. Can be "CHECKBOX", "EDITBOX", "LIST", "SLIDER", "COLOR" or "TIME" <STRING>
    SETLSTRING(aiCigs_delay),
                                            //    _title       - Display name or display name + tooltip (optional, default: same as setting name) <STRING, ARRAY>
    [LSTRING(set_mainCat_ai), LSTRING(set_subCat_aiCigs)],                //    _category    - Category for the settings menu + optional sub-category <STRING, ARRAY>
    [5,120,5,0, false],                    //    _valueInfo   - Extra properties of the setting depending of _settingType. See examples below <ANY>
    1,                                        //    _isGlobal    - 1: all clients share the same setting, 2: setting can't be overwritten (optional, default: 0) <NUMBER>
    {},                                        //    _script      - Script to execute when setting is changed. (optional) <CODE>
    false                                    //    _needRestart - Setting will be marked as needing mission restart after being changed. (optional, default false) <BOOL>
] call CBA_fnc_addSetting;

// Config presets - compat presets (cigs_ai_compats), then cigs_packs[] / cigs_lighters[] in CfgVehicles and CfgFactionClasses, see fn_getConfigPresets
// When off, units skip that level and get the default presets
[
    QSET(aiCigs_configPresets_enable),
    "CHECKBOX",
    SETLSTRING(aiCigs_configPresets_enable),
    [LSTRING(set_mainCat_ai), LSTRING(set_subCat_aiCigs)],
    true,
    1,
    {},
    false
] call CBA_fnc_addSetting;

// Terrain presets - packs[] in cigs_terrainPacks >> worldName, for all sides, see fn_getTerrainPacks
// When off, units without a faction preset get the default presets
[
    QSET(aiCigs_terrainPresets_enable),
    "CHECKBOX",
    SETLSTRING(aiCigs_terrainPresets_enable),
    [LSTRING(set_mainCat_ai), LSTRING(set_subCat_aiCigs)],
    true,
    1,
    {},
    false
] call CBA_fnc_addSetting;

// Lighter era - the lighter pool (cigs_ai_lighterPools) of units without cigs_lighters[], for all sides, see fn_getLighterEra
// Auto: the era of the unit's presets or of the terrain, else modern (Vietnam while S.O.G. Prairie Fire is loaded).
// Below the cigs_aiCigs_era API, above the config and terrain presets.
[
    QSET(aiCigs_lighterEra),
    "LIST",
    SETLSTRING(aiCigs_lighterEra),
    [LSTRING(set_mainCat_ai), LSTRING(set_subCat_aiCigs)],
    [
        ["auto", "ww2", "coldwar", "vietnam", "modern"],
        [LSTRING(set_aiCigs_lighterEra_auto), LSTRING(set_aiCigs_lighterEra_ww2), LSTRING(set_aiCigs_lighterEra_coldwar), LSTRING(set_aiCigs_lighterEra_vietnam), LSTRING(set_aiCigs_lighterEra_modern)],
        0
    ],
    1,
    {},
    false
] call CBA_fnc_addSetting;


// Coins (#550) - pack carriers get 1 to max coins for the vending machines with this probability, see fn_addCoinsToUnit
[
    QSET(aiCigs_coinChance),
    "SLIDER",
    SETLSTRING(aiCigs_coinChance),
    [LSTRING(set_mainCat_ai), LSTRING(set_subCat_aiCigs)],
    [0, 1, 0.25, 0, true],
    1,
    {},
    false
] call CBA_fnc_addSetting;

[
    QSET(aiCigs_coinMax),
    "SLIDER",
    SETLSTRING(aiCigs_coinMax),
    [LSTRING(set_mainCat_ai), LSTRING(set_subCat_aiCigs)],
    [1, 10, 3, 0],
    1,
    {},
    false
] call CBA_fnc_addSetting;

// Enable individual Sides
{
    private _sideStr = str _x;

    [
        [Q(ADDON), "set", "aiCigs", "side", "enabled", _sideStr] joinString "_",
        "CHECKBOX",
        [format [LLSTRING(set_aiCigs_side_enabled), _sideStr], format [LLSTRING(set_aiCigs_side_enabled_desc), _sideStr]],
        [LSTRING(set_mainCat_ai), LSTRING(set_subCat_aiCigs_sides_enabled)],
        true,
        1,
        {},
        true
    ] call CBA_fnc_addSetting;

} forEach [west,east,independent,civilian];


// Pack Selection - a level of its own, below the API and the module, above the config presets (see fn_getCigItems)
// While active, it defines all sides: a side without ticked packs gets none.
// Any change clears the cached map, which fn_getSettingsPacks rebuilds on demand.
[
    QSET(aiCigs_packSelection_enable),
    "CHECKBOX",
    SETLSTRING(aiCigs_packSelection_enable),
    [LSTRING(set_mainCat_ai), LSTRING(set_subCat_aiCigs_packSelection)],
    false,
    1,
    { EGVAR(aiCigs,settings) = nil; },
    false
] call CBA_fnc_addSetting;

// One checkbox per side and pack, one sub-category per side
{
    private _sideStr = _x;
    // 05. - 08., after "04. AI Cigs - Pack Selection"
    private _category = format [LLSTRING(set_subCat_aiCigs_packSelection_side), "0" + str (5 + _forEachIndex), _sideStr];

    {
        private _displayName = getText ( _x >> "displayName" );

        [
            [QSET(aiCigs_packSelection), _sideStr, configName _x] joinString "_",
            "CHECKBOX",
            [_displayName, format [LLSTRING(set_aiCigs_packSelection_pack_desc), _displayName, _sideStr]],
            [LSTRING(set_mainCat_ai), _category],
            false,
            1,
            { EGVAR(aiCigs,settings) = nil; },
            false
        ] call CBA_fnc_addSetting;

    } forEach ( ["PACKAGES", true] call EFUNC(core,getAllItems) );

} forEach ["WEST", "EAST", "GUER", "CIV"];

