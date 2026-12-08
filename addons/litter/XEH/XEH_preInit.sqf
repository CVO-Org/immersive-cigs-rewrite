#include "..\script_component.hpp"

#include "cba_settings.inc.sqf"

// Server: cap and lifetime of the butts on the ground (#456)
if (isServer) then {
    GVAR(butts) = [];
    [QGVAR(buttDropped), FUNC(registerButt)] call CBA_fnc_addEventHandler;
    [{ call FUNC(cleanUp) }, 10] call CBA_fnc_addPerFrameHandler;
};
