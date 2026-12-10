// The Configure window's script (BIS_fnc_initDisplay, CfgScriptPaths >> cigs_vending_zeus): Bohemia's layout script of every
// Zeus attributes window, the same one RscDisplayAttributesVehicleEmpty includes. Compiled once per game.
private _layout = uiNamespace getVariable "cigs_vending_zeus_fnc_layout";
if (isNil "_layout") then {
    _layout = compileScript ["\A3\ui_f_curator\UI\Displays\RscDisplayAttributes.sqf", true];
    uiNamespace setVariable ["cigs_vending_zeus_fnc_layout", _layout];
};
_this call _layout;

// the title: the machine and the window ("Edit Cigarette Vending Machine (Pole): Configure"), also when a module opened it
if ((_this select 0) == "onLoad") then {
    private _display = (_this select 1) select 0;
    private _target = missionNamespace getVariable ["BIS_fnc_initCuratorAttributes_target", objNull];
    private _machine = _target getVariable ["bis_fnc_curatorAttachObject_object", _target];
    private _template = getText (configFile >> (_this select 2) >> "Controls" >> "Title" >> "text");
    private _name = format ["%1: %2", getText (configOf _machine >> "displayName"), localize "STR_cigs_vending_zeus_configure"];
    (_display displayCtrl 30002) ctrlSetText format [_template, toUpper _name];   // IDC_RSCDISPLAYATTRIBUTES_TITLE
};
