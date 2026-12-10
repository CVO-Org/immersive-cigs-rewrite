#include "..\script_component.hpp"

/*
* Author: Zorn
* Opens a vending machine's Zeus window for the local Zeus, the same one its module opens: "configure" (settings and
* Restock) or "brands" (the brand in each column). Used by ZEN's context menu (cigs_vending_compat_zen).
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Window <STRING> "configure" or "brands" (default: "configure")
*
* Return Value:
* The window opened <BOOL>
*
* Example:
* [cursorObject, "brands"] call cigs_vending_zeus_fnc_openWindow
*
* Public: Yes
*/

params [["_machine", objNull, [objNull]], ["_window", "configure", [""]]];

if (!hasInterface || { isNull findDisplay 312 } || { !(_machine isKindOf QEGVAR(vending,machine_base)) }) exitWith { false };

// what Bohemia's attribute framework reads (BIS_fnc_showCuratorAttributes sets the same before it opens a window)
BIS_fnc_initCuratorAttributes_target = _machine;
BIS_fnc_initCuratorAttributes_attributes = ["%ALL"];
createDialog ([QGVAR(RscDisplayConfigure), QGVAR(RscDisplayBrands)] select (toLower _window == "brands"))
