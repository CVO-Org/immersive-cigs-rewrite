#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Server side of inserting a coin: the machine's credit goes up by 1 (the unit already paid where it is local,
* cigs_vending_fnc_insertCoin). Event: cigs_vending_EH_insert
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Unit <OBJECT>
*
* Return Value:
* Credit now <NUMBER>, -1 when nothing changed
*
* Example:
* [QGVAR(EH_insert), [_machine, _unit]] call CBA_fnc_serverEvent
*
* Public: No
*/

params [["_machine", objNull, [objNull]], ["_unit", objNull, [objNull]]];

if (!isServer || { isNull _machine }) exitWith { -1 };
if (((_machine call FUNC(getPrice)) select 0) isEqualTo "") exitWith { -1 };

private _credit = (_machine getVariable [VAR_CREDIT, 0]) + 1;
_machine setVariable [VAR_CREDIT, _credit, true];
[_machine, "soundInsert"] call FUNC(playSound);
_credit
