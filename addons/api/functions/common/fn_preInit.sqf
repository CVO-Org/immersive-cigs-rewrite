#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Registers the events of the API on every machine.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* Runs on its own (preInit)
*
* Public: No
*/

// makeUnitSmoke routes itself: to the server to resolve "SIDE", then to the machine where the unit is local
[QGVAR(EH_makeUnitSmoke), { _this call FUNC(makeUnitSmoke) }] call CBA_fnc_addEventHandler;

// lightWith and eatCig send the request to where the unit is local
[QGVAR(EH_lightWith), { _this call FUNC(lightWith) }] call CBA_fnc_addEventHandler;
[QGVAR(EH_eatCig), { _this call FUNC(eatCig) }] call CBA_fnc_addEventHandler;
