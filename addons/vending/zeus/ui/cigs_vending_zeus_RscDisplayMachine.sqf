// The machine window's script (BIS_fnc_initDisplay, CfgScriptPaths >> cigs_vending_zeus): lays the window out, starts
// its pages and shows a tab (cigs_vending_zeus_fnc_initWindow). Bohemia's framework calls it inside uiNamespace; the
// function runs in missionNamespace, where the mission's variables and CBA's events are.
if ((_this select 0) == "onLoad") then {
    with missionNamespace do { ["onLoad", _this select 1] call (missionNamespace getVariable ["cigs_vending_zeus_fnc_initWindow", {}]) };
};
