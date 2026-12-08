#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Server: removes the butts on the ground that are past their lifetime (setting cigs_litter_set_lifetime, minutes)
* and, oldest first, those over the cap (cigs_litter_set_maxButts). 0 turns either off. Butts someone took are
* dropped from the list. Runs every 10 seconds, after each new butt and when a setting changes (#456).
*
* Arguments:
* None
*
* Return Value:
* Number of butts removed <NUMBER>
*
* Example:
* call cigs_litter_fnc_cleanUp
*
* Public: No
*/

if (!isServer || {isNil QGVAR(butts)}) exitWith { 0 };

// taken or deleted by someone else
GVAR(butts) = GVAR(butts) select { !isNull (_x select 0) };

private _removed = 0;

private _lifetime = 60 * (missionNamespace getVariable [QSET(lifetime), 60]);
if (_lifetime > 0) then {
    private _bornBefore = CBA_missionTime - _lifetime;
    while { GVAR(butts) isNotEqualTo [] && { ((GVAR(butts) select 0) select 1) <= _bornBefore } } do {
        deleteVehicle ((GVAR(butts) deleteAt 0) select 0);
        _removed = _removed + 1;
    };
};

private _max = round (missionNamespace getVariable [QSET(maxButts), 200]);
if (_max > 0) then {
    while { count GVAR(butts) > _max } do {
        deleteVehicle ((GVAR(butts) deleteAt 0) select 0);
        _removed = _removed + 1;
    };
};

_removed
