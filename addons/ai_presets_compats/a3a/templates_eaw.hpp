// EAW Antistasi templates (East Asia War on IFA3: EAW_Base, a child of IFA_Base, basepath Templates\Templates\EAW).
// Parents as in Antistasi's Templates.hpp. The templates are part of Antistasi itself, so no EAW dependency is needed.
//
// Second Sino-Japanese War, 1937-45: WW2 pack looks only (era rule in docs/brands.md). Without these entries the units
// would get the terrain preset of the map, which hands out modern or 2035 brands.
//
// - The Chinese side (NRA, PLA, Rebels, Civilians) smokes Hatamen (#484), the British-American Tobacco brand of
//   British Cigarette Co.: BAT held about two thirds of the Chinese market in the 1930s.
// - NRA: Lucky Strike as second brand for the American aid of the 1940s.
// - PLA, Rebels and Civilians: Golden Bat (#478) as second brand, the Japanese cigarette sold in occupied China and
//   taken from Japanese stocks. Dropped until it is in the mod.

class EAW_Base;

// ---------------------------------------------------------------------------- China
// NRA (Occupants): National Revolutionary Army
class EAW_NRA : EAW_Base {
    PVAR(packs)[] = { QEGVAR(hatamen,cigpack), QEGVAR(lucky_strike,cigpack) };
};
// PLA (Invaders): People's Liberation Army
class EAW_PLA : EAW_Base {
    PVAR(packs)[] = { QEGVAR(hatamen,cigpack), QEGVAR(golden_bat,cigpack) };
};
// Rebels: Local Independence Movement
class EAW_Reb : EAW_Base {
    PVAR(packs)[] = { QEGVAR(hatamen,cigpack), QEGVAR(golden_bat,cigpack) };
};
// Civilians: East Asian Civilians
class EAW_Civ : EAW_Base {
    PVAR(packs)[] = { QEGVAR(hatamen,cigpack), QEGVAR(golden_bat,cigpack) };
};
