/*
* Author: Zorn
* Vending machine model (#459, model only): config of both variants, every selection and memory point, the model
* standing at its own height (autocenter = 0), geometry, the close-up camera. The pictures of the model are in the
* vendingshots mission (hemtt launch default vendingshots).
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
#define MEMORY_POINTS ["view", "view_target", "coin_slot", "button_1", "button_2", "button_3", "button_4", "button_5", "button_6", "button_7", "button_8", "tray_1", "tray_2", "tray_3", "tray_4", "tray_5", "tray_6", "tray_7", "tray_8", "light_pos", "light_dir", "tag_cvo"]
#define COLUMNS [1, 2, 3, 4, 5, 6, 7, 8]
#define SELECTIONS ["pack_1", "pack_2", "pack_3", "pack_4", "pack_5", "pack_6", "pack_7", "pack_8", "sign", "plate", "body", "grime", "raven", "stickers", "stickers_more", "name_1", "name_2", "name_3", "name_4", "name_5", "name_6", "name_7", "name_8", "price_1", "price_2", "price_3", "price_4", "price_5", "price_6", "price_7", "price_8"]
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
            [format ["%1 3DEN attribute Weathering", _x], isClass (_cfg >> "Attributes" >> "cigs_vending_bodyWeathering")] call autotest_fnc_check;
            [format ["%1 3DEN attribute Stickers", _x], isClass (_cfg >> "Attributes" >> "cigs_vending_stickers")] call autotest_fnc_check;
            [format ["%1 sticker modes", _x], getArray (_cfg >> "cigs_vending_stickerModes"), ["auto", "none", "few", "all"]] call autotest_fnc_checkEqual;
            private _colours = getArray (_cfg >> "cigs_vending_bodyColours");
            private _levels = getArray (_cfg >> "cigs_vending_bodyWeatherings");
            [format ["%1 body colours", _x], _colours, ["red", "cream", "green", "blue"]] call autotest_fnc_checkEqual;
            [format ["%1 body weatherings", _x], _levels, ["new", "light", "weathered"]] call autotest_fnc_checkEqual;
            private _missingBody = [];
            {
                private _level = _x;
                private _material = format [getText (_cfg >> "cigs_vending_bodyMaterial"), _level];
                if !(fileExists _material) then { _missingBody pushBack _material };
                {
                    private _texture = format [getText (_cfg >> "cigs_vending_bodyTexture"), _x, _level];
                    if !(fileExists _texture) then { _missingBody pushBack _texture };
                } forEach _colours;
            } forEach _levels;
            [format ["%1 every body texture and material exists", _x], _missingBody, []] call autotest_fnc_checkEqual;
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
        // created while the mission runs, so the server gives both a random look (#464): wait for it, then start
        // both from the config's default look (red, weathered, stickers auto) for the checks below
        [{ (_wallMachine getVariable ["cigs_vending_initServer", false]) && { _poleMachine getVariable ["cigs_vending_initServer", false] } }, 5] call autotest_fnc_waitFor;
        uiSleep 0.2;
        { [_x, "red", "weathered", "auto"] call cigs_vending_fnc_setBody } forEach [_wallMachine, _poleMachine];

        // plate text (3DEN attribute "Plate text"): on the pole machine, the wall machine keeps the blank plate
        private _plateIndex = SELECTIONS find "plate";
        private _texture = [_poleMachine, "1 coin per pack"] call cigs_vending_fnc_setPlateText;
        ["plate text texture is procedural text", "text(" in _texture && { "1 coin per pack" in _texture }, _texture] call autotest_fnc_check;
        ["plate text set on the object", toLower ((getObjectTextures _poleMachine) select _plateIndex), toLower _texture] call autotest_fnc_checkEqual;
        private _blank = [_wallMachine, "a ""quoted"" text"] call cigs_vending_fnc_setPlateText;
        ["quotes taken out of the plate text", "a quoted text" in _blank, _blank] call autotest_fnc_check;
        private _own = "#(rgb,1024,512,3)text(1,1,""EtelkaMonospacePro"",0.1,""#000000"",""#FFD000"",""CLOSED"")";
        ["a procedural texture is used as it is", [_wallMachine, "  " + _own] call cigs_vending_fnc_setPlateText, _own] call autotest_fnc_checkEqual;
        private _image = "a3\ui_f\data\gui\cfg\hints\miss_icon_ca.paa";
        ["an image path is used as it is", [_wallMachine, _image] call cigs_vending_fnc_setPlateText, _image] call autotest_fnc_checkEqual;
        ["the image is on the plate", toLower ((getObjectTextures _wallMachine) select _plateIndex), _image] call autotest_fnc_checkEqual;
        [_wallMachine, ""] call cigs_vending_fnc_setPlateText;

        // body paint (3DEN attributes "Colour" and "Weathering")
        // (the config's paths start with a backslash, getObjectTextures and getObjectMaterials drop it)
        private _bodyIndex = SELECTIONS find "body";
        private _grimeIndex = SELECTIONS find "grime";
        private _body = { toLower ((getObjectTextures _this) select _bodyIndex) };
        private _bodyMat = { toLower ((getObjectMaterials _this) select _bodyIndex) };
        [_poleMachine, "green"] call cigs_vending_fnc_setBody;
        ["body colour green", _poleMachine call _body, "zrn\cigs\addons\vending\data\body_green_weathered_co.paa"] call autotest_fnc_checkEqual;
        private _set = [_poleMachine, "", "New"] call cigs_vending_fnc_setBody;
        ["weathering new keeps the colour (any case)", _set, ["green", "new", "auto"]] call autotest_fnc_checkEqual;
        ["weathering new: texture", _poleMachine call _body, "zrn\cigs\addons\vending\data\body_green_new_co.paa"] call autotest_fnc_checkEqual;
        ["weathering new: material", _poleMachine call _bodyMat, "zrn\cigs\addons\vending\data\body_new.rvmat"] call autotest_fnc_checkEqual;
        ["weathering new: no grime over the sign and the plate", (getObjectTextures _poleMachine) select _grimeIndex, ""] call autotest_fnc_checkEqual;
        ["weathering new: the raven is sprayed on already", toLower ((getObjectTextures _poleMachine) select (SELECTIONS find "raven")) find "cvo_stencil" >= 0, (getObjectTextures _poleMachine) select (SELECTIONS find "raven")] call autotest_fnc_check;
        ["weathering new: the early stickers are there", toLower ((getObjectTextures _poleMachine) select (SELECTIONS find "stickers")), "zrn\cigs\addons\vending\data\stickers_ca.paa"] call autotest_fnc_checkEqual;
        ["weathering new: not the sticker bomb yet", (getObjectTextures _poleMachine) select (SELECTIONS find "stickers_more"), ""] call autotest_fnc_checkEqual;
        _set = [_poleMachine, "Cream", "light"] call cigs_vending_fnc_setBody;
        ["cream, lightly weathered", _set, ["cream", "light", "auto"]] call autotest_fnc_checkEqual;
        ["cream, lightly weathered: texture", _poleMachine call _body, "zrn\cigs\addons\vending\data\body_cream_light_co.paa"] call autotest_fnc_checkEqual;
        ["lightly weathered: the grime is back", toLower ((getObjectTextures _poleMachine) select _grimeIndex), "zrn\cigs\addons\vending\data\grime_ca.paa"] call autotest_fnc_checkEqual;
        ["lightly weathered: the sticker bomb is back", toLower ((getObjectTextures _poleMachine) select (SELECTIONS find "stickers_more")), "zrn\cigs\addons\vending\data\stickers_ca.paa"] call autotest_fnc_checkEqual;
        _set = [_wallMachine, "pink", "rusty"] call cigs_vending_fnc_setBody;
        ["unknown names: the config's default", _set, ["red", "weathered", "auto"]] call autotest_fnc_checkEqual;
        ["unknown names: the default texture", _wallMachine call _body, "zrn\cigs\addons\vending\data\body_red_weathered_co.paa"] call autotest_fnc_checkEqual;
        ["unknown names: the default material", _wallMachine call _bodyMat, "zrn\cigs\addons\vending\data\body_weathered.rvmat"] call autotest_fnc_checkEqual;

        // stickers (3DEN attribute "Stickers") on the wall machine, back to its default at the end
        private _stickerTex = { toLower ((getObjectTextures _wallMachine) select (SELECTIONS find _this)) };
        private _atlas = "zrn\cigs\addons\vending\data\stickers_ca.paa";
        _set = [_wallMachine, "", "", "None"] call cigs_vending_fnc_setBody;
        ["stickers none: keeps colour and weathering (any case)", _set, ["red", "weathered", "none"]] call autotest_fnc_checkEqual;
        ["stickers none: no early stickers", "stickers" call _stickerTex, ""] call autotest_fnc_checkEqual;
        ["stickers none: no sticker bomb", "stickers_more" call _stickerTex, ""] call autotest_fnc_checkEqual;
        ["stickers none: the raven stays", ("raven" call _stickerTex) find "cvo_stencil" >= 0, "raven" call _stickerTex] call autotest_fnc_check;
        [_wallMachine, "", "", "few"] call cigs_vending_fnc_setBody;
        ["stickers few: the early ones", "stickers" call _stickerTex, _atlas] call autotest_fnc_checkEqual;
        ["stickers few: no sticker bomb on a weathered machine", "stickers_more" call _stickerTex, ""] call autotest_fnc_checkEqual;
        _set = [_wallMachine, "", "new", "all"] call cigs_vending_fnc_setBody;
        ["stickers all on a new machine", _set, ["red", "new", "all"]] call autotest_fnc_checkEqual;
        ["stickers all: the sticker bomb on a new machine too", "stickers_more" call _stickerTex, _atlas] call autotest_fnc_checkEqual;
        ["stickers all: a new machine still has no grime", "grime" call _stickerTex, ""] call autotest_fnc_checkEqual;
        _set = [_wallMachine, "", "weathered", "unknown"] call cigs_vending_fnc_setBody;
        ["unknown sticker mode: the config's default", _set, ["red", "weathered", "auto"]] call autotest_fnc_checkEqual;
        ["back to auto, weathered: the sticker bomb", "stickers_more" call _stickerTex, _atlas] call autotest_fnc_checkEqual;
        ["empty plate text: the blank plate again", (getObjectTextures _wallMachine) select _plateIndex, "zrn\cigs\addons\vending\data\plate_co.paa"] call autotest_fnc_checkEqual;

        // the init (cigs_vending_fnc_initMachine): default names and the sign text with their capitals
        // (once the server has filled the columns, #459 logic, the tag shows column 1's brand instead of the default)
        private _tex = getObjectTextures _poleMachine;
        private _slot1 = (_poleMachine getVariable ["cigs_vending_slots", []]) param [0, ""];
        private _name1 = [((_slot1 call cigs_vending_fnc_getPackInfo) param [2, ""]), "Marlboro"] select (_slot1 isEqualTo "");
        ["init: name 1 with its capital", _name1 in (_tex select (SELECTIONS find "name_1")), [_name1, _tex select (SELECTIONS find "name_1")]] call autotest_fnc_check;
        ["init: sign text in capitals", "CIGARETTES" in (_tex select (SELECTIONS find "sign")), _tex select (SELECTIONS find "sign")] call autotest_fnc_check;

        // brand names on the tags (cigs_vending_fnc_setPackName): a long one on the pole machine
        private _name = [_poleMachine, 8, "Sobranie Black Russian"] call cigs_vending_fnc_setPackName;
        ["pack name: procedural text", "text(" in _name && { "Sobranie Black Russian" in _name }, _name] call autotest_fnc_check;
        ["pack name set on its tag", toLower ((getObjectTextures _poleMachine) select (SELECTIONS find "name_8")), toLower _name] call autotest_fnc_checkEqual;
        ["a long name gets smaller letters", !(",0.2," in _name), _name] call autotest_fnc_check;
        private _short = [_poleMachine, 3, "Matelot"] call cigs_vending_fnc_setPackName;
        ["a short name: full size", ",0.25," in _short, _short] call autotest_fnc_check;
        ["no column 9", [_poleMachine, 9, "Camel"] call cigs_vending_fnc_setPackName, ""] call autotest_fnc_checkEqual;
        private _blankTag = [_wallMachine, 5, "a ""NIL"""] call cigs_vending_fnc_setPackName;
        ["quotes taken out of the pack name", "a NIL" in _blankTag, _blankTag] call autotest_fnc_check;
        [_wallMachine, 5, "NIL"] call cigs_vending_fnc_setPackName;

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
    }],

    ["Close-up camera: the parts the logic clicks on are in its view", {
        params ["_ctx"];
        private _machines = _ctx getOrDefault ["machines", []];
        if (count _machines < 2) exitWith { ["machines not placed"] call autotest_fnc_skip };
        // the close-up view as the logic uses it: from the view memory point at view_target, fov 0.75
        private _cam = "camera" camCreate (getPosATL (_machines select 0));
        _cam cameraEffect ["internal", "back"];
        {
            private _obj = _x;
            _cam camSetPos (_obj modelToWorld (_obj selectionPosition ["view", "Memory"]));
            _cam camSetTarget (_obj modelToWorld (_obj selectionPosition ["view_target", "Memory"]));
            _cam camSetFov 0.75;
            _cam camCommit 0;
            uiSleep 0.2;
            private _off = (["view_target", "coin_slot"] + (COLUMNS apply { format ["button_%1", _x] }) + (COLUMNS apply { format ["tray_%1", _x] })) select {
                (worldToScreen (_obj modelToWorldVisual (_obj selectionPosition [_x, "Memory"]))) isEqualTo []
            };
            [format ["%1: view target, coin slot, knobs and trays on screen", typeOf _obj], _off, []] call autotest_fnc_checkEqual;
        } forEach _machines;
        _cam cameraEffect ["terminate", "back"];
        camDestroy _cam;
    }],

    ["Clean up", {
        params ["_ctx"];
        { deleteVehicle _x } forEach ((_ctx getOrDefault ["machines", []]) + [_ctx getOrDefault ["wall", objNull]]);
        ["test objects deleted", true] call autotest_fnc_check;
    }]
]
