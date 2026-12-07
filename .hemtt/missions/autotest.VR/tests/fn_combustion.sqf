/*
* Author: Zorn
* Spontaneous combustion (#453): the deflagration sound plays at once, not queued behind what the unit is already saying.
* An AI unit gets four smoke sounds queued on itself (about 10 seconds of say3D), then cigs_core_fnc_combustion_do runs.
* The deflagration (0.65 s) must play from CBA's parallel helper and be done while the unit's own queue is still busy.
* The unit catches fire (ACE Fire) and is deleted afterwards. About 5 seconds.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["combustion"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

[
    ["AI: deflagration plays at once, not after the queued sounds (#453)", {
        if (!hasInterface) exitWith { ["needs an interface, CBA's say3D handler only runs there"] call autotest_fnc_skip };

        waitUntil { !isNull player && { time > 1 } };

        private _group = createGroup [west, true];
        private _unit = _group createUnit ["B_Soldier_F", player getPos [5, getDir player], [], 0, "CAN_COLLIDE"];
        _unit setSpeaker "NoVoice";
        _unit disableAI "ALL";
        [{ alive _unit }, 5] call autotest_fnc_waitFor;

        private _sounds = { attachedObjects _this select { typeOf _x isEqualTo "#soundonvehicle" } };

        // keep the unit's own say3D queue busy, as smoking and coughing do; a sound object lives while it plays or waits
        private _queued = [];
        for "_i" from 1 to 4 do { _queued pushBack (_unit say3D ["cigs_smoke_3", 50]) };
        private _busy = { _queued findIf { alive _x } > -1 };
        uiSleep 0.5;
        ["unit is saying something", call _busy, str _queued] call autotest_fnc_check;

        private _started = diag_tickTime;
        [_unit] call cigs_core_fnc_combustion_do;

        // CBA's say3D handler runs at once on this machine: the sound has to be on a helper of its own
        private _helpers = attachedObjects _unit select { typeOf _x isEqualTo "Helper_Base_F" };
        ["deflagration on a parallel helper", count _helpers, 1] call autotest_fnc_checkEqual;
        if (_helpers isEqualTo []) exitWith { { deleteVehicle _x } forEach _queued; deleteVehicle _unit };
        private _helper = _helpers select 0;
        ["helper is saying the deflagration", count (_helper call _sounds), 1] call autotest_fnc_checkEqual;

        // the helper goes when its sound is done: about 0.65 s, while the unit's queue still has seconds left
        private _done = [{ isNull _helper }, 3] call autotest_fnc_waitFor;
        private _took = diag_tickTime - _started;
        ["deflagration done within 3 s", _done, format ["%1 s", _took toFixed 2]] call autotest_fnc_check;
        ["unit's queue still busy when it was done", call _busy, str _queued] call autotest_fnc_check;

        // clean up: after the burn combustion_do schedules (1 s)
        uiSleep 2;
        { deleteVehicle _x } forEach _queued;
        deleteVehicle _unit;
    }, 30]
]
