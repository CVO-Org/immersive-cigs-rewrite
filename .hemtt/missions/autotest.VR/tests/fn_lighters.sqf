/*
* Author: Zorn
* The lighter presets (#409): unit classes with cigs_lighters[] (crews and pilots, CREW_LIGHTER) and factions with
* cigs_lighters[] (irregulars, IRREGULAR_MATCHES), for whichever mods are loaded.
*
* 1. Config: every unit class with cigs_lighters[] is still a sound unit - a CAManBase with a faction, a name and a
*    uniform (a wrong parent in CREW_LIGHTER breaks this) - and its list is exactly the crew list (Cricket, disposable,
*    refillable lighter, weighted), or the WW2 crew list (matches, storm matches) in a "ww2" faction - never the crew
*    list there. Every faction list is exactly the matches. The lighter pools are sound.
* 2. Live: one unit of every spawnable crew / pilot class and one plain unit of every faction with matches go through
*    the real chain with the mission's module cleared. A crewman carries no other lighters than the crew list, an
*    irregular no other than matches. Across all units, some carry one.
*    Every unit carries at most 2 of them, with lights for at most 85% of its smokable cigarettes.
* 3. Live: NATO riflemen that come with a pack of their own (dynamic smoking, path 1 of processQueue) get a lighter
*    or matches too.
* 4. Eras (cigs_ai_fnc_getLighterEra): every era pool exists, ww2 has no lighters, coldwar has the refillable lighter
*    at about 1%. Every cigs_era of a faction / unit class / terrain names a pool. The resolution order: API (string and
*    per side) > CBA setting (auto skips) > compat / class / faction presets > terrain > default. Units on the ww2 era
*    only get matches.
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
        private _crewWW2 = [["cigs_matches_standard", 60], ["cigs_matches_storm", 40]];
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
            private _list = getArray (_cfg >> "cigs_lighters");
            private _ww2 = getText (configFile >> "CfgFactionClasses" >> _faction >> "cigs_era") == "ww2";
            [format ["%1 lighters are the %2crew list", _class, ["", "WW2 "] select _ww2], _list isEqualTo ([_crew, _crewWW2] select _ww2), str _list] call _check;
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
        private _spawn = values _bySource apply { [_x, getArray (configFile >> "CfgVehicles" >> _x >> "cigs_lighters") apply { _x select 0 }] };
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
    }, 600],

    ["Lighter eras: pools, presets, resolution order", {
        params ["_ctx"];

        if (!isServer) exitWith {};

        waitUntil { missionNamespace getVariable ["cba_settings_ready", false] && { !isNil "cigs_aiCigs_default" } };

        private _check = {
            params ["_name", "_ok", ["_detail", ""]];
            [_name, _ok, ["", _detail] select !_ok] call autotest_fnc_check;
        };
        private _equal = {
            params ["_name", "_got", "_expected"];
            [_name, _got isEqualTo _expected, format ["got %1, expected %2", _got, _expected]] call autotest_fnc_check;
        };
        private _pools = configFile >> "cigs_ai_lighterPools";
        private _isLighter = { getNumber (configFile >> "CfgMagazines" >> _x >> "cigs_isLighter") isEqualTo 1 };
        // the refillable Zippo-style lighter and its children (disposable, Cricket) - everything else are matches
        private _isRealLighter = { _x isKindOf ["cigs_lighter_zippo", configFile >> "CfgMagazines"] };

        // ---------------------------------------------------------------- pools
        {
            [format ["pool %1 exists", _x], isClass (_pools >> _x)] call _check;
        } forEach ["ww2", "coldwar", "vietnam", "modern"];

        private _ww2 = getArray (_pools >> "ww2" >> "lighters") apply { _x select 0 };
        ["pool ww2: matches only", _ww2 isNotEqualTo [] && { _ww2 findIf _isRealLighter isEqualTo -1 }, str _ww2] call _check;
        ["pool ww2: every item is loaded", _ww2 findIf { !(call _isLighter) } isEqualTo -1, str _ww2] call _check;

        private _cold = getArray (_pools >> "coldwar" >> "lighters");
        private _total = 0;
        { _total = _total + (_x select 1) } forEach _cold;
        private _refill = _cold select { (_x select 0) == "cigs_lighter_zippo" };
        private _share = if ( _refill isEqualTo [] || { _total <= 0 } ) then { -1 } else { (_refill select 0 select 1) / _total };
        [format ["pool coldwar: refillable lighter at about 1 percent (%1)", _share], _share > 0 && { _share <= 0.02 }] call _check;

        // ---------------------------------------------------------------- every era in config names a pool
        private _bad = [];
        {
            private _era = toLowerANSI getText (_x >> "cigs_era");
            if !( isClass (_pools >> _era) ) then { _bad pushBack format ["%1: %2", configName _x, _era]; };
        } forEach ( "isText (_x >> 'cigs_era')" configClasses (configFile >> "CfgFactionClasses") );
        {
            private _era = toLowerANSI getText (_x >> "era");
            if !( isClass (_pools >> _era) ) then { _bad pushBack format ["terrain %1: %2", configName _x, _era]; };
        } forEach ( "isText (_x >> 'era')" configClasses (configFile >> "cigs_terrainPacks") );
        ["every faction and terrain era names a pool", _bad isEqualTo [], str _bad] call _check;
        // the WW2 crews ride with WW2 factions: their era is ww2
        {
            private _faction = getText (_x >> "faction");
            if ( getArray (_x >> "cigs_lighters") isEqualTo [["cigs_matches_standard", 60], ["cigs_matches_storm", 40]] ) then {
                [format ["%1 (WW2 crew) is in a ww2 faction", configName _x], getText (configFile >> "CfgFactionClasses" >> _faction >> "cigs_era") == "ww2", _faction] call _check;
            };
        } forEach ( "isArray (_x >> 'cigs_lighters') && { getNumber (_x >> 'scope') isEqualTo 2 }" configClasses (configFile >> "CfgVehicles") );

        // ---------------------------------------------------------------- resolution order
        private _settings = [ "cigs_ai_set_aiCigs_lighterEra", "cigs_ai_set_aiCigs_configPresets_enable", "cigs_ai_set_aiCigs_terrainPresets_enable" ];
        private _savedSettings = _settings apply { [_x, "server"] call CBA_settings_fnc_get };
        private _savedVars = [ "cigs_aiCigs_era", "cigs_ai_compatFunctions" ] apply { missionNamespace getVariable _x };
        private _set = { params ["_setting", "_value"]; [_setting, _value, nil, "server"] call CBA_settings_fnc_set };

        private _group = createGroup [west, true];
        private _unit = _group createUnit ["B_Soldier_F", [-2500, -2500, 0], [], 0, "CAN_COLLIDE"];
        _unit disableAI "ALL";
        _unit allowDamage false;
        private _era = { [_unit] call cigs_ai_fnc_getLighterEra };
        private _default = ["modern", "vietnam"] select (missionNamespace getVariable ["cigs_isLoaded_SOG", false]);

        cigs_aiCigs_era = nil;
        cigs_ai_compatFunctions = [];
        ["cigs_ai_set_aiCigs_lighterEra", "auto"] call _set;
        ["cigs_ai_set_aiCigs_configPresets_enable", true] call _set;
        ["cigs_ai_set_aiCigs_terrainPresets_enable", true] call _set;
        ["default: nothing set (VR has no terrain era)", call _era, _default] call _equal;

        cigs_ai_compatFunctions = [{ createHashMapFromArray [["era", "coldwar"]] }];
        ["config presets: era of the compat", call _era, "coldwar"] call _equal;
        ["cigs_ai_set_aiCigs_configPresets_enable", false] call _set;
        ["config presets off: compat era ignored", call _era, _default] call _equal;
        ["cigs_ai_set_aiCigs_configPresets_enable", true] call _set;
        cigs_ai_compatFunctions = [{ createHashMapFromArray [["era", "nonsense"]] }];
        ["config presets: an era without a pool is skipped", call _era, _default] call _equal;
        cigs_ai_compatFunctions = [{ createHashMapFromArray [["era", "coldwar"]] }];

        ["cigs_ai_set_aiCigs_lighterEra", "ww2"] call _set;
        ["CBA setting beats the presets", call _era, "ww2"] call _equal;

        cigs_aiCigs_era = "Vietnam";
        ["API string beats the setting (any case)", call _era, "vietnam"] call _equal;
        cigs_aiCigs_era = createHashMapFromArray [["WEST", "modern"]];
        ["API per side: WEST", call _era, "modern"] call _equal;
        cigs_aiCigs_era = createHashMapFromArray [["EAST", "modern"]];
        ["API per side: WEST missing -> setting", call _era, "ww2"] call _equal;
        ["cigs_ai_set_aiCigs_lighterEra", "auto"] call _set;
        ["API per side: WEST missing, setting auto -> presets", call _era, "coldwar"] call _equal;

        // ---------------------------------------------------------------- live: the ww2 era hands out matches only
        cigs_aiCigs_era = "ww2";
        cigs_ai_compatFunctions = [];
        private _carried = [];
        for "_i" from 1 to 25 do {
            private _soldier = _group createUnit ["B_Soldier_F", [-2510 - 3 * _i, -2500, 0], [], 0, "CAN_COLLIDE"];
            _soldier disableAI "ALL";
            _soldier allowDamage false;
            { _soldier removeMagazines _x } forEach ( magazines _soldier select _isLighter );
            [_soldier, 20] call cigs_ai_fnc_addFireToUnit;
            _carried append ( magazines _soldier select _isLighter );
            deleteVehicle _soldier;
        };
        private _real = _carried select _isRealLighter;
        ["ww2 era: units got matches", _carried isNotEqualTo []] call _check;
        ["ww2 era: no lighters, only matches", _real isEqualTo [], str (_real arrayIntersect _real)] call _check;

        // cigs_lighters[] of the unit still beats the era
        cigs_ai_compatFunctions = [{ createHashMapFromArray [["lighters", ["cigs_lighter_cricket"]]] }];
        private _soldier = _group createUnit ["B_Soldier_F", [-2600, -2500, 0], [], 0, "CAN_COLLIDE"];
        { _soldier removeMagazines _x } forEach ( magazines _soldier select _isLighter );
        [_soldier, 20] call cigs_ai_fnc_addFireToUnit;
        private _own = magazines _soldier select _isLighter;
        ["cigs_lighters[] beats the ww2 era", _own isNotEqualTo [] && { _own findIf { _x != "cigs_lighter_cricket" } isEqualTo -1 }, str _own] call _check;
        deleteVehicle _soldier;

        // ---------------------------------------------------------------- restore
        { [_x, _savedSettings select _forEachIndex] call _set } forEach _settings;
        { missionNamespace setVariable [_x, _savedVars select _forEachIndex] } forEach [ "cigs_aiCigs_era", "cigs_ai_compatFunctions" ];
        deleteVehicle _unit;
        deleteGroup _group;
    }, 120]
]
