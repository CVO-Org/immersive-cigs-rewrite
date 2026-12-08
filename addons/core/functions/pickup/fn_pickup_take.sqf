#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Statement of the "Take" action on a pickup object, where the unit is local: with room in the inventory it asks the
* server to hand the item over (cigs_core_fnc_pickup_take_server), otherwise it says so and the object stays.
*
* Arguments:
* 0: Pickup object <OBJECT>
* 1: Unit <OBJECT>
*
* Return Value:
* Asked the server <BOOL>
*
* Example:
* [cursorObject, player] call cigs_core_fnc_pickup_take
*
* Public: Yes
*/

params [["_object", objNull, [objNull]], ["_unit", objNull, [objNull]]];

if !([_object, _unit] call FUNC(pickup_canTake)) exitWith { false };

(_object call FUNC(pickup_getItem)) params ["_item", "_displayName"];

if !(_unit canAdd _item) exitWith {
    [QGVAR(EH_notify), [format [LLSTRING(pickup_noRoom), _displayName], 1]] call CBA_fnc_localEvent;
    false
};

[QGVAR(EH_pickup_take), [_object, _unit]] call CBA_fnc_serverEvent;
true
