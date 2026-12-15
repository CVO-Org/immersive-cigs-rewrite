#include "..\..\script_component.hpp"

/*
* Author: Zorn
* What a column of a vending machine costs: the payment item and the price in credit (#546).
* Payment (3DEN attribute cigs_vending_payment): 0 Default = the CBA settings cigs_vending_set_payment (needs an item
* or not) and cigs_vending_set_payItem (which one), 1 Free, 2 Requires item = the machine's cigs_vending_payItem.
* Which items the coin slot takes and the credit each gives: cigs_vending_fnc_getPayItems.
* Price, in currency units (5 = 5.00): the machine's cigs_vending_price (3DEN and Zeus "Price") when above 0, the same
* for every column (a fixed price); 0 = the price of the column's pack (cigs_vending_fnc_getItemPrice).
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Column <NUMBER> 1 = the viewer's leftmost (default: 0 = no column: the fixed price, or 1 when the machine has none;
*    only tells whether the machine wants payment)
*
* Return Value:
* [item class, price] <ARRAY>, ["", 0] on a free machine
*
* Example:
* ([cursorObject, 3] call cigs_vending_fnc_getPrice) params ["_item", "_price"];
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

private _fixed = _machine getVariable [QGVAR(price), 0];
_fixed = FROM_CENTS(TO_CENTS(_fixed));
if (_fixed > 0) exitWith { [_item, _fixed] };

private _pack = (_machine getVariable [VAR_SLOTS, []]) param [_column - 1, ""];
if (_column < 1 || { _pack isEqualTo "" }) exitWith { [_item, 1] };
[_item, _pack call FUNC(getItemPrice)]
