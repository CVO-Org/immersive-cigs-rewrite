#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Server side of pulling a knob: checks the button again (cigs_vending_fnc_canPress without the hook, which ran where
* the unit pressed it), takes the price from the machine's credit, one pack from the column's stock, and puts the
* brand's pack object (#458) on the column's tray spot (memory point tray_<column>). It lies there until someone takes
* it, and blocks that column's button meanwhile. What credit is left comes back as change into the coin return cup
* (cigs_vending_fnc_giveChange, #546). Raises the CBA event cigs_vending_bought [unit, machine, pack] on the
* server. Event: cigs_vending_EH_press
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Unit <OBJECT>
* 2: Column <NUMBER> 1 = the viewer's leftmost
*
* Return Value:
* The pack object <OBJECT>, objNull when the button gave nothing
*
* Example:
* [QGVAR(EH_press), [_machine, _unit, _column]] call CBA_fnc_serverEvent
*
* Public: No
*/

params [["_machine", objNull, [objNull]], ["_unit", objNull, [objNull]], ["_column", 0, [0]]];

if (!isServer || { isNull _machine }) exitWith { objNull };

[_machine, "soundButton"] call FUNC(playSound);

if !(([_unit, _machine, _column, false] call FUNC(canPress)) select 0) exitWith { objNull };

private _pack = (_machine getVariable [VAR_SLOTS, []]) select (_column - 1);
private _info = _pack call FUNC(getPackInfo);
if (_info isEqualTo []) exitWith { objNull };

// pay
private _amount = ([_machine, _column] call FUNC(getPrice)) select 1;
if (_amount > 0) then { _machine setVariable [VAR_CREDIT, ((_machine getVariable [VAR_CREDIT, 0]) - TO_CENTS(_amount)) max 0, true] };

private _stock = +(_machine getVariable [VAR_STOCK, []]);
private _left = _stock param [_column - 1, -1];
if (_left > 0) then {
    _stock set [_column - 1, _left - 1];
    _machine setVariable [VAR_STOCK, _stock, true];
    if (_left == 1) then { _machine call FUNC(updateWindows) };
};

// the pack drops into the tray below its column
private _object = [_machine, _column, _pack] call FUNC(dispense);
[QGVAR(bought), [_unit, _machine, _pack]] call CBA_fnc_localEvent;
// the rest of the credit as change (not on a machine set to give none)
[_machine, _unit] call FUNC(giveChange);

_object
