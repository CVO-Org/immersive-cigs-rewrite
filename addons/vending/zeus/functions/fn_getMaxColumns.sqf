#include "..\script_component.hpp"

/*
* Author: Zorn
* The most columns a vending machine class has (cigs_vending_columns in CfgVehicles), so a window can show a row for
* each: column N means the same on every machine, a machine with fewer columns leaves the last rows out. Looked up
* once per game. The vending addon's cigs_vending_fnc_getMaxColumns (the CBA settings need it too).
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

[] call EFUNC(vending,getMaxColumns)
