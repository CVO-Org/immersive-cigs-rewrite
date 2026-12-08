/*
* Author: Zorn
* Litter (#456): what's left when a unit stops smoking.
* - Config: every brand's stage-4 cigarette and cigar (facewear and NVG) has a butt with its model, picture, texture,
*   name and type.
* - Player: smoked to the last stage -> the brand's butt; stopped earlier -> the half-smoked cigarette. Each on the
*   ground or in the pocket, as the two settings say. No room in the pocket -> on the ground.
* - AI on the ground, unless their faction keeps its butts (cigs_keepButts: CTRG into the pocket, NATO on the ground);
*   vanishing (underwater, paying respect) leaves nothing.
* - On fire: a burned-up cigarette or cigar stays in the slot (facewear and NVG); vanishing still wins.
* - Server: the cap (oldest go first, 0 = no limit), a taken butt leaves the list, the lifetime (3 s in the test).
* - Field-strip: what each type leaves, the leftover items, one at a time and the chained action with its progress bar.
* Each case lights the cigarette through cigs_core_fnc_loopStart and puts it out with cigs_core_fnc_loopStop.
* About 30 seconds. The player's loadout and the two settings are restored.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["litter"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

// What's on the ground around _unit: weapon holders (a half-smoked cigarette) and butt objects (cigs_litter_buttObject)
cigs_test_fnc_litterLeftovers = {
    params ["_unit"];
    (_unit nearObjects ["WeaponHolder", 5]) + (_unit nearObjects ["cigs_litter_buttObject", 5])
};

// Lights _class in its slot on _unit, puts it out, and returns what's left: [slot, inventory, ground] - the slot's
// class, and the classes of interest (the smoked class, its butt) in the inventory and on the ground within 5 m
// (in weapon holders, or the item a butt object gives).
cigs_test_fnc_litterSmokeAndStop = {
    params ["_unit", "_class", ["_forceVanish", false]];
    private _isHmd = isClass (configFile >> "CfgWeapons" >> _class);
    private _butt = [_class] call cigs_litter_fnc_getButt;
    private _ofInterest = [_class, _butt] - [""];

    // what the last case left: deleteVehicle takes effect at the end of the frame, so wait until it's gone
    { deleteVehicle _x } forEach ([_unit] call cigs_test_fnc_litterLeftovers);
    [{ ([_unit] call cigs_test_fnc_litterLeftovers) isEqualTo [] }, 5] call autotest_fnc_waitFor;
    // removeItem one by one: removeItems on a CfgGlasses class pops up a "No entry" warning that holds the game
    { if (_x in _ofInterest) then { _unit removeItem _x } } forEach items _unit;
    if (_isHmd) then { _unit linkItem _class } else { _unit addGoggles _class };
    _unit setVariable ["cigs_isConsuming", false, true];

    [_unit, "SMOKE"] call cigs_core_fnc_loopStart;
    private _data = _unit getVariable "cigs_loopData";
    if (isNil "_data") exitWith { [["not lit"], [], []] };
    [_unit, _data, true, _forceVanish] call cigs_core_fnc_loopStop;

    private _slot = [goggles _unit, hmd _unit] select _isHmd;
    private _inv = items _unit select { _x in _ofInterest };
    private _ground = [];
    { _ground append ((itemCargo _x + weaponCargo _x) select { _x in _ofInterest }) } forEach (_unit nearObjects ["WeaponHolder", 5]);
    { _ground append ([_x getVariable ["cigs_item", ""]] select { _x in _ofInterest }) } forEach (_unit nearObjects ["cigs_litter_buttObject", 5]);
    [_slot, _inv, _ground]
};

[
    ["Config: every stage-4 smokable has a butt", {
        private _smokables = [];
        {
            private _root = _x;
            {
                if (
                    getNumber (_x >> "cigs_isSmokable") == 1
                    && { getNumber (_x >> "cigs_endStage") > 0 }
                    && { getNumber (_x >> "cigs_curStage") == getNumber (_x >> "cigs_endStage") }
                    && { configName _x find "cigs_" == 0 }
                ) then { _smokables pushBack [_root, configName _x] };
            } forEach ("getNumber (_x >> 'scope') > 0" configClasses (configFile >> _root));
        } forEach ["CfgGlasses", "CfgWeapons"];
        ["stage-4 smokables found", count _smokables > 50, count _smokables] call autotest_fnc_check;

        private _missing = [];
        private _bad = [];
        {
            _x params ["_root", "_class"];
            private _butt = [_class] call cigs_litter_fnc_getButt;
            if (_butt isEqualTo "") then { _missing pushBack _class; continue };
            private _cfg = configFile >> "CfgWeapons" >> _butt;
            private _problems = [];
            if !(getText (_cfg >> "cigs_type") in ["filter", "filterless", "papirosa", "cigar"]) then { _problems pushBack ("type " + getText (_cfg >> "cigs_type")) };
            if !(fileExists getText (_cfg >> "model")) then { _problems pushBack ("model " + getText (_cfg >> "model")) };
            if !(fileExists getText (_cfg >> "picture")) then { _problems pushBack ("picture " + getText (_cfg >> "picture")) };
            { if !(fileExists _x) then { _problems pushBack ("texture " + _x) } } forEach getArray (_cfg >> "hiddenSelectionsTextures");
            { if !(fileExists _x) then { _problems pushBack ("material " + _x) } } forEach getArray (_cfg >> "hiddenSelectionsMaterials");
            private _name = getText (_cfg >> "displayName");
            if (_name isEqualTo "" || { _name find "STR_" == 0 }) then { _problems pushBack ("name " + _name) };
            // the same shape: the butt model (data\butts\butt_<shape>_1.p3d) matches the smokable's stage-4 model
            private _fileOf = { private _parts = toLower _this splitString "\"; _parts select (count _parts - 1) };
            private _stage4 = getText (configFile >> _root >> _class >> "model") call _fileOf;
            private _shape = createHashMapFromArray [
                ["cig4.p3d", "filter"], ["cig_slim4.p3d", "slim"], ["cig_nofilter4.p3d", "filterless"],
                ["cig_papirosa4.p3d", "papirosa"], ["cigar4.p3d", "cigar"]
            ] getOrDefault [_stage4, "?"];
            if ((getText (_cfg >> "model") call _fileOf) != format ["butt_%1_1.p3d", _shape]) then {
                _problems pushBack format ["model %1 for %2", getText (_cfg >> "model"), _stage4]
            };
            if (_problems isNotEqualTo []) then { _bad pushBack [_butt, _problems] };
        } forEach _smokables;
        ["every stage-4 smokable has a butt", _missing, []] call autotest_fnc_checkEqual;
        ["every butt complete", _bad, []] call autotest_fnc_checkEqual;

        private _byType = createHashMap;
        { private _t = getText (configFile >> "CfgWeapons" >> ([_x select 1] call cigs_litter_fnc_getButt) >> "cigs_type"); _byType set [_t, (_byType getOrDefault [_t, 0]) + 1] } forEach _smokables;
        [format ["butts by type: %1", _byType]] call autotest_fnc_log;
        ["Belomorkanal is a papirosa", getText (configFile >> "CfgWeapons" >> "cigs_belomorkanal_butt" >> "cigs_type"), "papirosa"] call autotest_fnc_checkEqual;
        ["Lucky Strike is filterless", getText (configFile >> "CfgWeapons" >> "cigs_lucky_strike_butt" >> "cigs_type"), "filterless"] call autotest_fnc_checkEqual;
        ["the cigar's butt", "cigs_cigars_cigar4_nv" call cigs_litter_fnc_getButt, "cigs_cigars_butt"] call autotest_fnc_checkEqual;
        ["a half-smoked one has the same butt", "cigs_marlboro_cig2" call cigs_litter_fnc_getButt, "cigs_marlboro_butt"] call autotest_fnc_checkEqual;
        ["no butt for a class that isn't a smokable", "cigs_marlboro_cigpack" call cigs_litter_fnc_getButt, ""] call autotest_fnc_checkEqual;
        ["butts are hidden in the arsenal (scope 1)", getNumber (configFile >> "CfgWeapons" >> "cigs_marlboro_butt" >> "scope"), 1] call autotest_fnc_checkEqual;

        // the ground objects: four per shape, each a pickup object with its own model
        private _objects = [];
        {
            private _shape = _x;
            for "_n" from 1 to 4 do {
                private _cfg = configFile >> "CfgVehicles" >> format ["cigs_litter_butt_%1_%2", _shape, _n];
                if (!isClass _cfg || { !(configName _cfg isKindOf "cigs_base_pickupObject") } || { !fileExists getText (_cfg >> "model") }) then {
                    _objects pushBack configName _cfg;
                };
            };
        } forEach ["filter", "slim", "filterless", "papirosa", "cigar"];
        ["four ground objects per shape, pickup objects with a model", _objects, []] call autotest_fnc_checkEqual;
    }],

    ["Player: butt or half-smoked, ground or pocket", {
        if (!hasInterface) exitWith { ["needs a player"] call autotest_fnc_skip };
        waitUntil { !isNull player && { time > 1 } };

        private _unit = player;
        private _savedLoadout = getUnitLoadout _unit;
        private _savedSettings = ["cigs_litter_set_finished", "cigs_litter_set_halfSmoked"] apply { missionNamespace getVariable [_x, "GROUND"] };
        if (uniform _unit isEqualTo "") then { _unit forceAddUniform "U_B_CombatUniform_mcam" };
        removeHeadgear _unit;  // a helmet that covers the mouth would stop the cigarette at once

        private _set = { missionNamespace setVariable ["cigs_litter_set_finished", _this select 0]; missionNamespace setVariable ["cigs_litter_set_halfSmoked", _this select 1] };

        // [name, class, finished, halfSmoked, expected [slot, inventory, ground]]
        {
            _x params ["_name", "_class", "_finished", "_half", "_expected"];
            [_finished, _half] call _set;
            private _got = [_unit, _class] call cigs_test_fnc_litterSmokeAndStop;
            [_name, _got, _expected] call autotest_fnc_checkEqual;
        } forEach [
            ["finished, ground: the butt on the ground",           "cigs_marlboro_cig4",    "GROUND", "POCKET", ["", [], ["cigs_marlboro_butt"]]],
            ["finished, pocket: the butt in the inventory",        "cigs_marlboro_cig4",    "POCKET", "GROUND", ["", ["cigs_marlboro_butt"], []]],
            ["half-smoked, pocket: the cigarette in the inventory", "cigs_marlboro_cig1",   "GROUND", "POCKET", ["", ["cigs_marlboro_cig1"], []]],
            ["half-smoked, ground: the cigarette on the ground",   "cigs_marlboro_cig1",    "POCKET", "GROUND", ["", [], ["cigs_marlboro_cig1"]]],
            ["NVG slot, finished, pocket: the butt",               "cigs_lucky_strike_cig4_nv", "POCKET", "GROUND", ["", ["cigs_lucky_strike_butt"], []]],
            ["cigar, finished, pocket: the stub",                  "cigs_cigars_cigar4",    "POCKET", "GROUND", ["", ["cigs_cigars_butt"], []]],
            ["papirosa, finished, ground: the butt",               "cigs_belomorkanal_cig4", "GROUND", "GROUND", ["", [], ["cigs_belomorkanal_butt"]]]
        ];

        // the butt on the ground is an object of its own: a variant of its shape, the brand's texture, flat on the
        // ground in front of the unit, and taking it gives the butt back
        ["GROUND", "GROUND"] call _set;
        [_unit, "cigs_marlboro_cig4"] call cigs_test_fnc_litterSmokeAndStop;
        private _objects = _unit nearObjects ["cigs_litter_buttObject", 5];
        ["one butt object on the ground", count _objects, 1] call autotest_fnc_checkEqual;
        if (_objects isNotEqualTo []) then {
            private _object = _objects select 0;
            ["a filter variant", (typeOf _object) regexMatch "cigs_litter_butt_filter_[1-4]", true] call autotest_fnc_checkEqual;
            ["the brand's texture", toLower (getObjectTextures _object select 0) find "marlboro" > -1, true] call autotest_fnc_checkEqual;
            ["on the ground (ATL height)", (getPosATL _object select 2) < 0.05, true] call autotest_fnc_checkEqual;
            ["within 1 m of the unit", _object distance2D _unit < 1, true] call autotest_fnc_checkEqual;
            ["it gives the brand's butt", (_object call cigs_core_fnc_pickup_getItem) select 0, "cigs_marlboro_butt"] call autotest_fnc_checkEqual;
            [format ["butt object: %1 at %2, up %3", typeOf _object, getPosATL _object, vectorUp _object]] call autotest_fnc_log;
            { if (_x == "cigs_marlboro_butt") then { _unit removeItem _x } } forEach items _unit;
            ["taken: the server takes it", [_object, _unit] call cigs_core_fnc_pickup_take_server, true] call autotest_fnc_checkEqual;
            [{ "cigs_marlboro_butt" in items _unit }, 5] call autotest_fnc_waitFor;
            ["taken: the butt in the inventory", "cigs_marlboro_butt" in items _unit, true] call autotest_fnc_checkEqual;
            ["taken: the object is gone", isNull _object || { _object getVariable ["cigs_core_pickup_taken", false] }, true] call autotest_fnc_checkEqual;
        };

        // vanishing (underwater, burning, paying respect): nothing left
        ["POCKET", "POCKET"] call _set;
        ["vanish: nothing left", [_unit, "cigs_marlboro_cig4", true] call cigs_test_fnc_litterSmokeAndStop, ["", [], []]] call autotest_fnc_checkEqual;

        // no room in the pocket: on the ground
        removeUniform _unit; removeVest _unit; removeBackpack _unit;
        ["no room, pocket: on the ground", [_unit, "cigs_marlboro_cig4"] call cigs_test_fnc_litterSmokeAndStop, ["", [], ["cigs_marlboro_butt"]]] call autotest_fnc_checkEqual;

        // the event for other mods
        private _events = [];
        private _id = ["cigs_litter_smokingEnded", { _thisArgs pushBack (_this select [1, 3]) }, _events] call CBA_fnc_addEventHandlerArgs;
        _unit forceAddUniform "U_B_CombatUniform_mcam";
        [_unit, "cigs_marlboro_cig2"] call cigs_test_fnc_litterSmokeAndStop;
        ["cigs_litter_smokingEnded", _id] call CBA_fnc_removeEventHandler;
        ["event cigs_litter_smokingEnded: item, where, finished", _events, [["cigs_marlboro_cig2", "POCKET", false]]] call autotest_fnc_checkEqual;

        // restore
        { deleteVehicle _x } forEach ([_unit] call cigs_test_fnc_litterLeftovers);
        _savedSettings call _set;
        _unit setUnitLoadout _savedLoadout;
    }, 60],

    ["AI: always on the ground", {
        private _savedSettings = ["cigs_litter_set_finished", "cigs_litter_set_halfSmoked"] apply { missionNamespace getVariable [_x, "GROUND"] };
        missionNamespace setVariable ["cigs_litter_set_finished", "POCKET"];
        missionNamespace setVariable ["cigs_litter_set_halfSmoked", "POCKET"];

        private _group = createGroup [west, true];
        private _unit = _group createUnit ["B_Soldier_F", (getPos player) vectorAdd [30, 30, 0], [], 0, "CAN_COLLIDE"];
        _unit disableAI "ALL";
        removeHeadgear _unit;
        [{ alive _unit }, 5] call autotest_fnc_waitFor;

        ["AI, finished: the butt on the ground, pocket setting ignored", [_unit, "cigs_marlboro_cig4"] call cigs_test_fnc_litterSmokeAndStop, ["", [], ["cigs_marlboro_butt"]]] call autotest_fnc_checkEqual;
        ["AI, half-smoked: on the ground", [_unit, "cigs_marlboro_cig1"] call cigs_test_fnc_litterSmokeAndStop, ["", [], ["cigs_marlboro_cig1"]]] call autotest_fnc_checkEqual;

        { deleteVehicle _x } forEach ([_unit] call cigs_test_fnc_litterLeftovers);
        deleteVehicle _unit;
        missionNamespace setVariable ["cigs_litter_set_finished", _savedSettings select 0];
        missionNamespace setVariable ["cigs_litter_set_halfSmoked", _savedSettings select 1];
    }, 30],

    ["Server: cap and lifetime of the butts on the ground", {
        if (!isServer) exitWith { ["needs the server"] call autotest_fnc_skip };
        private _unit = player;
        private _names = ["cigs_litter_set_maxButts", "cigs_litter_set_lifetime"];
        private _saved = _names apply { missionNamespace getVariable [_x, 0] };
        private _drop = { [_unit, "cigs_marlboro_butt"] call cigs_litter_fnc_dropButt };
        { deleteVehicle _x } forEach ([_unit] call cigs_test_fnc_litterLeftovers);
        [{ ([_unit] call cigs_test_fnc_litterLeftovers) isEqualTo [] }, 5] call autotest_fnc_waitFor;
        call cigs_litter_fnc_cleanUp;

        // cap 3, no lifetime: the two oldest of five go
        missionNamespace setVariable ["cigs_litter_set_maxButts", 3];
        missionNamespace setVariable ["cigs_litter_set_lifetime", 0];
        private _butts = [];
        for "_i" from 1 to 5 do { _butts pushBack (call _drop) };
        [{ isNull (_butts select 1) }, 5] call autotest_fnc_waitFor;
        ["cap 3: the two oldest are gone", _butts apply { isNull _x }, [true, true, false, false, false]] call autotest_fnc_checkEqual;
        ["cap 3: three in the list", count cigs_litter_butts, 3] call autotest_fnc_checkEqual;

        // one taken: it leaves the list, the others stay
        deleteVehicle (_butts select 2);
        [{ isNull (_butts select 2) }, 5] call autotest_fnc_waitFor;
        call cigs_litter_fnc_cleanUp;
        ["taken: two in the list", count cigs_litter_butts, 2] call autotest_fnc_checkEqual;

        // cap 0: no limit
        missionNamespace setVariable ["cigs_litter_set_maxButts", 0];
        for "_i" from 1 to 3 do { _butts pushBack (call _drop) };
        call cigs_litter_fnc_cleanUp;
        ["cap 0: no limit, five in the list", count cigs_litter_butts, 5] call autotest_fnc_checkEqual;

        // lifetime 3 seconds (0.05 minutes): still there at once, gone after it
        missionNamespace setVariable ["cigs_litter_set_lifetime", 0.05];
        ["lifetime: nothing removed at once", call cigs_litter_fnc_cleanUp, 0] call autotest_fnc_checkEqual;
        uiSleep 3.5;
        // the 10 s timer may have been first, so count what's left rather than what this call removed
        call cigs_litter_fnc_cleanUp;
        ["lifetime: the list is empty after 3 s", count cigs_litter_butts, 0] call autotest_fnc_checkEqual;
        [{ ([_unit] call cigs_test_fnc_litterLeftovers) isEqualTo [] }, 5] call autotest_fnc_waitFor;
        ["lifetime: nothing left on the ground", count ([_unit] call cigs_test_fnc_litterLeftovers), 0] call autotest_fnc_checkEqual;

        // restore
        { deleteVehicle _x } forEach ([_unit] call cigs_test_fnc_litterLeftovers);
        { missionNamespace setVariable [_x, _saved select _forEachIndex] } forEach _names;
        [{ ([_unit] call cigs_test_fnc_litterLeftovers) isEqualTo [] }, 5] call autotest_fnc_waitFor;
        call cigs_litter_fnc_cleanUp;
    }, 40],

    ["Burned-up: on fire, a charred one stays in the slot", {
        // the four classes: hidden, not smokable, with model and picture
        private _bad = [];
        {
            _x params ["_root", "_class"];
            private _cfg = configFile >> _root >> _class;
            if (
                !isClass _cfg
                || { getNumber (_cfg >> "scope") != 1 }
                || { getNumber (_cfg >> "cigs_isSmokable") == 1 }
                || { getNumber (_cfg >> "cigs_isBurned") != 1 }
                || { !fileExists getText (_cfg >> "model") }
                || { !fileExists getText (_cfg >> "picture") }
            ) then { _bad pushBack _class };
        } forEach [
            ["CfgGlasses", "cigs_litter_burnedCig"], ["CfgGlasses", "cigs_litter_burnedCigar"],
            ["CfgWeapons", "cigs_litter_burnedCig_nv"], ["CfgWeapons", "cigs_litter_burnedCigar_nv"]
        ];
        ["burned-up items complete", _bad, []] call autotest_fnc_checkEqual;

        if (!hasInterface) exitWith { ["the rest needs a player"] call autotest_fnc_skip };
        private _unit = player;
        private _savedLoadout = getUnitLoadout _unit;
        private _savedFire = _unit getVariable ["ace_fire_intensity", 0];
        if (uniform _unit isEqualTo "") then { _unit forceAddUniform "U_B_CombatUniform_mcam" };

        // what smoking_stop reads to know the unit is on fire
        _unit setVariable ["ace_fire_intensity", 1];
        ["cigarette, facewear: burned-up in the slot, nothing else", [_unit, "cigs_marlboro_cig2"] call cigs_test_fnc_litterSmokeAndStop, ["cigs_litter_burnedCig", [], []]] call autotest_fnc_checkEqual;
        ["finished cigarette: burned-up, no butt", [_unit, "cigs_marlboro_cig4"] call cigs_test_fnc_litterSmokeAndStop, ["cigs_litter_burnedCig", [], []]] call autotest_fnc_checkEqual;
        removeGoggles _unit;
        ["cigar, NVG slot: burned-up cigar", [_unit, "cigs_cigars_cigar2_nv"] call cigs_test_fnc_litterSmokeAndStop, ["cigs_litter_burnedCigar_nv", [], []]] call autotest_fnc_checkEqual;
        _unit unlinkItem hmd _unit;
        ["vanish wins over fire: nothing left", [_unit, "cigs_marlboro_cig2", true] call cigs_test_fnc_litterSmokeAndStop, ["", [], []]] call autotest_fnc_checkEqual;

        _unit setVariable ["ace_fire_intensity", _savedFire];
        { deleteVehicle _x } forEach ([_unit] call cigs_test_fnc_litterLeftovers);
        _unit setUnitLoadout _savedLoadout;
    }, 30],

    ["AI that keep their butts (cigs_keepButts)", {
        ["CTRG keep their butts", getNumber (configFile >> "CfgFactionClasses" >> "BLU_CTRG_F" >> "cigs_keepButts"), 1] call autotest_fnc_checkEqual;
        ["Viper keep their butts", getNumber (configFile >> "CfgFactionClasses" >> "OPF_V_F" >> "cigs_keepButts"), 1] call autotest_fnc_checkEqual;
        ["Spetsnaz keep their butts", getNumber (configFile >> "CfgFactionClasses" >> "OPF_R_F" >> "cigs_keepButts"), 1] call autotest_fnc_checkEqual;
        ["NATO drop theirs", getNumber (configFile >> "CfgFactionClasses" >> "BLU_F" >> "cigs_keepButts"), 0] call autotest_fnc_checkEqual;

        // a CTRG soldier: finished and half-smoked go into the pocket; a NATO rifleman still drops them
        private _ctrg = "getText (_x >> 'faction') == 'BLU_CTRG_F' && { getNumber (_x >> 'scope') == 2 } && { configName _x isKindOf 'CAManBase' }" configClasses (configFile >> "CfgVehicles");
        if (_ctrg isEqualTo []) exitWith { ["no CTRG unit class"] call autotest_fnc_skip };
        private _group = createGroup [west, true];
        private _sf = _group createUnit [configName (_ctrg select 0), (getPos player) vectorAdd [30, -30, 0], [], 0, "CAN_COLLIDE"];
        private _rifleman = _group createUnit ["B_Soldier_F", (getPos player) vectorAdd [34, -30, 0], [], 0, "CAN_COLLIDE"];
        { _x disableAI "ALL"; removeHeadgear _x; removeGoggles _x } forEach [_sf, _rifleman];
        [{ alive _sf && { alive _rifleman } }, 5] call autotest_fnc_waitFor;
        [format ["CTRG unit: %1", typeOf _sf]] call autotest_fnc_log;

        ["keepsButts: CTRG", _sf call cigs_litter_fnc_keepsButts, true] call autotest_fnc_checkEqual;
        ["keepsButts: NATO", _rifleman call cigs_litter_fnc_keepsButts, false] call autotest_fnc_checkEqual;
        ["CTRG, finished: the butt in the pocket", [_sf, "cigs_marlboro_cig4"] call cigs_test_fnc_litterSmokeAndStop, ["", ["cigs_marlboro_butt"], []]] call autotest_fnc_checkEqual;
        ["CTRG, half-smoked: in the pocket", [_sf, "cigs_marlboro_cig1"] call cigs_test_fnc_litterSmokeAndStop, ["", ["cigs_marlboro_cig1"], []]] call autotest_fnc_checkEqual;
        ["NATO, finished: on the ground", [_rifleman, "cigs_marlboro_cig4"] call cigs_test_fnc_litterSmokeAndStop, ["", [], ["cigs_marlboro_butt"]]] call autotest_fnc_checkEqual;

        { { deleteVehicle _x } forEach ([_x] call cigs_test_fnc_litterLeftovers); deleteVehicle _x } forEach [_sf, _rifleman];
    }, 30],

    ["Field-strip: what's left, the items, the action", {
        // what each type leaves
        ["filter: a filter", "cigs_marlboro_butt" call cigs_litter_fnc_getLeftover, [true, "cigs_litter_strippedFilter"]] call autotest_fnc_checkEqual;
        ["slim: a filter", "cigs_virginia_slims_butt" call cigs_litter_fnc_getLeftover, [true, "cigs_litter_strippedFilter"]] call autotest_fnc_checkEqual;
        ["papirosa: the tube", "cigs_belomorkanal_butt" call cigs_litter_fnc_getLeftover, [true, "cigs_litter_strippedTube"]] call autotest_fnc_checkEqual;
        ["filterless: nothing", "cigs_lucky_strike_butt" call cigs_litter_fnc_getLeftover, [true, ""]] call autotest_fnc_checkEqual;
        ["cigar: can't be stripped", "cigs_cigars_butt" call cigs_litter_fnc_getLeftover, [false, ""]] call autotest_fnc_checkEqual;
        ["not a butt: can't be stripped", "cigs_marlboro_cig2" call cigs_litter_fnc_getLeftover, [false, ""]] call autotest_fnc_checkEqual;

        // the leftover items: model, picture, name, hidden in the arsenal
        private _bad = [];
        {
            private _cfg = configFile >> "CfgWeapons" >> _x;
            if (
                !isClass _cfg
                || { !fileExists getText (_cfg >> "model") }
                || { !fileExists getText (_cfg >> "picture") }
                || { getText (_cfg >> "displayName") isEqualTo "" }
                || { getNumber (_cfg >> "scope") != 1 }
            ) then { _bad pushBack _x };
        } forEach ["cigs_litter_strippedFilter", "cigs_litter_strippedTube"];
        ["leftover items complete", _bad, []] call autotest_fnc_checkEqual;

        if (!hasInterface) exitWith { ["the rest needs a player"] call autotest_fnc_skip };
        private _unit = player;
        private _savedLoadout = getUnitLoadout _unit;
        private _ofInterest = ["cigs_marlboro_butt", "cigs_belomorkanal_butt", "cigs_lucky_strike_butt", "cigs_cigars_butt", "cigs_litter_strippedFilter", "cigs_litter_strippedTube"];
        private _count = { params ["_class"]; { _x == _class } count items _unit };
        { if (_x in _ofInterest) then { _unit removeItem _x } } forEach items _unit;
        if (uniform _unit isEqualTo "") then { _unit forceAddUniform "U_B_CombatUniform_mcam" };

        // one at a time, without the progress bar
        private _events = [];
        private _id = ["cigs_litter_fieldStripped", { _thisArgs pushBack (_this select [1, 2]) }, _events] call CBA_fnc_addEventHandlerArgs;
        { _unit addItem _x } forEach ["cigs_marlboro_butt", "cigs_belomorkanal_butt", "cigs_lucky_strike_butt", "cigs_cigars_butt"];
        ["filter butt stripped", [_unit, "cigs_marlboro_butt"] call cigs_litter_fnc_fieldStripOne, true] call autotest_fnc_checkEqual;
        ["papirosa butt stripped", [_unit, "cigs_belomorkanal_butt"] call cigs_litter_fnc_fieldStripOne, true] call autotest_fnc_checkEqual;
        ["filterless butt stripped", [_unit, "cigs_lucky_strike_butt"] call cigs_litter_fnc_fieldStripOne, true] call autotest_fnc_checkEqual;
        ["cigar butt refused", [_unit, "cigs_cigars_butt"] call cigs_litter_fnc_fieldStripOne, false] call autotest_fnc_checkEqual;
        ["a butt you don't have: refused", [_unit, "cigs_marlboro_butt"] call cigs_litter_fnc_fieldStripOne, false] call autotest_fnc_checkEqual;
        ["inventory: butts gone, cigar butt kept, a filter and a tube", ["cigs_marlboro_butt", "cigs_belomorkanal_butt", "cigs_lucky_strike_butt", "cigs_cigars_butt", "cigs_litter_strippedFilter", "cigs_litter_strippedTube"] apply { [_x] call _count }, [0, 0, 0, 1, 1, 1]] call autotest_fnc_checkEqual;
        ["event cigs_litter_fieldStripped: butt, leftover", _events, [["cigs_marlboro_butt", "cigs_litter_strippedFilter"], ["cigs_belomorkanal_butt", "cigs_litter_strippedTube"], ["cigs_lucky_strike_butt", ""]]] call autotest_fnc_checkEqual;
        ["cigs_litter_fieldStripped", _id] call CBA_fnc_removeEventHandler;

        // the action: a progress bar per butt, then the next one; the cigar butt stays
        for "_i" from 1 to 2 do { _unit addItem "cigs_marlboro_butt" };
        _unit addItem "cigs_belomorkanal_butt";
        [_unit, "cigs_marlboro_butt"] call cigs_litter_fnc_fieldStrip;
        [{ ["cigs_marlboro_butt", "cigs_belomorkanal_butt"] findIf { [_x] call _count > 0 } == -1 }, 12] call autotest_fnc_waitFor;
        ["action: every butt stripped, one after the other", ["cigs_marlboro_butt", "cigs_belomorkanal_butt", "cigs_litter_strippedFilter", "cigs_litter_strippedTube", "cigs_cigars_butt"] apply { [_x] call _count }, [0, 0, 3, 2, 1]] call autotest_fnc_checkEqual;

        _unit setUnitLoadout _savedLoadout;
    }, 40]
]
