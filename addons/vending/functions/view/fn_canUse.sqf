#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Condition of "Use vending machine": a living unit on foot, close to the machine, no dialog open.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Machine <OBJECT>
*
* Return Value:
* Can use <BOOL>
*
* Example:
* [player, cursorObject] call cigs_vending_fnc_canUse
*
* Public: No
*/

params [["_unit", objNull, [objNull]], ["_machine", objNull, [objNull]]];

alive _unit
&& { !isNull _machine }
&& { isNull objectParent _unit }
&& { !dialog }
&& { (_unit distance (_machine modelToWorld (_machine selectionPosition ["view_target", "Memory"]))) < 3 }
