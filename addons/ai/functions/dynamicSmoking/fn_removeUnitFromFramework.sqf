#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Takes a unit out of Dynamic AI Smoking: it no longer lights up on its own. A cigarette it is smoking now burns on.
* Server only - raise cigs_ai_EH_removeUnitFromFramework from elsewhere.
* The entry becomes objNull instead of being deleted: the loop and the cleanup walk the array by index, and the
* cleanup removes it.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* None
*
* Example:
* _unit call cigs_ai_fnc_removeUnitFromFramework;
*
* Public: No
*/

params [ ["_unit", objNull, [objNull] ] ];

if (!isServer || {isNull _unit}) exitWith {};

private _index = GVAR(dynamicSmoking_units) find _unit;
if (_index > -1) then { GVAR(dynamicSmoking_units) set [_index, objNull]; };

_unit setVariable [QGVAR(dynamicSmoking_member), nil, true];
