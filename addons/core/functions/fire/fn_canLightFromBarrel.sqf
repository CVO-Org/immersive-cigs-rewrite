#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Condition: can the player light their cigarette at the hot barrel of their own weapon (ACE Overheating, #449).
*
* Arguments:
* 0: Player <OBJECT>
* 1: Check that the player can start smoking <BOOL> (default: true)
*
* Return Value:
* Can light <BOOL>
*
* Example:
* [player] call cigs_core_fnc_canLightFromBarrel
*
* Public: No
*/

params ["_player", ["_checkSmoking", true, [true]]];

private _threshold = SET(light_from_barrel_threshold);

_threshold > 0
&&
{ !_checkSmoking || { [_player] call FUNC(canStartSmoking) } }
&&
{
    // Cooling only lowers the temperature: skip ACE's update while the stored value is already too low
    ( _player getVariable [format ["ace_overheating_%1_temp", currentWeapon _player], 0] ) / 1000 >= _threshold
}
&&
{ [_player] call FUNC(getBarrelHeat) >= _threshold }
