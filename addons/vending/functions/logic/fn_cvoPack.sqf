#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Knocking on the CVO raven of a vending machine (#464, easter egg, the ACE action on the memory point tag_cvo): where
* the unit is local, checks it may (cigs_vending_fnc_canCvoPack: a CVO member, cooldown per player per machine) and asks
* the server for the free pack (cigs_vending_fnc_cvoPack_server).
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Machine <OBJECT>
*
* Return Value:
* Asked the server <BOOL>
*
* Example:
* [player, cursorObject] call cigs_vending_fnc_cvoPack
*
* Public: No
*/

params [["_unit", objNull, [objNull]], ["_machine", objNull, [objNull]]];

if (isNull _machine || { !local _unit } || { !alive _unit }) exitWith { false };
if (([_unit, _machine] call FUNC(canCvoPack)) == 0) exitWith { false };

[QGVAR(EH_cvo), [_machine, _unit]] call CBA_fnc_serverEvent;
true
