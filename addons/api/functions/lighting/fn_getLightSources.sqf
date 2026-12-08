#include "..\..\script_component.hpp"

/*
* Author: Zorn
* What the unit could light the cigarette in its facewear/NVG slot with right now, in the order the automatic choice
* ("Light up") takes them: its lighters and matches (one entry per class), a fire within reach, its own hot barrel,
* then the burning cigarettes of other units within 3 m. While it smokes: only its next cigarette from the current
* one (chain lighting), when it has one.
* Pass an entry to cigs_api_fnc_lightWith.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* Sources <ARRAY> of [kind <STRING>, data <ANY>, display name <STRING>, icon <STRING>], [] when there is none:
*   "LIGHTER":   data = lighter class <STRING>
*   "FIRE":      data = the fire, or a burning unit <OBJECT>
*   "BARREL":    data = "" <STRING> - the unit's own hot weapon
*   "CIGARETTE": data = the smoking unit <OBJECT>
*   "CHAIN":     data = the unit itself <OBJECT> - the next cigarette from the current one
*
* Example:
* [player] call cigs_api_fnc_getLightSources
*
* Public: Yes
*/

params [["_unit", objNull, [objNull]]];

if ( isNull _unit || { !(_unit isKindOf "CAManBase") } ) exitWith { [] };

if ( [_unit] call EFUNC(core,canStartSmoking) ) exitWith {
    private _sources = +([_unit, false] call EFUNC(core,getLightSources));
    {
        if ( _x isNotEqualTo _unit && { [_x, _unit] call EFUNC(core,canLightFromTheirs) } ) then {
            _sources pushBack ["CIGARETTE", _x, name _x, QPATHTOEF(core,data\ui\light_cig.paa)];
        };
    } forEach (nearestObjects [_unit, ["CAManBase"], 3]);
    _sources
};

if ( [_unit] call EFUNC(core,canChainLight) ) exitWith {
    [["CHAIN", _unit, LELSTRING(core,chain_light), QPATHTOEF(core,data\ui\light_cig.paa)]]
};

[]
