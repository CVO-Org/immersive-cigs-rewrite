#include "..\script_component.hpp"

/*
* Author: Zorn
* Whole days from a date to another (default: now, systemTimeUTC). Dates are arrays as systemTimeUTC gives them,
* [year, month, day, ...]; only year, month and day count.
*
* Arguments:
* 0: From <ARRAY>
* 1: To <ARRAY> (default: systemTimeUTC)
*
* Return Value:
* Days <NUMBER>, negative when From lies after To, -1e6 when From isn't a date
*
* Example:
* [profileNamespace getVariable ["CVO-Member", []]] call cigs_propaganda_fnc_daysSince
*
* Public: No
*/

// no type check in params: the profile may hold anything (the old flag was a bool), _valid sorts it out quietly
params [["_from", []], ["_to", systemTimeUTC]];

// days since 1970-01-01 of [y, m, d] (Howard Hinnant's days_from_civil)
private _days = {
    params ["_y", "_m", "_d"];
    if (_m <= 2) then { _y = _y - 1 };
    private _era = floor (_y / 400);
    private _yoe = _y - _era * 400;
    private _doy = floor ((153 * (_m + ([-3, 9] select (_m <= 2))) + 2) / 5) + _d - 1;
    private _doe = _yoe * 365 + floor (_yoe / 4) - floor (_yoe / 100) + _doy;
    _era * 146097 + _doe - 719468
};

private _valid = {
    params ["_date"];
    _date isEqualType [] && { count _date >= 3 } && { (_date select [0, 3]) isEqualTypeAll 0 }
    && { (_date select 1) in [1,2,3,4,5,6,7,8,9,10,11,12] } && { (_date select 2) >= 1 && { (_date select 2) <= 31 } }
};

if !([_from] call _valid && { [_to] call _valid }) exitWith { -1e6 };

((_to select [0, 3]) call _days) - ((_from select [0, 3]) call _days)
