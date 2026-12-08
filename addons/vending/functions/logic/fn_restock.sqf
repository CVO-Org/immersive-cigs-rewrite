#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Restocks a vending machine: sets the packs left in every column (or one column) to a number, -1 = unlimited.
* Sold-out windows show their pack again. Server only.
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Packs per column <NUMBER> (default: -1), -1 = unlimited
* 2: Column <NUMBER> (default: 0), 1 = the viewer's leftmost, 0 = every column
*
* Return Value:
* The stock now <ARRAY of NUMBERs>, [] when not called on the server
*
* Example:
* [cursorObject, 5] call cigs_vending_fnc_restock
* [cursorObject, -1, 3] call cigs_vending_fnc_restock
*
* Public: Yes
*/

params [["_machine", objNull, [objNull]], ["_count", -1, [0]], ["_column", 0, [0]]];

if (!isServer || { isNull _machine }) exitWith { [] };

private _columns = getNumber (configOf _machine >> QGVAR(columns));
private _old = _machine getVariable [VAR_STOCK, []];
_count = floor _count max -1;
private _stock = [];
for "_i" from 1 to _columns do {
    _stock pushBack ([_old param [_i - 1, -1], _count] select (_column == 0 || { _column == _i }));
};

_machine setVariable [VAR_STOCK, _stock, true];
_machine call FUNC(updateWindows);
_stock
