// Spearhead 1944 with SPEX Antistasi templates (SPEX_Base, basepath Templates\Templates\SPEX).
// Parents as in Antistasi's Templates.hpp. The templates are part of Antistasi itself, so no SPEX dependency is needed.
//
// - 1940s templates: only WW2 pack looks (docs/brands.md, "Era first").
// - Police have no entry: they get the terrain preset of the map (see fn_getPresets).
// - Rebels and civilians have no entry either: Antistasi plays them on any map, so they get the terrain preset.
//   The exception is Poland below: its rebels and civilians are only played on Staszów, and a modern terrain preset
//   would hand out the wrong era.

class SPEX_Base;
class SEP_Base : SPEX_Base {};

// ---------------------------------------------------------------------------- Britain and the Commonwealth
// SPEX Commonwealth (Invaders), and SPEX CW NAC (SPEX_CW_Trop, North Africa) through inheritance
class SPEX_CW : SPEX_Base {
    PVAR(packs)[] = { QEGVAR(navy_cut,cigpack), QEGVAR(craven,cigpack) };
    PVAR(era) = "ww2";
};

// ---------------------------------------------------------------------------- Poland
// SEP AK (Rebels): the Polish resistance, the same list as IFA AK (templates_ifa.hpp):
// Egipskie Specjalne, then Juno.
class SEP_Reb_AK : SEP_Base {
    PVAR(packs)[] = { QEGVAR(egipskie,cigpack), QEGVAR(juno,cigpack) };
    PVAR(era) = "ww2";
};
