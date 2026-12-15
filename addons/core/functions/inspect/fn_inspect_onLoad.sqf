#include "..\..\script_component.hpp"

/*
* Author: Zorn
* onLoad of the inspect view (#571): the picture with the item's name above and the controls below, the mouse handlers
* and the per-frame update.
*
* Arguments:
* 0: Display <DISPLAY>
*
* Return Value:
* None
*
* Example:
* (onLoad of cigs_core_inspect)
*
* Public: No
*/

params ["_display"];

private _view = GVAR(inspect_view);
private _name = getText ((_view get "item") call CBA_fnc_getItemConfig >> "displayName");

// the window in the middle of the screen, or the whole screen
private _window = _view get "window";
private _height = _view get "height";
private _pictureWidth = _height * safeZoneW / safeZoneH;
private _width = [_pictureWidth, INSPECT_COLUMNS * INSPECT_GRID_W min _pictureWidth] select _window;
private _left = safeZoneX + (safeZoneW - _width) / 2;
private _top = safeZoneY + (safeZoneH - _height) / 2;
private _titleHeight = INSPECT_GRID_H;
private _infoHeight = INSPECT_GRID_H;

private _background = _display displayCtrl IDC_INSPECT_BACKGROUND;
_background ctrlSetPosition [_left, _top, _width, _height];
_background ctrlShow _window;
_background ctrlCommit 0;

if ("model" in _view) then {
    private _control = _display ctrlCreate [QGVAR(inspect_object), IDC_INSPECT_OBJECT];
    _control ctrlSetModel (_view get "model");
    _control ctrlEnable false;    // the engine would let the mouse drag it
    _view set ["control", _control];
    _view set ["middleOfWindow", [_left + _width / 2, _top + _height / 2]];
    [] call FUNC(inspect_show);
};

if (_window && { "camera" in _view }) then {
    // the camera always draws in the shape of the screen: the picture keeps it, the group cuts off what's too wide
    private _group = _display ctrlCreate ["RscControlsGroupNoScrollbars", -1];
    _group ctrlSetPosition [_left, _top, _width, _height];
    _group ctrlEnable false;
    _group ctrlCommit 0;

    private _picture = _display ctrlCreate ["RscPicture", -1, _group];
    _picture ctrlSetPosition [(_width - _pictureWidth) / 2, 0, _pictureWidth, _height];
    _picture ctrlSetText format ["#(argb,2048,1024,1)r2t(%1,1.0)", INSPECT_R2T];
    _picture ctrlEnable false;
    _picture ctrlCommit 0;
};

{
    _x params ["_text", "_y", "_h"];
    private _line = _display ctrlCreate ["RscStructuredText", -1];
    _line ctrlSetBackgroundColor [0.1, 0.1, 0.11, 0.9];
    _line ctrlSetPosition [_left, _y, _width, _h];
    _line ctrlSetStructuredText composeText [text _text setAttributes ["align", "center", "size", "0.85"]];
    _line ctrlEnable false;
    _line ctrlCommit 0;
} forEach [
    [_name, [_top, _top - _titleHeight] select _window, _titleHeight],
    [LLSTRING(inspect_info), [_top + _height - _infoHeight, _top + _height] select _window, _infoHeight]
];

_display displayAddEventHandler ["MouseButtonDown", {
    params ["", "_button"];
    if (_button in [0, 1]) then {
        GVAR(inspect_view) set ["mouse", getMousePosition];
        GVAR(inspect_view) set ["drag", _button];
    };
    false
}];
_display displayAddEventHandler ["MouseButtonUp", {
    params ["", "_button"];
    if (_button isEqualTo (GVAR(inspect_view) get "drag")) then { GVAR(inspect_view) set ["drag", -1] };
    false
}];
_display displayAddEventHandler ["MouseZChanged", {
    params ["", "_change"];
    private _fov = (GVAR(inspect_view) get "fov") * (INSPECT_ZOOM_STEP ^ _change);
    GVAR(inspect_view) set ["fov", INSPECT_FOV_MIN max _fov min INSPECT_FOV_MAX];
    false
}];

_view set ["display", _display];
_view set ["pfh", [FUNC(inspect_update), 0, _display] call CBA_fnc_addPerFrameHandler];

// ACE Medical doesn't change the unit's damage, it has its own event
_view set ["woundEH", ["ace_medical_woundReceived", {
    params ["_unit"];
    if (isNil QGVAR(inspect_view)) exitWith {};
    if (_unit isEqualTo (GVAR(inspect_view) get "unit")) then {
        GVAR(inspect_view) deleteAt "inventory";
        (GVAR(inspect_view) get "display") closeDisplay 2;
    };
}] call CBA_fnc_addEventHandler];
