// IFA3 Antistasi templates (IFA_Base, basepath Templates\Templates\IFA). Parents as in Antistasi's Templates.hpp.
// The templates are part of Antistasi itself, so no IFA3 dependency is needed.
//
// - 1940s templates: only WW2 pack looks (docs/brands.md, "Era first").
// - Police have no entry: they get the terrain preset of the map (see fn_getPresets).
// - Rebels and civilians have no entry either: Antistasi plays them on any map, so they get the terrain preset.

class IFA_Base;

// ---------------------------------------------------------------------------- Britain and the Commonwealth
// IFA UK ARMY (Occupants)
class IFA_UK : IFA_Base {
    PVAR(packs)[] = { QEGVAR(navy_cut,cigpack), QEGVAR(craven,cigpack) };
};
// IFA ALLIES (Occupants): British and US kit mixed, mostly US weapons. The British brands first, then the US ones.
class IFA_ALLIES : IFA_Base {
    PVAR(packs)[] = { QEGVAR(navy_cut,cigpack), QEGVAR(lucky_strike,cigpack), QEGVAR(craven,cigpack), QEGVAR(camel,cigpack) };
};
