#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Whether a column's button at a vending machine gives a pack now, and if not, why. Checks, in this order: the
* column sells something, has stock, its tray spot is free (a pack lying there blocks the button), the machine's
* credit covers the column's price (cigs_vending_fnc_getPrice); then the hook cigs_vending_condition.
*
* Hook: cigs_vending_condition <CODE>, when defined: [unit, machine, pack class] -> BOOL, false = no pack for this
* unit. Checked where the unit presses the button.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Machine <OBJECT>
* 2: Column <NUMBER> 1 = the viewer's leftmost
* 3: Check the hook <BOOL> (default: true)
*
* Return Value:
* [can press <BOOL>, reason <STRING>: "", "empty", "soldOut", "tray", "credit" or "condition"] <ARRAY>
*
* Example:
* [player, cursorObject, 3] call cigs_vending_fnc_canPress
*
* Public: Yes
*/

params [["_unit", objNull, [objNull]], ["_machine", objNull, [objNull]], ["_column", 0, [0]], ["_withHook", true, [true]]];

private _pack = (_machine getVariable [VAR_SLOTS, []]) param [_column - 1, ""];
if (_pack isEqualTo "") exitWith { [false, "empty"] };
if (((_machine getVariable [VAR_STOCK, []]) param [_column - 1, -1]) == 0) exitWith { [false, "soldOut"] };
if !(isNull ((_machine getVariable [VAR_TRAY, []]) param [_column - 1, objNull])) exitWith { [false, "tray"] };
private _price = ([_machine, _column] call FUNC(getPrice)) select 1;
if ((_machine getVariable [VAR_CREDIT, 0]) < TO_CENTS(_price)) exitWith { [false, "credit"] };

if (_withHook) then {
    private _hook = missionNamespace getVariable QGVAR(condition);
    if (!isNil "_hook" && { ([_unit, _machine, _pack] call _hook) isNotEqualTo true }) exitWith { [false, "condition"] };
    [true, ""]
} else {
    [true, ""]
};
