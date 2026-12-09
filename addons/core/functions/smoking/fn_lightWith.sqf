#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Lights the unit's cigarette with one source from getLightSources.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Source <ARRAY> - an entry of getLightSources
*
* Return Value:
* None
*
* Example:
* [player, ([player] call cigs_core_fnc_getLightSources) select 0] call cigs_core_fnc_lightWith
*
* Public: No
*/

params ["_unit", "_source"];
_source params ["_kind", "_data"];

if !([_unit] call FUNC(canStartSmoking)) exitWith {};

switch (_kind) do {
    case "LIGHTER": { [_unit, false, "NORMAL", _data] call FUNC(start_cig); };
    case "FIRE":    { if ([_data] call FUNC(isFireSource)) then { [_data, _unit, true, "FIRE"] call FUNC(lightFromSource); }; };
    case "BARREL":  { if ([_unit] call FUNC(canLightFromBarrel)) then { [_unit, _unit, true, "BARREL"] call FUNC(lightFromSource); }; };
    default { ERROR_1("lightWith: unknown source %1",_source); };
};
