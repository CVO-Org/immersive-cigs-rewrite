#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The items a vending machine takes at the coin slot and the credit each gives (#546): the machine's payment item
* (cigs_vending_fnc_getPrice) and, when it is registered in cigs_vending >> payItems with a group, every registered
* item of that group. Value: the entry's value in currency units (default 1 = 1.00, rounded to cents, at least 0.01).
* An item that isn't registered gives 1.
* Sorted by value, the smallest first.
*
* Arguments:
* 0: Machine <OBJECT>
*
* Return Value:
* [[item class, value], ...] <ARRAY>, [] on a free machine
*
* Example:
* cursorObject call cigs_vending_fnc_getPayItems
*
* Public: Yes
*/

params [["_machine", objNull, [objNull]]];

private _item = (_machine call FUNC(getPrice)) select 0;
if (_item isEqualTo "") exitWith { [] };

private _root = configFile >> QUOTE(ADDON) >> "payItems";
private _fnc_value = {
    private _value = [_root >> _this, "value", 1] call BIS_fnc_returnConfigEntry;
    FROM_CENTS(1 max TO_CENTS(_value))
};

private _cfg = _root >> _item;
private _group = [getText (_cfg >> "group"), ""] select !(isClass _cfg);
if (_group isEqualTo "") exitWith { [[_item, [1, _item call _fnc_value] select (isClass _cfg)]] };

private _items = ("true" configClasses _root) select {
    getText (_x >> "group") == _group
    && { isClass (configFile >> "CfgMagazines" >> configName _x) || { isClass (configFile >> "CfgWeapons" >> configName _x) } }
} apply { [(configName _x) call _fnc_value, configName _x] };
if ((_items findIf { (_x select 1) == _item }) < 0) then { _items pushBack [_item call _fnc_value, _item] };
_items sort true;
_items apply { [_x select 1, _x select 0] }
