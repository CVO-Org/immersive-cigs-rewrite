// Inspect shots: pictures of the inspect view (#571), in Screenshots\cigs_inspect\:
//   <class>_start, _turned, _zoomed    each item as it opens, turned, zoomed in
//   night_<class>                      at midnight
//   box_<n>                            the box without the item, in all six directions: nothing but dark walls
// Screenshots have no UI, and the view is a window: these pictures show it on the whole screen, as it is with
// Picture-in-Picture off. After them the window itself opens on a few items for 3 s each, with a "window" line and the
// time in the RPT: to get a picture of it, capture the game's window from outside.
// The RPT gets "[cigs][inspectshots] ..." lines.
// Screenshots need HDR quality >= 16 and no -profiles parameter.
//
// Run it chained last, after a modset:  hemtt launch default inspectshots

if !( hasInterface ) exitWith {};

#define FOLDER ("cigs_inspect" + toString [92])

inspectshots_fnc_log = { diag_log text ("[cigs][inspectshots] " + (_this joinString "|")); };

// a moment for the camera's motion blur, then a few frames for the file to be written
inspectshots_fnc_shot = {
    params ["_name"];
    uiSleep 0.6;
    private _ok = screenshot (FOLDER + _name + ".png");
    if !( _ok ) then { ["ERROR", "screenshot failed", _name] call inspectshots_fnc_log; };
    private _frame = diag_frameNo;
    waitUntil { diag_frameNo > _frame + 2 };
    ["shot", _name, str _ok] call inspectshots_fnc_log;
    _ok
};

// the real view, as the context menu opens it
inspectshots_fnc_open = {
    params ["_item", ["_window", false]];
    private _ok = [player, _item, _window] call cigs_core_fnc_inspect;
    if !( _ok ) then { ["ERROR", "did not open", _item] call inspectshots_fnc_log; };
    uiSleep 1;  // let textures stream in
    _ok
};

// the window, long enough to capture it from outside
inspectshots_fnc_window = {
    params ["_item", "_note", ["_view", []]];
    if ( [_item, true] call inspectshots_fnc_open ) then {
        { cigs_core_inspect_view set _x } forEach _view;
        uiSleep 0.5;
        ["window", _note, _item, (systemTime select [3, 4]) joinString ":"] call inspectshots_fnc_log;
        uiSleep 3;
    };
    call inspectshots_fnc_close;
};

inspectshots_fnc_close = {
    (findDisplay 94591) closeDisplay 2;
    private _until = diag_tickTime + 3;
    waitUntil { isNil "cigs_core_inspect_view" || { diag_tickTime > _until } };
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

    {
        if ( [_x] call inspectshots_fnc_open ) then {
            [_x + "_start"] call inspectshots_fnc_shot;

            cigs_core_inspect_view set ["azimuth", (cigs_core_inspect_view get "azimuth") + 35];
            cigs_core_inspect_view set ["pitch", 25];
            [_x + "_turned"] call inspectshots_fnc_shot;

            cigs_core_inspect_view set ["fov", 0.12];
            [_x + "_zoomed"] call inspectshots_fnc_shot;
        };
        call inspectshots_fnc_close;
    } forEach [
        "cigs_marlboro_cigpack", "cigs_hatamen_cigpack", "cigs_cigars_cigarbox_5", "cigs_crayons_crayonpack", "cigs_pops_poppack",
        "cigs_lighter_zippo", "cigs_lighter_zippo_raven_brass", "cigs_lighter_zippo_raven_black", "cigs_lighter_cricket", "cigs_matches_standard", "cigs_matchbook",
        "cigs_marlboro_cig0", "cigs_marlboro_cig3", "cigs_belomorkanal_cig0_nv", "cigs_cigars_cigar0", "cigs_crayons_crayon_red", "cigs_pops_pop0",
        "cigs_marlboro_butt", "cigs_vending_coin"
    ];

    // the box: nothing of the world may be visible
    if ( ["cigs_marlboro_cigpack"] call inspectshots_fnc_open ) then {
        hideObject (cigs_core_inspect_view get "object");
        cigs_core_inspect_view set ["fov", 0.6];
        {
            _x params ["_azimuth", "_pitch"];
            cigs_core_inspect_view set ["azimuth", _azimuth];
            cigs_core_inspect_view set ["pitch", _pitch];
            [format ["box_%1", _forEachIndex]] call inspectshots_fnc_shot;
        } forEach [[0, 0], [90, 0], [180, 0], [270, 0], [0, 89], [0, -89], [45, 35], [225, -35]];
    };
    call inspectshots_fnc_close;

    ["PiP", str isPiPEnabled] call inspectshots_fnc_log;
    {
        [_x, "day"] call inspectshots_fnc_window;
        [_x, "day_zoomed", [["azimuth", 30], ["pitch", 20], ["fov", 0.1]]] call inspectshots_fnc_window;
    } forEach ["cigs_marlboro_cigpack", "cigs_lighter_zippo", "cigs_marlboro_cig0"];

    setDate [2035, 6, 24, 0, 0];
    uiSleep 2;
    {
        if ( [_x] call inspectshots_fnc_open ) then { ["night_" + _x] call inspectshots_fnc_shot; };
        call inspectshots_fnc_close;
    } forEach ["cigs_marlboro_cigpack", "cigs_lighter_zippo", "cigs_marlboro_cig0"];

    { [_x, "night"] call inspectshots_fnc_window } forEach ["cigs_marlboro_cigpack", "cigs_lighter_zippo", "cigs_marlboro_cig0"];

    // the player's own view again, nothing left of the box
    ["after"] call inspectshots_fnc_shot;

    ["done", "true"] call inspectshots_fnc_log;
    uiNamespace setVariable ["inspectshots_done", true];
    endMission "END1";
    uiSleep 10;
    forceEnd;
};
