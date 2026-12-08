#include "..\..\script_component.hpp"

/*
* Author: Zorn
* What a part of a vending machine says: the tooltip in the close-up view and the name of its ACE node.
* - Coin slot (column 0): "Insert <item>" with the credit ("Credit: 3 Coin"), or "" on a free machine.
* - Button (column 1..): the brand and the stock ("Matelot, 4 left"), or why it gives nothing now (empty, sold out,
*   a pack in the tray, no credit); on a paying machine with the column's price ("(5 x Coin)", "(Free)").
*   The hook cigs_vending_condition isn't asked here, only when pressing.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Machine <OBJECT>
* 2: Column <NUMBER> 0 = the coin slot, 1 = the viewer's leftmost button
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

([_machine, _column] call FUNC(getPrice)) params ["_item", "_amount"];

private _itemName = "";
if (_item isNotEqualTo "") then {
    private _isMagazine = isClass (configFile >> "CfgMagazines" >> _item);
    _itemName = getText (configFile >> (["CfgWeapons", "CfgMagazines"] select _isMagazine) >> _item >> "displayName");
    if (_itemName isEqualTo "") then { _itemName = _item };
};

if (_column == 0) exitWith {
    if (_item isEqualTo "") exitWith { "" };
    format ["%1 (%2)", format [LLSTRING(tip_insert), _itemName], format [LLSTRING(info_creditOnly), _machine getVariable [VAR_CREDIT, 0], _itemName]]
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
// the column's price, on a paying machine
if (_item isEqualTo "" || { _reason == "empty" }) exitWith { _text };
format ["%1 (%2)", _text, [format ["%1 x %2", _amount, _itemName], LLSTRING(info_free)] select (_amount == 0)]
