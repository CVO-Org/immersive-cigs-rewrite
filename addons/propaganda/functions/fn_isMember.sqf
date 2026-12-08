#include "..\script_component.hpp"

/*
* Author: Zorn
* Whether the unit counts as a CVO member: the mission flag cigs_propaganda_cvo, set on this machine at post init by
* cigs_propaganda_fnc_checkMember. Only the local player has that flag, so any other unit returns false.
* Used by the spray tags, the kits (class cigs_propaganda >> cvo_member) and the vending machine's raven.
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

!isNull _unit && { _unit isEqualTo player } && { GETMGVAR(cvo,false) isEqualTo true }
