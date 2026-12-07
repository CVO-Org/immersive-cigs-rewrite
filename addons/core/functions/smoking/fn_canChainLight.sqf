#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Condition: is the unit smoking and has a next cigarette - a loose one in the inventory or a pack (see getNextCig).
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* Can chain light <BOOL>
*
* Example:
* [player] call cigs_core_fnc_canChainLight
*
* Public: No
*/

params ["_unit"];

private _loopData = _unit getVariable QPVAR(loopData);

_unit getVariable [QPVAR(isConsuming), false] isEqualTo "SMOKE"
&&
{ !isNil "_loopData" }
&&
{ [_unit, _loopData get "itemType"] call FUNC(getNextCig) isNotEqualTo [] }
