#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Server side of knocking on the CVO raven (#464): checks the limit and the tray again (membership was checked where
* the player knocked, the server can't read their profile), starts the player's cooldown on the machine (cigs_vending_cvoNext:
* [UID, CBA_missionTime it ends], cigs_vending_cvoCooldown seconds from the machine config). The hand slaps the machine's side (soundKnock[]), a moment later the free pack (the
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

// this player's new cooldown; drops the ones that are over
private _uid = getPlayerUID _unit;
private _next = (_machine getVariable [QGVAR(cvoNext), []]) select { (_x select 0) isNotEqualTo _uid && { (_x select 1) > CBA_missionTime } };
_next pushBack [_uid, CBA_missionTime + getNumber (configOf _machine >> QGVAR(cvoCooldown))];
_machine setVariable [QGVAR(cvoNext), _next, true];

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
