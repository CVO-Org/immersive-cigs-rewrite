#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Server side of knocking on the CVO raven (#464): checks the limit and the tray again (membership was checked where
* the player knocked, the server can't read their profile), notes the player's UID on the machine (once per player per
* machine, cigs_vending_cvoTaken) and drops the free pack (the machine config's cigs_vending_cvoPack) into the first
* free tray spot, like a purchase but without credit or stock. The raven caws (the propaganda addon's sound).
* Event: cigs_vending_EH_cvo
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Unit <OBJECT>
*
* Return Value:
* The pack object <OBJECT>, objNull when nothing was given
*
* Example:
* [QGVAR(EH_cvo), [_machine, _unit]] call CBA_fnc_serverEvent
*
* Public: No
*/

params [["_machine", objNull, [objNull]], ["_unit", objNull, [objNull]]];

if (!isServer || { isNull _machine } || { isNull _unit }) exitWith { objNull };

private _column = [_unit, _machine, false] call FUNC(canCvoPack);
if (_column == 0) exitWith { objNull };

private _taken = +(_machine getVariable [QGVAR(cvoTaken), []]);
_taken pushBack getPlayerUID _unit;
_machine setVariable [QGVAR(cvoTaken), _taken, true];

private _cfg = configOf _machine;
private _sound = getText (_cfg >> QGVAR(cvoSound));
if (isClass (configFile >> "CfgSounds" >> _sound)) then { [QGVAR(EH_sound), [_machine, _sound]] call CBA_fnc_globalEvent };

[_machine, _column, getText (_cfg >> QGVAR(cvoPack))] call FUNC(dispense)
