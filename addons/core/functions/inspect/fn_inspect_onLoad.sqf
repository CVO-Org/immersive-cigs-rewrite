#include "..\..\script_component.hpp"

/*
* Author: Zorn
* onLoad of the inspect view (#571): the item's name on top, the controls at the bottom, the mouse handlers and the
* per-frame update.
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

{
    _x params ["_text", "_y"];
    private _line = _display ctrlCreate ["ctrlStructuredText", -1];
    _line ctrlSetBackgroundColor [0, 0, 0, 0.5];
    _line ctrlSetPosition [safeZoneX + safeZoneW * 0.3, _y, safeZoneW * 0.4, 0.05];
    _line ctrlSetStructuredText composeText [text _text setAttributes ["align", "center", "size", "0.9"]];
    _line ctrlEnable false;
    _line ctrlCommit 0;
} forEach [
    [_name,                   safeZoneY + 0.03],
    [LLSTRING(inspect_info),  safeZoneY + safeZoneH - 0.08]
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
