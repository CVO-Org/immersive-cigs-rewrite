#include "..\script_component.hpp"

/*
* Author: Zorn
* Init of a vending machine (init event handler in its config, on every machine, in 3DEN too): puts the default brand names
* (cigs_vending_names[]) on the tags until the server has set the slots, and the sign text (cigs_vending_fnc_refresh).
* Done by script because the engine lowercases the hiddenSelectionsTextures[] of the config like file paths, which
* would turn "Marlboro" into "marlboro" in a procedural text texture.
* In a mission also: the scroll-wheel action "Use vending machine" without ACE, and on the server the machine's
* setup once the mission runs (cigs_vending_fnc_initServer), with a random look for machines created while the mission
* runs (cigs_vending_fnc_randomLook).
*
* Arguments:
* 0: Machine <OBJECT>
*
* Return Value:
* None
*
* Example:
* [cursorObject] call cigs_vending_fnc_initMachine
*
* Public: No
*/

params [["_machine", objNull, [objNull]]];

if (isNull _machine) exitWith {};

private _cfg = configOf _machine;
// the default names until the server has set the machine's slots (JIP: they're there already)
if (isNil { _machine getVariable VAR_SLOTS }) then {
    {
        [_machine, _forEachIndex + 1, _x] call FUNC(setPackName);
    } forEach getArray (_cfg >> QGVAR(names));
};

// the slots' names and the sign (#459): the mission's text, or the localized word for cigarettes
_machine call FUNC(refresh);

if (is3DEN) exitWith {};

// "Use vending machine" without ACE (with ACE: an ACE interaction, XEH_postInit)
if (hasInterface && { !isClass (configFile >> "CfgPatches" >> "ace_interact_menu") }) then {
    _machine addAction [
        localize LSTRING(use),
        { (_this select 0) call FUNC(view_open) },
        nil,
        1.5,
        true,
        true,
        "",
        QUOTE([ARR_2(_this,_target)] call FUNC(canUse)),
        3,
        false,
        "",
        "view_target"
    ];
};

// the server fills the columns once the mission runs, after the 3DEN attributes are applied. A machine created while
// the mission runs (Zeus, scripts) also gets a random look there (#464); the mission's own keep their attributes
if (isServer) then {
    if (time > 0) then { _machine setVariable [QGVAR(rollLook), true] };
    [{ time > 0 }, { [{ _this call FUNC(initServer) }, _this] call CBA_fnc_execNextFrame }, _machine] call CBA_fnc_waitUntilAndExecute;
};
