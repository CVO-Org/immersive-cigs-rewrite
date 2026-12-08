#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Whether the unit, AI or player, could start smoking or sucking now: alive and conscious, a compatible skeleton,
* nothing over its mouth (cigs_coversMouth), not consuming already, and something to consume - a cigarette/lollipop
* in its facewear or NVG slot, or a pack. Like the check of Dynamic AI Smoking, without its AI-only parts (combat
* behaviour, on foot, timer, cigs_api_blockDynamicSmoking). A lighter is not needed: see cigs_api_fnc_hasLighter.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* Can smoke or suck <BOOL>
*
* Example:
* [player] call cigs_api_fnc_canSmoke
*
* Public: Yes
*/

params [["_unit", objNull, [objNull]]];

private _isConsumable = { getNumber (_this >> QPVAR(isSmokable)) == 1 || { getNumber (_this >> QPVAR(isSuckable)) == 1 } };

!isNull _unit
&& { _unit isKindOf "CAManBase" }
&& { lifeState _unit in ["HEALTHY", "INJURED"] }
&& { _unit getVariable [QPVAR(isConsuming), false] isEqualTo false }
&& { [_unit] call EFUNC(core,checkCompatibleSkeleton) }
&& { !([_unit] call EFUNC(core,isMouthCovered)) }
&& {
    (configFile >> "CfgGlasses" >> goggles _unit) call _isConsumable
    || { (configFile >> "CfgWeapons" >> hmd _unit) call _isConsumable }
    || { [_unit] call EFUNC(core,canTakeFromPack) }
}
