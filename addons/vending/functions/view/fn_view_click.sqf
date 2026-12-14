#include "..\..\script_component.hpp"

/*
* Author: Zorn
* A left click in the close-up view: on the coin slot inserts a coin, on a button pulls that column's knob, on a pack
* in the tray takes it (the pack object's Take, #458), on the return knob pays the credit back, on the coin return cup
* takes the change (#546). The click areas are the ones the last frame placed
* (cigs_vending_fnc_view_update).
*
* Arguments:
* 0: Display <DISPLAY>
* 1: Mouse button <NUMBER>
* 2: X <NUMBER>
* 3: Y <NUMBER>
*
* Return Value:
* Handled <BOOL>
*
* Example:
* (MouseButtonDown event handler of cigs_vending_view)
*
* Public: No
*/

params ["_display", "_button", "_mx", "_my"];

if (_button != 0) exitWith { false };

private _machine = missionNamespace getVariable [QGVAR(view_machine), objNull];
if (isNull _machine) exitWith { false };

private _areas = _display getVariable [QGVAR(areas), []];
private _index = _areas findIf {
    (_x select 2) params ["_x0", "_y0", "_x1", "_y1"];
    _mx >= _x0 && { _mx <= _x1 } && { _my >= _y0 } && { _my <= _y1 }
};
if (_index < 0) exitWith { false };

(_areas select _index) params ["_kind", "_column", "", "_object"];
switch (_kind) do {
    case "coin": { [player, _machine] call FUNC(insertCoin) };
    case "button": { [player, _machine, _column] call FUNC(pressButton) };
    case "pack": { [_object, player] call EFUNC(core,pickup_take) };
    case "return": { [player, _machine] call FUNC(returnCoins) };
    case "change": { [player, _machine] call FUNC(takeChange) };
};
true
