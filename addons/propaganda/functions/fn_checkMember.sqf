#include "..\script_component.hpp"

/*
* Author: Zorn
* Post init: whether the local player is a CVO member, stored in the mission flag cigs_propaganda_cvo. A member has
* the CVO squad XML loaded (Arma 3 Units id 183649) or a profile date "CVO-Member" (systemTimeUTC, written by
* CVO Auxiliary while the squad XML is loaded) at most MEMBER_DAYS days old. The old profile flag "CVO-Tagging" is
* no longer read.
*
* Arguments:
* None
*
* Return Value:
* Member <BOOL>
*
* Example:
* call cigs_propaganda_fnc_checkMember
*
* Public: No
*/

// squadParams: [squadInfo, memberInfo, squadId, a3unitsId]
private _xml = ((squadParams player) param [3, ""]) isEqualTo CVO_SQUAD_ID;

private _age = [profileNamespace getVariable [PROFILE_MEMBER, []]] call FUNC(daysSince);
private _recent = _age >= 0 && { _age <= MEMBER_DAYS };

private _member = _xml || _recent;
SETMGVAR(cvo,_member);
_member
