#include "..\..\script_component.hpp"

/*
* Author: Zorn
* What a part of a vending machine says: the tooltip in the close-up view and the name of its ACE node.
* - Coin slot (column 0): "Insert <currency>" with the credit, or "" on a free machine.
* - Button (column 1..): the brand and the stock ("Matelot, 4 left"), or why it gives nothing now (empty, sold out,
*   a pack in the tray, no credit); on a machine that wants payment with the column's price ("· 3 Coin"). The hook cigs_vending_condition isn't asked here, only when pressing.
* - Return knob (column -1, #546): "Return coins", "" on a free machine or one that gives no change.
* - Coin return cup (column -2): "Take change (2.00 + 1.00 Coin)", "" when it's empty.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Machine <OBJECT>
* 2: Column <NUMBER> 0 = the coin slot, 1 = the viewer's leftmost button, -1 the return knob, -2 the coin return cup
*
* Return Value:
* Text <STRING>
*
* Example:
* [player, cursorObject, 3] call cigs_vending_fnc_getText
*
* Public: No
*/

params [["_unit", objNull, [objNull]], ["_machine", objNull, [objNull]], ["_column", 0, [0]]];

(_machine call FUNC(getPrice)) params ["_item", "_amount"];
private _currency = _machine call FUNC(getCurrency);

if (_column == -1) exitWith {
    if (_amount == 0 || { (_machine getVariable [QGVAR(changeMode), CHANGE_COINS]) == CHANGE_NONE }) exitWith { "" };
    LLSTRING(tip_return)
};
if (_column == -2) exitWith {
    private _change = _machine getVariable [VAR_RETURN, []];
    if (_change isEqualTo []) exitWith { "" };
    format [LLSTRING(tip_takeChange), (_change apply { (_x select 1) call FUNC(formatMoney) }) joinString " + ", _currency]
};
if (_column == 0) exitWith {
    if (_amount == 0) exitWith { "" };
    private _credit = _machine getVariable [VAR_CREDIT, 0];
    format ["%1 (%2)", format [LLSTRING(tip_insert), _currency], format [LLSTRING(info_creditOnly), FROM_CENTS(_credit) call FUNC(formatMoney), _currency]]
};

private _pack = (_machine getVariable [VAR_SLOTS, []]) param [_column - 1, ""];
private _name = (_pack call FUNC(getPackInfo)) param [2, ""];
private _left = (_machine getVariable [VAR_STOCK, []]) param [_column - 1, -1];
([_unit, _machine, _column, false] call FUNC(canPress)) params ["", "_reason"];
private _text = switch (_reason) do {
    case "empty": { LLSTRING(tip_empty) };
    case "soldOut": { format [LLSTRING(tip_soldOut), _name] };
    case "tray": { format [LLSTRING(tip_tray), _name] };
    case "credit": { format [LLSTRING(tip_credit), _name] };
    default { [format [LLSTRING(tip_left), _name, _left], _name] select (_left < 0) };
};
// the column's price (#546), on a machine that wants payment and a column that sells something
if (_amount > 0 && { _pack isNotEqualTo "" }) then {
    _text = format ["%1 · %2 %3", _text, (([_machine, _column] call FUNC(getPrice)) select 1) call FUNC(formatMoney), _currency];
};
_text
