#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Server side of "Take": the first request for an object wins. With room in the unit's inventory the object is deleted
* and the item goes to the unit (added where the unit is local); without room the object stays and the unit is told.
* Event: cigs_core_EH_pickup_take
*
* Arguments:
* 0: Pickup object <OBJECT>
* 1: Unit <OBJECT>
*
* Return Value:
* Handed over <BOOL>
*
* Example:
* [QGVAR(EH_pickup_take), [_object, _unit]] call CBA_fnc_serverEvent
*
* Public: No
*/

if (!isServer) exitWith { false };

params [["_object", objNull, [objNull]], ["_unit", objNull, [objNull]]];

if !([_object, _unit] call FUNC(pickup_canTake)) exitWith { false };

(_object call FUNC(pickup_getItem)) params ["_item", "_displayName"];

if !(_unit canAdd _item) exitWith {
    [QGVAR(EH_notify), [format [LLSTRING(pickup_noRoom), _displayName], 1], _unit] call CBA_fnc_targetEvent;
    false
};

// Taken: a second request (another player, the same frame) finds it gone
_object setVariable [QGVAR(pickup_taken), true, true];
deleteVehicle _object;

[QGVAR(EH_pickup_give), [_unit, _item], _unit] call CBA_fnc_targetEvent;
true
