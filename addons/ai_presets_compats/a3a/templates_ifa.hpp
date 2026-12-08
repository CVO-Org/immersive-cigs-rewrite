// IFA Antistasi templates (IFA_Base, basepath Templates\Templates\IFA), Iron Front: WW2.
// Parents as in Antistasi's Templates.hpp. The templates are part of Antistasi itself, so no IFA dependency is needed.
//
// WW2 pack looks only (era rule in docs/brands.md).

class IFA_Base;

// ---------------------------------------------------------------------------- Poland
// The Polish resistance (Armia Krajowa) and Polish civilians, both played on Staszów.
// Egipskie Specjalne, the pre-war Polish Tobacco Monopoly brand, first; then Juno, the German cigarette sold on the
// street in occupied Poland. Rebels and civilians usually get the terrain preset, but a modern terrain preset would
// hand out the wrong era here.
#define PACKS_POLAND_WW2 QEGVAR(egipskie,cigpack), QEGVAR(juno,cigpack)

// IFA Polish Resistance (Rebels)
class IFA_AK : IFA_Base {
    PVAR(packs)[] = { PACKS_POLAND_WW2 };
};
// IFA Polish (Civilians)
class IFA_CIV_PL : IFA_Base {
    PVAR(packs)[] = { PACKS_POLAND_WW2 };
};
