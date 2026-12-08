#include "..\..\script_component.hpp"

/*
* Author: Zorn
* What an item costs at a vending machine: the payment item one insert takes and how many inserts it needs.
* Payment (3DEN attribute cigs_vending_payment): 0 Default = the CBA settings cigs_vending_set_payment (needs an item
* or not) and cigs_vending_set_payItem (which one), 1 Free, 2 Requires item = the machine's cigs_vending_payItem.
* Amount (#464): the machine's "Price override" (cigs_vending_price) when above 0, the same for everything it sells;
* else the price of what the column sells (cigs_vending_fnc_getItemPrice: packs 5, matches 1, ...). Without a column,
* or for an empty one, the default price (cigs_vending >> defaultPrice, a pack's).
* "Does the machine take payment" is the item: "" on a free machine. An item priced 0 is free on a paying machine.
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Column <NUMBER> (default: 0) 1 = the viewer's leftmost, 0 = none
*
* Return Value:
* [item class, amount] <ARRAY>, ["", 0] on a free machine
*
* Example:
* ([cursorObject, 3] call cigs_vending_fnc_getPrice) params ["_item", "_amount"];
*
* Public: Yes
*/

params [["_machine", objNull, [objNull]], ["_column", 0, [0]]];

private _payment = _machine getVariable [QGVAR(payment), 0];
private _item = switch (_payment) do {
    case 1: { "" };
    case 2: { _machine getVariable [QGVAR(payItem), QGVAR(coin)] };
    default { [missionNamespace getVariable [QSET(payItem), QGVAR(coin)], ""] select !(missionNamespace getVariable [QSET(payment), true]) };
};

if (_item isEqualTo "") exitWith { ["", 0] };

// the machine's override: missions saved before #464 stored "Amount" here, the price of a pack then (default 1, unsaved)
private _override = floor (_machine getVariable [QGVAR(price), 0]);
if (_override > 0) exitWith { [_item, _override] };

private _class = if (_column > 0) then { (_machine getVariable [VAR_SLOTS, []]) param [_column - 1, ""] } else { "" };
if (_class isEqualTo "") exitWith { [_item, 0 max getNumber (configFile >> QUOTE(ADDON) >> "defaultPrice")] };
[_item, _class call FUNC(getItemPrice)]
