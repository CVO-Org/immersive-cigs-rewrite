#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Take the change out of a vending machine's coin return cup (#546), where the unit is local: asks the server for it
* (cigs_vending_fnc_takeChange_server).
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Machine <OBJECT>
*
* Return Value:
* Asked the server <BOOL>
*
* Example:
* [player, cursorObject] call cigs_vending_fnc_takeChange
*
* Public: Yes
*/

params [["_unit", objNull, [objNull]], ["_machine", objNull, [objNull]]];

if (isNull _machine || { !local _unit } || { !alive _unit }) exitWith { false };
if ((_machine getVariable [VAR_RETURN, []]) isEqualTo []) exitWith { false };

[QGVAR(EH_takeChange), [_machine, _unit]] call CBA_fnc_serverEvent;
true
