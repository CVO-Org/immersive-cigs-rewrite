/*
* Author: Zorn
* The inspect view (#571): every pack, lighter, smokable, suckable, butt and leftover can be inspected, its model has a
* size, and a model that takes its look from the item's textures has its class; opening the view (camera and 3D control),
* turning and zooming, closing it, nothing left behind, a hit ends it.
* Pictures of it: hemtt launch default inspectshots
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["inspect"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

[
    ["Config: every item can be inspected, shared models have a class", {
        private _flags = ["cigs_isPack", "cigs_isLighter", "cigs_isSmokable", "cigs_isSuckable", "cigs_isButt", "cigs_isLeftover", "cigs_isBurned"];
        private _items = ["cigs_vending_coin"];
        {
            private _root = _x;
            {
                private _cfg = _x;
                if (
                    configName _cfg select [0, 5] == "cigs_"
                    && { getNumber (_cfg >> "scope") > 0 }
                    && { _flags findIf { getNumber (_cfg >> _x) == 1 } >= 0 }
                ) then { _items pushBack configName _cfg };
            } forEach ("true" configClasses (configFile >> _root));
        } forEach ["CfgMagazines", "CfgGlasses", "CfgWeapons"];
        [format ["%1 items", count _items]] call autotest_fnc_log;
        ["items found", count _items > 500, count _items] call autotest_fnc_check;

        // the Savage pack's model is S.O.G. Prairie Fire's
        private _no = _items select { !([_x] call cigs_core_fnc_canInspect) && { !("savage" in toLower _x) } };
        ["every item can be inspected", _no, []] call autotest_fnc_checkEqual;
        ["not something else", ["FirstAidKit"] call cigs_core_fnc_canInspect, false] call autotest_fnc_checkEqual;

        private _models = createHashMap;
        private _noClass = [];
        {
            private _cfg = _x call CBA_fnc_getItemConfig;
            private _model = toLower getText (_cfg >> "model");
            _models set [_model, _x];
            if (getArray (_cfg >> "hiddenSelectionsTextures") isNotEqualTo []) then {
                private _file = (_model splitString "\") select -1;
                private _class = "cigs_inspect_" + (_file splitString "." select 0);
                if (!isClass (configFile >> "CfgVehicles" >> _class)) then { _noClass pushBackUnique _class };
            };
        } forEach (_items select { [_x] call cigs_core_fnc_canInspect });
        ["every retextured model has its class", _noClass, []] call autotest_fnc_checkEqual;

        private _centre = getPosASL player vectorAdd [0, 0, 60];
        private _bad = [];
        {
            private _object = [_y, _centre] call cigs_core_fnc_inspect_createObject;
            if (isNull _object || { getObjectScale _object < 2 }) then { _bad pushBack [_y, _x] };
            deleteVehicle _object;
        } forEach _models;
        [format ["%1 models", count _models]] call autotest_fnc_log;
        ["every model loads and is enlarged", _bad, []] call autotest_fnc_checkEqual;
    }],

    ["View: open, textures, turn, zoom, close, a hit ends it", {
        private _camera = { (missionNamespace getVariable "cigs_core_inspect_view") get "camera" };

        ["opens", [player, "cigs_marlboro_cig0"] call cigs_core_fnc_inspect] call autotest_fnc_check;
        ["dialog open", [{ !isNull findDisplay 94591 }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
        if (isNil "cigs_core_inspect_view") exitWith {};
        private _view = cigs_core_inspect_view;
        private _object = _view get "object";
        private _objects = +(_view get "objects");

        private _texture = toLower (getObjectTextures _object param [0, ""]);
        ["the brand's texture", "marlboro" in _texture, _texture] call autotest_fnc_check;
        ["a second view is refused", [player, "cigs_marlboro_cigpack"] call cigs_core_fnc_inspect, false] call autotest_fnc_checkEqual;

        // a window with the picture, or the whole screen with Picture-in-Picture off
        private _pictures = allControls findDisplay 94591 select { "r2t(" in ctrlText _x };
        [format ["Picture-in-Picture on: %1", isPiPEnabled]] call autotest_fnc_log;
        ["in a window when Picture-in-Picture is on", count _pictures, [0, 1] select isPiPEnabled] call autotest_fnc_checkEqual;

        // the model is tilted 14 degrees, the copy lies level
        private _axis = vectorNormalized (_object vectorModelToWorld [0.104, 0.964, 0.247]);    // the copy is enlarged
        ["a cigarette lies level", _axis vectorDistance [0, 1, 0] < 0.02, _axis] call autotest_fnc_check;

        private _before = getPosASL (call _camera);
        _view set ["azimuth", 180];
        _view set ["pitch", 30];
        _view set ["fov", 0.1];
        uiSleep 0.3;
        ["the camera circles the item", _before distance getPosASL (call _camera) > 2, _before distance getPosASL (call _camera)] call autotest_fnc_check;
        private _distance = (getPosASL (call _camera)) distance (_view get "centre");
        ["at the same distance", abs (_distance - 3) < 0.05, _distance] call autotest_fnc_check;

        (findDisplay 94591) closeDisplay 2;
        ["closes", [{ isNil "cigs_core_inspect_view" && { isNull findDisplay 94591 } }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 0.2;
        ["nothing left behind", { !isNull _x } count _objects, 0] call autotest_fnc_checkEqual;
        ["the player's own view is back", cameraOn isEqualTo player] call autotest_fnc_check;

        // on the whole screen, as with Picture-in-Picture off
        ["opens on the whole screen", [player, "cigs_marlboro_cig0", false] call cigs_core_fnc_inspect] call autotest_fnc_check;
        [{ !isNull findDisplay 94591 }, 3] call autotest_fnc_waitFor;
        // as if the player had been unhurt before: a hit without hurting the player
        if (!isNil "cigs_core_inspect_view") then { cigs_core_inspect_view set ["damage", (damage player) - 0.1] };
        ["a hit ends it", [{ isNull findDisplay 94591 }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
        if (!isNull findDisplay 94591) then { (findDisplay 94591) closeDisplay 2 };
        uiSleep 0.2;
        ["the player's own view is back again", cameraOn isEqualTo player && { isNil "cigs_core_inspect_view" }] call autotest_fnc_check;
    }],

    ["View: a pack as a 3D control", {
        private _control = { (findDisplay 94591) displayCtrl 11 };

        ["opens", [player, "cigs_marlboro_cigpack"] call cigs_core_fnc_inspect] call autotest_fnc_check;
        ["dialog open", [{ !isNull findDisplay 94591 }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
        if (isNil "cigs_core_inspect_view") exitWith {};
        private _view = cigs_core_inspect_view;

        private _model = toLower ctrlModel (call _control);
        ["the pack's model", "marlboro" in _model, _model] call autotest_fnc_check;
        ["no camera, nothing in the world", !("camera" in _view) && { (_view get "objects") isEqualTo [] }] call autotest_fnc_check;

        _view set ["azimuth", 180];
        _view set ["pitch", 0];
        uiSleep 0.3;
        // the model's top points up, its front to the viewer: [right, away, up]
        (ctrlModelDirAndUp (call _control)) params ["_dir", "_up"];
        ["upright", (vectorNormalized _dir) vectorDistance [0, 0, 1] < 0.02, _dir] call autotest_fnc_check;
        ["front to the viewer", (vectorNormalized _up) vectorDistance [0, -1, 0] < 0.02, _up] call autotest_fnc_check;

        private _scale = ctrlModelScale (call _control);
        _view set ["azimuth", 270];
        _view set ["fov", 0.1];
        uiSleep 0.3;
        (ctrlModelDirAndUp (call _control)) params ["", "_turned"];
        ["turns", (vectorNormalized _turned) vectorDistance [0, -1, 0] > 1, _turned] call autotest_fnc_check;
        ["zooms", ctrlModelScale (call _control) > _scale * 2.5, [_scale, ctrlModelScale (call _control)]] call autotest_fnc_check;

        _view set ["pan", [5, 5]];
        uiSleep 0.3;
        ["can't be moved out of the window", selectMax (_view get "pan") < 0.5, _view get "pan"] call autotest_fnc_check;

        (findDisplay 94591) closeDisplay 2;
        ["closes", [{ isNil "cigs_core_inspect_view" && { isNull findDisplay 94591 } }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
    }],

    ["Inventory: back to the same container after the view, not after a hit", {
        private _crate = createVehicle ["Box_NATO_Ammo_F", player modelToWorld [0, 1.5, 0], [], 0, "CAN_COLLIDE"];
        private _option = values (cba_ui_ItemContextMenuOptions get "#All") select { "cigs_core_fnc_inspect" in str _x };
        ["the menu entry exists", count _option, 1] call autotest_fnc_checkEqual;
        private _statement = (_option param [0, []]) param [7, {}];

        uiSleep 0.5;
        player action ["Gear", _crate];
        ["inventory opens on the crate", [{ !isNull findDisplay 602 }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["the crate is remembered", cigs_core_inventoryContainer isEqualTo _crate, cigs_core_inventoryContainer] call autotest_fnc_check;

        [player, _crate, "cigs_marlboro_cigpack", "CARGO", []] call _statement;
        ["the menu entry opens the view", [{ !isNull findDisplay 94591 && { isNull findDisplay 602 } }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 0.3;
        cigs_core_inventoryContainer = objNull;
        (findDisplay 94591) closeDisplay 2;
        ["the inventory is back", [{ !isNull findDisplay 602 }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["on the same crate", cigs_core_inventoryContainer isEqualTo _crate, cigs_core_inventoryContainer] call autotest_fnc_check;

        [player, _crate, "cigs_marlboro_cigpack", "CARGO", []] call _statement;
        [{ !isNil "cigs_core_inspect_view" && { "inventory" in cigs_core_inspect_view } }, 5] call autotest_fnc_waitFor;
        if (!isNil "cigs_core_inspect_view") then { cigs_core_inspect_view set ["damage", (damage player) - 0.1] };
        ["a hit closes the view", [{ isNil "cigs_core_inspect_view" && { isNull findDisplay 94591 } }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 2;
        ["the inventory stays closed after a hit", isNull findDisplay 602] call autotest_fnc_check;

        if (!isNull findDisplay 602) then { (findDisplay 602) closeDisplay 2 };
        deleteVehicle _crate;
    }]
]
