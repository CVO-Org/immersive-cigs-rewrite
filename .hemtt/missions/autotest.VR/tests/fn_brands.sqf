/*
* Author: Zorn
* Brands: the config of every pack and its cigarettes (files exist, every burn stage exists), and for the newest brands
* the whole chain on the player: take a cigarette from the pack, light it, burn through every stage, drop the butt.
* Smoking runs at a high frequency setting, so a cigarette takes about 20 s. The player's facewear, NVG and the
* setting are restored. About 2 minutes.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["brands"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

// the brands that get the live test: new ones, and Morley as the known-good reference
#define LIVE_BRANDS ["belomorkanal", "capstan", "egipskie", "fdgo_flecktarn", "hatamen", "morley", "prima", "samsun", "tyomies", "virginia_slims"]

// the class of the next burn stage, the same way the smoking loop builds it (fn_loop.sqf)
cigs_test_fnc_nextStage = {
    params ["_class", "_stage"];
    private _array = _class splitString "_";
    private _n = count _array;
    private _i = if (_array select -1 isEqualTo "nv") then { _n - 2 } else { _n - 1 };
    _array set [_i, (_array select _i trim [str _stage, 2]) + str (_stage + 1)];
    _array joinString "_"
};

// a path from the config as the engine reads it; paths without an extension are .paa (pictures) or .p3d (models)
cigs_test_fnc_fileOk = {
    params ["_path", "_ext"];
    if (_path isEqualTo "") exitWith { false };
    if (_path select [0, 1] isEqualTo toString [92]) then { _path = _path select [1]; };
    if !("." in (_path select [count _path - 5])) then { _path = _path + _ext; };
    fileExists _path
};

private _tests = [
    ["Config: every pack, its cigarettes and their files", {
        private _packs = "getNumber (_x >> 'cigs_isPack') == 1 && { getNumber (_x >> 'scope') == 2 }" configClasses (configFile >> "CfgMagazines");
        ["packs found", count _packs > 40, count _packs] call autotest_fnc_check;

        private _problems = [];
        private _items = 0;
        {
            private _pack = configName _x;
            if !([getText (_x >> "model"), ".p3d"] call cigs_test_fnc_fileOk) then { _problems pushBack (_pack + ": model " + getText (_x >> "model")) };
            if !([getText (_x >> "picture"), ".paa"] call cigs_test_fnc_fileOk) then { _problems pushBack (_pack + ": picture " + getText (_x >> "picture")) };

            {
                _x params ["_property", "_root"];
                private _entry = _pack call { configFile >> "CfgMagazines" >> _this >> _property };
                private _classes = if (isArray _entry) then { getArray _entry } else { [getText _entry] };
                {
                    private _class = _x;
                    private _cfg = _root >> _class;
                    if !(isClass _cfg) then { _problems pushBack format ["%1: %2 %3 missing", _pack, _property, _class]; continue };
                    private _endStage = getNumber (_cfg >> "cigs_endStage");
                    for "_stage" from getNumber (_cfg >> "cigs_curStage") to _endStage do {
                        _items = _items + 1;
                        if !(isClass _cfg) exitWith { _problems pushBack format ["%1: stage %2 missing (%3)", _pack, _stage, _class] };
                        private _model = getText (_cfg >> "model");
                        private _picture = getText (_cfg >> "picture");
                        if !([_model, ".p3d"] call cigs_test_fnc_fileOk) then { _problems pushBack format ["%1: model %2", _class, _model] };
                        if !([_picture, ".paa"] call cigs_test_fnc_fileOk) then { _problems pushBack format ["%1: picture %2", _class, _picture] };
                        {
                            if !([_x, ".paa"] call cigs_test_fnc_fileOk) then { _problems pushBack format ["%1: texture %2", _class, _x] };
                        } forEach (getArray (_cfg >> "hiddenSelectionsTextures") select { _x isNotEqualTo "" });
                        if (_stage < _endStage) then {
                            _class = [_class, _stage] call cigs_test_fnc_nextStage;
                            _cfg = _root >> _class;
                        };
                    };
                } forEach (_classes select { _x isNotEqualTo "" });
            } forEach [
                ["cigs_item_glasses", configFile >> "CfgGlasses"],
                ["cigs_item_hmd", configFile >> "CfgWeapons"]
            ];

            private _holder = configFile >> "CfgVehicles" >> ((_pack select [0, count _pack - 4]) + "packItem");
            if (_pack select [count _pack - 4] isEqualTo "pack" && { !isClass _holder }) then { _problems pushBack (_pack + ": no ground item " + configName _holder) };
        } forEach _packs;

        ["items checked", _items > 400, _items] call autotest_fnc_check;
        ["no missing classes or files", _problems, []] call autotest_fnc_checkEqual;
    }]
];

{
    private _brand = _x;
    _tests pushBack [format ["Player: %1 from the pack to the butt", _brand], compile format ['
        private _brand = %1;
        private _pack = "cigs_" + _brand + "_cigpack";
        if !(isClass (configFile >> "CfgMagazines" >> _pack)) exitWith { [_pack + " not loaded"] call autotest_fnc_skip };
        if (!hasInterface) exitWith { ["needs a player"] call autotest_fnc_skip };
        waitUntil { !isNull player && { time > 1 } };

        private _unit = player;
        private _saved = [goggles _unit, hmd _unit, missionNamespace getVariable ["cigs_core_set_smoking_frequency", 1], headgear _unit];
        removeGoggles _unit;
        if (hmd _unit isNotEqualTo "") then { _unit unlinkItem hmd _unit };
        removeHeadgear _unit;  // a helmet that covers the mouth would send the cigarette to the inventory
        _unit setVariable ["cigs_isConsuming", false, true];
        _unit setVariable ["cigs_loopData", nil];

        _unit addMagazine _pack;
        private _count = { _x select 0 isEqualTo _pack } count magazinesAmmoFull _unit;
        ["pack in the inventory", _count >= 1, _count] call autotest_fnc_check;
        private _full = getNumber (configFile >> "CfgMagazines" >> _pack >> "count");

        [_unit, _pack] call cigs_core_fnc_takeFromPack;
        private _cig0 = getText (configFile >> "CfgMagazines" >> _pack >> "cigs_item_glasses");
        ["cigarette in the mouth", goggles _unit, _cig0] call autotest_fnc_checkEqual;
        private _left = magazinesAmmoFull _unit select { _x select 0 isEqualTo _pack } apply { _x select 1 };
        ["one cigarette less in the pack", _full - 1 in _left, _left] call autotest_fnc_check;

        missionNamespace setVariable ["cigs_core_set_smoking_frequency", 40];
        [_unit, true] call cigs_core_fnc_start_cig;
        private _lit = [{ _unit getVariable ["cigs_isConsuming", false] isEqualTo "SMOKE" }, 10] call autotest_fnc_waitFor;
        ["lit", _lit] call autotest_fnc_check;

        // every class the mouth holds until the cigarette is gone
        private _seen = [goggles _unit];
        private _gone = [{
            private _now = goggles _unit;
            if (_now isNotEqualTo "" && { !(_now in _seen) }) then { _seen pushBack _now };
            _unit getVariable ["cigs_isConsuming", false] isEqualTo false
        }, 150] call autotest_fnc_waitFor;
        ["burnt down and stopped", _gone] call autotest_fnc_check;

        private _expected = [_cig0];
        private _end = getNumber (configFile >> "CfgGlasses" >> _cig0 >> "cigs_endStage");
        for "_s" from 0 to _end - 1 do { _expected pushBack ([_expected select -1, _s] call cigs_test_fnc_nextStage) };
        ["every burn stage in order", _seen, _expected] call autotest_fnc_checkEqual;
        [{ goggles _unit isEqualTo "" }, 10] call autotest_fnc_waitFor;
        ["mouth empty afterwards", goggles _unit, ""] call autotest_fnc_checkEqual;

        // restore
        missionNamespace setVariable ["cigs_core_set_smoking_frequency", _saved select 2];
        _unit removeMagazines _pack;
        removeGoggles _unit;
        if ((_saved select 0) isNotEqualTo "") then { _unit addGoggles (_saved select 0) };
        if ((_saved select 1) isNotEqualTo "") then { _unit linkItem (_saved select 1) };
        if ((_saved select 3) isNotEqualTo "") then { _unit addHeadgear (_saved select 3) };
    ', str _brand], 200];
} forEach LIVE_BRANDS;

_tests
