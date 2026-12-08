/*
* Author: Zorn
* Vending machine model (#459, model only): config of both variants, every selection and memory point, the model
* standing at its own height (autocenter = 0), geometry, and in-game screenshots of both variants from a few angles,
* the wall variant against a vanilla wall. The screenshots land in <profile>\Screenshots\cigs_vending\. About 70 seconds.
* The machines stay in place until the suite ends; then they are deleted.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["vending"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

#define CLASSES ["cigs_vending_machine_wall", "cigs_vending_machine_pole"]
#define MEMORY_POINTS ["view", "view_target", "coin_slot", "button_1", "button_2", "button_3", "button_4", "button_5", "button_6", "button_7", "button_8", "tray_1", "tray_2", "tray_3", "tray_4", "tray_5", "tray_6", "tray_7", "tray_8", "light_pos", "light_dir"]
#define COLUMNS [1, 2, 3, 4, 5, 6, 7, 8]
#define SELECTIONS ["pack_1", "pack_2", "pack_3", "pack_4", "pack_5", "pack_6", "pack_7", "pack_8", "sign", "plate", "body"]
// height of the tray floor above the ground (tools/models/vending.py: MOUNT + TRAY[0])
#define TRAY_HEIGHT 1.08

[
    ["Config: both variants placeable, model, textures", {
        {
            private _cfg = configFile >> "CfgVehicles" >> _x;
            [format ["%1 exists", _x], isClass _cfg] call autotest_fnc_check;
            [format ["%1 scope", _x], getNumber (_cfg >> "scope"), 2] call autotest_fnc_checkEqual;
            [format ["%1 scopeCurator", _x], getNumber (_cfg >> "scopeCurator"), 2] call autotest_fnc_checkEqual;
            [format ["%1 is static", _x], _x isKindOf "Static"] call autotest_fnc_check;
            [format ["%1 editor subcategory", _x], getText (_cfg >> "editorSubcategory"), "cigs_subcategory_vending"] call autotest_fnc_checkEqual;
            [format ["%1 model exists", _x], fileExists getText (_cfg >> "model"), getText (_cfg >> "model")] call autotest_fnc_check;
            [format ["%1 hiddenSelections", _x], getArray (_cfg >> "hiddenSelections"), SELECTIONS] call autotest_fnc_checkEqual;
            private _textures = getArray (_cfg >> "hiddenSelectionsTextures");
            [format ["%1 a texture per selection", _x], count _textures, count SELECTIONS] call autotest_fnc_checkEqual;
            private _missing = _textures select { (_x select [0, 1]) != "#" && { !fileExists _x } };
            [format ["%1 every texture file exists", _x], _missing, []] call autotest_fnc_checkEqual;
            [format ["%1 3DEN attribute Plate text", _x], isClass (_cfg >> "Attributes" >> "cigs_vending_plateText")] call autotest_fnc_check;
            [format ["%1 3DEN attribute Colour", _x], isClass (_cfg >> "Attributes" >> "cigs_vending_bodyColour")] call autotest_fnc_check;
            private _colours = getArray (_cfg >> "cigs_vending_bodyColours");
            [format ["%1 body colours", _x], _colours apply { _x select 0 }, ["red", "cream", "green", "blue"]] call autotest_fnc_checkEqual;
            [format ["%1 every body colour texture exists", _x], _colours select { !fileExists (_x select 1) }, []] call autotest_fnc_checkEqual;
        } forEach CLASSES;
    }],

    ["Place both variants: selections, memory points, height, geometry", {
        params ["_ctx"];
        waitUntil { !isNull player && { time > 1 } };

        // a test area north of the player, away from the other suites' objects
        private _origin = (getPosATL player) vectorAdd [0, 60, 0];
        _origin set [2, 0];

        // the wall variant against a vanilla wall (its +y face); the machine's back is at its model origin
        private _wallClass = ["Land_Mil_WallBig_4m_F", "Land_City_4m_F"] select { isClass (configFile >> "CfgVehicles" >> _x) } param [0, ""];
        private _wall = objNull;
        private _wallPos = _origin;
        if (_wallClass != "") then {
            _wall = createVehicle [_wallClass, _origin, [], 0, "CAN_COLLIDE"];
            _wall setDir 0;
            _wall setPosATL _origin;
            private _front = (boundingBoxReal _wall) select 1 select 1;
            _wallPos = _wall modelToWorld [0, _front, 0];
            _wallPos set [2, 0];
        } else {
            ["no vanilla wall class found, the wall machine stands alone"] call autotest_fnc_log;
        };
        private _wallMachine = createVehicle ["cigs_vending_machine_wall", _wallPos, [], 0, "CAN_COLLIDE"];
        _wallMachine setDir 0;
        _wallMachine setPosATL _wallPos;

        private _polePos = _origin vectorAdd [6, 0, 0];
        private _poleMachine = createVehicle ["cigs_vending_machine_pole", _polePos, [], 0, "CAN_COLLIDE"];
        _poleMachine setDir 0;
        _poleMachine setPosATL _polePos;

        // plate text (3DEN attribute "Plate text"): on the pole machine, the wall machine keeps the blank plate
        private _plateIndex = SELECTIONS find "plate";
        private _texture = [_poleMachine, "1 coin per pack"] call cigs_vending_fnc_setPlateText;
        ["plate text texture is procedural text", "text(" in _texture && { "1 coin per pack" in _texture }, _texture] call autotest_fnc_check;
        ["plate text set on the object", toLower ((getObjectTextures _poleMachine) select _plateIndex), toLower _texture] call autotest_fnc_checkEqual;
        private _blank = [_wallMachine, "a ""quoted"" text"] call cigs_vending_fnc_setPlateText;
        ["quotes taken out of the plate text", "a quoted text" in _blank, _blank] call autotest_fnc_check;
        [_wallMachine, ""] call cigs_vending_fnc_setPlateText;

        // body colour (3DEN attribute "Colour"): the pole machine in cream for the screenshots
        private _bodyIndex = SELECTIONS find "body";
        [_poleMachine, "green"] call cigs_vending_fnc_setBodyColour;
        ["body colour green", toLower ((getObjectTextures _poleMachine) select _bodyIndex), "zrn\cigs\addons\vending\data\body_green_co.paa"] call autotest_fnc_checkEqual;
        [_poleMachine, "Cream"] call cigs_vending_fnc_setBodyColour;
        ["body colour cream (any case)", toLower ((getObjectTextures _poleMachine) select _bodyIndex), "zrn\cigs\addons\vending\data\body_cream_co.paa"] call autotest_fnc_checkEqual;
        private _unknown = [_wallMachine, "pink"] call cigs_vending_fnc_setBodyColour;
        // (the config's path starts with a backslash, getObjectTextures drops it)
        ["unknown body colour: the config's texture", toLower ((getObjectTextures _wallMachine) select _bodyIndex), "zrn\cigs\addons\vending\data\body_co.paa"] call autotest_fnc_checkEqual;
        ["unknown body colour returns the texture set", "body_co.paa" in toLower _unknown, _unknown] call autotest_fnc_check;
        ["empty plate text: the blank plate again", (getObjectTextures _wallMachine) select _plateIndex, "zrn\cigs\addons\vending\data\plate_co.paa"] call autotest_fnc_checkEqual;

        _ctx set ["wall", _wall];
        _ctx set ["machines", [_wallMachine, _poleMachine]];

        {
            private _obj = _x;
            private _name = typeOf _obj;
            [format ["%1 LODs: %2", _name, allLODs _obj apply { [_x select 1, _x select 2] }]] call autotest_fnc_log;

            private _visual = (selectionNames _obj) apply { toLower _x };
            [format ["%1 visual selections", _name], SELECTIONS select { !(_x in _visual) }, []] call autotest_fnc_checkEqual;

            private _memory = (_obj selectionNames "Memory") apply { toLower _x };
            [format ["%1 memory points", _name], MEMORY_POINTS select { !(_x in _memory) }, []] call autotest_fnc_checkEqual;
            private _zero = MEMORY_POINTS select { (_obj selectionPosition [_x, "Memory"]) isEqualTo [0, 0, 0] };
            [format ["%1 no memory point at the origin", _name], _zero, []] call autotest_fnc_checkEqual;

            // column order (column 1 = the viewer's leftmost = model +x) and each tray spot below its button
            private _bx = COLUMNS apply { (_obj selectionPosition [format ["button_%1", _x], "Memory"]) select 0 };
            [format ["%1 columns run from the viewer's left to right", _name], _bx isEqualTo ([+_bx, [], { -_x }] call BIS_fnc_sortBy), _bx] call autotest_fnc_check;
            private _offColumn = COLUMNS select {
                private _b = _obj selectionPosition [format ["button_%1", _x], "Memory"];
                private _t = _obj selectionPosition [format ["tray_%1", _x], "Memory"];
                abs ((_b select 0) - (_t select 0)) > 0.001 || { (_t select 2) >= (_b select 2) }
            };
            [format ["%1 tray spots below their buttons", _name], _offColumn, []] call autotest_fnc_checkEqual;

            // the view camera in front of the machine, looking at it
            private _view = _obj selectionPosition ["view", "Memory"];
            private _target = _obj selectionPosition ["view_target", "Memory"];
            private _dist = _view distance _target;
            [format ["%1 view 0.6-0.8 m from view_target", _name], _dist > 0.6 && { _dist < 0.8 }, _dist] call autotest_fnc_check;
            [format ["%1 view in front of the machine", _name], (_view select 1) > (_target select 1), [_view, _target]] call autotest_fnc_check;

            // autocenter = 0: the model's origin stays on the ground, the tray floor at its height above it
            private _trayZ = ((_obj modelToWorld (_obj selectionPosition ["tray_1", "Memory"])) select 2);
            [format ["%1 tray floor %2 m above the ground", _name, TRAY_HEIGHT], abs (_trayZ - TRAY_HEIGHT) < 0.02, _trayZ] call autotest_fnc_check;

            // hidden selection textures applied
            [format ["%1 object textures", _name], count getObjectTextures _obj, count SELECTIONS] call autotest_fnc_checkEqual;

            // geometry and view geometry: a line from the front onto the plate hits the machine
            private _from = _obj modelToWorldWorld [0, 1.2, 1.7];
            private _to = _obj modelToWorldWorld [0, 0.05, 1.7];
            {
                private _hits = lineIntersectsSurfaces [_from, _to, objNull, objNull, true, 1, _x, "NONE"];
                [format ["%1 %2 LOD hit from the front", _name, _x], _hits findIf { (_x select 2) isEqualTo _obj } > -1, str _hits] call autotest_fnc_check;
            } forEach ["GEOM", "VIEW", "FIRE"];

            // can't be damaged: DestructNo keeps the model as it is (no ruin, no swap) even at damage 1
            private _model = (getModelInfo _obj) select 1;
            _obj setDamage 1;
            uiSleep 0.5;
            [format ["%1 still there at damage 1", _name], !isNull _obj] call autotest_fnc_check;
            [format ["%1 model unchanged at damage 1", _name], (getModelInfo _obj) select 1, _model] call autotest_fnc_checkEqual;
            _obj setDamage 0;
        } forEach [_wallMachine, _poleMachine];

        // a pack in a tray spot, as the logic will spawn it (pickup object, #458) - for the screenshots
        private _packs = [];
        {
            _x params ["_machine", "_column", "_class"];
            if (isClass (configFile >> "CfgVehicles" >> _class)) then {
                private _pack = createVehicle [_class, [0, 0, 0], [], 0, "CAN_COLLIDE"];
                // turned round, so the pack's top points to the back and its front reads the right way up from the front
                _pack setDir (getDir _machine + 180);
                _pack setPosASL ((_machine modelToWorldWorld (_machine selectionPosition [format ["tray_%1", _column], "Memory"])));
                _packs pushBack _pack;
            };
        } forEach [[_wallMachine, 2, "cigs_camel_packObject"], [_poleMachine, 7, "cigs_ernte_23_packObject"]];
        _ctx set ["packs", _packs];
    }],

    ["Screenshots of both variants", {
        params ["_ctx"];
        private _machines = _ctx getOrDefault ["machines", []];
        if (count _machines < 2) exitWith { ["machines not placed"] call autotest_fnc_skip };
        _machines params ["_wallMachine", "_poleMachine"];

        private _date = date;
        setDate [2035, 6, 24, 13, 0];

        private _cam = "camera" camCreate (getPosATL _wallMachine);
        _cam cameraEffect ["internal", "back"];
        showCinemaBorder false;
        uiSleep 3;  // let textures stream in

        // [machine, file, camera pos (model, [x, forward, up]), target (model)]; model +x = the viewer's left
        private _shots = [
            [_wallMachine, "wall_front",   [0, 2.3, 1.6],     [0, 0.15, 1.55]],
            [_wallMachine, "wall_left",    [1.5, 1.8, 1.75],  [0, 0.15, 1.55]],
            [_wallMachine, "wall_right",   [-1.5, 1.8, 1.45], [0, 0.15, 1.55]],
            [_wallMachine, "wall_tray",    [0.15, 0.75, 1.35],[0, 0.18, 1.12]],
            [_poleMachine, "pole_front",   [0, 3.2, 1.3],     [0, 0.15, 1.05]],
            [_poleMachine, "pole_left",    [2.2, 2.4, 1.6],   [0, 0.15, 1.05]],
            [_poleMachine, "pole_back",    [-1.8, -2.4, 1.6], [0, 0.15, 1.05]]
        ];
        private _failed = [];
        {
            _x params ["_obj", "_file", "_camPos", "_targetPos"];
            _cam camSetPos (_obj modelToWorld _camPos);
            _cam camSetTarget (_obj modelToWorld _targetPos);
            _cam camSetFov 0.75;
            _cam camCommit 0;
            // the camera has to stand still for a while (motion blur), and the screenshot is written a few frames
            // later - moving on too early puts the next view into this file
            uiSleep 3;
            if !(screenshot format ["cigs_vending\%1.png", _file]) then { _failed pushBack _file };
            uiSleep 3;
        } forEach _shots;

        // the close-up view as the logic will use it: from the view memory point at view_target
        {
            private _obj = _x;
            _cam camSetPos (_obj modelToWorld (_obj selectionPosition ["view", "Memory"]));
            _cam camSetTarget (_obj modelToWorld (_obj selectionPosition ["view_target", "Memory"]));
            _cam camSetFov 0.75;
            _cam camCommit 0;
            uiSleep 3;
            private _file = ["wall_view", "pole_view"] select _forEachIndex;
            if !(screenshot format ["cigs_vending\%1.png", _file]) then { _failed pushBack _file };
            uiSleep 3;

            // which memory points the close-up shows (the logic puts its click areas there)
            private _off = MEMORY_POINTS select {
                _x != "view" && { (worldToScreen (_obj modelToWorld (_obj selectionPosition [_x, "Memory"]))) isEqualTo [] }
            };
            [format ["%1: memory points off screen at fov 0.75: %2", typeOf _obj, _off]] call autotest_fnc_log;
        } forEach _machines;

        ["every screenshot written (needs HDR quality >= 16, no -profiles)", _failed, []] call autotest_fnc_checkEqual;

        _cam cameraEffect ["terminate", "back"];
        camDestroy _cam;
        setDate _date;
    }, 90],

    ["Clean up", {
        params ["_ctx"];
        { deleteVehicle _x } forEach ((_ctx getOrDefault ["machines", []]) + (_ctx getOrDefault ["packs", []]) + [_ctx getOrDefault ["wall", objNull]]);
        ["test objects deleted", true] call autotest_fnc_check;
    }]
]
