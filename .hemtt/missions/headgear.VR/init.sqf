// Headgear face shots (#429): a close-up of the player's face for every headgear model, to find the headgear that
// covers the mouth. tools\headgear-faces.ps1 compares the pictures and sorts them.
//
// Per model, two pictures in Screenshots\cigs_headgear\:  hNNNN_cig.png (cigarette on), hNNNN_nocig.png (no cigarette)
// and the baseline without headgear:                       base_cig.png, base_nocig.png
// The RPT gets one line per headgear class and per model ("[cigs][headgear] class|..." / "model|..."); the runner reads them.
// A class line has the class's parent, so the review page can write the compat config with the right inheritance.
//
// Only one class per model is shot: the colour variants of a helmet share its model. A class without a model is logged
// as "nomodel" and not shot.

if !( hasInterface ) exitWith {};

#define WAIT_HEADGEAR 1.5  // seconds after a headgear change, for the model and its textures to load
#define WAIT_CIG      0.3   // seconds after the cigarette goes on or off
#define CIG_CLASS     "cigs_apollo_cig0"
// the backslash written as a character code, so no tool reads it as an escape
#define FOLDER        ("cigs_headgear" + toString [92])

headgear_fnc_log = { diag_log text ("[cigs][headgear] " + (_this joinString "|")); };

headgear_fnc_shot = {
    params ["_name"];
    private _ok = screenshot (FOLDER + _name + ".png");
    if !( _ok ) then { ["ERROR", "screenshot failed", _name] call headgear_fnc_log; };
    // the screenshot is taken from the next frame drawn: wait until it is, before anything on the unit changes
    private _frame = diag_frameNo;
    waitUntil { diag_frameNo > _frame + 2 };
    _ok
};

[] spawn {
    if ( isClass (configFile >> "CfgPatches" >> "cba_settings") ) then {
        waitUntil { missionNamespace getVariable ["cba_settings_ready", false] };
    };
    uiSleep 2;

    private _unit = player;

    // a plain unit: nothing on the head, no weapon (the unarmed idle keeps the head still and facing forward)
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
    uiSleep 2;

    // freeze the unit, so the pictures only differ where the headgear and the cigarette are
    _unit enableSimulation false;

    // close-up of the face, looking straight at the mouth
    private _dir = getDirVisual _unit;
    // aimed a bit above the mouth, so tall helmets fit in the picture
    private _mouth = (eyePos _unit) vectorAdd [0, 0, -0.07];
    private _aim = _mouth vectorAdd [0, 0, 0.05];
    private _camPos = _aim vectorAdd [0.9 * sin _dir, 0.9 * cos _dir, 0.03];
    private _cam = "camera" camCreate ASLToAGL _camPos;
    _cam cameraEffect ["internal", "back"];
    _cam camSetTarget ASLToAGL _aim;
    _cam camSetFov 0.2;
    _cam camCommit 0;
    showCinemaBorder false;
    cameraEffectEnableHUD false;
    uiSleep 1;

    // every headgear item that units or the arsenal can use, grouped by model
    private _models = createHashMap;
    private _order = [];
    private _classes = "getNumber (_x >> 'scope') >= 1 && { getNumber (_x >> 'ItemInfo' >> 'type') == 605 }" configClasses (configFile >> "CfgWeapons");
    {
        private _class = configName _x;
        private _model = toLowerANSI getText (_x >> "ItemInfo" >> "uniformModel");
        if ( _model select [0, 1] == toString [92] ) then { _model = _model select [1]; };
        if ( _model isNotEqualTo "" && { !(".p3d" in _model) } ) then { _model = _model + ".p3d"; };
        private _addon = (configSourceAddonList _x) param [0, ""];
        // the mod that defines the class first (configSourceMod is the last one that changed it, e.g. ACE)
        private _mod = (configSourceModList _x) param [0, ""];
        private _parent = configName inheritsFrom _x;

        if ( _model isEqualTo "" ) then {
            ["nomodel", _class, _parent, _addon, _mod, getText (_x >> "displayName")] call headgear_fnc_log;
        } else {
            ["class", _class, _parent, _model, _addon, _mod, getText (_x >> "displayName")] call headgear_fnc_log;
            if !( _model in _models ) then { _models set [_model, _class]; _order pushBack _model; };
        };
    } forEach _classes;
    ["count", str count _classes, str count _order] call headgear_fnc_log;

    // baseline: no headgear
    _unit addGoggles CIG_CLASS;
    uiSleep WAIT_HEADGEAR;
    private _ok = ["base_cig"] call headgear_fnc_shot;
    removeGoggles _unit;
    uiSleep WAIT_CIG;
    _ok = _ok && { ["base_nocig"] call headgear_fnc_shot };

    // tools\headgear-faces.ps1 -Resume writes skip.txt: the number of models shot in an earlier session. The game stops
    // saving screenshots after about 10 GB in one session, so a big modset takes two.
    private _skip = 0;
    if ( fileExists "skip.txt" ) then { _skip = parseNumber loadFile "skip.txt"; };
    if ( _skip > 0 ) then { ["skip", str _skip] call headgear_fnc_log; };

    if ( _ok ) then {
        // the cigarette goes on and off in turn, so each model needs only one cigarette change
        private _cigOn = false;
        {
            if ( _forEachIndex < _skip ) then { continue; };
            private _model = _x;
            private _class = _models get _model;
            private _name = str (_forEachIndex + 1);
            while { count _name < 4 } do { _name = "0" + _name; };
            _name = "h" + _name;

            _unit addHeadgear _class;
            private _worn = headgear _unit isEqualTo _class;
            uiSleep WAIT_HEADGEAR;
            private _first = [_name + (["_nocig", "_cig"] select _cigOn)] call headgear_fnc_shot;
            if ( _cigOn ) then { removeGoggles _unit; } else { _unit addGoggles CIG_CLASS; };
            _cigOn = !_cigOn;
            uiSleep WAIT_CIG;
            private _second = [_name + (["_nocig", "_cig"] select _cigOn)] call headgear_fnc_shot;
            removeHeadgear _unit;

            ["model", _name, _model, _class, str _worn] call headgear_fnc_log;
            if !( _first && _second ) exitWith { _ok = false; };
            if ( _forEachIndex % 25 == 0 ) then { systemChat format ["Headgear shots: %1 / %2", _forEachIndex + 1, count _order]; };
        } forEach _order;
    };

    ["done", str _ok] call headgear_fnc_log;

    _cam cameraEffect ["terminate", "back"];
    camDestroy _cam;

    // flag for init3DEN.sqf: the editor quits the game once the preview has ended
    uiNamespace setVariable ["headgear_done", true];
    endMission "END1";
    uiSleep 10;
    forceEnd;
};
