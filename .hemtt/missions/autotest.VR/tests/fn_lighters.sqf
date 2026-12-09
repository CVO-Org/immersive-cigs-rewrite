/*
* Author: Zorn
* The lighter presets (#409): unit classes with cigs_lighters[] (crews and pilots, CREW_LIGHTER) and factions with
* cigs_lighters[] (irregulars, IRREGULAR_MATCHES), for whichever mods are loaded.
*
* 1. Config: every unit class with cigs_lighters[] is still a sound unit - a CAManBase with a faction, a name and a
*    uniform (a wrong parent in CREW_LIGHTER breaks this) - and its list is exactly the crew list (Cricket, disposable,
*    refillable lighter, weighted). Every faction list is exactly the matches. The lighter pools are sound.
* 2. Live: one unit of every spawnable crew / pilot class and one plain unit of every faction with matches go through
*    the real chain with the mission's module cleared. A crewman carries no other lighters than the crew list, an
*    irregular no other than matches. Across all units, some carry one.
*    Every unit carries at most 2 of them, with lights for at most 85% of its smokable cigarettes.
* 3. Live: NATO riflemen that come with a pack of their own (dynamic smoking, path 1 of processQueue) get a lighter
*    or matches too.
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

        private _crew = [["cigs_lighter_cricket", 50], ["cigs_lighter_disposable", 40], ["cigs_lighter_zippo", 10]];
        private _crewClasses = _crew apply { _x select 0 };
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
            [format ["%1 lighters are the crew list", _class], getArray (_cfg >> "cigs_lighters") isEqualTo _crew, str getArray (_cfg >> "cigs_lighters")] call _check;
        } forEach _classes;

        {
            [format ["faction %1 lighters are matches", configName _x], getArray (_x >> "cigs_lighters") isEqualTo [_matches], str getArray (_x >> "cigs_lighters")] call _check;
        } forEach _factions;

        // The lighter pools: every entry a { classname, weight } pair; the default pool has loaded lighters
        {
            private _pool = configName _x;
            private _entries = getArray (_x >> "lighters");
            [format ["pool %1 entries are pairs", _pool], _entries findIf { !(_x isEqualTypeParams ["", 0]) } isEqualTo -1, str _entries] call _check;
        } forEach ( "true" configClasses (configFile >> "cigs_ai_lighterPools") );
        private _modern = getArray (configFile >> "cigs_ai_lighterPools" >> "modern" >> "lighters") apply { _x select 0 };
        ["pool modern: every item is a loaded lighter", _modern isNotEqualTo [] && { _modern findIf { !(call _isLighter) } isEqualTo -1 }, str _modern] call _check;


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
        private _spawn = values _bySource apply { [_x, _crewClasses] };
        private _matchFactions = _factions apply { toLowerANSI configName _x };
        private _byFaction = createHashMap;
        {
            private _faction = toLowerANSI getText (_x >> "faction");
            if ( _faction in _matchFactions && { !(_faction in _byFaction) } && { getNumber (_x >> "scope") isEqualTo 2 }
                && { configName _x isKindOf "CAManBase" } && { !isArray (_x >> "cigs_lighters") } && { !isArray (_x >> "cigs_packs") } ) then {
                _byFaction set [_faction, configName _x];
            };
        } forEach ( "true" configClasses (configFile >> "CfgVehicles") );
        _spawn append ( values _byFaction apply { [_x, [_matches]] } );
        // 3. riflemen with a pack of their own: any lighter or matches (path 1 of processQueue)
        private _ownPack = [];
        if ( isClass (configFile >> "CfgVehicles" >> "B_Soldier_F") && { missionNamespace getVariable ["cigs_ai_set_aiCigs_side_enabled_WEST", false] } ) then {
            for "_i" from 1 to 5 do { _spawn pushBack ["B_Soldier_F", []]; };
        };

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
            if ( _expected isEqualTo [] ) then {
                // before the queue gets to it: the unit came with its own pack
                ( uniformContainer _unit ) addMagazineAmmoCargo ["cigs_morley_cigpack", 1, 12];
                _ownPack pushBack _unit;
            } else {
                _units pushBack [_unit, _expected];
            };
        } forEach _spawn;

        [format ["Spawned %1 units (%2 crew / pilot classes, %3 irregular factions, %4 with their own pack), waiting for the AI cigs queue", count _spawn, count _units - count _byFaction, count _byFaction, count _ownPack]] call _log;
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
            private _foreign = _carried select { !(_x in _expected) };
            [format ["%1 carries no other lighter than %2", _class, _expected], _foreign isEqualTo [], "also: " + str (_foreign arrayIntersect _foreign)] call _check;
            if ( _carried isNotEqualTo [] ) then { _withOne = _withOne + 1; };
            [format ["%1 carries at most 2 lighters", _class], count _carried <= 2, str _carried] call _check;

            // lights for at most 85% of the smokable cigarettes
            private _lights = 0;
            private _smokables = 0;
            {
                _x params ["_mag", "_ammo"];
                private _magCfg = configFile >> "CfgMagazines" >> _mag;
                if ( getNumber (_magCfg >> "cigs_isLighter") isEqualTo 1 ) then { _lights = _lights + _ammo; };
                if ( getNumber (_magCfg >> "cigs_isPack") isEqualTo 1
                    && { getNumber (configFile >> "CfgGlasses" >> getText (_magCfg >> "cigs_item_glasses") >> "cigs_isSmokable") isEqualTo 1 } ) then { _smokables = _smokables + _ammo; };
            } forEach magazinesAmmoCargo uniformContainer _unit;
            if ( _smokables > 0 ) then {
                [format ["%1 lights cover at most 85 percent (%2 for %3)", _class, _lights, _smokables], _lights <= ceil (_smokables * 0.85)] call _check;
            };
        } forEach _units;

        {
            private _carried = ( magazineCargo uniformContainer _x ) select _isLighter;
            [format ["rifleman %1 with his own pack got a lighter or matches", _forEachIndex + 1], count _carried in [1, 2], str _carried] call _check;
        } forEach _ownPack;

        if ( _units isNotEqualTo [] ) then {
            [format ["some units carry their lighter (%1 of %2)", _withOne, count _units], _withOne > 0] call _check;
        };

        missionNamespace setVariable ["cigs_aiCigs_module", _module];
        { deleteVehicle (_x select 0) } forEach _units;
        { deleteVehicle _x } forEach _ownPack;
        { deleteGroup _x } forEach values _groups;
    }, 600]
]
