#include "..\script_component.hpp"

if (!hasInterface) exitWith {};

// the player can still be null here when joining in progress
[
    { !isNull player },
    {
        call FUNC(checkMember);

        // on CVO's own server (CVO Auxiliary's branding loaded) the kits come from there
        if (isClass (configFile >> "CfgPatches" >> "cvo_branding")) exitWith {};

        GVAR(kit) = [player] call FUNC(getKits);
        if ((GVAR(kit) select 0) isEqualTo []) exitWith {};

        GVAR(fillRun) = GVAR(fillRun) + 1;
        [FUNC(fillKit), [player, GVAR(fillRun)], FILL_DELAY + random 3] call CBA_fnc_waitAndExecute;

        // on respawn only: the handler moves to the new body, Zeus remote control and team switch don't fire it
        player addEventHandler ["Respawn", {
            params ["_unit"];
            GVAR(fillRun) = GVAR(fillRun) + 1;
            [FUNC(fillKit), [_unit, GVAR(fillRun)], FILL_DELAY + random 3] call CBA_fnc_waitAndExecute;
        }];
    }
] call CBA_fnc_waitUntilAndExecute;
