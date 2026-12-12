#include "..\..\script_component.hpp"

/*
* Author: Zorn
* A sum of credit as a vending machine shows it (#546): with the currency's decimals and without its name. Credit,
* coin values and prices are whole numbers in the smallest unit; the decimals only change how they read. Decimals:
* the mission variable cigs_vending_currencyDecimals, else the CBA setting "Currency decimals" (default 0).
* E.g. with 2 decimals 350 reads "3.50".
*
* Arguments:
* 0: Sum <NUMBER>
*
* Return Value:
* Text <STRING>
*
* Example:
* 350 call cigs_vending_fnc_formatMoney
*
* Public: Yes
*/

params [["_sum", 0, [0]]];

private _decimals = missionNamespace getVariable [QGVAR(currencyDecimals), -1];
if (!(_decimals isEqualType 0) || { _decimals < 0 }) then { _decimals = missionNamespace getVariable [QSET(currencyDecimals), 0] };
_decimals = 0 max (floor _decimals) min 3;

if (_decimals == 0) exitWith { str (floor _sum) };
(floor _sum / (10 ^ _decimals)) toFixed _decimals
