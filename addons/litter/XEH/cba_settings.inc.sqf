// Player preferences (#456): what happens to what's left when you stop smoking. Per player, AI always drop on the ground.

[
    QSET(finished),                         //    _setting     - Unique setting name. Matches resulting variable name <STRING>
    "LIST",                                 //    _settingType <STRING>
    SETLSTRING(finished),                   //    _title       - Display name + tooltip <ARRAY>
    [ELSTRING(core,set_mainCat_player), LSTRING(set_subCat_litter)],  //    _category <ARRAY>
    [["GROUND", "POCKET"], [LLSTRING(set_entry_ground), LLSTRING(set_entry_pocket)], 0],  //    _valueInfo <ARRAY>
    0,                                      //    _isGlobal    - 0: each player decides <NUMBER>
    {},                                     //    _script <CODE>
    false                                   //    _needRestart <BOOL>
] call CBA_fnc_addSetting;

[
    QSET(halfSmoked),
    "LIST",
    SETLSTRING(halfSmoked),
    [ELSTRING(core,set_mainCat_player), LSTRING(set_subCat_litter)],
    [["GROUND", "POCKET"], [LLSTRING(set_entry_ground), LLSTRING(set_entry_pocket)], 0],
    0,
    {},
    false
] call CBA_fnc_addSetting;

// Server (#456): how many butts lie on the map and for how long. Only the butt objects, not half-smoked cigarettes.
// A change applies at once (cigs_litter_fnc_cleanUp).

[
    QSET(maxButts),
    "SLIDER",
    SETLSTRING(maxButts),
    [ELSTRING(core,set_mainCat_common), LSTRING(set_subCat_litter)],
    [0, 1000, 200, 0],                      //    min, max, default, decimals; 0: no limit
    1,                                      //    _isGlobal    - 1: the server decides <NUMBER>
    { if (isServer) then { call FUNC(cleanUp) } },
    false
] call CBA_fnc_addSetting;

[
    QSET(lifetime),
    "SLIDER",
    SETLSTRING(lifetime),
    [ELSTRING(core,set_mainCat_common), LSTRING(set_subCat_litter)],
    [0, 240, 60, 0],                        //    minutes; 0: until the cap removes it
    1,
    { if (isServer) then { call FUNC(cleanUp) } },
    false
] call CBA_fnc_addSetting;
