// The Global Defaults field group's script (BIS_fnc_initCuratorAttribute, CfgScriptPaths >> cigs_vending_zeus): ["onLoad" or
// "confirmed" or "onUnload", [display], target]. Bohemia's framework calls it inside uiNamespace; the field group's
// function runs in missionNamespace, where the mission's variables and CBA's events are.
with missionNamespace do { _this call (missionNamespace getVariable ["cigs_vending_zeus_fnc_attributeDefaults", {}]) };
