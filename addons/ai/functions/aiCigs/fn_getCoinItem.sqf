#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The coin an AI unit carries (#550): the item the vending machines take by default, so players can loot it for them.
* For now that is the vending CBA setting "Pay item" (cigs_vending_set_payItem, default cigs_vending_coin).
* The economy update (#546) replaces this with its own chain (API, module, settings, presets), so callers only use the return.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* Classname, a CfgMagazines or CfgWeapons class <STRING> - "" when there is no coin to give (e.g. vending is not loaded)
*
* Example:
* [_unit] call cigs_ai_fnc_getCoinItem
*
* Public: No
*/

params [ [ "_unit", objNull, [objNull] ] ];

private _item = missionNamespace getVariable [ "cigs_vending_set_payItem", "cigs_vending_coin" ];
if !( _item isEqualType "" ) exitWith { "" };

[ "", _item ] select ( isClass ( configFile >> "CfgMagazines" >> _item ) || { isClass ( configFile >> "CfgWeapons" >> _item ) } )
