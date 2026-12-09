/*
* Author: Zorn
* Pickup objects (#458): placeable packs and cigar boxes with a "Take" action. Config of every pickup object, the
* class init event handler (CBA turns XEH off for Static), the ACE action, taking a pack and a cigar box, taking
* with no room, two requests for the same object, and the pickup sounds. About 10 seconds; the player's gear is restored.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["pickup"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

[
    ["Config: every pickup object, hidden weapon holders", {
        private _base = configFile >> "CfgVehicles" >> "cigs_base_pickupObject";
        ["cigs_base_pickupObject exists", isClass _base] call autotest_fnc_check;

        private _objects = ("configName _x isKindOf ['cigs_base_pickupObject', configFile >> 'CfgVehicles'] && { getNumber (_x >> 'scope') == 2 }" configClasses (configFile >> "CfgVehicles"));
        [format ["%1 placeable pickup objects", count _objects]] call autotest_fnc_log;
        ["at least 50 placeable pickup objects", count _objects >= 50, count _objects] call autotest_fnc_check;

        private _badItem = [];
        private _badFiles = [];
        private _badSelections = [];
        {
            private _item = getText (_x >> "cigs_item");
            if !(isClass (configFile >> "CfgMagazines" >> _item)) then { _badItem pushBack configName _x };
            private _files = getArray (_x >> "hiddenSelectionsTextures") + getArray (_x >> "hiddenSelectionsMaterials");
            // retextured objects (packs, cigar boxes) need their textures; lighters, matches, pops use their own model
            private _retextured = getArray (_x >> "hiddenSelections") isNotEqualTo [];
            if ((_retextured && { _files isEqualTo [] }) || { _files findIf { !fileExists _x } > -1 }) then { _badFiles pushBack configName _x };
            if !(fileExists getText (_x >> "model") || { fileExists (getText (_x >> "model") + ".p3d") }) then { _badFiles pushBack configName _x };
            if (count getArray (_x >> "hiddenSelections") < count getArray (_x >> "hiddenSelectionsTextures")) then { _badSelections pushBack configName _x };
        } forEach _objects;
        ["every object gives an existing item", _badItem, []] call autotest_fnc_checkEqual;
        ["every texture and material exists", _badFiles, []] call autotest_fnc_checkEqual;
        ["a selection for every texture", _badSelections, []] call autotest_fnc_checkEqual;

        // the weapon holder of every item with a pickup object is hidden (cigs_<brand>_cigpack -> cigs_<brand>_cigpackItem);
        // items without one (crayons, pops, savage) keep theirs
        private _visible = [];
        {
            private _holder = configFile >> "CfgVehicles" >> (getText (_x >> "cigs_item") + "Item");
            if (isClass _holder && { getNumber (_holder >> "scope") > 1 || { getNumber (_holder >> "scopeCurator") > 1 } }) then { _visible pushBack configName _holder };
        } forEach _objects;
        ["weapon holders of items with a pickup object hidden", _visible, []] call autotest_fnc_checkEqual;
        ["crayons have a pickup object", getNumber (configFile >> "CfgVehicles" >> "cigs_crayons_packObject" >> "scope"), 2] call autotest_fnc_checkEqual;
        if (isClass (configFile >> "CfgPatches" >> "cigs_savage")) then {
            ["savage holder still placeable", getNumber (configFile >> "CfgVehicles" >> "cigs_savage_cigpackItem" >> "scopeCurator"), 2] call autotest_fnc_checkEqual;
        };

        // Zeus: lists an empty object only with scopeCurator = 2, side = 3 (Static has 4) and the class in its addon's units[]
        private _notInZeus = [];
        {
            private _class = configName _x;
            private _listed = configSourceAddonList _x findIf {
                toLower _class in (getArray (configFile >> "CfgPatches" >> _x >> "units") apply { toLower _x })
            } > -1;
            if (getNumber (_x >> "scopeCurator") != 2 || { getNumber (_x >> "side") != 3 } || { !_listed }) then { _notInZeus pushBack _class };
        } forEach (_objects select { getNumber (_x >> "isDepricated") != 1 });
        ["every pickup object can show up in Zeus (the deprecated ones aside, #532)", _notInZeus, []] call autotest_fnc_checkEqual;
    }],

    ["Class init handler fires, scroll-wheel action, ACE action", {
        waitUntil { !isNull player && { time > 1 } };
        // the handler runs in its own scope: collect through a global
        missionNamespace setVariable ["autotest_pickup_fired", []];
        ["cigs_base_pickupObject", "init", { autotest_pickup_fired pushBack (_this select 0) }] call CBA_fnc_addClassEventHandler;

        private _obj = createVehicle ["cigs_marlboro_packObject", player getPos [3, getDir player], [], 0, "CAN_COLLIDE"];
        private _ok = [{ _obj in autotest_pickup_fired }, 5] call autotest_fnc_waitFor;
        ["class init event handler fired (XEH on for the Static child)", _ok] call autotest_fnc_check;

        // getObjectTextures drops the leading backslash of the config path
        ["hidden selection texture", getObjectTextures _obj apply { toLower _x }, ["zrn\cigs\addons\marlboro\data\texture.paa"]] call autotest_fnc_checkEqual;

        // the geometry LOD: a line down onto the pack hits it
        private _top = _obj modelToWorldWorld [0, 0, 0.2];
        private _hits = lineIntersectsSurfaces [_top, _obj modelToWorldWorld [0, 0, 0.005], objNull, objNull, true, 1, "GEOM", "NONE"];
        ["geometry LOD hit from above", _hits findIf { (_x select 2) isEqualTo _obj } > -1, str _hits] call autotest_fnc_check;

        // scroll-wheel action (used without ACE): added by hand here
        private _action = _obj call cigs_core_fnc_pickup_addAction;
        ["scroll-wheel action added", _action > -1, _action] call autotest_fnc_check;
        private _text = (_obj actionParams _action) param [0, ""];
        ["scroll-wheel action text", _text, format [localize "STR_cigs_core_pickup_take", getText (configFile >> "CfgMagazines" >> "cigs_marlboro_cigpack" >> "displayName")]] call autotest_fnc_checkEqual;

        if (isClass (configFile >> "CfgPatches" >> "ace_interact_menu")) then {
            private _ns = missionNamespace getVariable ["ace_interact_menu_ActNamespace", locationNull];
            private _list = if (_ns isEqualType createHashMap) then { _ns getOrDefault [typeOf _obj, []] } else { _ns getVariable [typeOf _obj, []] };
            ["ACE action on the object's class", (str _list) find "cigs_core_pickup_take" > -1, str _list select [0, 300]] call autotest_fnc_check;
        } else {
            ["ACE not loaded"] call autotest_fnc_log;
        };

        deleteVehicle _obj;
        missionNamespace setVariable ["autotest_pickup_fired", nil];
    }],

    ["Take a pack and a cigar box, with and without room, twice at once", {
        waitUntil { !isNull player && { time > 1 } };
        private _unit = player;
        private _loadout = getUnitLoadout _unit;
        private _count = { params ["_class"]; { _x isEqualTo _class } count magazines _unit };
        private _place = { params ["_class"]; createVehicle [_class, _unit getPos [2, getDir _unit], [], 0, "CAN_COLLIDE"] };

        if (uniform _unit isEqualTo "") then { _unit forceAddUniform "U_B_CombatUniform_mcam" };
        if (backpack _unit isEqualTo "") then { _unit addBackpack "B_AssaultPack_mcamo" };
        _unit removeMagazines "cigs_marlboro_cigpack";
        _unit removeMagazines "cigs_papa_schultz_cigarbox_5";

        // ---------------------------------------------------------------- a pack
        private _obj = ["cigs_marlboro_packObject"] call _place;
        ["can take", [_obj, _unit] call cigs_core_fnc_pickup_canTake, true] call autotest_fnc_checkEqual;
        ["take asks the server", [_obj, _unit] call cigs_core_fnc_pickup_take, true] call autotest_fnc_checkEqual;
        private _ok = [{ isNull _obj && { ["cigs_marlboro_cigpack"] call _count == 1 } }, 5] call autotest_fnc_waitFor;
        ["pack: object gone, pack in the inventory", _ok, format ["object %1, packs %2", _obj, ["cigs_marlboro_cigpack"] call _count]] call autotest_fnc_check;
        private _ammo = magazinesAmmoFull _unit select { (_x select 0) isEqualTo "cigs_marlboro_cigpack" } apply { _x select 1 };
        ["pack is full", _ammo, [20]] call autotest_fnc_checkEqual;

        // ---------------------------------------------------------------- a cigar box (own texture and material)
        _obj = ["cigs_papa_schultz_boxObject"] call _place;
        ["box textures", getObjectTextures _obj apply { toLower _x }, ["zrn\cigs\addons\papa_schultz\data\cigarbox_5\cigarbox_5_co.paa", "zrn\cigs\addons\papa_schultz\data\cigars\cigar_co.paa"]] call autotest_fnc_checkEqual;
        [_obj, _unit] call cigs_core_fnc_pickup_take;
        _ok = [{ isNull _obj && { ["cigs_papa_schultz_cigarbox_5"] call _count == 1 } }, 5] call autotest_fnc_waitFor;
        ["box: object gone, box in the inventory", _ok, format ["object %1, boxes %2", _obj, ["cigs_papa_schultz_cigarbox_5"] call _count]] call autotest_fnc_check;

        // ---------------------------------------------------------------- two requests for one object: one item
        _unit removeMagazines "cigs_marlboro_cigpack";
        _obj = ["cigs_marlboro_packObject"] call _place;
        isNil {
            [_obj, _unit] call cigs_core_fnc_pickup_take_server;
            [_obj, _unit] call cigs_core_fnc_pickup_take_server;
        };
        uiSleep 1;
        ["two requests: one pack", ["cigs_marlboro_cigpack"] call _count, 1] call autotest_fnc_checkEqual;
        ["two requests: object gone", isNull _obj] call autotest_fnc_check;

        // ---------------------------------------------------------------- no room: the object stays
        _unit removeMagazines "cigs_marlboro_cigpack";
        removeUniform _unit;
        removeVest _unit;
        removeBackpack _unit;
        _obj = ["cigs_marlboro_packObject"] call _place;
        ["no room: take refused", [_obj, _unit] call cigs_core_fnc_pickup_take, false] call autotest_fnc_checkEqual;
        ["no room: server refuses too", [_obj, _unit] call cigs_core_fnc_pickup_take_server, false] call autotest_fnc_checkEqual;
        uiSleep 1;
        ["no room: object stays", !isNull _obj] call autotest_fnc_check;
        ["no room: nothing added", ["cigs_marlboro_cigpack"] call _count, 0] call autotest_fnc_checkEqual;
        ["no room: still takeable", [_obj, _unit] call cigs_core_fnc_pickup_canTake, true] call autotest_fnc_checkEqual;
        deleteVehicle _obj;

        _unit setUnitLoadout _loadout;
    }],

    ["Placed at ground height, nothing below the ground (autocenter = 0)", {
        waitUntil { !isNull player && { time > 1 } };
        {
            private _obj = createVehicle [_x, [0, 0, 0], [], 0, "CAN_COLLIDE"];
            _obj setPosATL (player getPos [3, getDir player]);
            private _bottom = (boundingBoxReal _obj select 0) select 2;
            [format ["%1: model bottom at the origin", _x], abs _bottom < 0.002, format ["%1 mm", _bottom * 1000]] call autotest_fnc_check;
            deleteVehicle _obj;
        } forEach ["cigs_marlboro_packObject", "cigs_cigars_boxObject", "cigs_papa_schultz_boxObject", "cigs_matches_standardObject", "cigs_lighter_zippoObject", "cigs_pops_packObject"];
    }],

    ["Take a lighter, matches and a PopRocks pack (own models)", {
        waitUntil { !isNull player && { time > 1 } };
        private _unit = player;
        private _loadout = getUnitLoadout _unit;
        if (uniform _unit isEqualTo "") then { _unit forceAddUniform "U_B_CombatUniform_mcam" };
        if (backpack _unit isEqualTo "") then { _unit addBackpack "B_AssaultPack_mcamo" };
        {
            _x params ["_class", "_item"];
            _unit removeMagazines _item;
            private _obj = createVehicle [_class, _unit getPos [2, getDir _unit], [], 0, "CAN_COLLIDE"];
            [_obj, _unit] call cigs_core_fnc_pickup_take;
            private _ok = [{ isNull _obj && { _item in magazines _unit } }, 5] call autotest_fnc_waitFor;
            [format ["%1: object gone, %2 in the inventory", _class, _item], _ok, format ["object %1", _obj]] call autotest_fnc_check;
            private _ammo = magazinesAmmoFull _unit select { (_x select 0) isEqualTo _item } apply { _x select 1 };
            [format ["%1 is full", _item], _ammo, [getNumber (configFile >> "CfgMagazines" >> _item >> "count")]] call autotest_fnc_checkEqual;
        } forEach [
            ["cigs_lighter_cricketObject", "cigs_lighter_cricket"],
            ["cigs_matches_stormObject", "cigs_matches_storm"],
            ["cigs_matches_storm_openObject", "cigs_matches_storm"],
            ["cigs_pops_packObject", "cigs_pops_poppack"]
        ];
        _unit setUnitLoadout _loadout;
    }],

    ["Pickup sounds: every CfgSounds class exists, every file exists", {
        private _sounds = getArray (configFile >> "CfgVehicles" >> "cigs_base_pickupObject" >> "cigs_pickupSounds");
        ["10 pickup sounds on the base object", count _sounds, 10] call autotest_fnc_checkEqual;
        private _bad = [];
        {
            private _sound = getArray (configFile >> "CfgSounds" >> _x >> "sound");
            if (_sound isEqualTo [] || { !fileExists (_sound select 0) }) then { _bad pushBack _x };
        } forEach _sounds;
        ["every pickup sound resolves to a file", _bad, []] call autotest_fnc_checkEqual;

        // what take_server plays: no leading backslash (playSound3D wants addon paths without one), the file exists
        private _objects = ["cigs_marlboro_packObject", "cigs_papa_schultz_boxObject", "cigs_lighter_zippoObject", "cigs_matches_standardObject"];
        {
            (_x call cigs_core_fnc_pickup_getSound) params [["_file", ""], ["_volume", 0], ["_pitch", 0], ["_distance", 0]];
            [format ["%1: sound file %2", _x, _file], _file != "" && { _file select [0, 1] != "\" } && { fileExists _file }] call autotest_fnc_check;
            // volume 2 since #509: still below the lighters (4) and the puffs (3), heard 5-10 m
            [format ["%1: quiet, 5-10 m", _x], _volume <= 2 && { _distance >= 5 } && { _distance <= 10 }, [_volume, _pitch, _distance]] call autotest_fnc_check;
        } forEach _objects;
        ["unknown class = silent", "cigs_noSuchObject" call cigs_core_fnc_pickup_getSound, []] call autotest_fnc_checkEqual;
    }],

    ["One Take for a pack with matches on it: none for the matches until they're laid down", {
        waitUntil { !isNull player && { time > 1 } };
        private _unit = player;
        private _pos = _unit getPos [2, getDir _unit];
        private _pack = createVehicle ["cigs_marlboro_packObject", _pos, [], 0, "CAN_COLLIDE"];
        private _matches = createVehicle ["cigs_matchbookObject", [0, 0, 0], [], 0, "CAN_COLLIDE"];
        _matches attachTo [_pack, [0, 0, 0.03]];
        ["the pack: Take", [_pack, _unit] call cigs_core_fnc_pickup_canTake, true] call autotest_fnc_checkEqual;
        ["the matches on it: no Take of their own", [_matches, _unit] call cigs_core_fnc_pickup_canTake, false] call autotest_fnc_checkEqual;
        detach _matches;
        ["laid down (no room when the pack was taken): Take again", [_matches, _unit] call cigs_core_fnc_pickup_canTake, true] call autotest_fnc_checkEqual;

        // attached to something that isn't a pickup object (a mission maker's table or crate): still Take
        private _crate = createVehicle ["Land_WoodenBox_F", _unit getPos [4, getDir _unit], [], 0, "CAN_COLLIDE"];
        _matches attachTo [_crate, [0, 0, 0.5]];
        ["on a crate: Take", [_matches, _unit] call cigs_core_fnc_pickup_canTake, true] call autotest_fnc_checkEqual;
        { deleteVehicle _x } forEach [_matches, _pack, _crate];
    }]
]
