#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The global default changed (cigs_vending_fnc_setDefaultSlots, a CBA setting "Global default: column N"): every machine
* on Global Default that the server has set up gets its columns again (cigs_vending_fnc_setSlots, all "#default"), the
* next frame, once for any number of changes in the same frame. Machines set up later read the new default anyway.
* Stock, credit and packs in the tray stay.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call cigs_vending_fnc_rerollDefaults
*
* Public: No
*/

if (!isServer || { missionNamespace getVariable [QGVAR(rerollPending), false] }) exitWith {};
GVAR(rerollPending) = true;

[{
    GVAR(rerollPending) = false;
    // the machines the server has set up (cigs_vending_fnc_initServer)
    GVAR(machines) = (missionNamespace getVariable [QGVAR(machines), []]) select { !isNull _x };
    {
        if (_x getVariable [QGVAR(globalDefault), false]) then {
            private _slots = [];
            _slots resize [getNumber (configOf _x >> QGVAR(columns)), "#default"];
            [_x, _slots] call FUNC(setSlots);
        };
    } forEach GVAR(machines);
}] call CBA_fnc_execNextFrame;
