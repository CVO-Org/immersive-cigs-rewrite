#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Adds the scroll-wheel "Take <item>" action to a pickup object - without ACE; with ACE the action is an ACE
* interaction (cigs_core_fnc_pickup_addActions). Runs from the class init event handler on every client.
*
* Arguments:
* 0: Pickup object <OBJECT>
*
* Return Value:
* Action ID, -1 when none was added <NUMBER>
*
* Example:
* cursorObject call cigs_core_fnc_pickup_addAction
*
* Public: No
*/

params [["_object", objNull, [objNull]]];

if (!hasInterface || { isNull _object }) exitWith { -1 };

(_object call FUNC(pickup_getItem)) params ["_item", "_displayName"];
if (_item isEqualTo "") exitWith { -1 };

_object addAction [
    format [LLSTRING(pickup_take), _displayName],
    { params ["_target", "_caller"]; [_target, _caller] call FUNC(pickup_take) },
    nil,
    1.5,
    true,
    true,
    "",
    QUOTE([ARR_2(_target,_this)] call FUNC(pickup_canTake)),
    2.5
]
