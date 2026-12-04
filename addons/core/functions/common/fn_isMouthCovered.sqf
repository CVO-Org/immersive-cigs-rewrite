#include "..\..\script_component.hpp"

/*
 * Author: OverlordZorn [CVO]
 * Checks if the unit's headgear or facewear covers the mouth (#429): a mask, a visor or a full-face helmet.
 * With the mouth covered, nothing goes into the mouth and nothing can be smoked or sucked.
 * Set by cigs_coversMouth = 1 on the headgear (CfgWeapons) or facewear (CfgGlasses) class.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * Mouth is covered <BOOL>
 *
 * Example:
 * [player] call cigs_core_fnc_isMouthCovered
 *
 * Public: Yes
 */

params [["_unit", objNull, [objNull]]];

getNumber (configFile >> "CfgWeapons" >> headgear _unit >> QPVAR(coversMouth)) == 1
||
{ getNumber (configFile >> "CfgGlasses" >> goggles _unit >> QPVAR(coversMouth)) == 1 }
