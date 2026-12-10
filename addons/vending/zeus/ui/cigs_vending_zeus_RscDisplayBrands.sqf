// The Brands window's script (BIS_fnc_initDisplay, CfgScriptPaths >> cigs_vending_zeus): first a row per column
// (cigs_vending_zeus_fnc_createBrandRows), then Bohemia's layout script of every Zeus attributes window, the same one
// RscDisplayAttributesVehicleEmpty includes, which sizes the window to the rows, and last the field group's script.
// Compiled once per game.
if ((_this select 0) == "onLoad") then {
    with missionNamespace do { [(_this select 1) select 0] call (missionNamespace getVariable ["cigs_vending_zeus_fnc_createBrandRows", {}]) };
};
private _layout = uiNamespace getVariable "cigs_vending_zeus_fnc_layout";
if (isNil "_layout") then {
    _layout = compileScript ["\A3\ui_f_curator\UI\Displays\RscDisplayAttributes.sqf", true];
    uiNamespace setVariable ["cigs_vending_zeus_fnc_layout", _layout];
};
_this call _layout;

// the title: the machine and the window ("Edit Cigarette Vending Machine (Pole): Brands"), also when a module opened it
if ((_this select 0) == "onLoad") then {
    private _display = (_this select 1) select 0;
    private _target = missionNamespace getVariable ["BIS_fnc_initCuratorAttributes_target", objNull];
    private _machine = _target getVariable ["bis_fnc_curatorAttachObject_object", _target];
    private _template = getText (configFile >> (_this select 2) >> "Controls" >> "Title" >> "text");
    private _name = format ["%1: %2", getText (configOf _machine >> "displayName"), localize "STR_cigs_vending_zeus_brands"];
    (_display displayCtrl 30002) ctrlSetText format [_template, toUpper _name];   // IDC_RSCDISPLAYATTRIBUTES_TITLE
};

// the field group's script (Bohemia's attribute framework, as onSetFocus would start it), now that the rows exist
if ((_this select 0) == "onLoad") then {
    private _group = ((_this select 1) select 0) displayCtrl 94620;   // IDC_BRANDS (script_component.hpp)
    [[_group], "cigs_vending_zeus_RscAttributeBrands", "cigs_vending_zeus"] call (uiNamespace getVariable "BIS_fnc_initCuratorAttribute");
};
