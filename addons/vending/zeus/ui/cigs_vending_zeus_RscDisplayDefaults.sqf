// The Global Defaults window's script (BIS_fnc_initDisplay, CfgScriptPaths >> cigs_vending_zeus): first a row per column
// (cigs_vending_zeus_fnc_attributeDefaults "rows", below the fill buttons), then Bohemia's layout script of every Zeus
// attributes window, which sizes the window to the rows, and last the field group's script. Compiled once per game.
if ((_this select 0) == "onLoad") then {
    with missionNamespace do {
        ["rows", _this select 1] call (missionNamespace getVariable ["cigs_vending_zeus_fnc_attributeDefaults", {}]);
    };
};
private _layout = uiNamespace getVariable "cigs_vending_zeus_fnc_layout";
if (isNil "_layout") then {
    _layout = compileScript ["\A3\ui_f_curator\UI\Displays\RscDisplayAttributes.sqf", true];
    uiNamespace setVariable ["cigs_vending_zeus_fnc_layout", _layout];
};
_this call _layout;

if ((_this select 0) == "onLoad") then {
    private _display = (_this select 1) select 0;
    // the title: "Edit Global Defaults"
    private _template = getText (configFile >> (_this select 2) >> "Controls" >> "Title" >> "text");
    (_display displayCtrl 30002) ctrlSetText format [_template, toUpper localize "STR_cigs_vending_moduleDefaults"];   // IDC_RSCDISPLAYATTRIBUTES_TITLE
    // the field group's script (Bohemia's attribute framework, as onSetFocus would start it), now that the rows exist
    [[_display displayCtrl 95300], "cigs_vending_zeus_RscAttributeDefaults", "cigs_vending_zeus"] call (uiNamespace getVariable "BIS_fnc_initCuratorAttribute");   // IDC_DEFAULTS (defaults_defines.hpp)
};
