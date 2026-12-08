#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Returns the item a pickup object (cigs_base_pickupObject) gives, and its display name.
* The object's variable cigs_item comes first (a butt on the ground gives its brand's butt, #456), then its config.
*
* Arguments:
* 0: Pickup object <OBJECT>
*
* Return Value:
* [item class, display name] <ARRAY> - ["", ""] when the object has no valid cigs_item
*
* Example:
* (cursorObject call cigs_core_fnc_pickup_getItem) params ["_item", "_displayName"];
*
* Public: Yes
*/

params [["_object", objNull, [objNull]]];

private _item = _object getVariable [QPVAR(item), getText (configOf _object >> QPVAR(item))];
if (_item isEqualTo "") exitWith { ["", ""] };

private _index = ["CfgMagazines", "CfgWeapons", "CfgGlasses"] findIf { isClass (configFile >> _x >> _item) };
if (_index == -1) exitWith { ["", ""] };

private _root = ["CfgMagazines", "CfgWeapons", "CfgGlasses"] select _index;
[_item, getText (configFile >> _root >> _item >> "displayName")]
