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
private _width = _height / pixelH * pixelW;
private _left = safeZoneX + (safeZoneW - _width) / 2;
private _top = safeZoneY + (safeZoneH - _height) / 2;
private _titleHeight = safeZoneH * 0.035;
private _infoHeight = safeZoneH * 0.055;

if (_window) then {
    private _picture = _display ctrlCreate ["RscPicture", -1];
    _picture ctrlSetPosition [_left, _top, _width, _height];
    _picture ctrlSetText format ["#(argb,1024,1024,1)r2t(%1,1.0)", INSPECT_R2T];
    _picture ctrlEnable false;
    _picture ctrlCommit 0;
};

{
    _x params ["_text", "_y", "_h"];
    private _line = _display ctrlCreate ["RscStructuredText", -1];
    _line ctrlSetBackgroundColor [0.1, 0.1, 0.11, 0.9];
    _line ctrlSetPosition [_left, _y, _width, _h];
    _line ctrlSetStructuredText composeText [text _text setAttributes ["align", "center", "size", str (safeZoneH * 0.5)]];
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
    if (_unit isEqualTo (GVAR(inspect_view) get "unit")) then { (GVAR(inspect_view) get "display") closeDisplay 2 };
}] call CBA_fnc_addEventHandler];
