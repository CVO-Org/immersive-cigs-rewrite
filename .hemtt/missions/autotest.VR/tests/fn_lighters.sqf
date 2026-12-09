/*
* Author: Zorn
* The lighter presets (#409): unit classes with cigs_lighters[] (crews and pilots, CREW_LIGHTER) and factions with
* cigs_lighters[] (irregulars, IRREGULAR_MATCHES), for whichever mods are loaded.
*
* 1. Config: every unit class with cigs_lighters[] is still a sound unit - a CAManBase with a faction, a name and a
*    uniform (a wrong parent in CREW_LIGHTER breaks this) - and its list is exactly the lighter. Every faction list
*    is exactly the matches.
* 2. Live: one unit of every spawnable crew / pilot class and one plain unit of every faction with matches go through
*    the real chain with the mission's module cleared. A crewman carries no other lighter than the lighter, an
*    irregular no other than matches. Across all units, some carry one.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["lighters"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

[
    ["Lighter presets: crews, pilots and irregulars", {
        params ["_ctx"];

        if (!isServer) exitWith {};

        waitUntil { missionNamespace getVariable ["cba_settings_ready", false] && { !isNil "cigs_aiCigs_default" } };

        private _log = { params ["_line"]; [_line] call autotest_fnc_log; };
        private _check = {
            params ["_name", "_ok", ["_detail", ""]];
            [_name, _ok, ["", _detail] select !_ok] call autotest_fnc_check;
        };

        private _lighter = "cigs_lighter_zippo";
        private _matches = "cigs_matches_standard";
        private _isLighter = { getNumber (configFile >> "CfgMagazines" >> _x >> "cigs_isLighter") isEqualTo 1 };

        // ---------------------------------------------------------------- 1. config
        private _classes = "isArray (_x >> 'cigs_lighters') && { getNumber (_x >> 'scope') > 0 }" configClasses (configFile >> "CfgVehicles");
        private _factions = "isArray (_x >> 'cigs_lighters')" configClasses (configFile >> "CfgFactionClasses");
        [format ["%1 unit classes and %2 factions with cigs_lighters[]", count _classes, count _factions]] call _log;

        {
            private _cfg = _x;
            private _class = configName _cfg;
            private _faction = getText (_cfg >> "faction");
            private _uniform = getText (_cfg >> "uniformClass");
            [format ["%1 is a CAManBase", _class], _class isKindOf "CAManBase", "parent " + configName inheritsFrom _cfg] call _check;
            [format ["%1 has a faction", _class], _faction isNotEqualTo "" && { isClass (configFile >> "CfgFactionClasses" >> _faction) }, str _faction] call _check;
            // scope 1 base classes (3CB's _Crew_base) have no name of their own
            if ( getNumber (_cfg >> "scope") isEqualTo 2 ) then {
                [format ["%1 has a name", _class], getText (_cfg >> "displayName") isNotEqualTo ""] call _check;
            };
            [format ["%1 has a uniform", _class], _uniform isNotEqualTo "" && { isClass (configFile >> "CfgWeapons" >> _uniform) }, str _uniform] call _check;
            [format ["%1 lighters are the lighter", _class], getArray (_cfg >> "cigs_lighters") isEqualTo [_lighter], str getArray (_cfg >> "cigs_lighters")] call _check;
        } forEach _classes;

        {
            [format ["faction %1 lighters are matches", configName _x], getArray (_x >> "cigs_lighters") isEqualTo [_matches], str getArray (_x >> "cigs_lighters")] call _check;
        } forEach _factions;


        // ---------------------------------------------------------------- 2. live
        // [class, expected lighter]
        // one unit per class that sets cigs_lighters[] itself (a CREW_LIGHTER line): the first spawnable class below it.
        // That class may be a scope 0 base (3CB's _Crew_base), so it is found by walking up from the spawnable ones.
        // The other variants inherit the same list, which part 1 checks in config.
        private _bySource = createHashMap;
        {
            private _cfg = _x;
            while { isArray (inheritsFrom _cfg >> "cigs_lighters") } do { _cfg = inheritsFrom _cfg };
            private _source = toLowerANSI configName _cfg;
            if !( _source in _bySource ) then { _bySource set [_source, configName _x] };
        } forEach ( _classes select { getNumber (_x >> "scope") isEqualTo 2 } );
        private _spawn = values _bySource apply { [_x, _lighter] };
        private _matchFactions = _factions apply { toLowerANSI configName _x };
        private _byFaction = createHashMap;
        {
            private _faction = toLowerANSI getText (_x >> "faction");
            if ( _faction in _matchFactions && { !(_faction in _byFaction) } && { getNumber (_x >> "scope") isEqualTo 2 }
                && { configName _x isKindOf "CAManBase" } && { !isArray (_x >> "cigs_lighters") } && { !isArray (_x >> "cigs_packs") } ) then {
                _byFaction set [_faction, configName _x];
            };
        } forEach ( "true" configClasses (configFile >> "CfgVehicles") );
        _spawn append ( values _byFaction apply { [_x, _matches] } );

        private _module = missionNamespace getVariable "cigs_aiCigs_module";
        cigs_aiCigs_module = nil;

        private _groups = createHashMap;
        private _units = [];
        {
            _x params ["_class", "_expected"];
            private _side = [east, west, independent, civilian] select ( getNumber (configFile >> "CfgVehicles" >> _class >> "side") min 3 );
            private _group = _groups getOrDefault [str _side, grpNull];
            if ( isNull _group ) then { _group = createGroup [_side, true]; _groups set [str _side, _group]; };
            private _unit = _group createUnit [_class, [-3000 - 3 * (_forEachIndex mod 40), -3000 - 3 * floor (_forEachIndex / 40), 0], [], 0, "CAN_COLLIDE"];
            _unit disableAI "ALL";
            _unit allowDamage false;
            _units pushBack [_unit, _expected];
        } forEach _spawn;

        [format ["Spawned %1 units (%2 crew / pilot classes, %3 irregular factions), waiting for the AI cigs queue", count _units, count _spawn - count _byFaction, count _byFaction]] call _log;
        private _start = time;
        sleep 6;
        waitUntil { sleep 1; isNil "cigs_ai_aiCigs_queue" || { time - _start > 420 } };
        sleep ((missionNamespace getVariable ["cigs_ai_set_aiCigs_delay", 5]) + 3);
        ["queue finished in time", isNil "cigs_ai_aiCigs_queue", format ["still busy after %1 s", round (time - _start)]] call _check;

        private _withOne = 0;
        {
            _x params ["_unit", "_expected"];
            private _class = typeOf _unit;
            private _carried = ( magazineCargo uniformContainer _unit ) select _isLighter;
            private _foreign = _carried select { _x isNotEqualTo _expected };
            [format ["%1 carries no other lighter than %2", _class, _expected], _foreign isEqualTo [], "also: " + str (_foreign arrayIntersect _foreign)] call _check;
            if ( _expected in _carried ) then { _withOne = _withOne + 1; };
        } forEach _units;

        if ( _units isNotEqualTo [] ) then {
            [format ["some units carry their lighter (%1 of %2)", _withOne, count _units], _withOne > 0] call _check;
        };

        missionNamespace setVariable ["cigs_aiCigs_module", _module];
        { deleteVehicle (_x select 0) } forEach _units;
        { deleteGroup _x } forEach values _groups;
    }, 600]
]
