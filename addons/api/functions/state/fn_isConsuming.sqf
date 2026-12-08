#include "..\..\script_component.hpp"

/*
* Author: Zorn
* What the unit is consuming right now. The flag is public, so this works on every machine.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* "SMOKE", "SUCK", or false when the unit consumes nothing <STRING or BOOL>
*
* Example:
* if ([player] call cigs_api_fnc_isConsuming isEqualTo "SMOKE") then { hint "smoking" };
*
* Public: Yes
*/

params [["_unit", objNull, [objNull]]];

_unit getVariable [QPVAR(isConsuming), false]
