#include "..\..\script_component.hpp"

/*
* Author: Zorn
* What a pack costs at a vending machine: the item one insert takes and how many inserts a pack needs.
* Payment (3DEN attribute cigs_vending_payment): 0 Default = the CBA settings cigs_vending_set_payment (needs an item
* or not) and cigs_vending_set_payItem (which one), 1 Free, 2 Requires item = the machine's cigs_vending_payItem.
* The amount is the machine's cigs_vending_price (3DEN "Amount", default 1, at least 1).
*
* Arguments:
* 0: Machine <OBJECT>
*
* Return Value:
* [item class, amount] <ARRAY>, ["", 0] on a free machine
*
* Example:
* (cursorObject call cigs_vending_fnc_getPrice) params ["_item", "_amount"];
*
* Public: Yes
*/

params [["_machine", objNull, [objNull]]];

private _payment = _machine getVariable [QGVAR(payment), 0];
private _item = switch (_payment) do {
    case 1: { "" };
    case 2: { _machine getVariable [QGVAR(payItem), QGVAR(coin)] };
    default { [missionNamespace getVariable [QSET(payItem), QGVAR(coin)], ""] select !(missionNamespace getVariable [QSET(payment), true]) };
};

if (_item isEqualTo "") exitWith { ["", 0] };
[_item, 1 max floor (_machine getVariable [QGVAR(price), 1])]
