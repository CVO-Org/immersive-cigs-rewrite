/*
* Author: Zorn
* The new lighter models and the matchbook (#464): config and files of the disposable lighters, the Storm Matches and the
* matchbook; lighting a cigarette with each of them; their pickup objects (textures, resting on the ground, take); and
* in-game screenshots of all lighters and matches on the ground. The screenshots land in
* <profile>\Screenshots\cigs_lighters\. About 40 seconds; the player's gear is restored.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["lighterModels"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

[
    ["Config: models, icons, the matchbook, Storm Matches", {
        private _cfgMag = configFile >> "CfgMagazines";
        private _exists = { params ["_p"]; fileExists _p || { fileExists (_p + ".p3d") } };

        private _models = [
            ["cigs_lighter_cheap", "\zrn\cigs\addons\core\data\lighter_disposable\disposable.p3d"],
            ["cigs_lighter_cricket", "\zrn\cigs\addons\core\data\lighter_disposable\disposable_cricket.p3d"],
            ["cigs_matches_hunting", "\zrn\cigs\addons\core\data\matches_storm\matches_storm.p3d"],
            ["cigs_matchbook", "\zrn\cigs\addons\core\data\matchbook\matchbook.p3d"],
            ["cigs_lighter", "\zrn\cigs\addons\core\data\lighter\lighter.p3d"],
            ["cigs_matches", "\zrn\cigs\addons\core\data\matches\matches.p3d"]
        ];
        {
            _x params ["_class", "_model"];
            [format ["%1 model", _class], toLower getText (_cfgMag >> _class >> "model"), toLower _model] call autotest_fnc_checkEqual;
            [format ["%1 model file exists", _class], [getText (_cfgMag >> _class >> "model")] call _exists] call autotest_fnc_check;
            [format ["%1 icon exists", _class], fileExists getText (_cfgMag >> _class >> "picture"), getText (_cfgMag >> _class >> "picture")] call autotest_fnc_check;
        } forEach _models;

        private _book = _cfgMag >> "cigs_matchbook";
        ["matchbook is a lighter", getNumber (_book >> "cigs_isLighter"), 1] call autotest_fnc_checkEqual;
        ["matchbook placeable (scope 2)", getNumber (_book >> "scope"), 2] call autotest_fnc_checkEqual;
        ["matchbook count", getNumber (_book >> "count"), 6] call autotest_fnc_checkEqual;
        ["matchbook is very light", getNumber (_book >> "mass") <= 0.25, getNumber (_book >> "mass")] call autotest_fnc_check;
        ["matchbook uses the match sounds", getArray (_book >> "cigs_LighterSound") isEqualTo getArray (_cfgMag >> "cigs_matches" >> "cigs_LighterSound")] call autotest_fnc_check;
        ["matchbook has a name", getText (_book >> "displayName"), localize "STR_cigs_core_matchbook"] call autotest_fnc_checkEqual;
        ["matchbook in the lighter list", "cigs_matchbook" in (["LIGHTERS"] call cigs_core_fnc_getAllItems)] call autotest_fnc_check;

        ["Storm Matches: classname kept, new name", getText (_cfgMag >> "cigs_matches_hunting" >> "displayName"), localize "STR_cigs_core_matches_hunting"] call autotest_fnc_checkEqual;
        ["Storm Matches: English name", localize "STR_cigs_core_matches_hunting" in ["Storm Matches", "Allumettes tempête", "Sturmstreichhölzer", "ストームマッチ"]] call autotest_fnc_check;
        ["Storm Matches: count 6", getNumber (_cfgMag >> "cigs_matches_hunting" >> "count"), 6] call autotest_fnc_checkEqual;

        private _holder = configFile >> "CfgVehicles" >> "cigs_matchbookItem";
        ["matchbook weapon holder exists, hidden", isClass _holder && { getNumber (_holder >> "scope") == 1 }] call autotest_fnc_check;
        ["matchbook weapon holder holds the matchbook", getText (_holder >> "TransportMagazines" >> "cigs_matchbook" >> "magazine"), "cigs_matchbook"] call autotest_fnc_checkEqual;
        ["matchbook pickup object in CfgPatches units", "cigs_matchbookObject" in getArray (configFile >> "CfgPatches" >> "cigs_base" >> "units")] call autotest_fnc_check;
    }],

    ["Light a cigarette with each new lighter", {
        if (!hasInterface) exitWith { ["needs a player"] call autotest_fnc_skip };
        waitUntil { !isNull player && { time > 1 } };
        uiSleep 1;

        private _unit = player;
        private _cig = "cigs_morley_cig0";
        private _isLighter = { getNumber (configFile >> "CfgMagazines" >> _this >> "cigs_isLighter") == 1 };
        private _savedGoggles = goggles _unit;
        private _savedLighters = magazinesAmmoFull _unit select { (_x select 0) call _isLighter } apply { [_x select 0, _x select 1] };
        private _savedChance = missionNamespace getVariable ["cigs_core_set_effect_combustion_chance", 0];
        missionNamespace setVariable ["cigs_core_set_effect_combustion_chance", 0];
        private _addedUniform = false;
        if (uniform _unit isEqualTo "") then { _unit forceAddUniform "U_B_CombatUniform_mcam"; _addedUniform = true };

        private _ammo = {
            params ["_class"];
            private _n = 0;
            { if ((_x select 0) isEqualTo _class) then { _n = _n + (_x select 1) } } forEach magazinesAmmoFull _unit;
            _n
        };
        private _stop = {
            private _data = _unit getVariable "cigs_loopData";
            if (!isNil "_data") then { [_unit, _data, true, true] call cigs_core_fnc_loopStop };
            _unit setVariable ["cigs_isConsuming", false, true];
            _unit setVariable ["cigs_loopData", nil];
        };

        {
            private _lighter = _x;
            call _stop;
            removeGoggles _unit;
            { if (_x call _isLighter) then { _unit removeMagazine _x } } forEach magazines _unit;
            _unit setVariable ["cigs_core_lightSources", nil];
            _unit addMagazine _lighter;
            _unit addGoggles _cig;
            private _sources = [_unit, false] call cigs_core_fnc_getLightSources;
            private _i = _sources findIf { (_x select 1) isEqualTo _lighter };
            [format ["%1: offered as a source", _lighter], _i > -1, str (_sources apply { _x select 1 })] call autotest_fnc_check;
            if (_i < 0) then { continue };
            private _before = [_lighter] call _ammo;
            [_unit, _sources select _i] call cigs_core_fnc_lightWith;
            private _lit = [{ _unit getVariable ["cigs_isConsuming", false] isEqualTo "SMOKE" }, 10] call autotest_fnc_waitFor;
            [format ["%1: lit", _lighter], _lit] call autotest_fnc_check;
            [format ["%1: one use", _lighter], [_lighter] call _ammo, _before - 1] call autotest_fnc_checkEqual;
        } forEach ["cigs_matchbook", "cigs_matches_hunting", "cigs_lighter_cheap", "cigs_lighter_cricket"];

        // ---------------------------------------------------------------- restore
        call _stop;
        removeGoggles _unit;
        { if (_x call _isLighter) then { _unit removeMagazine _x } } forEach magazines _unit;
        { _unit addMagazine _x } forEach _savedLighters;
        if (_savedGoggles isNotEqualTo "") then { _unit addGoggles _savedGoggles };
        if (_addedUniform) then { removeUniform _unit };
        _unit setVariable ["cigs_core_lightSources", nil];
        missionNamespace setVariable ["cigs_core_set_effect_combustion_chance", _savedChance];
    }, 90],

    ["Pickup objects: textures, on the ground, take", {
        waitUntil { !isNull player && { time > 1 } };
        private _unit = player;
        private _loadout = getUnitLoadout _unit;
        if (uniform _unit isEqualTo "") then { _unit forceAddUniform "U_B_CombatUniform_mcam" };

        private _objects = ["cigs_lighter_cheapObject", "cigs_lighter_cricketObject", "cigs_matches_huntingObject", "cigs_matchbookObject"];

        // the disposable lighters: one model, the body's texture from config
        {
            _x params ["_class", "_tex"];
            private _obj = createVehicle [_class, _unit getPos [3, getDir _unit], [], 0, "CAN_COLLIDE"];
            [format ["%1 texture", _class], getObjectTextures _obj apply { toLower _x }, [_tex]] call autotest_fnc_checkEqual;
            deleteVehicle _obj;
        } forEach [
            ["cigs_lighter_cheapObject", "zrn\cigs\addons\core\data\lighter_disposable\disposable_green_co.paa"],
            ["cigs_lighter_cricketObject", "zrn\cigs\addons\core\data\lighter_disposable\disposable_orange_co.paa"]
        ];

        // placed at ground height: the model's bottom at its origin, standing on the ground, a geometry to hit
        {
            private _obj = createVehicle [_x, [0, 0, 0], [], 0, "CAN_COLLIDE"];
            _obj setPosATL (_unit getPos [3, getDir _unit]);
            uiSleep 0.3;
            private _bb = boundingBoxReal _obj;
            private _bottom = (_bb select 0) select 2;
            [format ["%1: model bottom at the origin", _x], abs _bottom < 0.002, format ["%1 mm", _bottom * 1000]] call autotest_fnc_check;
            [format ["%1: standing on the ground", _x], abs ((getPosATL _obj) select 2) < 0.01, format ["%1 m", (getPosATL _obj) select 2]] call autotest_fnc_check;
            private _height = ((_bb select 1) select 2) - _bottom;
            [format ["%1: small and flat (under 3 cm tall)", _x], _height > 0.003 && { _height < 0.03 }, format ["%1 mm", _height * 1000]] call autotest_fnc_check;
            private _hits = lineIntersectsSurfaces [_obj modelToWorldWorld [0, 0, 0.2], _obj modelToWorldWorld [0, 0, 0.002], objNull, objNull, true, 1, "GEOM", "NONE"];
            [format ["%1: geometry LOD hit from above", _x], _hits findIf { (_x select 2) isEqualTo _obj } > -1, str _hits] call autotest_fnc_check;
            deleteVehicle _obj;
        } forEach _objects;

        // take each: the object goes, the full item comes
        {
            private _class = _x;
            private _item = getText (configFile >> "CfgVehicles" >> _class >> "cigs_item");
            _unit removeMagazines _item;
            private _obj = createVehicle [_class, _unit getPos [2, getDir _unit], [], 0, "CAN_COLLIDE"];
            [_obj, _unit] call cigs_core_fnc_pickup_take;
            private _ok = [{ isNull _obj && { _item in magazines _unit } }, 5] call autotest_fnc_waitFor;
            [format ["%1: object gone, %2 in the inventory", _class, _item], _ok, format ["object %1", _obj]] call autotest_fnc_check;
            private _ammo = magazinesAmmoFull _unit select { (_x select 0) isEqualTo _item } apply { _x select 1 };
            [format ["%1 is full", _item], _ammo, [getNumber (configFile >> "CfgMagazines" >> _item >> "count")]] call autotest_fnc_checkEqual;
        } forEach _objects;

        _unit setUnitLoadout _loadout;
    }],

    ["Screenshots: every lighter and matches on the ground, and their weapon holders", {
        if (!hasInterface) exitWith { ["needs a player"] call autotest_fnc_skip };
        waitUntil { !isNull player && { time > 1 } };
        private _date = date;
        setDate [2035, 6, 24, 13, 0];

        // a row of pickup objects 30 cm apart, 20 m out on the VR ground; weapon holders in a second row behind
        private _base = player getPos [20, getDir player];
        _base set [2, 0];
        private _dir = getDir player;
        private _row = ["cigs_lighterObject", "cigs_lighter_cheapObject", "cigs_lighter_cricketObject", "cigs_matchesObject", "cigs_matches_huntingObject", "cigs_matchbookObject"];
        private _spawned = [];
        {
            private _pos = _base getPos [0.12 * (_forEachIndex - 2.5), _dir + 90];
            private _obj = createVehicle [_x, [0, 0, 0], [], 0, "CAN_COLLIDE"];
            _obj setDir (_dir + 30);
            _obj setPosATL [_pos select 0, _pos select 1, 0];
            _spawned pushBack _obj;
        } forEach _row;
        {
            private _pos = (_base getPos [0.15, _dir]) getPos [0.12 * (_forEachIndex - 2.5), _dir + 90];
            private _holder = createVehicle ["WeaponHolderSimulated_Scripted", [0, 0, 0], [], 0, "CAN_COLLIDE"];
            _holder setPosATL [_pos select 0, _pos select 1, 0.01];
            _holder addMagazineCargoGlobal [_x, 1];
            _spawned pushBack _holder;
        } forEach ["cigs_lighter", "cigs_lighter_cheap", "cigs_lighter_cricket", "cigs_matches", "cigs_matches_hunting", "cigs_matchbook"];

        private _cam = "camera" camCreate (_base vectorAdd [0, 0, 1]);
        _cam cameraEffect ["internal", "back"];
        showCinemaBorder false;
        uiSleep 3;

        private _target = (_base getPos [0.07, _dir]) vectorAdd [0, 0, 0.01];
        // [file, camera offset from the target: distance along the row's front, sideways, height]
        private _shots = [
            ["row_front", 0.55, 0, 0.30],
            ["row_left", 0.45, -0.35, 0.25],
            ["row_top", 0.05, 0, 0.62],
            ["row_low", 0.45, 0.15, 0.06]
        ];
        private _failed = [];
        {
            _x params ["_file", "_back", "_side", "_up"];
            private _pos = ((_target getPos [_back, _dir + 180]) getPos [_side, _dir + 90]);
            _pos set [2, _up];
            _cam camSetPos _pos;
            _cam camSetTarget _target;
            _cam camSetFov 0.35;
            _cam camCommit 0;
            uiSleep 3;
            if !(screenshot format ["cigs_lighters\%1.png", _file]) then { _failed pushBack _file };
            uiSleep 3;
        } forEach _shots;

        // each new pickup object on its own, close up
        {
            private _obj = _spawned select _x;
            private _pos = _obj getPos [0.16, (getDir _obj) + 200];
            _pos set [2, 0.11];
            _cam camSetPos _pos;
            _cam camSetTarget (getPosATL _obj vectorAdd [0, 0, 0.005]);
            _cam camSetFov 0.35;
            _cam camCommit 0;
            uiSleep 3;
            private _file = "close_" + (typeOf _obj);
            if !(screenshot format ["cigs_lighters\%1.png", _file]) then { _failed pushBack _file };
            uiSleep 3;
        } forEach [1, 2, 4, 5];

        ["every screenshot written (needs HDR quality >= 16, no -profiles)", _failed, []] call autotest_fnc_checkEqual;

        _cam cameraEffect ["terminate", "back"];
        camDestroy _cam;
        { deleteVehicle _x } forEach _spawned;
        setDate _date;
    }, 120]
]
