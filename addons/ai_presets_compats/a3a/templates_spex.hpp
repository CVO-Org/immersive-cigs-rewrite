// SPEX Antistasi templates (SPEX_Base), Spearhead 1944 Expansion, and the SEP templates built on it (SEP_Base : SPEX_Base).
// Parents as in Antistasi's Templates.hpp. The templates are part of Antistasi itself, so no SPEX or SEP dependency is needed.
//
// WW2 pack looks only (era rule in docs/brands.md).

class SPEX_Base;
class SEP_Base : SPEX_Base {};

// ---------------------------------------------------------------------------- Poland
// SEP AK (Rebels): the Polish resistance, the same list as IFA AK (templates_ifa.hpp):
// Egipskie Specjalne, then Juno.
class SEP_Reb_AK : SEP_Base {
    PVAR(packs)[] = { QEGVAR(egipskie,cigpack), QEGVAR(juno,cigpack) };
};
