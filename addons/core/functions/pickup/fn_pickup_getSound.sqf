#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Picks one of a pickup object's sounds at random (cigs_pickupSounds[], CfgSounds classes) and returns what
* playSound3D needs from its CfgSounds entry.
*
* Arguments:
* 0: Pickup object or its class <OBJECT, STRING>
*
* Return Value:
* [file, volume, pitch, distance] <ARRAY> - [] when the object has no (valid) sound
*
* Example:
* (cursorObject call cigs_core_fnc_pickup_getSound) params ["_file", "_volume", "_pitch", "_distance"];
*
* Public: Yes
*/

params [["_object", objNull, [objNull, ""]]];

private _config = if (_object isEqualType "") then { configFile >> "CfgVehicles" >> _object } else { configOf _object };
private _sounds = getArray (_config >> QPVAR(pickupSounds));
if (_sounds isEqualTo []) exitWith { [] };

private _sound = getArray (configFile >> "CfgSounds" >> selectRandom _sounds >> "sound");
if (_sound isEqualTo []) exitWith { [] };

_sound params [["_file", "", [""]], ["_volume", 1, [0]], ["_pitch", 1, [0]], ["_distance", 8, [0]]];
if (_file isEqualTo "") exitWith { [] };

// playSound3D wants addon paths without the leading backslash
if (_file select [0, 1] isEqualTo "\") then { _file = _file select [1] };

[_file, _volume, _pitch, _distance]
