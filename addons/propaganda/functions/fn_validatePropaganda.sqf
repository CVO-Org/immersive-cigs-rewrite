#include "..\script_component.hpp"

/*
* Author: Zorn
* Post init: a CVO member (cigs_propaganda_fnc_isMember) gets the spray tags; sets the mission variable
* "CVO-Tagging" (the ACE tags' condition) and hands out the spray cans a minute later. Skipped where cvo_branding
* is loaded (it does this itself).
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* call cigs_propaganda_fnc_validatePropaganda
*
* Public: No
*/

if ( isClass (configFile >> "CfgPatches" >> "cvo_branding") ) exitWith {};

private _player = player;

// the member check is shared with the vending machine's raven (cigs_propaganda_fnc_isMember)
private _privileged = [_player] call FUNC(isMember);

if !(_privileged) exitWith {};

missionNamespace setVariable ["CVO-Tagging", true];

[
    FUNC(providePropaganda),
    _player,
    60 + random 3
] call CBA_fnc_waitAndExecute;
