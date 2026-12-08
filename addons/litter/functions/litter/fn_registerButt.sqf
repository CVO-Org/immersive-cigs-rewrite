#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Server: adds a butt dropped on the ground to the list the cap and the lifetime work on (#456), then applies both.
* Handler of the server event cigs_litter_buttDropped, raised by cigs_litter_fnc_dropButt.
*
* Arguments:
* 0: Butt object (cigs_litter_buttObject) <OBJECT>
*
* Return Value:
* None
*
* Example:
* [QGVAR(buttDropped), [_object]] call CBA_fnc_serverEvent
*
* Public: No
*/

params [["_object", objNull, [objNull]]];

if (!isServer || {isNull _object}) exitWith {};
if (isNil QGVAR(butts)) then { GVAR(butts) = [] };

// oldest first: [object, CBA_missionTime when it was registered]
GVAR(butts) pushBack [_object, CBA_missionTime];
call FUNC(cleanUp);
