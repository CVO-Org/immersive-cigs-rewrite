#include "..\..\script_component.hpp"

/*
* Author: Zorn
* ACE self-action: the player lights their cigarette at the hot barrel of their own weapon (ACE Overheating, #449).
* Keeps the weapon in hand. Might singe themselves (ACE Fire, combustion chance setting).
*
* Arguments:
* 0: Player <OBJECT>
*
* Return Value:
* None
*
* Example:
* [player] call cigs_core_fnc_lightFromBarrel
*
* Public: No
*/

params ["_player"];

[_player, _player] call FUNC(lightFromCig);

// A glowing barrel is hot - uses the combustion chance setting
if ( isClass (configFile >> "CfgPatches" >> "ace_fire") && { missionNamespace getVariable ["ace_fire_enabled", false] } ) then {
    [ FUNC(combustion_check), [_player], 2 + random 2 ] call CBA_fnc_waitAndExecute;
};
