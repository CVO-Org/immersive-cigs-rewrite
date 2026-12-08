#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Step 2 at a vending machine: pull a column's knob. Where the unit is local: checks the button
* (cigs_vending_fnc_canPress, with the hook cigs_vending_condition) and asks the server for the pack
* (cigs_vending_fnc_pressButton_server). When the button can't give a pack, the player is told why; without enough
* credit or on a sold-out column the knob clunks (soundRefused[], heard by everyone near the machine).
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Machine <OBJECT>
* 2: Column <NUMBER> 1 = the viewer's leftmost
*
* Return Value:
* Asked the server <BOOL>
*
* Example:
* [player, cursorObject, 3] call cigs_vending_fnc_pressButton
*
* Public: Yes
*/

params [["_unit", objNull, [objNull]], ["_machine", objNull, [objNull]], ["_column", 0, [0]]];

if (isNull _machine || { !local _unit } || { !alive _unit }) exitWith { false };

([_unit, _machine, _column] call FUNC(canPress)) params ["_can", "_reason"];
if (!_can) exitWith {
    // the knob clunks without giving anything: not enough credit, or the column is sold out
    if (_reason in ["credit", "soldOut"]) then { [_machine, "soundRefused"] call FUNC(playSound) };
    private _message = switch (_reason) do {
        case "soldOut": { LLSTRING(msg_soldOut) };
        case "tray": { LLSTRING(msg_tray) };
        case "credit": { LLSTRING(msg_credit) };
        case "condition": { LLSTRING(msg_condition) };
        default { "" };
    };
    if (_message isNotEqualTo "" && { hasInterface }) then { [QEGVAR(core,EH_notify), [_message, 1]] call CBA_fnc_localEvent };
    false
};

[QGVAR(EH_press), [_machine, _unit, _column]] call CBA_fnc_serverEvent;
true
