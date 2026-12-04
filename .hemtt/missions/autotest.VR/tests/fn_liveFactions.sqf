/*
* Author: Zorn
* One unit per faction with a faction preset (plus a civilian and an officer) goes through EntityCreated -> queue -> items;
* each unit's packs are checked against getCigItems. The mission's module is cleared for the test and restored.
*
* Notes from the old test:
* AI cigs live test: one unit per faction that has a faction preset (plus a civilian and an officer) goes through the real chain:
* EntityCreated -> queue -> delay -> items. Afterwards each unit's packs are checked against what getCigItems allows,
* and the report says which level decided.
* The mission's Configure AI Cigs module (level 2) would win over the faction presets, so it is cleared for the
* duration of the test and restored afterwards. The units can't move, shoot or be hurt; they are deleted at the end.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["liveFactions"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

[
    ["AI cigs live: one unit per faction through the real chain", {
        params ["_ctx"];

        if (!isServer) exitWith {};

        private _log = { params ["_line"]; [_line] call autotest_fnc_log; };

        // Which level decides for a unit - mirrors cigs_ai_fnc_getCigItems
        private _level = {
            params ["_unit"];
            switch (true) do {
                case ( !isNil "cigs_aiCigs_api" ): { "api" };
                case ( !isNil "cigs_aiCigs_module" ): { "module" };
                case ( missionNamespace getVariable ["cigs_ai_set_aiCigs_packSelection_enable", false] ): { "pack selection" };
                case ( missionNamespace getVariable ["cigs_ai_set_aiCigs_configPresets_enable", true] && { "packsExtra" in ([_unit] call cigs_ai_fnc_getConfigPresets) } ): { "unit class preset" };
                case ( missionNamespace getVariable ["cigs_ai_set_aiCigs_configPresets_enable", true] && { "packs" in ([_unit] call cigs_ai_fnc_getConfigPresets) } ): { "faction preset" };
                default { "default preset" };
            };
        };

        // one unit class per faction
        private _classByFaction = createHashMap;
        {
            // skip unit classes with their own presets (the officers), so the unit stands for its faction only
            if ( getNumber (_x >> "scope") isEqualTo 2 && { configName _x isKindOf "CAManBase" } && { !isArray (_x >> "cigs_packs") && { !isArray (_x >> "cigs_packsExtra") } && { getNumber (_x >> "cigs_noCigs") isNotEqualTo 1 } } ) then {
                private _faction = getText (_x >> "faction");
                if !( _faction in _classByFaction ) then { _classByFaction set [_faction, configName _x] };
            };
        } forEach ( "true" configClasses (configFile >> "CfgVehicles") );

        private _factions = ( "isArray (_x >> 'cigs_packs')" configClasses (configFile >> "CfgFactionClasses") ) apply { configName _x };
        _factions pushBack "CIV_F";     // no entry: default presets
        _factions pushBack "B_officer_F";   // a unit class, not a faction: unit class preset (faction packs + cigar box)

        // clear the module for the test
        private _module = missionNamespace getVariable "cigs_aiCigs_module";
        cigs_aiCigs_module = nil;

        // a row in front of the player (or the map centre without one)
        private _origin = if ( isNull player ) then { [worldSize / 2, worldSize / 2, 0] } else { getPosATL player };
        private _dir = if ( isNull player ) then { 0 } else { getDir player };

        private _units = [];
        {
            private _class = if ( isClass (configFile >> "CfgVehicles" >> _x) ) then { _x } else { _classByFaction getOrDefault [_x, ""] };
            if ( _class isNotEqualTo "" ) then {
                private _side = [east, west, independent, civilian] select ( getNumber (configFile >> "CfgVehicles" >> _class >> "side") );
                private _pos = _origin getPos [6, _dir] getPos [3 * (_forEachIndex - count _factions / 2), _dir + 90];
                private _unit = (createGroup [_side, true]) createUnit [_class, _pos, [], 0, "CAN_COLLIDE"];
                _unit setDir (_dir + 180);
                _unit disableAI "ALL";
                _unit allowDamage false;
                _unit setVariable ["cigs_test_faction", _x, true];
                _units pushBack _unit;
            };
        } forEach _factions;

        // Wait for the AI cigs queue to process them (one unit per PFH tick - slow while the game is still loading),
        // then for the item delay plus a margin. Times out after 90 s.
        private _start = time;
        [format ["Spawned %1 units (one per faction), waiting for the AI cigs queue", count _units]] call _log;
        sleep 6;    // the queue starts 5 s after its first unit
        waitUntil { sleep 1; isNil "cigs_ai_aiCigs_queue" || { time - _start > 90 } };
        sleep ((missionNamespace getVariable ["cigs_ai_set_aiCigs_delay", 5]) + 3);
        [format ["Queue %1 after %2 s, reporting", ["still busy (timeout)", "empty"] select (isNil "cigs_ai_aiCigs_queue"), round (time - _start)]] call _log;

        // report
        private _isPack = { getNumber (configFile >> "CfgMagazines" >> _x >> "cigs_isPack") isEqualTo 1 };
        private _failed = 0;
        private _empty = 0;
        {
            private _unit = _x;
            private _carried = ( magazineCargo uniformContainer _unit ) select _isPack;
            _carried = _carried arrayIntersect _carried;
            private _allowed = [_unit] call cigs_ai_fnc_getCigItems;
            private _foreign = _carried select { !(_x in _allowed) };
            private _result = switch (true) do {
                case ( _carried isEqualTo [] ): { _empty = _empty + 1; "NONE" };
                case ( _foreign isNotEqualTo [] ): { _failed = _failed + 1; "FAIL" };
                default { "PASS" };
            };
            private _label = format ["%1 (%2) [%3]: %4", _unit getVariable ["cigs_test_faction", faction _unit], typeOf _unit, [_unit] call _level, _carried];
            if ( _result isEqualTo "NONE" ) then {
                [_label + " - no packs (chance roll)"] call _log;
            } else {
                [_label, _result isEqualTo "PASS", ["", "not allowed: " + str _foreign] select (_foreign isNotEqualTo [])] call autotest_fnc_check;
            };
        } forEach _units;

        // restore and clean up
        missionNamespace setVariable ["cigs_aiCigs_module", _module];
        { deleteVehicle _x } forEach _units;
    }, 180]
]
