#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Statement Function which will be executed after confirming the Dialog
*
* Arguments:
*
* Return Value:
* None
*
* Example:
* ['something', player] call prefix_component_fnc_functionname
*
* Public: No
*/

params ["_return", "_params"];
_return params ["_return_cigpacks", "_return_lighters", "_return_slot", "_addToDynamicSmoking"];
_params params ["_posASL", "_unit"];

// "SIDE" and "RANDOM" are resolved by the API function: "SIDE" on the server, where the package tables exist.
// It sends the request on to where the unit is local.
[_unit, _return_cigpacks, _return_lighters, _return_slot, _addToDynamicSmoking] call EFUNC(api,makeUnitSmoke);

// Info
[ LLSTRING(module_makeUnitSmoke_success) ] call zen_common_fnc_showMessage;
