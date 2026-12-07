#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Returns how hot the barrel of the unit's current weapon is, as ACE Overheating shows it (0 to 1, 1 = full bar).
* Applies ACE's cooling since the last shot first, so the value is current.
* Only where the unit is local: ACE heats the barrel on the shooter's machine, other machines only get a rough copy.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* Barrel heat, 0 to 1 <NUMBER>
*
* Example:
* [player] call cigs_core_fnc_getBarrelHeat
*
* Public: No
*/

params [ ["_unit", objNull, [objNull]] ];

if (
    isNull _unit
    || { !local _unit }
    || { !(missionNamespace getVariable ["ace_overheating_enabled", false]) }
    || { isNil "ace_overheating_fnc_updateTemperature" }
) exitWith { 0 };

// Rifles and pistols only - the barrel has to be in your hands
private _weapon = currentWeapon _unit;
if ( _weapon isEqualTo "" || { !(_weapon in [primaryWeapon _unit, handgunWeapon _unit]) } ) exitWith { 0 };

// A weapon that was never fired has no temperature yet
private _varName = format ["ace_overheating_%1_temp", _weapon];
if ( _unit isNil _varName ) exitWith { 0 };

// Heat 0: only applies the cooling since the last shot, returns the new temperature
private _temperature = [_unit, _weapon, 0] call ace_overheating_fnc_updateTemperature;

(_temperature / 1000) max 0 min 1
