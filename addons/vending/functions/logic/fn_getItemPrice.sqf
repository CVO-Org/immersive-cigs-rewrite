#include "..\..\script_component.hpp"

/*
* Author: Zorn
* What an item costs at a vending machine whose Price is 0 ("price of each item", #546), in currency units (5 = 5.00).
* The first that says wins:
* 1. the mission: the hashmap cigs_vending_prices, class (lower case) -> price, e.g.
*    cigs_vending_prices = createHashMapFromArray [["cigs_matelot_cigpack", 6.5]]; publicVariable "cigs_vending_prices";
* 2. the item's config: cigs_vending_price, inherited (cigs_base_cigpack has 5, so every pack has a price)
* 3. cigs_vending >> prices: the entry of the item or of its closest parent class (for items a mod can't change)
* 4. 1
* Rounded to cents, at least 0.01. Steps 2-4 are cached per item.
*
* Arguments:
* 0: Item class <STRING>
*
* Return Value:
* Price <NUMBER>
*
* Example:
* "cigs_matelot_cigpack" call cigs_vending_fnc_getItemPrice
*
* Public: Yes
*/

params [["_item", "", [""]]];

private _fnc_round = { FROM_CENTS(1 max TO_CENTS(_this)) };

private _key = toLower _item;
private _price = (missionNamespace getVariable [QGVAR(prices), createHashMap]) getOrDefault [_key, -1];
if (_price isEqualType 0 && { _price >= 0 }) exitWith { _price call _fnc_round };

if (isNil QGVAR(priceCache)) then { GVAR(priceCache) = createHashMap };
_price = GVAR(priceCache) get _key;
if (!isNil "_price") exitWith { _price };

private _cfg = configFile >> "CfgMagazines" >> _item;
if !(isClass _cfg) then { _cfg = configFile >> "CfgWeapons" >> _item };
_price = -1;
if (isNumber (_cfg >> QGVAR(price))) then { _price = getNumber (_cfg >> QGVAR(price)) };
if (_price < 0 && { isClass _cfg }) then {
    private _list = configFile >> QUOTE(ADDON) >> "prices";
    {
        if (isNumber (_list >> _x)) exitWith { _price = getNumber (_list >> _x) };
    } forEach ([_cfg, true] call BIS_fnc_returnParents);
};
_price = ([_price, 1] select (_price < 0)) call _fnc_round;
GVAR(priceCache) set [_key, _price];
_price
