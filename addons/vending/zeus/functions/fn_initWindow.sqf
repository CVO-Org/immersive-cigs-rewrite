#include "..\script_component.hpp"

/*
* Author: Zorn
* The machine window (ui.hpp, cigs_vending_zeus_RscDisplayMachine): tabs on top (Configure, Brands, Stock), one page
* per tab below them, all at the same place. Bohemia's layout script stacks the field groups of an attributes window
* one below the other, so this lays the window out itself, the same way otherwise: centred, as tall as the tallest
* page, OK and Cancel below. Then it starts each page's script (Bohemia's attribute framework: "onLoad" now, "confirmed"
* on OK, "onUnload") and shows the tab cigs_vending_zeus_fnc_openWindow asked for (else Configure).
* - "onLoad" (the window's script, ui\cigs_vending_zeus_RscDisplayMachine.sqf): [display]
* - "tab" (the tabs): [display, tab index]
* A module whose window opens next to a machine says so, deletes itself and closes the window.
*
* Arguments:
* 0: Mode <STRING> "onLoad" or "tab"
* 1: [Display, tab index] <ARRAY>
*
* Return Value:
* None
*
* Example:
* ["tab", [_display, 1]] call cigs_vending_zeus_fnc_initWindow
*
* Public: No
*/

params [["_mode", "", [""]], ["_params", []]];
_params params [["_display", displayNull, [displayNull]], ["_tab", 0, [0]]];
if (isNull _display) exitWith {};

private _pages = [IDC_CONFIGURE, IDC_BRANDS, IDC_STOCK] apply { _display displayCtrl _x };

if (_mode == "tab") exitWith {
    { _x ctrlShow (_forEachIndex == _tab) } forEach _pages;
};
if (_mode != "onLoad") exitWith {};

private _target = missionNamespace getVariable ["BIS_fnc_initCuratorAttributes_target", objNull];
private _machine = [_target, _display] call FUNC(getMachine);
if (isNull _machine) exitWith {
    if (_target isKindOf QGVAR(module)) then { deleteVehicle _target };
};

[_display] call FUNC(createRows);

// Bohemia's layout (\A3\ui_f_curator\UI\Displays\RscDisplayAttributes.sqf), with the tabs and the pages
private _ctrlBackground = _display displayCtrl 30001;   // IDC_RSCDISPLAYATTRIBUTES_BACKGROUND
private _ctrlTitle = _display displayCtrl 30002;        // IDC_RSCDISPLAYATTRIBUTES_TITLE
private _ctrlContent = _display displayCtrl 30003;      // IDC_RSCDISPLAYATTRIBUTES_CONTENT
private _ctrlButtonOK = _display displayCtrl 1;
private _ctrlButtonCancel = _display displayCtrl 2;
private _backgroundPos = ctrlPosition _ctrlBackground;
private _titlePos = ctrlPosition _ctrlTitle;
private _contentPos = ctrlPosition _ctrlContent;
private _titleOffsetY = (_backgroundPos select 1) - (_titlePos select 1) - (_titlePos select 3);
private _contentOffsetY = (_contentPos select 1) - (_backgroundPos select 1);

// the window's map (behind the fields) shows only while Zeus is on its map, where it stands in for it
private _ctrlMap = _display displayCtrl 50;   // IDC_RSCDISPLAYCURATOR_MAINMAP
_ctrlMap ctrlEnable false;
if (visibleMap) then {
    private _ctrlCuratorMap = (findDisplay 312) displayCtrl 50;
    _ctrlMap ctrlMapAnimAdd [0, ctrlMapScale _ctrlCuratorMap, _ctrlCuratorMap ctrlMapScreenToWorld [0.5, 0.5]];
    ctrlMapAnimCommit _ctrlMap;
} else {
    _ctrlMap ctrlShow false;
};

private _gridH = GRID_H;
private _ctrlTabs = _display displayCtrl IDC_TABS;
private _tabsPos = ctrlPosition _ctrlTabs;
_ctrlTabs ctrlSetPosition [0, _contentOffsetY, _tabsPos select 2, _tabsPos select 3];
_ctrlTabs ctrlCommit 0;
private _pageY = _contentOffsetY + (_tabsPos select 3) + 0.3 * _gridH;
private _height = 0;
{
    private _position = ctrlPosition _x;
    _x ctrlSetPosition [0, _pageY, _position select 2, _position select 3];
    _x ctrlCommit 0;
    _height = _height max (_position select 3);
} forEach _pages;
private _posH = ((_pageY + _height + _contentOffsetY) min 0.9) * 0.5;

// the title: the machine's name
private _template = getText (configFile >> QGVAR(RscDisplayMachine) >> "Controls" >> "Title" >> "text");
_ctrlTitle ctrlSetText format [_template, toUpper getText (configOf _machine >> "displayName")];
_titlePos set [1, (0.5 - _posH) - (_titlePos select 3) - _titleOffsetY];
_ctrlTitle ctrlSetPosition _titlePos;
_ctrlTitle ctrlCommit 0;
{
    _x params ["_ctrl", "_position"];
    _position set [1, 0.5 - _posH];
    _position set [3, _posH * 2];
    _ctrl ctrlSetPosition _position;
    _ctrl ctrlCommit 0;
} forEach [[_ctrlContent, _contentPos], [_ctrlBackground, _backgroundPos]];
{
    private _position = ctrlPosition _x;
    _position set [1, 0.5 + _posH + _titleOffsetY];
    _x ctrlSetPosition _position;
    _x ctrlCommit 0;
} forEach [_ctrlButtonOK, _ctrlButtonCancel];
ctrlSetFocus _ctrlButtonOK;

// each page's script, as Bohemia's framework starts a field group's (onSetFocus)
{
    [[_x select 0], _x select 1, QUOTE(SUBADDON)] call (uiNamespace getVariable "BIS_fnc_initCuratorAttribute");
} forEach [
    [_pages select 0, QGVAR(RscAttributeConfigure)],
    [_pages select 1, QGVAR(RscAttributeBrands)],
    [_pages select 2, QGVAR(RscAttributeStock)]
];

// the tab asked for (cigs_vending_zeus_fnc_openWindow), else Configure
_tab = 0 max (uiNamespace getVariable [QGVAR(tab), 0]) min 2;
uiNamespace setVariable [QGVAR(tab), nil];
_ctrlTabs lbSetCurSel _tab;
["tab", [_display, _tab]] call FUNC(initWindow);
_ctrlTabs ctrlAddEventHandler ["ToolBoxSelChanged", {
    params ["_ctrlTabs", "_tab"];
    with missionNamespace do { ["tab", [ctrlParent _ctrlTabs, _tab]] call FUNC(initWindow) };
}];
