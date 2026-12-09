/*
* Author: Zorn
* Which packs a unit gets from which level (cigs_ai_fnc_getCigItems): every level switched on and off, restored afterwards.
*
* Notes from the old test:
* AI cigs: checks which packs a unit gets from which level (cigs_ai_fnc_getCigItems).
* Spawns one unit per faction far away, asks getCigItems directly and compares with the expected packs.
* Every level is switched on and off through its variable, and restored afterwards.
*
* Order under test, highest first:
* cigs_aiCigs_api > module > pack selection > compat presets (cigs_ai_compats) > unit class presets > faction presets > terrain presets > default presets
* The compat level is tested by setting its resolved list (cigs_ai_compatFunctions) directly, with test functions.
* The unit class level is tested with the vanilla officers (ai_presets_factions\vanilla\CfgVehicles.hpp): cigs_packsExtra[] = cigar box.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["aiPresets"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

[
    ["AI cigs: the level order of getCigItems", {
        params ["_ctx"];

        if (!isServer) exitWith {};

        waitUntil { missionNamespace getVariable ["cba_settings_ready", false] && { !isNil "cigs_aiCigs_default" } };
        sleep 5;

        private _log = { params ["_line"]; [_line] call autotest_fnc_log; };

        private _sameSet = {
            params ["_a", "_b"];
            private _sa = +_a; _sa sort true;
            private _sb = +_b; _sb sort true;
            _sa isEqualTo _sb
        };

        private _check = {
            params ["_name", "_got", "_expected"];
            private _ok = [_got, _expected] call _sameSet;
            [_name, _ok, ["", format ["got %1, expected %2", _got, _expected]] select !_ok] call autotest_fnc_check;
        };


        // ---------------------------------------------------------------- one unit class per faction
        private _classByFaction = createHashMap;
        {
            // skip unit classes with their own presets (the officers), so the unit stands for its faction only
            if ( getNumber (_x >> "scope") isEqualTo 2 && { configName _x isKindOf "CAManBase" } && { !isArray (_x >> "cigs_packs") && { !isArray (_x >> "cigs_packsExtra") } } ) then {
                private _faction = getText (_x >> "faction");
                if !( _faction in _classByFaction ) then { _classByFaction set [_faction, configName _x] };
            };
        } forEach ( "true" configClasses (configFile >> "CfgVehicles") );

        private _spawned = [];
        private _spawn = {
            params ["_faction"];
            private _class = _classByFaction getOrDefault [_faction, ""];
            if ( _class isEqualTo "" ) exitWith { objNull };
            private _side = [east, west, independent, civilian] select ( getNumber (configFile >> "CfgFactionClasses" >> _faction >> "side") );
            private _group = createGroup [_side, true];
            private _unit = _group createUnit [_class, [-2000, -2000, 0], [], 0, "CAN_COLLIDE"];
            _unit setVariable ["cigs_api_blockAiCigs", true];
            _unit enableSimulationGlobal false;
            _spawned pushBack _unit;
            _unit
        };

        // a unit of one class, same as _spawn
        private _spawnClass = {
            params ["_class"];
            if !( isClass (configFile >> "CfgVehicles" >> _class) ) exitWith { objNull };
            private _side = [east, west, independent, civilian] select ( getNumber (configFile >> "CfgVehicles" >> _class >> "side") );
            private _group = createGroup [_side, true];
            private _unit = _group createUnit [_class, [-2000, -2000, 0], [], 0, "CAN_COLLIDE"];
            _unit setVariable ["cigs_api_blockAiCigs", true];
            _unit enableSimulationGlobal false;
            _spawned pushBack _unit;
            _unit
        };

        // loaded packs only: a preset can list planned brands (e.g. Belomorkanal), which getConfigPresets drops
        private _factionPacks = { params ["_faction"]; getArray (configFile >> "CfgFactionClasses" >> _faction >> "cigs_packs") select { getNumber (configFile >> "CfgMagazines" >> _x >> "cigs_isPack") isEqualTo 1 } };
        private _defaultPacks = { params ["_sideStr"]; cigs_aiCigs_default getOrDefault [_sideStr, []] };
        private _packs = { params ["_unit"]; [_unit] call cigs_ai_fnc_getCigItems };


        // ---------------------------------------------------------------- levels: save, reset, restore
        // Script variables (api, module, resolved compat functions) are set directly.
        // CBA settings go through CBA_settings_fnc_set ("server" source, as in init.sqf), so their change scripts run too:
        // the pack selection's script clears its cached map (cigs_aiCigs_settings), which the tests rely on.
        private _packSelVar = "cigs_ai_set_aiCigs_packSelection_WEST_cigs_morley_cigpack";
        private _scriptVars = [ "cigs_aiCigs_api", "cigs_aiCigs_module", "cigs_ai_compatFunctions" ];
        private _settings = [ "cigs_ai_set_aiCigs_packSelection_enable", "cigs_ai_set_aiCigs_configPresets_enable", _packSelVar ];

        private _savedVars = _scriptVars apply { missionNamespace getVariable _x };
        private _savedSettings = _settings apply { [_x, "server"] call CBA_settings_fnc_get };

        private _set = { params ["_setting", "_value"]; [_setting, _value, nil, "server"] call CBA_settings_fnc_set };

        private _reset = {
            cigs_aiCigs_api = nil;
            cigs_aiCigs_module = nil;
            cigs_ai_compatFunctions = [];
            ["cigs_ai_set_aiCigs_packSelection_enable", false] call _set;
            ["cigs_ai_set_aiCigs_configPresets_enable", true] call _set;
            [_packSelVar, false] call _set;
        };

        call _reset;

        private _blu = ["BLU_F"] call _spawn;
        private _opf = ["OPF_F"] call _spawn;
        private _civ = ["CIV_F"] call _spawn;


        // ---------------------------------------------------------------- 1. faction presets of every faction that has one
        // Also catches typos and brands that aren't loaded: getConfigPresets drops those, so the lists would differ.
        {
            private _faction = configName _x;
            private _unit = [_faction] call _spawn;
            if ( isNull _unit ) then {
                [format ["faction preset %1 not checked - no unit class with this faction", _faction]] call _log;
            } else {
                [format ["faction preset %1", _faction], [_unit] call _packs, [_faction] call _factionPacks] call _check;
            };
        } forEach ( "isArray (_x >> 'cigs_packs')" configClasses (configFile >> "CfgFactionClasses") );

        // ---------------------------------------------------------------- 2. no entry: default presets
        ["CIV_F has no entry -> default presets", [_civ] call _packs, ["CIV"] call _defaultPacks] call _check;

        // ---------------------------------------------------------------- 3. Use Faction Presets off
        call _reset;
        ["cigs_ai_set_aiCigs_configPresets_enable", false] call _set;
        ["faction presets off -> default presets (WEST)", [_blu] call _packs, ["WEST"] call _defaultPacks] call _check;

        // ---------------------------------------------------------------- 4. compat presets: resolved from config
        // Without Antistasi (or another compat mod) and without a description.ext entry, nothing is active
        cigs_ai_compatFunctions = nil;
        ["compat presets: none active in the test mission", [] call cigs_ai_fnc_getCompats, []] call _check;

        // ---------------------------------------------------------------- 5. compat presets: the three answers
        // A hashmap decides, nil hands the unit on to the class and faction presets, a hashmap without "packs" skips to terrain / default
        private _compatTest = {
            params ["_unit"];
            switch ( side group _unit ) do {
                case west:     { createHashMapFromArray [["packs", ["cigs_voron_cigpack"]], ["lighters", ["cigs_matches_standard"]]] };
                case civilian: { createHashMap };
                default        { nil };
            };
        };
        call _reset;
        cigs_ai_compatFunctions = [_compatTest];
        ["compat: hashmap for WEST", [_blu] call _packs, ["cigs_voron_cigpack"]] call _check;
        ["compat: lighters from the compat", ([_blu] call cigs_ai_fnc_getConfigPresets) get "lighters", ["cigs_matches_standard"]] call _check;
        ["compat: nil -> faction preset (OPF_F)", [_opf] call _packs, ["OPF_F"] call _factionPacks] call _check;
        ["compat: empty hashmap -> default presets (VR has no terrain preset)", [_civ] call _packs, ["CIV"] call _defaultPacks] call _check;

        // the first one that doesn't return nil decides
        cigs_ai_compatFunctions = [{ nil }, { createHashMapFromArray [["packs", []]] }, _compatTest];
        ["compat: first non-nil decides, empty packs -> none", [_blu] call _packs, []] call _check;

        // switched with the config presets
        ["cigs_ai_set_aiCigs_configPresets_enable", false] call _set;
        cigs_ai_compatFunctions = [_compatTest];
        ["compat: config presets off -> default presets", [_blu] call _packs, ["WEST"] call _defaultPacks] call _check;

        // ---------------------------------------------------------------- 6. compat presets of a wrong type are ignored (logs an error)
        call _reset;
        ["Provoking an intended error: the next [CIGS] (ai) ERROR line (Compat presets ... got STRING) is expected"] call _log;
        cigs_ai_compatFunctions = [{ "oops" }];
        ["compat wrong type -> ignored, faction preset", [_blu] call _packs, ["BLU_F"] call _factionPacks] call _check;

        // ---------------------------------------------------------------- 7. pack selection beats the compat presets
        call _reset;
        cigs_ai_compatFunctions = [{ createHashMapFromArray [["packs", ["cigs_nil_cigpack"]]] }];
        ["cigs_ai_set_aiCigs_packSelection_enable", true] call _set;
        [_packSelVar, true] call _set;
        ["pack selection: WEST ticked Morley", [_blu] call _packs, ["cigs_morley_cigpack"]] call _check;
        ["pack selection: EAST nothing ticked -> none", [_opf] call _packs, []] call _check;

        // the change script clears the cached map, so unticking shows at once
        [_packSelVar, false] call _set;
        ["pack selection: Morley unticked again -> none (cache cleared)", [_blu] call _packs, []] call _check;
        [_packSelVar, true] call _set;

        // ---------------------------------------------------------------- 8. module beats the pack selection
        cigs_aiCigs_module = createHashMapFromArray [["WEST", ["cigs_kosmos_cigpack"]], ["EAST", []], ["GUER", []], ["CIV", []]];
        ["module beats pack selection", [_blu] call _packs, ["cigs_kosmos_cigpack"]] call _check;

        // ---------------------------------------------------------------- 9. cigs_aiCigs_api beats everything
        cigs_aiCigs_api = createHashMapFromArray [["WEST", ["cigs_pops_poppack"]]];
        ["api beats module", [_blu] call _packs, ["cigs_pops_poppack"]] call _check;

        // ---------------------------------------------------------------- 10. vanilla factions define no lighters
        call _reset;
        ["no cigs_lighters[] on BLU_F", keys ([_blu] call cigs_ai_fnc_getConfigPresets), ["packs"]] call _check;


        // ---------------------------------------------------------------- 11. unit class presets: the vanilla officers
        // cigs_packsExtra[] adds the cigar box to the faction's packs. Child classes (Pacific, Woodland, parade) inherit it.
        call _reset;
        private _cigars = "cigs_cigars_cigarbox_5";
        {
            _x params ["_class", "_faction"];
            private _unit = [_class] call _spawnClass;
            if ( isNull _unit ) then {
                [format ["officer %1 not checked - class not loaded", _class]] call _log;
            } else {
                [format ["officer %1 -> %2 + cigars", _class, _faction], [_unit] call _packs, ([_faction] call _factionPacks) + [_cigars]] call _check;
            };
        } forEach [
            ["B_officer_F", "BLU_F"],
            ["B_T_Officer_F", "BLU_T_F"],       // inherits from B_officer_F
            ["O_officer_F", "OPF_F"],
            ["I_officer_F", "IND_F"],
            ["I_E_Officer_F", "IND_E_F"],
            ["I_G_officer_F", "IND_G_F"],
            ["B_G_officer_F", "BLU_G_F"]        // inherits from I_G_officer_F, NATO's FIA
        ];

        private _officer = ["B_officer_F"] call _spawnClass;
        ["officer presets: keys packs + packsExtra", keys ([_officer] call cigs_ai_fnc_getConfigPresets), ["packs", "packsExtra"]] call _check;

        // getCached hands out copies: merging the officer's presets must not change the cached faction presets
        ["after the officer, BLU_F rifleman still faction only", [_blu] call _packs, ["BLU_F"] call _factionPacks] call _check;

        // presets switched off: no unit class level either, and no extra packs
        ["cigs_ai_set_aiCigs_configPresets_enable", false] call _set;
        ["officer, presets off -> default presets, no cigars", [_officer] call _packs, ["WEST"] call _defaultPacks] call _check;

        // a higher level decides: cigs_packsExtra[] is ignored
        call _reset;
        cigs_ai_compatFunctions = [{ createHashMapFromArray [["packs", ["cigs_nil_cigpack"]]] }];
        ["officer, compat decides -> no cigars", [_officer] call _packs, ["cigs_nil_cigpack"]] call _check;
        call _reset;
        cigs_ai_compatFunctions = [{ nil }];
        ["officer, compat returns nil -> faction + cigars", [_officer] call _packs, (["BLU_F"] call _factionPacks) + [_cigars]] call _check;


        // ---------------------------------------------------------------- restore and clean up
        { missionNamespace setVariable [_x, _savedVars # _forEachIndex] } forEach _scriptVars;
        { [_x, _savedSettings # _forEachIndex] call _set } forEach _settings;
        { deleteVehicle _x } forEach _spawned;
    }, 180]
]
