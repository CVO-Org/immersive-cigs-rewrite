/*
* Author: Zorn
* The new lighter models and the matchbook (#464): config and files of the disposable lighters, the Storm Matches and the
* matchbook; lighting a cigarette with each of them; their pickup objects (textures, resting on the ground, take); the
* renamed classnames (#532): the old ones deprecated and mapped, an old lighter still lights.
* The player's gear is restored. Pictures of them: hemtt launch default lightershots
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
            ["cigs_lighter_disposable", "\zrn\cigs\addons\core\data\lighter_disposable\disposable.p3d"],
            ["cigs_lighter_cricket", "\zrn\cigs\addons\core\data\lighter_disposable\disposable_cricket.p3d"],
            ["cigs_matches_storm", "\zrn\cigs\addons\core\data\matches_storm\matches_storm.p3d"],
            ["cigs_matchbook", "\zrn\cigs\addons\core\data\matchbook\matchbook.p3d"],
            ["cigs_lighter_zippo", "\zrn\cigs\addons\core\data\lighter\lighter.p3d"],
            ["cigs_matches_standard", "\zrn\cigs\addons\core\data\matches\matches.p3d"]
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
        ["matchbook uses the match sounds", getArray (_book >> "cigs_LighterSound") isEqualTo getArray (_cfgMag >> "cigs_matches_standard" >> "cigs_LighterSound")] call autotest_fnc_check;
        ["matchbook has a name", getText (_book >> "displayName"), localize "STR_cigs_core_matchbook"] call autotest_fnc_checkEqual;
        ["matchbook in the lighter list", "cigs_matchbook" in (["LIGHTERS"] call cigs_core_fnc_getAllItems)] call autotest_fnc_check;

        ["Storm Matches: its name", getText (_cfgMag >> "cigs_matches_storm" >> "displayName"), localize "STR_cigs_core_matches_storm"] call autotest_fnc_checkEqual;
        ["Storm Matches: English name", localize "STR_cigs_core_matches_storm" in ["Storm Matches", "Allumettes tempête", "Sturmstreichhölzer", "ストームマッチ"]] call autotest_fnc_check;
        ["Storm Matches: count 6", getNumber (_cfgMag >> "cigs_matches_storm" >> "count"), 6] call autotest_fnc_checkEqual;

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
        } forEach ["cigs_matchbook", "cigs_matches_storm", "cigs_lighter_disposable", "cigs_lighter_cricket"];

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

        private _objects = ["cigs_lighter_disposableObject", "cigs_lighter_cricketObject", "cigs_matches_stormObject", "cigs_matches_storm_openObject", "cigs_matchbookObject"];

        // the disposable lighters: one model, the body's texture from config
        {
            _x params ["_class", "_tex"];
            private _obj = createVehicle [_class, _unit getPos [3, getDir _unit], [], 0, "CAN_COLLIDE"];
            [format ["%1 texture", _class], getObjectTextures _obj apply { toLower _x }, [_tex]] call autotest_fnc_checkEqual;
            deleteVehicle _obj;
        } forEach [
            ["cigs_lighter_disposableObject", "zrn\cigs\addons\core\data\lighter_disposable\disposable_green_co.paa"],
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

        // lying like the packs: the lighters and the matchbook have their long side forward (the model's y), top first
        {
            private _obj = createVehicle [_x, _unit getPos [3, getDir _unit], [], 0, "CAN_COLLIDE"];
            private _bb = 0 boundingBoxReal _obj;
            private _sizeX = ((_bb select 1) select 0) - ((_bb select 0) select 0);
            private _sizeY = ((_bb select 1) select 1) - ((_bb select 0) select 1);
            [format ["%1: long side forward, like the packs", _x], _sizeY > _sizeX, format ["%1 x %2 mm", round (_sizeX * 1000), round (_sizeY * 1000)]] call autotest_fnc_check;
            deleteVehicle _obj;
        } forEach ["cigs_lighter_disposableObject", "cigs_lighter_cricketObject", "cigs_lighter_zippoObject", "cigs_matchbookObject"];
        // the Storm box reads upright seen from its front: the drawer of the open one pulls out to the left (-x)
        private _open = createVehicle ["cigs_matches_storm_openObject", _unit getPos [3, getDir _unit], [], 0, "CAN_COLLIDE"];
        private _bbOpen = 0 boundingBoxReal _open;
        ["the open Storm box: drawer out to the left", abs ((_bbOpen select 0) select 0) > abs ((_bbOpen select 1) select 0), str _bbOpen] call autotest_fnc_check;
        deleteVehicle _open;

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

    ["Renamed lighters and matches (#532): new names, the old ones deprecated", {
        private _cfgMag = configFile >> "CfgMagazines";
        private _cfgVeh = configFile >> "CfgVehicles";
        private _pairs = [
            ["cigs_lighter", "cigs_lighter_zippo"],
            ["cigs_lighter_cheap", "cigs_lighter_disposable"],
            ["cigs_matches", "cigs_matches_standard"],
            ["cigs_matches_hunting", "cigs_matches_storm"]
        ];
        private _lighters = ["LIGHTERS"] call cigs_core_fnc_getAllItems;
        {
            _x params ["_old", "_new"];
            [format ["%1: placeable", _new], getNumber (_cfgMag >> _new >> "scope"), 2] call autotest_fnc_checkEqual;
            [format ["%1: in the lighter list", _new], _new in _lighters] call autotest_fnc_check;
            [format ["%1: deprecated (scope 1 outside dev builds), a %2", _old, _new], [getNumber (_cfgMag >> _old >> "isDepricated"), getText (_cfgMag >> _old >> "displayName"), configName inheritsFrom (_cfgMag >> _old)], [1, "DEPRECATED", _new]] call autotest_fnc_checkEqual;
            [format ["%1: not in the lighter list", _old], !(_old in _lighters)] call autotest_fnc_check;
            [format ["%1: renamed to %2", _old, _new], _old call cigs_core_fnc_getRenamedItem, _new] call autotest_fnc_checkEqual;
            [format ["%1: stays", _new], _new call cigs_core_fnc_getRenamedItem, _new] call autotest_fnc_checkEqual;
        } forEach _pairs;
        ["the common parent isn't an item", !("cigs_lighterBase" in _lighters) && { getNumber (_cfgMag >> "cigs_lighterBase" >> "scope") == 0 }] call autotest_fnc_check;
        ["murshun_cigs_lighter renamed to the Zippo-style lighter", "murshun_cigs_lighter" call cigs_core_fnc_getRenamedItem, "cigs_lighter_zippo"] call autotest_fnc_checkEqual;

        // pickup objects: the old classnames deprecated (scope 1 outside dev builds), Take gives the renamed item
        {
            _x params ["_old", "_new", "_item"];
            [format ["%1: hidden, a %2 giving %3", _old, _new], [getNumber (_cfgVeh >> _old >> "isDepricated"), getNumber (_cfgVeh >> _old >> "scopeCurator"), configName inheritsFrom (_cfgVeh >> _old), getText (_cfgVeh >> _old >> "cigs_item")], [1, 1, _new, _item]] call autotest_fnc_checkEqual;
            [format ["%1: placeable", _new], getNumber (_cfgVeh >> _new >> "scope"), 2] call autotest_fnc_checkEqual;
        } forEach [
            ["cigs_lighterObject", "cigs_lighter_zippoObject", "cigs_lighter_zippo"],
            ["cigs_lighter_cheapObject", "cigs_lighter_disposableObject", "cigs_lighter_disposable"],
            ["cigs_matchesObject", "cigs_matches_standardObject", "cigs_matches_standard"],
            ["cigs_matches_huntingObject", "cigs_matches_stormObject", "cigs_matches_storm"],
            ["cigs_matches_hunting_openObject", "cigs_matches_storm_openObject", "cigs_matches_storm"]
        ];
        // the hidden ground holders keep their classnames and hold the renamed items
        {
            _x params ["_holder", "_item"];
            [format ["%1 holds %2", _holder, _item], (configProperties [_cfgVeh >> _holder >> "TransportMagazines", "isClass _x"]) apply { getText (_x >> "magazine") }, [_item]] call autotest_fnc_checkEqual;
        } forEach [["cigs_lighterItem", "cigs_lighter_zippo"], ["cigs_matchesItem", "cigs_matches_standard"], ["cigs_matches_huntingItem", "cigs_matches_storm"], ["cigs_lighter_cheapItem", "cigs_lighter_disposable"]];

        // an old lighter a player still carries lights a cigarette
        waitUntil { !isNull player };
        private _unit = player;
        private _loadout = getUnitLoadout _unit;
        if (uniform _unit isEqualTo "") then { _unit forceAddUniform "U_B_CombatUniform_mcam" };
        { _unit removeMagazines _x } forEach (_lighters + ["cigs_lighter", "cigs_lighter_cheap", "cigs_matches", "cigs_matches_hunting"]);
        // also scope 1 lighters getAllItems leaves out, e.g. the CVO raven Zippos an earlier suite's kit hands out (#553)
        { if (getNumber (configFile >> "CfgMagazines" >> _x >> "cigs_isLighter") == 1) then { _unit removeMagazines _x } } forEach (magazines _unit);
        { if (getNumber (configFile >> "CfgWeapons" >> _x >> "cigs_isLighter") == 1) then { _unit removeItems _x } } forEach (items _unit);
        _unit addMagazine "cigs_lighter";
        ["an old cigs_lighter: has a lighter", [_unit] call cigs_core_fnc_hasLighter] call autotest_fnc_check;
        ["... and it's the one used", ([_unit] call cigs_core_fnc_getLighter) select 0, "cigs_lighter"] call autotest_fnc_checkEqual;
        _unit setUnitLoadout _loadout;
    }]
]
