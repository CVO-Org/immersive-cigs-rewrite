#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Takes a unit out of Dynamic AI Smoking: it no longer lights up on its own. A cigarette it is smoking now burns on;
* stop it with cigs_core_fnc_stop_cig. To keep a unit from ever smoking on its own, set cigs_api_blockDynamicSmoking.
* Can be called on any machine; the framework runs on the server.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* true when the request was sent to the server; false for null <BOOL>
*
* Example:
* [_unit] call cigs_api_fnc_removeFromDynamicSmoking
*
* Public: Yes
*/

params [["_unit", objNull, [objNull]]];

if ( isNull _unit ) exitWith { false };

[QEGVAR(ai,EH_removeUnitFromFramework), _unit] call CBA_fnc_serverEvent;
true
