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
