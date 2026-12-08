// Brand shots: pictures of each brand in BRANDS, in Screenshots\cigs_brands\<brand>_<shot>.png:
//   face_s0..s4   the face from the front, every burn stage
//   side_s0, side_s4  the face from the side, first and last stage
//   lit           the face from the front, the cigarette lit (glow)
//   ground        the pack, its ground item and a cigarette on the floor
// The RPT gets "[cigs][brandshots] ..." lines. Morley is the known-good reference to compare with.
// Not shot: the inventory, the arsenal and first person. The screenshot command leaves out the UI, and in first person
// the cigarette isn't in view.
//
// Run it chained last, after a modset:  hemtt launch default brandshots

if !( hasInterface ) exitWith {};

// the brands to shoot: change the list to the brands of the PR under test
#define BRANDS ["belomorkanal", "egipskie", "hatamen", "morley", "tyomies", "virginia_slims"]
#define FOLDER ("cigs_brands" + toString [92])

brandshots_fnc_log = { diag_log text ("[cigs][brandshots] " + (_this joinString "|")); };

brandshots_fnc_shot = {
    params ["_name"];
    uiSleep 0.6;
    private _ok = screenshot (FOLDER + _name + ".png");
    if !( _ok ) then { ["ERROR", "screenshot failed", _name] call brandshots_fnc_log; };
    private _frame = diag_frameNo;
    waitUntil { diag_frameNo > _frame + 2 };
    ["shot", _name, str _ok] call brandshots_fnc_log;
    _ok
};

brandshots_fnc_cam = {
    params ["_unit", "_angle", "_dist", "_fov"];
    // where the head looks, not the body: the idle animation turns the head now and then
    private _eye = eyeDirection _unit;
    private _dir = (_eye select 0) atan2 (_eye select 1) + _angle;
    private _aim = (eyePos _unit) vectorAdd [0, 0, -0.06];
    private _camPos = _aim vectorAdd [_dist * sin _dir, _dist * cos _dir, 0.02];
    private _cam = "camera" camCreate ASLToAGL _camPos;
    _cam cameraEffect ["internal", "back"];
    _cam camSetTarget ASLToAGL _aim;
    _cam camSetFov _fov;
    _cam camCommit 0;
    _cam
};

brandshots_fnc_endCam = {
    params ["_cam"];
    _cam cameraEffect ["terminate", "back"];
    camDestroy _cam;
};

[] spawn {
    if ( isClass (configFile >> "CfgPatches" >> "cba_settings") ) then {
        waitUntil { missionNamespace getVariable ["cba_settings_ready", false] };
    };
    uiSleep 3;

    private _unit = player;
    removeAllWeapons _unit;
    removeHeadgear _unit;
    removeGoggles _unit;
    if ( hmd _unit isNotEqualTo "" ) then { _unit unlinkItem hmd _unit; };
    _unit setFace "WhiteHead_02";
    _unit setDir 0;
    _unit switchMove "AmovPercMstpSnonWnonDnon";
    setDate [2035, 6, 21, 12, 0];
    0 setFog 0;
    0 setOvercast 0;
    forceWeatherChange;
    showCinemaBorder false;
    cameraEffectEnableHUD false;
    uiSleep 2;

    {
        private _brand = _x;
        private _pack = "cigs_" + _brand + "_cigpack";
        if !( isClass (configFile >> "CfgMagazines" >> _pack) ) then { ["missing", _pack] call brandshots_fnc_log; continue };
        private _cig0 = getText (configFile >> "CfgMagazines" >> _pack >> "cigs_item_glasses");
        private _base = _cig0 select [0, count _cig0 - 1];
        ["brand", _brand, _cig0] call brandshots_fnc_log;

        // the face, every stage, from the front
        _unit enableSimulation false;
        private _cam = [_unit, 0, 0.9, 0.18] call brandshots_fnc_cam;
        for "_s" from 0 to 4 do {
            removeGoggles _unit;
            _unit addGoggles (_base + str _s);
            uiSleep 1;
            [format ["%1_face_s%2", _brand, _s]] call brandshots_fnc_shot;
        };
        [_cam] call brandshots_fnc_endCam;

        // from the side
        _cam = [_unit, 90, 0.8, 0.2] call brandshots_fnc_cam;
        {
            removeGoggles _unit;
            _unit addGoggles (_base + str _x);
            uiSleep 1;
            [format ["%1_side_s%2", _brand, _x]] call brandshots_fnc_shot;
        } forEach [0, 4];
        [_cam] call brandshots_fnc_endCam;
        _unit enableSimulation true;

        // lit: smoking at a high frequency, so the glow of the last puff is still on
        removeGoggles _unit;
        _unit addGoggles _cig0;
        private _freq = missionNamespace getVariable ["cigs_core_set_smoking_frequency", 1];
        missionNamespace setVariable ["cigs_core_set_smoking_frequency", 40];
        [_unit, true] call cigs_core_fnc_start_cig;
        uiSleep 7;
        missionNamespace setVariable ["cigs_core_set_smoking_frequency", _freq];
        _unit enableSimulation false;
        _cam = [_unit, 20, 0.9, 0.2] call brandshots_fnc_cam;
        [format ["%1_lit", _brand]] call brandshots_fnc_shot;
        [_cam] call brandshots_fnc_endCam;
        _unit enableSimulation true;
        _unit setVariable ["cigs_isConsuming", false, true];
        uiSleep 3;
        removeGoggles _unit;

        // on the ground: the pack's own ground item, a pack and a cigarette in a weapon holder
        private _front = (getPosATL _unit) vectorAdd [0, 1.6, 0];
        private _item = createVehicle [(_pack select [0, count _pack - 4]) + "packItem", _front vectorAdd [-0.25, 0, 0], [], 0, "CAN_COLLIDE"];
        private _holder = createVehicle ["GroundWeaponHolder_Scripted", _front vectorAdd [0.25, 0, 0], [], 0, "CAN_COLLIDE"];
        _holder addItemCargoGlobal [_cig0, 1];
        _holder addMagazineCargoGlobal [_pack, 1];
        private _cam2 = "camera" camCreate (_front vectorAdd [0, -0.55, 0.65]);
        _cam2 cameraEffect ["internal", "back"];
        _cam2 camSetTarget (_front vectorAdd [0, 0, 0.02]);
        _cam2 camSetFov 0.45;
        _cam2 camCommit 0;
        uiSleep 1.5;
        [format ["%1_ground", _brand]] call brandshots_fnc_shot;
        [_cam2] call brandshots_fnc_endCam;
        ["ground", typeOf _item, str !isNull _item] call brandshots_fnc_log;
        deleteVehicle _item;
        deleteVehicle _holder;

        // removeItem, not removeItems: removeItems looks the class up in CfgWeapons, and a cigarette is CfgGlasses
        while { _cig0 in items _unit } do { _unit removeItem _cig0; };
        removeGoggles _unit;
        { deleteVehicle _x } forEach (nearestObjects [_unit, ["GroundWeaponHolder", "WeaponHolderSimulated"], 5]);
        uiSleep 1;
    } forEach BRANDS;

    ["done", "true"] call brandshots_fnc_log;
    uiNamespace setVariable ["brandshots_done", true];
    endMission "END1";
    uiSleep 10;
    forceEnd;
};
