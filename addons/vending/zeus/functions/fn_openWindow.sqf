#include "..\script_component.hpp"

/*
* Author: Zorn
* Opens a vending machine's Zeus window for the local Zeus, the same one its module opens, on a tab: "configure"
* (settings), "brands" (the brand in each column) or "stock" (the packs left). Used by ZEN's context menu
* (cigs_vending_compat_zen).
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Tab <STRING> "configure", "brands" or "stock" (default: "configure")
*
* Return Value:
* The window opened <BOOL>
*
* Example:
* [cursorObject, "brands"] call cigs_vending_zeus_fnc_openWindow
*
* Public: Yes
*/

params [["_machine", objNull, [objNull]], ["_tab", "configure", [""]]];

if (!hasInterface || { isNull findDisplay 312 } || { !(_machine isKindOf QEGVAR(vending,machine_base)) }) exitWith { false };

// what Bohemia's attribute framework reads (BIS_fnc_showCuratorAttributes sets the same before it opens a window)
BIS_fnc_initCuratorAttributes_target = _machine;
BIS_fnc_initCuratorAttributes_attributes = ["%ALL"];
// the tab the window shows first (cigs_vending_zeus_fnc_initWindow)
uiNamespace setVariable [QGVAR(tab), 0 max (TABS find toLower _tab)];
createDialog QGVAR(RscDisplayMachine)
