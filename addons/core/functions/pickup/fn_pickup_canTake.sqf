#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Condition of the "Take" action on a pickup object. Room in the inventory is checked when taking,
* so a full inventory gets a message instead of a missing action.
*
* Arguments:
* 0: Pickup object <OBJECT>
* 1: Unit <OBJECT>
*
* Return Value:
* Can take <BOOL>
*
* Example:
* [cursorObject, player] call cigs_core_fnc_pickup_canTake
*
* Public: No
*/

params [["_object", objNull, [objNull]], ["_unit", objNull, [objNull]]];

!isNull _object
&& { alive _unit }
&& { !(_object getVariable [QGVAR(pickup_taken), false]) }
&& { (_object call FUNC(pickup_getItem)) select 0 isNotEqualTo "" }
