#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Server side of taking the change (#546): hands the unit what lies in the coin return cup (cigs_vending_returnCup),
* as much as fits into its inventory (added where the unit is local), and tells it what it got:
* "Change: 2.00 + 1.00 + 1.00 Coin" (cigs_vending_EH_changeTaken). What doesn't fit stays in the cup.
* Event: cigs_vending_EH_takeChange
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Unit <OBJECT>
*
* Return Value:
* What the unit got [[item class, value], ...] <ARRAY>
*
* Example:
* [QGVAR(EH_takeChange), [_machine, _unit]] call CBA_fnc_serverEvent
*
* Public: No
*/

params [["_machine", objNull, [objNull]], ["_unit", objNull, [objNull]]];

if (!isServer || { isNull _machine } || { !alive _unit }) exitWith { [] };

private _change = _machine getVariable [VAR_RETURN, []];
if (_change isEqualTo []) exitWith { [] };

// room for each piece, counting the ones of the same item already handed over
private _given = [];
private _left = [];
private _counts = createHashMap;
{
    _x params ["_item"];
    private _n = (_counts getOrDefault [_item, 0]) + 1;
    if (_unit canAdd [_item, _n]) then {
        _counts set [_item, _n];
        _given pushBack _x;
    } else {
        _left pushBack _x;
    };
} forEach _change;

_machine setVariable [VAR_RETURN, _left, true];
_machine call FUNC(updateReturn);

{ [QEGVAR(core,EH_pickup_give), [_unit, _x select 0], _unit] call CBA_fnc_targetEvent } forEach _given;
// the messages in the player's own language, where it is local
[QGVAR(EH_changeTaken), [_machine, _given, _left], _unit] call CBA_fnc_targetEvent;
_given
