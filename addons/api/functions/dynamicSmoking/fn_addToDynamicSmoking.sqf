#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Adds an AI unit to Dynamic AI Smoking: from now on it lights up on its own now and then, while it has a pack and is
* not in combat (CBA settings "Dynamic AI Smoking"). What the Zeus module and the 3DEN attribute do.
* Can be called on any machine; the framework runs on the server.
* Has no effect while Dynamic AI Smoking is disabled in the CBA settings or cigs_api_blockDynamicSmoking is set.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* true when the request was sent to the server; false for null, not a man, dead or a player <BOOL>
*
* Example:
* [_unit] call cigs_api_fnc_addToDynamicSmoking
*
* Public: Yes
*/

params [["_unit", objNull, [objNull]]];

if ( isNull _unit || { !(_unit isKindOf "CAManBase") } || { !alive _unit } || { _unit call EFUNC(core,isPlayer) } ) exitWith { false };

[QEGVAR(ai,EH_addUnitToFramework), _unit] call CBA_fnc_serverEvent;
true
