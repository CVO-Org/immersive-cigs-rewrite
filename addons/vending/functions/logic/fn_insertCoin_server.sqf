#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Server side of inserting a coin: the machine's credit (whole cents) goes up by the coin's value (the unit already paid where it is local,
* cigs_vending_fnc_insertCoin). On a machine with a limited coin pool the item goes into it, for change
* (cigs_vending_fnc_getPool, #546). Event: cigs_vending_EH_insert
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Unit <OBJECT>
* 2: Value <NUMBER> in currency units (default: 1)
* 3: Item class <STRING> the unit paid with (default: "" = none, a payment hook's number)
*
* Return Value:
* Credit now <NUMBER>, -1 when nothing changed
*
* Example:
* [QGVAR(EH_insert), [_machine, _unit, _value, _item]] call CBA_fnc_serverEvent
*
* Public: No
*/

params [["_machine", objNull, [objNull]], ["_unit", objNull, [objNull]], ["_value", 1, [0]], ["_item", "", [""]]];

if (!isServer || { isNull _machine }) exitWith { -1 };
if (((_machine call FUNC(getPrice)) select 1) == 0) exitWith { -1 };

private _credit = (_machine getVariable [VAR_CREDIT, 0]) + (1 max TO_CENTS(_value));
_machine setVariable [VAR_CREDIT, _credit, true];
if (_item isNotEqualTo "") then {
    (_machine call FUNC(getPool)) params ["_limited", "_pool"];
    if (_limited) then { _pool set [_item, (_pool getOrDefault [_item, 0]) + 1] };
};
[_machine, "soundInsert"] call FUNC(playSound);
_credit
