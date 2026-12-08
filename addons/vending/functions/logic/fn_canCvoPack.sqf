#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The CVO raven on a vending machine's side (#464, easter egg): whether a unit can knock on it for a free pack
* (cigs_vending >> machine config cigs_vending_cvoPack, a Voron pack), and in which tray spot the pack would land.
* Needs the propaganda addon (cigs_propaganda_fnc_isMember: CVO members only, checked where the unit is the player),
* the pack's addon, a free tray spot, and the unit not having had its free pack from this machine yet: once per
* player per machine, for the whole mission (cigs_vending_cvoTaken, player UIDs, kept by the server).
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Machine <OBJECT>
* 2: Check membership <BOOL> (default: true), false on the server, which can't read the player's profile
*
* Return Value:
* Column whose tray spot gets the pack <NUMBER>, 0 = no free pack now
*
* Example:
* [player, cursorObject] call cigs_vending_fnc_canCvoPack
*
* Public: No
*/

params [["_unit", objNull, [objNull]], ["_machine", objNull, [objNull]], ["_checkMember", true, [true]]];

if (isNull _unit || { isNull _machine }) exitWith { 0 };
if (isNil "cigs_propaganda_fnc_isMember") exitWith { 0 };
if ((getPlayerUID _unit) in (_machine getVariable [QGVAR(cvoTaken), []])) exitWith { 0 };
private _cfg = configOf _machine;
if ((getText (_cfg >> QGVAR(cvoPack)) call FUNC(getPackInfo)) isEqualTo []) exitWith { 0 };
if (_checkMember && { !([_unit] call cigs_propaganda_fnc_isMember) }) exitWith { 0 };

// the first free tray spot from the viewer's left
private _tray = _machine getVariable [VAR_TRAY, []];
private _column = 0;
for "_i" from 1 to getNumber (_cfg >> QGVAR(columns)) do {
    if (isNull (_tray param [_i - 1, objNull])) exitWith { _column = _i };
};
_column
