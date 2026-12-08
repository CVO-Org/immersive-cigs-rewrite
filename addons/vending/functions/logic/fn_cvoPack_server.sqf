#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Server side of knocking on the CVO raven (#464): checks the limit and the tray again (membership was checked where
* the player knocked, the server can't read their profile), notes the player's UID on the machine (once per player per
* machine, cigs_vending_cvoTaken). The hand slaps the machine's side (soundKnock[]), a moment later the free pack (the
* machine config's cigs_vending_cvoPack) drops into the first free tray spot, like a purchase but without credit or
* stock, and then the raven caws (cigs_vending_cvoSound, the propaganda addon's sound).
* Event: cigs_vending_EH_cvo
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Unit <OBJECT>
*
* Return Value:
* Whether the knock gives a pack <BOOL>
*
* Example:
* [QGVAR(EH_cvo), [_machine, _unit]] call CBA_fnc_serverEvent
*
* Public: No
*/

params [["_machine", objNull, [objNull]], ["_unit", objNull, [objNull]]];

if (!isServer || { isNull _machine } || { isNull _unit }) exitWith { false };

if (([_unit, _machine, false] call FUNC(canCvoPack)) == 0) exitWith { false };

private _taken = +(_machine getVariable [QGVAR(cvoTaken), []]);
_taken pushBack getPlayerUID _unit;
_machine setVariable [QGVAR(cvoTaken), _taken, true];

[_machine, "soundKnock"] call FUNC(playSound);

// the pack drops after the slap, into the first spot free by then; the raven caws after the drop
[{
    params ["_machine"];
    if (isNull _machine) exitWith {};
    private _cfg = configOf _machine;
    private _tray = _machine getVariable [VAR_TRAY, []];
    private _column = 0;
    for "_i" from 1 to getNumber (_cfg >> QGVAR(columns)) do {
        if (isNull (_tray param [_i - 1, objNull])) exitWith { _column = _i };
    };
    if (_column == 0) exitWith {};
    [_machine, _column, getText (_cfg >> QGVAR(cvoPack))] call FUNC(dispense);

    [{
        params ["_machine"];
        private _sound = getText (configOf _machine >> QGVAR(cvoSound));
        if (!isNull _machine && { isClass (configFile >> "CfgSounds" >> _sound) }) then { [QGVAR(EH_sound), [_machine, _sound]] call CBA_fnc_globalEvent };
    }, [_machine], 0.6] call CBA_fnc_waitAndExecute;
}, [_machine], 0.35] call CBA_fnc_waitAndExecute;

true
