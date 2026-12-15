#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Server: pays a vending machine's credit back as change into its coin return cup (#546), after every purchase and
* when the return knob is pulled. The credit goes to 0. The machine config's cigs_vending_changeMode, per model (a
* script can override it with the machine variable): 0 coins only (default; items of kind "coin" in
* cigs_vending >> payItems), 1 coins and notes, 2 none (the credit stays, nothing is paid). The pieces: the machine's currency (cigs_vending_fnc_getPayItems), from its coin pool when it has a
* limited one (cigs_vending_fnc_getPool), as few as possible (cigs_vending_fnc_getChange). What the pieces can't pay
* the machine keeps, without a word: the customer has to count.
* The change waits in the cup (cigs_vending_returnCup) until someone takes it (cigs_vending_fnc_takeChange).
*
* Hook: cigs_vending_onChange <CODE>, when defined, replaces the coins (for money systems): it runs here with
* [machine, unit, amount in currency units], and pays the unit itself.
*
* Raises the CBA event cigs_vending_change [unit, machine, change [[item, value], ...]] on the server.
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Unit <OBJECT> who gets it (for the hook and the event)
*
* Return Value:
* The change paid into the cup [[item class, value], ...] <ARRAY>
*
* Example:
* [_machine, _unit] call cigs_vending_fnc_giveChange
*
* Public: No
*/

params [["_machine", objNull, [objNull]], ["_unit", objNull, [objNull]]];

if (!isServer || { isNull _machine }) exitWith { [] };

private _credit = _machine getVariable [VAR_CREDIT, 0];
if (_credit < 1) exitWith { [] };
private _mode = CHANGE_MODE(_machine);
if (_mode == CHANGE_NONE) exitWith { [] };

_machine setVariable [VAR_CREDIT, 0, true];

private _hook = missionNamespace getVariable QGVAR(onChange);
if (!isNil "_hook") exitWith {
    [_machine, _unit, FROM_CENTS(_credit)] call _hook;
    []
};

(_machine call FUNC(getPool)) params ["_limited", "_pool"];
private _root = configFile >> QUOTE(ADDON) >> "payItems";
private _pieces = [];
{
    _x params ["_item", "_value"];
    private _kind = getText (_root >> _item >> "kind");
    if (_mode == CHANGE_COINS && { _kind isNotEqualTo "" } && { _kind != "coin" }) then { continue };
    _pieces pushBack [_item, _value, [-1, _pool getOrDefault [_item, 0]] select _limited];
} forEach (_machine call FUNC(getPayItems));

private _change = [FROM_CENTS(_credit), _pieces] call FUNC(getChange);
if (_change isEqualTo []) exitWith { [] };
if (_limited) then {
    { _pool set [_x select 0, ((_pool getOrDefault [_x select 0, 0]) - 1) max 0] } forEach _change;
};

_machine setVariable [VAR_RETURN, (_machine getVariable [VAR_RETURN, []]) + _change, true];
_machine call FUNC(updateReturn);
[_machine, "soundChange"] call FUNC(playSound);
[QGVAR(change), [_unit, _machine, _change]] call CBA_fnc_localEvent;
_change
