// Vending shots: pictures of the vending machines (#459, #464), in Screenshots\cigs_vending\<name>.png:
//   wall_* / pole_*                 both variants from a few angles, the wall one against a vanilla wall, a pack in a tray
//   wall_view / pole_view           the close-up camera as the logic uses it (view at view_target)
//   lineup_<weathering>, closeup_<weathering>   every colour side by side, at every weathering
//   wall_back, wall_back_corner     a free-standing wall machine from behind
//   model_<variant>_closeup         the close-up view (the dialog itself is left out of a screenshot)
//   model_<variant>_tray / _trayAngle / _side   the tray and the side, magenta markers on the coin slot and the knobs
//   model_<variant>_stickers        the knobs and their price stickers (#546)
//   change_plate / _cup / _cupAngle / _cupTop / _cupEmpty   the coin plate with the return knob and the coin return cup
//                                   (#546), five coins of change in the cup, and the cup empty
// The RPT gets "[cigs][vendingshots] ..." lines. Not a test: run it when the model or the textures change.
// Screenshots need HDR quality >= 16 and no -profiles parameter.
//
// Run it chained last, after a modset:  hemtt launch default vendingshots

if !( hasInterface ) exitWith {};

#define FOLDER ("cigs_vending" + toString [92])
#define BRANDS ["cigs_matelot_cigpack", "cigs_camel_cigpack", "cigs_kosmos_cigpack", "cigs_nil_cigpack", "cigs_marlboro_cigpack", "cigs_parliament_cigpack", "cigs_newport_cigpack", "cigs_prism_cigpack"]

vendingshots_fnc_log = { diag_log text ("[cigs][vendingshots] " + (_this joinString "|")); };

// the brandshots timing: a moment after the camera jumps (camCommit 0) for the motion blur to settle, and a few frames
// after the shot, as the file is written a few frames later - moving on too early puts the next view into it
vendingshots_fnc_shot = {
    params ["_name"];
    uiSleep 0.6;
    private _ok = screenshot (FOLDER + _name + ".png");
    if !( _ok ) then { ["ERROR", "screenshot failed", _name] call vendingshots_fnc_log; };
    private _frame = diag_frameNo;
    waitUntil { diag_frameNo > _frame + 2 };
    ["shot", _name, str _ok] call vendingshots_fnc_log;
    _ok
};

// the camera from a point to a point, both in world (AGL) positions
vendingshots_fnc_aim = {
    params ["_cam", "_from", "_to", ["_fov", 0.75]];
    _cam camSetPos _from;
    _cam camSetTarget _to;
    _cam camSetFov _fov;
    _cam camCommit 0;
};

// a machine, once the server has given it its random look (#464)
vendingshots_fnc_machine = {
    params ["_class", "_pos", ["_dir", 0]];
    private _machine = createVehicle [_class, _pos, [], 0, "CAN_COLLIDE"];
    _machine setDir _dir;
    _machine setPosATL _pos;
    private _until = diag_tickTime + 5;
    waitUntil { (_machine getVariable ["cigs_vending_initServer", false]) || { diag_tickTime > _until } };
    uiSleep 0.2;
    _machine
};

// a vanilla wall right behind the machine's back, its long side along it
vendingshots_fnc_wall = {
    params ["_machine"];
    private _wallClass = ["Land_Mil_WallBig_4m_F", "Land_ConcreteWall_01_l_8m_F", "Land_VR_Block_02_F"] select { isClass (configFile >> "CfgVehicles" >> _x) } param [0, ""];
    if ( _wallClass == "" ) exitWith { ["no vanilla wall class found"] call vendingshots_fnc_log; objNull };
    private _wall = createVehicle [_wallClass, [0, 0, 0], [], 0, "CAN_COLLIDE"];
    private _bb = boundingBoxReal _wall;
    private _sizeX = (_bb select 1 select 0) - (_bb select 0 select 0);
    private _sizeY = (_bb select 1 select 1) - (_bb select 0 select 1);
    private _turn = [0, 90] select (_sizeY > _sizeX);
    private _thick = (_sizeX min _sizeY) / 2;
    private _back = (boundingBoxReal _machine) select 0 select 1;
    _wall setDir (getDir _machine + _turn);
    _wall setPosATL (_machine modelToWorld [0, _back - _thick - 0.01, 0]);
    _wall setPosATL [getPosATL _wall select 0, getPosATL _wall select 1, 0];
    _wall
};

[] spawn {
    if ( isClass (configFile >> "CfgPatches" >> "cba_settings") ) then {
        waitUntil { missionNamespace getVariable ["cba_settings_ready", false] };
    };
    waitUntil { !isNull player && { time > 1 } };
    uiSleep 1;
    setDate [2035, 6, 24, 13, 0];
    showCinemaBorder false;
    private _origin = (getPosATL player) vectorAdd [0, 60, 0];
    _origin set [2, 0];

    // --- both variants: the wall one against a wall, red and weathered; the pole one cream and lightly weathered,
    // with a plate text and a long brand name; a pack in a tray each
    private _wallMachine = ["cigs_vending_machine_wall", _origin] call vendingshots_fnc_machine;
    private _wall = [_wallMachine] call vendingshots_fnc_wall;
    private _poleMachine = ["cigs_vending_machine_pole", _origin vectorAdd [6, 0, 0]] call vendingshots_fnc_machine;
    [_wallMachine, "red", "weathered", "auto"] call cigs_vending_fnc_setBody;
    [_poleMachine, "cream", "light", "auto"] call cigs_vending_fnc_setBody;
    [_poleMachine, "1 coin per pack"] call cigs_vending_fnc_setPlateText;
    [_poleMachine, 8, "Sobranie Black Russian"] call cigs_vending_fnc_setPackName;
    [_poleMachine, 3, "Matelot"] call cigs_vending_fnc_setPackName;
    private _scene = [_wallMachine, _poleMachine, _wall];
    {
        _x params ["_machine", "_column", "_class"];
        if ( isClass (configFile >> "CfgVehicles" >> _class) ) then {
            private _pack = createVehicle [_class, [0, 0, 0], [], 0, "CAN_COLLIDE"];
            // turned round, so the pack's top points to the back and its front reads the right way up from the front
            _pack setDir (getDir _machine + 180);
            _pack setPosASL (_machine modelToWorldWorld (_machine selectionPosition [format ["tray_%1", _column], "Memory"]));
            _scene pushBack _pack;
        };
    } forEach [[_wallMachine, 2, "cigs_camel_packObject"], [_poleMachine, 7, "cigs_ernte_23_packObject"]];

    private _cam = "camera" camCreate (getPosATL _wallMachine);
    _cam cameraEffect ["internal", "back"];
    uiSleep 1;  // let the textures stream in

    // [machine, file, camera pos (model, [x, forward, up]), target (model)]; model +x = the viewer's left
    {
        _x params ["_obj", "_file", "_camPos", "_targetPos"];
        [_cam, _obj modelToWorld _camPos, _obj modelToWorld _targetPos] call vendingshots_fnc_aim;
        [_file] call vendingshots_fnc_shot;
    } forEach [
        [_wallMachine, "wall_front",   [0, 2.3, 1.6],     [0, 0.15, 1.55]],
        [_wallMachine, "wall_left",    [1.5, 1.8, 1.75],  [0, 0.15, 1.55]],
        [_wallMachine, "wall_right",   [-1.5, 1.8, 1.45], [0, 0.15, 1.55]],
        [_wallMachine, "wall_tray",    [0.15, 0.75, 1.35],[0, 0.18, 1.12]],
        [_poleMachine, "pole_front",   [0, 3.2, 1.3],     [0, 0.15, 1.05]],
        [_poleMachine, "pole_left",    [2.2, 2.4, 1.6],   [0, 0.15, 1.05]],
        [_poleMachine, "pole_back",    [-1.8, -2.4, 1.6], [0, 0.15, 1.05]],
        [_poleMachine, "pole_raven",   [-0.85, 0.45, 1.4],[-0.37, 0.12, 1.32]], // the sprayed raven on its right side
        [_poleMachine, "pole_bomb",    [0, -1.5, 1.55],   [0, 0.12, 1.55]],     // the sticker-bombed back, straight on
        [_poleMachine, "pole_top",     [0, 1.1, 1.85],    [0, 0.25, 1.83]],     // the stickers between the plate and the sign
        [_poleMachine, "pole_under",   [0, 0.95, 0.65],   [0, 0.12, 1.05]],     // looking up at the underside
        [_poleMachine, "pole_units",   [-0.8, 0.15, 1.25],[-0.37, 0.12, 1.15]], // the units' stickers, low on the right side
        [_poleMachine, "pole_mods",    [0.8, 0.15, 1.25], [0.37, 0.12, 1.15]]   // the mods' stickers, low on the left side
    ];

    // the close-up camera as the logic uses it: from the view memory point at view_target
    {
        _x params ["_obj", "_file"];
        [_cam, _obj modelToWorld (_obj selectionPosition ["view", "Memory"]), _obj modelToWorld (_obj selectionPosition ["view_target", "Memory"])] call vendingshots_fnc_aim;
        [_file] call vendingshots_fnc_shot;
    } forEach [[_wallMachine, "wall_view"], [_poleMachine, "pole_view"]];
    { deleteVehicle _x } forEach _scene;

    // --- every colour at every weathering: four pole machines side by side, a free-standing wall machine behind them
    private _colours = getArray (configFile >> "CfgVehicles" >> "cigs_vending_machine_pole" >> "cigs_vending_bodyColours");
    private _lineup = [];
    {
        private _obj = ["cigs_vending_machine_pole", _origin vectorAdd [(_forEachIndex - 1.5) * 1.05, 0, 0]] call vendingshots_fnc_machine;
        [_obj, _x, "", "auto"] call cigs_vending_fnc_setBody;
        _lineup pushBack _obj;
    } forEach _colours;
    private _freePos = _origin vectorAdd [0, -4, 0];
    private _free = ["cigs_vending_machine_wall", _freePos] call vendingshots_fnc_machine;
    [_free, "red", "weathered", "auto"] call cigs_vending_fnc_setBody;
    _lineup pushBack _free;
    {
        private _level = _x;
        { [_x, "", _level] call cigs_vending_fnc_setBody } forEach _lineup;
        uiSleep 1;  // let the new textures stream in
        {
            _x params ["_file", "_camPos", "_targetPos"];
            [_cam, _origin vectorAdd _camPos, _origin vectorAdd _targetPos] call vendingshots_fnc_aim;
            [format ["%1_%2", _file, _level]] call vendingshots_fnc_shot;
        } forEach [
            ["lineup", [0, 4.6, 1.5], [0, 0, 1.45]],
            ["closeup", [-0.6, 1.9, 1.75], [-1.58, 0.15, 1.55]]   // the viewer's rightmost one, from its left front
        ];
    } forEach ["new", "light", "weathered"];
    {
        _x params ["_file", "_camPos", "_targetPos"];
        [_cam, _freePos vectorAdd _camPos, _freePos vectorAdd _targetPos] call vendingshots_fnc_aim;
        [_file] call vendingshots_fnc_shot;
    } forEach [
        ["wall_back", [0.4, -2.2, 1.7], [0, 0.1, 1.55]],
        ["wall_back_corner", [1.3, -1.2, 2.3], [0, 0.1, 1.6]]
    ];
    { deleteVehicle _x } forEach _lineup;
    _cam cameraEffect ["terminate", "back"];
    camDestroy _cam;

    // --- each variant filled with 8 brands, facing south: the close-up view, the tray, the side, with magenta
    // markers on the coin slot and the knobs (the ACE nodes sit there; a screenshot has no UI)
    {
        _x params ["_class", "_shot"];
        private _pos = (getPosATL player) vectorAdd [8, 60, 0];
        _pos set [2, 0];
        private _machine = [_class, _pos, 180] call vendingshots_fnc_machine;
        [_machine, "red", "weathered", "auto"] call cigs_vending_fnc_setBody;
        private _cleanup = [_machine];
        private _until = diag_tickTime + 5;
        waitUntil { !isNil { _machine getVariable "cigs_vending_slots" } || { diag_tickTime > _until } };
        [_machine, BRANDS] call cigs_vending_fnc_setSlots;
        if ( _class == "cigs_vending_machine_wall" ) then {
            private _wall = [_machine] call vendingshots_fnc_wall;
            if !( isNull _wall ) then { _cleanup pushBack _wall };
        };
        {
            private _m = createSimpleObject ["Sign_Sphere10cm_F", _machine modelToWorldWorld (_machine selectionPosition [_x, "Memory"]), true];
            _m setObjectTexture [0, "#(argb,8,8,3)color(1,0,1,1)"];
            _m setObjectScale 0.3;
            _cleanup pushBack _m;
        } forEach (["coin_slot"] + ([1, 2, 3, 4, 5, 6, 7, 8] apply { format ["button_%1", _x] }));

        // paid, so the coin slot has its area in the view
        _machine setVariable ["cigs_vending_payment", 2, true];
        _machine call cigs_vending_fnc_refresh;   // the price stickers (#546)
        if ( _machine call cigs_vending_fnc_view_open ) then {
            _until = diag_tickTime + 3;
            waitUntil { !isNull findDisplay 94590 || { diag_tickTime > _until } };
            uiSleep 1;  // the view's camera: let the textures stream in
            [format ["model_%1_closeup", _shot]] call vendingshots_fnc_shot;
            (findDisplay 94590) closeDisplay 2;
            _until = diag_tickTime + 3;
            waitUntil { isNull findDisplay 94590 || { diag_tickTime > _until } };
        } else {
            ["ERROR", "the close-up view did not open", _shot] call vendingshots_fnc_log;
        };

        private _cam = "camera" camCreate (getPosATL _machine);
        _cam cameraEffect ["internal", "back"];
        uiSleep 1;  // let the textures stream in
        {
            _x params ["_from", "_to", "_name", "_fov"];
            [_cam, _machine modelToWorld _from, _machine modelToWorld _to, _fov] call vendingshots_fnc_aim;
            [format ["model_%1_%2", _shot, _name]] call vendingshots_fnc_shot;
        } forEach [
            [[0, 0.85, 1.3], [0, 0.18, 1.12], "tray", 0.7],
            [[0.35, 0.55, 1.2], [0.1, 0.18, 1.08], "trayAngle", 0.6],
            [[1.8, 1.4, 1.4], [0, 0, 0.9], "side", 0.75],
            [[0, 0.8, 1.36], [0, 0.25, 1.31], "stickers", 0.45]
        ];
        _cam cameraEffect ["terminate", "back"];
        camDestroy _cam;
        { deleteVehicle _x } forEach _cleanup;
        uiSleep 0.5;
    } forEach [["cigs_vending_machine_pole", "pole"], ["cigs_vending_machine_wall", "wall"]];

    // --- free with each pack (#464): every matches and lighter type on a pack, dropped by the machine itself, one per
    // column: the whole tray (free_tray), and each one up close (free_<item>)
    private _free = ["cigs_matchbook", "cigs_matches_standard", "cigs_matches_storm", "cigs_lighter_disposable", "cigs_lighter_cricket", "cigs_lighter_zippo"];
    private _freePos = (getPosATL player) vectorAdd [8, 60, 0];
    _freePos set [2, 0];
    private _freeMachine = ["cigs_vending_machine_pole", _freePos, 180] call vendingshots_fnc_machine;
    [_freeMachine, "cream", "light", "auto"] call cigs_vending_fnc_setBody;
    private _freeCleanup = [_freeMachine];
    {
        _freeMachine setVariable ["cigs_vending_freeLighter", _x];
        private _pack = [_freeMachine, _forEachIndex + 1, BRANDS select _forEachIndex] call cigs_vending_fnc_dispense;
        _freeCleanup pushBack _pack;
        _freeCleanup append attachedObjects _pack;
        ["free", _x, typeOf _pack, str (attachedObjects _pack apply { typeOf _x })] call vendingshots_fnc_log;
    } forEach _free;
    private _freeCam = "camera" camCreate (getPosATL _freeMachine);
    _freeCam cameraEffect ["internal", "back"];
    uiSleep 1;  // let the textures stream in
    [_freeCam, _freeMachine modelToWorld [0, 0.85, 1.3], _freeMachine modelToWorld [0, 0.18, 1.12], 0.7] call vendingshots_fnc_aim;
    ["free_tray"] call vendingshots_fnc_shot;
    {
        private _spot = _freeMachine selectionPosition [format ["tray_%1", _forEachIndex + 1], "Memory"];
        [_freeCam, _freeMachine modelToWorld (_spot vectorAdd [0.04, 0.3, 0.2]), _freeMachine modelToWorld _spot, 0.25] call vendingshots_fnc_aim;
        [format ["free_%1", _x]] call vendingshots_fnc_shot;
    } forEach _free;
    _freeCam cameraEffect ["terminate", "back"];
    camDestroy _freeCam;
    { deleteVehicle _x } forEach _freeCleanup;

    // --- change (#546): the coin plate, the return knob, the coin return cup with five coins of change in it
    private _changePos = (getPosATL player) vectorAdd [8, 60, 0];
    _changePos set [2, 0];
    private _changeMachine = ["cigs_vending_machine_pole", _changePos, 180] call vendingshots_fnc_machine;
    [_changeMachine, "red", "weathered", "auto"] call cigs_vending_fnc_setBody;
    _changeMachine setVariable ["cigs_vending_returnCup", [1, 2, 3, 4, 5] apply { ["cigs_vending_coin", 1] }, true];
    _changeMachine call cigs_vending_fnc_updateReturn;
    ["change", str count (_changeMachine getVariable ["cigs_vending_returnObjects", []])] call vendingshots_fnc_log;
    private _cup = _changeMachine selectionPosition ["return_cup", "Memory"];
    private _knob = _changeMachine selectionPosition ["return_button", "Memory"];
    private _changeCam = "camera" camCreate (getPosATL _changeMachine);
    _changeCam cameraEffect ["internal", "back"];
    uiSleep 1;  // let the textures stream in
    {
        _x params ["_from", "_to", "_name", "_fov"];
        [_changeCam, _changeMachine modelToWorld _from, _changeMachine modelToWorld _to, _fov] call vendingshots_fnc_aim;
        [format ["change_%1", _name]] call vendingshots_fnc_shot;
    } forEach [
        [_knob vectorAdd [0, 0.6, 0.05], _knob vectorAdd [0, 0, 0.02], "plate", 0.35],
        [_cup vectorAdd [0, 0.45, 0.25], _cup, "cup", 0.25],
        [_cup vectorAdd [-0.25, 0.35, 0.2], _cup, "cupAngle", 0.25],
        [_cup vectorAdd [0, 0.15, 0.4], _cup, "cupTop", 0.25]
    ];
    _changeMachine setVariable ["cigs_vending_returnCup", [], true];
    _changeMachine call cigs_vending_fnc_updateReturn;
    [_changeCam, _changeMachine modelToWorld (_cup vectorAdd [0, 0.45, 0.25]), _changeMachine modelToWorld _cup, 0.25] call vendingshots_fnc_aim;
    ["change_cupEmpty"] call vendingshots_fnc_shot;
    _changeCam cameraEffect ["terminate", "back"];
    camDestroy _changeCam;
    deleteVehicle _changeMachine;

    ["done", "true"] call vendingshots_fnc_log;
    uiNamespace setVariable ["vendingshots_done", true];
    endMission "END1";
    uiSleep 10;
    forceEnd;
};
