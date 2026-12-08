#include "..\script_component.hpp"

/*
* Author: Zorn
* Whether the local player belongs to CVO: the CVO squad XML (Arma 3 Units id 183649) loaded, the profile flag "CVO-Tagging" set,
* on the UID whitelist, or the mission variable "CVO-Tagging" already set (by cigs_propaganda_fnc_validatePropaganda,
* or by cvo_branding where that mod is loaded). Reads the local profile: only meaningful where the unit is the player.
* Used by the propaganda (spray tags) and the vending machine's raven (cigs_vending_fnc_canCvoPack).
*
* Arguments:
* 0: Unit <OBJECT> (default: player)
*
* Return Value:
* Member <BOOL>
*
* Example:
* [player] call cigs_propaganda_fnc_isMember
*
* Public: Yes
*/

params [["_unit", player, [objNull]]];

if (isNull _unit) exitWith { false };
if (_unit isEqualTo player && { (missionNamespace getVariable ["CVO-Tagging", false]) isEqualTo true }) exitWith { true };

private _squad = squadParams _unit;
switch (true) do {
    // Has CVO Unit loaded (the Arma 3 Units id)
    case ( _squad param [3, ""] isEqualTo "183649" ): { true };
    // Has CVO Profile Flag
    case ( _unit isEqualTo player && { profileNamespace getVariable ["CVO-Tagging", false] } ): { true };
    // Whitelisted
    case ( getPlayerUID _unit in [
        "76561197970306509" // Zorn
    ] ): { true };

    default { false };
}
