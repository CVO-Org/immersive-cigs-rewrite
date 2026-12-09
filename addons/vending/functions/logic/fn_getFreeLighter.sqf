#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The free matches or lighter a machine puts on every pack it drops (#464): its 3DEN attribute "Free with each pack"
* (cigs_vending_freeLighter), or on "default" (and for machines created by script) the CBA setting
* cigs_vending_set_freeLighter. Only items with a pickup object (<item>Object, e.g. cigs_matchbookObject). A classname
* renamed since (#532: cigs_lighter, ...), saved in an older mission, gives the renamed item (cigs_core_fnc_getRenamedItem).
*
* Arguments:
* 0: Machine <OBJECT>
*
* Return Value:
* Item class, "" = none <STRING>
*
* Example:
* _machine call cigs_vending_fnc_getFreeLighter
*
* Public: No
*/

params [["_machine", objNull, [objNull]]];

private _item = _machine getVariable [QGVAR(freeLighter), "default"];
if (_item isEqualTo "default") then { _item = missionNamespace getVariable [QSET(freeLighter), QPVAR(matchbook)] };
if !(_item isEqualType "") exitWith { "" };
_item = _item call EFUNC(core,getRenamedItem);
if (_item isEqualTo "" || { !isClass (configFile >> "CfgVehicles" >> (_item + "Object")) }) exitWith { "" };
_item
