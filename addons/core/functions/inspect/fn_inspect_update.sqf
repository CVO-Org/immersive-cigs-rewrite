#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Per-frame update of the inspect view (#571): ends it when the unit is dead, unconscious or took damage. While a mouse
* button is held, the left one turns the item and the right one moves it; the zoom comes from the mouse wheel.
*
* Arguments:
* 0: Display <DISPLAY> (the per-frame handler's arguments)
* 1: Handler ID <NUMBER>
*
* Return Value:
* None
*
* Example:
* [cigs_core_fnc_inspect_update, 0, _display] call CBA_fnc_addPerFrameHandler
*
* Public: No
*/

params ["_display", "_handle"];

if (isNull _display || { isNil QGVAR(inspect_view) }) exitWith { [_handle] call CBA_fnc_removePerFrameHandler };

private _view = GVAR(inspect_view);
private _unit = _view get "unit";
if (
    isNull _unit
    || { !(lifeState _unit in ["HEALTHY", "INJURED"]) }
    || { _unit getVariable ["ACE_isUnconscious", false] }
    || { damage _unit > (_view get "damage") }
) exitWith {
    _view deleteAt "inventory";     // no time for it now
    _display closeDisplay 2;
};

private _drag = _view get "drag";
if (_drag >= 0) then {
    getMousePosition params ["_x1", "_y1"];
    (_view get "mouse") params ["_x0", "_y0"];
    _view set ["mouse", [_x1, _y1]];
    private _height = _view get "height";
    private _dx = (_x1 - _x0) / pixelW * pixelH / _height;     // in heights of the picture, like _dy
    private _dy = (_y1 - _y0) / _height;
    private _fov = _view get "fov";

    if (_drag == 0) then {
        // slower when zoomed in
        private _speed = INSPECT_TURN_SPEED * (_fov / INSPECT_FOV_START min 1 max 0.1);
        _view set ["azimuth", ((_view get "azimuth") - _dx * _speed) % 360];
        _view set ["pitch",   -INSPECT_PITCH_MAX max ((_view get "pitch") + _dy * _speed) min INSPECT_PITCH_MAX];
    } else {
        // the item follows the mouse: heights of the picture to metres at the item's distance
        private _metres = 2 * INSPECT_DISTANCE * _fov * 0.75;
        (_view get "pan") params ["_panX", "_panY"];
        _view set ["pan", [
            -0.5 max (_panX - _dx * _metres) min 0.5,
            -0.5 max (_panY + _dy * _metres) min 0.5
        ]];
    };
};

[] call FUNC(inspect_show);
