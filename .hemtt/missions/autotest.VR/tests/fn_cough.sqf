/*
* Author: Zorn
* Coughing (#418): how often a puff makes the player cough at a given number of recent puffs.
* Calls cigs_core_fnc_adv_fatigue_addPuffs many times and counts the coughs it schedules in CBA's waitAndExecute queue
* (they are taken out again, so nobody coughs). The rate is compared with the rate of the formula
* linearConversion [0, LIMIT, puffs, 0, 1] against a threshold of 0.35 + random 0.75, for the new limit (270) and the
* old one (300). About a second.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["cough"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

#define TRIALS 1500

[
    ["Player: cough rate per puff matches the new limit", {
        if (!hasInterface) exitWith { ["needs a player"] call autotest_fnc_skip };
        if (isNil "cba_common_waitAndExecArray") exitWith { ["CBA's waitAndExecute queue not found"] call autotest_fnc_skip };

        private _unit = player;
        private _savedModifier = missionNamespace getVariable ["cigs_core_set_adv_fatigue_cough_modifier", 1];
        private _savedPuffs = _unit getVariable "cigs_recent_puffs";
        missionNamespace setVariable ["cigs_core_set_adv_fatigue_cough_modifier", 1];

        // chance that 0.35 + random 0.75 is below the intensity
        private _expected = {
            params ["_puffs", "_limit"];
            private _intensity = linearConversion [0, _limit, _puffs, 0, 1, true];
            ((_intensity - 0.35) / 0.75) max 0 min 1
        };

        {
            private _puffs = _x;
            private _coughs = 0;
            isNil {
                for "_i" from 1 to TRIALS do {
                    _unit setVariable ["cigs_recent_puffs", _puffs - 1];
                    [_unit, 1] call cigs_core_fnc_adv_fatigue_addPuffs;
                    private _queue = cba_common_waitAndExecArray;
                    for "_j" from count _queue - 1 to 0 step -1 do {
                        if ((_queue select _j) select 1 isEqualTo cigs_core_fnc_cough) then {
                            _queue deleteAt _j;
                            _coughs = _coughs + 1;
                        };
                    };
                };
            };
            private _rate = _coughs / TRIALS;
            private _new = [_puffs, 270] call _expected;
            private _old = [_puffs, 300] call _expected;
            private _detail = format ["rate %1, expected %2 (old limit: %3)", _rate toFixed 3, _new toFixed 3, _old toFixed 3];
            [format ["%1 puffs: rate near the new limit's", _puffs], abs (_rate - _new) < 0.04, _detail] call autotest_fnc_check;
            [format ["%1 puffs: rate nearer the new limit than the old", _puffs], abs (_rate - _new) < abs (_rate - _old), _detail] call autotest_fnc_check;
        } forEach [150, 270];

        // below the threshold no puff ever coughs
        private _coughs = 0;
        isNil {
            for "_i" from 1 to 200 do {
                _unit setVariable ["cigs_recent_puffs", 90];
                [_unit, 1] call cigs_core_fnc_adv_fatigue_addPuffs;
                private _queue = cba_common_waitAndExecArray;
                for "_j" from count _queue - 1 to 0 step -1 do {
                    if ((_queue select _j) select 1 isEqualTo cigs_core_fnc_cough) then { _queue deleteAt _j; _coughs = _coughs + 1; };
                };
            };
        };
        ["91 puffs (intensity 0.34): no cough", _coughs, 0] call autotest_fnc_checkEqual;

        _unit setVariable ["cigs_recent_puffs", _savedPuffs];
        missionNamespace setVariable ["cigs_core_set_adv_fatigue_cough_modifier", _savedModifier];
    }]
]
