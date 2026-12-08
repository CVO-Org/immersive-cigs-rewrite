#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Plays one of a vending machine's sounds at the machine, for everyone near it: a random CfgSounds class from the
* machine's config array (soundInsert[], soundButton[], soundDrop[], soundRefused[], soundKnock[]), with say3D at its CfgSounds distance. An empty array plays nothing.
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Config array name <STRING>, e.g. "soundInsert"
*
* Return Value:
* The sound played <STRING>, "" for none
*
* Example:
* [cursorObject, "soundDrop"] call cigs_vending_fnc_playSound
*
* Public: No
*/

params [["_machine", objNull, [objNull]], ["_entry", "", [""]]];

if (isNull _machine) exitWith { "" };

private _sounds = getArray (configOf _machine >> _entry);
if (_sounds isEqualTo []) exitWith { "" };
private _sound = [configOf _machine >> _entry] call CBA_fnc_getCfgDataRandom;
if (isNil "_sound" || { !(_sound isEqualType "") } || { _sound isEqualTo "" }) exitWith { "" };

[QGVAR(EH_sound), [_machine, _sound]] call CBA_fnc_globalEvent;
_sound
