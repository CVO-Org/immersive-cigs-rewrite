#include "..\..\script_component.hpp"

/*
* Author: Zorn
* A sum in currency units as a vending machine shows it (#546): with the currency's decimals and without its name.
* Decimals: the mission variable cigs_vending_currencyDecimals, else the CBA setting "Currency decimals" (default 2).
* E.g. 3.5 reads "3.50", with 0 decimals "4".
*
* Arguments:
* 0: Sum <NUMBER>
*
* Return Value:
* Text <STRING>
*
* Example:
* 3.5 call cigs_vending_fnc_formatMoney
*
* Public: Yes
*/

params [["_sum", 0, [0]]];

private _decimals = missionNamespace getVariable [QGVAR(currencyDecimals), -1];
if (!(_decimals isEqualType 0) || { _decimals < 0 }) then { _decimals = missionNamespace getVariable [QSET(currencyDecimals), 2] };
_decimals = 0 max (floor _decimals) min 3;

_sum toFixed _decimals
