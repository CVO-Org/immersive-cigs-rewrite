#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Whether the unit is in Dynamic AI Smoking. Set by the server: right after cigs_api_fnc_addToDynamicSmoking on
* another machine it can still be false for a moment. Units that died, carry no pack any more or got
* cigs_api_blockDynamicSmoking drop out at the framework's next round.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* In Dynamic AI Smoking <BOOL>
*
* Example:
* [_unit] call cigs_api_fnc_isInDynamicSmoking
*
* Public: Yes
*/

params [["_unit", objNull, [objNull]]];

!isNull _unit && { _unit getVariable [QEGVAR(ai,dynamicSmoking_member), false] }
