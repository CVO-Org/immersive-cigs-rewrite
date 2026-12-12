#include "..\..\script_component.hpp"

/*
* Author: Zorn
* What an item costs at a vending machine whose Price is 0 ("price of each item", #546), in credit. The first that
* says wins:
* 1. the mission: the hashmap cigs_vending_prices, class (lower case) -> price, e.g.
*    cigs_vending_prices = createHashMapFromArray [["cigs_matelot_cigpack", 3]]; publicVariable "cigs_vending_prices";
* 2. the item's config: cigs_vending_price (inherited, so a mod can set it on its base pack)
* 3. cigs_vending >> prices >> <item> (a number entry: my_brand_cigpack = 3;)
* 4. 1
* Whole numbers, at least 1.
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

private _price = (missionNamespace getVariable [QGVAR(prices), createHashMap]) getOrDefault [toLower _item, -1];
if !(_price isEqualType 0) then { _price = -1 };

if (_price < 0) then {
    private _cfg = configFile >> "CfgMagazines" >> _item;
    if !(isClass _cfg) then { _cfg = configFile >> "CfgWeapons" >> _item };
    if (isNumber (_cfg >> QGVAR(price))) then { _price = getNumber (_cfg >> QGVAR(price)) };
};
if (_price < 0) then {
    private _entry = configFile >> QUOTE(ADDON) >> "prices" >> _item;
    if (isNumber _entry) then { _price = getNumber _entry };
};

1 max floor ([_price, 1] select (_price < 0))
