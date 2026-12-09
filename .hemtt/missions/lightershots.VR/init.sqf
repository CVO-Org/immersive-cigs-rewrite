// Lighter shots: pictures of the lighters, matches and matchbook on the ground, in Screenshots\cigs_lighters\:
//   row_front, row_left, row_top, row_low   a row of every pickup object, their weapon holders in a second row behind
//   close_<class>                           each new pickup object on its own, close up
// The RPT gets "[cigs][lightershots] ..." lines.
// Screenshots need HDR quality >= 16 and no -profiles parameter.
//
// Run it chained last, after a modset:  hemtt launch default lightershots

if !( hasInterface ) exitWith {};

#define FOLDER ("cigs_lighters" + toString [92])

lightershots_fnc_log = { diag_log text ("[cigs][lightershots] " + (_this joinString "|")); };

// the camera jumped there with camCommit 0: a moment for the motion blur, then a few frames for the file to be written
lightershots_fnc_shot = {
    params ["_name"];
    uiSleep 0.6;
    private _ok = screenshot (FOLDER + _name + ".png");
    if !( _ok ) then { ["ERROR", "screenshot failed", _name] call lightershots_fnc_log; };
    private _frame = diag_frameNo;
    waitUntil { diag_frameNo > _frame + 2 };
    ["shot", _name, str _ok] call lightershots_fnc_log;
    _ok
};

[] spawn {
    if ( isClass (configFile >> "CfgPatches" >> "cba_settings") ) then {
        waitUntil { missionNamespace getVariable ["cba_settings_ready", false] };
    };
    uiSleep 1;

    setDate [2035, 6, 24, 13, 0];
    0 setFog 0;
    0 setOvercast 0;
    forceWeatherChange;
    showCinemaBorder false;
    cameraEffectEnableHUD false;

    // a row of pickup objects 12 cm apart, 20 m out on the VR ground; weapon holders in a second row behind
    private _base = player getPos [20, getDir player];
    _base set [2, 0];
    private _dir = getDir player;
    private _row = ["cigs_lighter_zippoObject", "cigs_lighter_disposableObject", "cigs_lighter_cricketObject", "cigs_matches_standardObject", "cigs_matches_stormObject", "cigs_matches_storm_openObject", "cigs_matchbookObject"];
    private _spawned = [];
    {
        if !( isClass (configFile >> "CfgVehicles" >> _x) ) then { ["missing", _x] call lightershots_fnc_log; };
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
    } forEach ["cigs_lighter_zippo", "cigs_lighter_disposable", "cigs_lighter_cricket", "cigs_matches_standard", "cigs_matches_storm", "cigs_matchbook"];

    private _cam = "camera" camCreate (_base vectorAdd [0, 0, 1]);
    _cam cameraEffect ["internal", "back"];
    uiSleep 1;  // let textures stream in

    private _target = (_base getPos [0.07, _dir]) vectorAdd [0, 0, 0.01];
    // [file, camera offset from the target: distance along the row's front, sideways, height]
    {
        _x params ["_file", "_back", "_side", "_up"];
        private _pos = ((_target getPos [_back, _dir + 180]) getPos [_side, _dir + 90]);
        _pos set [2, _up];
        _cam camSetPos _pos;
        _cam camSetTarget _target;
        _cam camSetFov 0.35;
        _cam camCommit 0;
        [_file] call lightershots_fnc_shot;
    } forEach [
        ["row_front", 0.55, 0, 0.30],
        ["row_left", 0.45, -0.35, 0.25],
        ["row_top", 0.05, 0, 0.62],
        ["row_low", 0.45, 0.15, 0.06]
    ];

    // each new pickup object on its own, close up
    {
        private _obj = _spawned select _x;
        private _pos = _obj getPos [0.16, (getDir _obj) + 200];
        _pos set [2, 0.11];
        _cam camSetPos _pos;
        _cam camSetTarget (getPosATL _obj vectorAdd [0, 0, 0.005]);
        _cam camSetFov 0.35;
        _cam camCommit 0;
        ["close_" + (typeOf _obj)] call lightershots_fnc_shot;
    } forEach [1, 2, 4, 5];

    _cam cameraEffect ["terminate", "back"];
    camDestroy _cam;
    { deleteVehicle _x } forEach _spawned;

    ["done", "true"] call lightershots_fnc_log;
    uiNamespace setVariable ["lightershots_done", true];
    endMission "END1";
    uiSleep 10;
    forceEnd;
};
