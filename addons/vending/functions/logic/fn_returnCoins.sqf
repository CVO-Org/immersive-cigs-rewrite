#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Pull a vending machine's return knob (#546), where the unit is local: the credit comes back as change into the coin
* return cup (cigs_vending_fnc_giveChange on the server). Without credit, or on a machine that gives no change, the
* knob only clunks.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Machine <OBJECT>
*
* Return Value:
* Asked the server <BOOL>
*
* Example:
* [player, cursorObject] call cigs_vending_fnc_returnCoins
*
* Public: Yes
*/

params [["_unit", objNull, [objNull]], ["_machine", objNull, [objNull]]];

if (isNull _machine || { !local _unit } || { !alive _unit }) exitWith { false };

if ((_machine getVariable [VAR_CREDIT, 0]) < 1 || { (_machine getVariable [QGVAR(changeMode), CHANGE_COINS]) == CHANGE_NONE }) exitWith {
    [_machine, "soundRefused"] call FUNC(playSound);
    false
};

[QGVAR(EH_return), [_machine, _unit]] call CBA_fnc_serverEvent;
true
