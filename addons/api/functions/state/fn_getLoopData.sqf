#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The state of the cigarette or lollipop the unit is consuming: the same _loopData hashmap the cigs_api_* events pass
* (keys in docs\api.md). Only known where the unit is local. Read it, don't change it: it is the loop's own hashmap.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* _loopData, or an empty hashmap when the unit consumes nothing or isn't local <HASHMAP>
*
* Example:
* ([player] call cigs_api_fnc_getLoopData) getOrDefault ["curConsumes", 0]
*
* Public: Yes
*/

params [["_unit", objNull, [objNull]]];

_unit getVariable [QPVAR(loopData), createHashMap]
