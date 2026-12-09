// EAW Antistasi templates (East Asia War on IFA3: EAW_Base, a child of IFA_Base, basepath Templates\Templates\EAW).
// Parents as in Antistasi's Templates.hpp. The templates are part of Antistasi itself, so no EAW dependency is needed.
//
// Second Sino-Japanese War, 1937-45: WW2 pack looks only (era rule in docs/brands.md). Without these entries the units
// would get the terrain preset of the map, which hands out modern or 2035 brands.
//
// - IJA (Invaders): Golden Bat (#478), the cheap everyday Japanese cigarette of the time. Japan sold it as Kinshi from
//   1940 to 1949; Golden Bat stands in for it.
// - The Chinese side (NRA, PLA, Rebels, Civilians) smokes Hatamen (#484), the British-American Tobacco brand of
//   British Cigarette Co.: BAT held about two thirds of the Chinese market in the 1930s.
// - NRA: Lucky Strike as second brand for the American aid of the 1940s.
// - PLA, Rebels and Civilians: Golden Bat as second brand, the Japanese cigarette sold in occupied China and
//   taken from Japanese stocks.
// - Police have no entry: they get the terrain preset of the map (see fn_getPresets).

class EAW_Base;

// ---------------------------------------------------------------------------- Japan
// IJA (Invaders): Imperial Japanese Army
class EAW_IJA : EAW_Base {
    PVAR(packs)[] = { QEGVAR(golden_bat,cigpack) };
    PVAR(era) = "ww2";
};

// ---------------------------------------------------------------------------- China
// NRA (Occupants): National Revolutionary Army
class EAW_NRA : EAW_Base {
    PVAR(packs)[] = { QEGVAR(hatamen,cigpack), QEGVAR(lucky_strike,cigpack) };
    PVAR(era) = "ww2";
};
// PLA (Invaders): People's Liberation Army
class EAW_PLA : EAW_Base {
    PVAR(packs)[] = { QEGVAR(hatamen,cigpack), QEGVAR(golden_bat,cigpack) };
    PVAR(era) = "ww2";
};
// Rebels: Local Independence Movement
class EAW_Reb : EAW_Base {
    PVAR(packs)[] = { QEGVAR(hatamen,cigpack), QEGVAR(golden_bat,cigpack) };
    PVAR(era) = "ww2";
};
// Civilians: East Asian Civilians
class EAW_Civ : EAW_Base {
    PVAR(packs)[] = { QEGVAR(hatamen,cigpack), QEGVAR(golden_bat,cigpack) };
    PVAR(era) = "ww2";
};
