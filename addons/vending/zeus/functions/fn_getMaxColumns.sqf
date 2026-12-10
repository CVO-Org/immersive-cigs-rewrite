#include "..\script_component.hpp"

/*
* Author: Zorn
* The most columns a vending machine class has (cigs_vending_columns in CfgVehicles), so a window can show a row for
* each: column N means the same on every machine, a machine with fewer columns leaves the last rows out. Looked up
* once per game.
*
* Arguments:
* None
*
* Return Value:
* Columns <NUMBER>
*
* Example:
* [] call cigs_vending_zeus_fnc_getMaxColumns
*
* Public: No
*/

private _max = uiNamespace getVariable QGVAR(maxColumns);
if (isNil "_max") then {
    _max = 0;
    {
        _max = _max max getNumber (_x >> QEGVAR(vending,columns));
    } forEach (format ["isNumber (_x >> '%1')", QEGVAR(vending,columns)] configClasses (configFile >> "CfgVehicles"));
    uiNamespace setVariable [QGVAR(maxColumns), _max];
};
_max
