#include "..\..\script_component.hpp"

/*
* Author: Zorn
* An item's own price at the vending machines, in payment items (#464), without a machine's override: the item's own
* config entry cigs_vending_price when it has one (a brand or mod sets its own), else the entry of the closest class in
* its inheritance in cigs_vending >> prices (packs: cigs_base_cigpack, matches, lighters), else
* cigs_vending >> defaultPrice. Never below 0; 0 = free. Cached per item for the game session.
*
* Arguments:
* 0: Item class <STRING> a CfgMagazines or CfgWeapons class, e.g. "cigs_marlboro_cigpack", "cigs_lighter_cheap"
*
* Return Value:
* Price <NUMBER>
*
* Example:
* "cigs_lighter_cheap" call cigs_vending_fnc_getItemPrice   // 2
*
* Public: Yes
*/

params [["_item", "", [""]]];

if (isNil QGVAR(itemPrices)) then { GVAR(itemPrices) = createHashMap };
private _key = toLower _item;
private _cached = GVAR(itemPrices) get _key;
if (!isNil "_cached") exitWith { _cached };

private _cfg = configFile >> "CfgMagazines" >> _item;
if (!isClass _cfg) then { _cfg = configFile >> "CfgWeapons" >> _item };

private _price = -1;
if (isNumber (_cfg >> QGVAR(price))) then {
    _price = getNumber (_cfg >> QGVAR(price));
} else {
    // the item itself, then its parents: the first class listed in cigs_vending >> prices
    private _prices = configFile >> QUOTE(ADDON) >> "prices";
    private _class = _cfg;
    while { _price < 0 && { isClass _class } } do {
        if (isNumber (_prices >> configName _class)) then { _price = getNumber (_prices >> configName _class) };
        _class = inheritsFrom _class;
    };
};
if (_price < 0) then { _price = getNumber (configFile >> QUOTE(ADDON) >> "defaultPrice") };
_price = 0 max floor _price;

GVAR(itemPrices) set [_key, _price];
_price
