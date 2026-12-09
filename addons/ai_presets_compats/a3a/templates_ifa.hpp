// IFA3 Antistasi templates (IFA_Base, basepath Templates\Templates\IFA). Parents as in Antistasi's Templates.hpp.
// The templates are part of Antistasi itself, so no IFA3 dependency is needed.
//
// - 1940s templates: only WW2 pack looks (docs/brands.md, "Era first").
// - Police have no entry: they get the terrain preset of the map (see fn_getPresets).
// - Rebels and civilians have no entry either: Antistasi plays them on any map, so they get the terrain preset.
//   The exception is Poland below: its rebels and civilians are only played on Staszów, and a modern terrain preset
//   would hand out the wrong era.

class IFA_Base;

// ---------------------------------------------------------------------------- Britain and the Commonwealth
// IFA UK ARMY (Occupants)
class IFA_UK : IFA_Base {
    PVAR(packs)[] = { QEGVAR(navy_cut,cigpack), QEGVAR(craven,cigpack) };
    PVAR(era) = "ww2";
};
// IFA ALLIES (Occupants): British and US kit mixed, mostly US weapons. The British brands first, then the US ones.
class IFA_ALLIES : IFA_Base {
    PVAR(packs)[] = { QEGVAR(navy_cut,cigpack), QEGVAR(lucky_strike,cigpack), QEGVAR(craven,cigpack), QEGVAR(camel,cigpack) };
    PVAR(era) = "ww2";
};

// ---------------------------------------------------------------------------- Poland
// The Polish resistance (Armia Krajowa) and Polish civilians, both played on Staszów.
// Egipskie Specjalne, the pre-war Polish Tobacco Monopoly brand, first; then Juno, the German cigarette sold on the
// street in occupied Poland. Rebels and civilians usually get the terrain preset, but a modern terrain preset would
// hand out the wrong era here.
#define PACKS_POLAND_WW2 QEGVAR(egipskie,cigpack), QEGVAR(juno,cigpack)

// IFA Polish Resistance (Rebels)
class IFA_AK : IFA_Base {
    PVAR(packs)[] = { PACKS_POLAND_WW2 };
    PVAR(era) = "ww2";
};
// IFA Polish (Civilians)
class IFA_CIV_PL : IFA_Base {
    PVAR(packs)[] = { PACKS_POLAND_WW2 };
    PVAR(era) = "ww2";
};
