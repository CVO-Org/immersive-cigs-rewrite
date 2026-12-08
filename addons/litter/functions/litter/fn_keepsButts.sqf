#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Whether an AI unit keeps what's left of its cigarette in the pocket instead of dropping it (#456), e.g. special
* forces that leave no trace. Set cigs_keepButts = 1 on its unit class (CfgVehicles, inherited) or on its faction
* (CfgFactionClasses); the unit class wins when it sets the property, so cigs_keepButts = 0 there opts a unit out.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* Keeps its butts <BOOL>
*
* Example:
* _unit call cigs_litter_fnc_keepsButts
*
* Public: Yes
*/

params [["_unit", objNull, [objNull]]];

private _class = configOf _unit >> QPVAR(keepButts);
if (isNumber _class) exitWith { getNumber _class == 1 };

getNumber (configFile >> "CfgFactionClasses" >> faction _unit >> QPVAR(keepButts)) == 1
