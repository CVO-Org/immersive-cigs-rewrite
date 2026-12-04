// Unit class presets for the 3CB Factions officers, demolition experts, crews and pilots (see docs/modders.md, "Unit class presets").
// Officers get a cigar box on top of their faction's cigarettes (cigs_packsExtra[]).
//
// - 3CB has no shared officer base class: every faction and side has its own officer (UK3CB_<X>_<side>_OFF), so each
//   gets its own entry. Child classes inherit it (the ANA commando officer from the ANA officer).
// - Officers and field officers only: no junior officers, crew commanders or police (APD, TPD, ADP, ANP / ABP, TKP),
//   whose "officers" are constables.
// - Each class is declared with its real parent, read from the 3CB configs, or the inheritance breaks. The parents are
//   defined in the per-side CfgPatches (UK3CB_Factions_<X>_<side>), listed in config.cpp.

class CfgVehicles {
    // ------------------------------------------------------------------------ Special forces: their own packs (cigs_packs[]), see docs/modders.md
    class UK3CB_AAF_B_AA;
    class UK3CB_AAF_B_SF_AA: UK3CB_AAF_B_AA {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_B_AA_ASST;
    class UK3CB_AAF_B_SF_AA_ASST: UK3CB_AAF_B_AA_ASST {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_B_AR;
    class UK3CB_AAF_B_SF_AR: UK3CB_AAF_B_AR {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_B_AT;
    class UK3CB_AAF_B_SF_AT: UK3CB_AAF_B_AT {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_B_AT_ASST;
    class UK3CB_AAF_B_SF_AT_ASST: UK3CB_AAF_B_AT_ASST {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_B_ENG;
    class UK3CB_AAF_B_SF_ENG: UK3CB_AAF_B_ENG {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_B_GL;
    class UK3CB_AAF_B_SF_GL: UK3CB_AAF_B_GL {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_B_LAT;
    class UK3CB_AAF_B_SF_LAT: UK3CB_AAF_B_LAT {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_B_MD;
    class UK3CB_AAF_B_SF_MD: UK3CB_AAF_B_MD {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_B_MG;
    class UK3CB_AAF_B_SF_MG: UK3CB_AAF_B_MG {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_B_MG_ASST;
    class UK3CB_AAF_B_SF_MG_ASST: UK3CB_AAF_B_MG_ASST {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_B_MK;
    class UK3CB_AAF_B_SF_MK: UK3CB_AAF_B_MK {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_B_RIF_1;
    class UK3CB_AAF_B_SF_RIF_1: UK3CB_AAF_B_RIF_1 {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_B_RIF_2;
    class UK3CB_AAF_B_SF_RIF_2: UK3CB_AAF_B_RIF_2 {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_B_SL;
    class UK3CB_AAF_B_SF_SL: UK3CB_AAF_B_SL {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_B_TL;
    class UK3CB_AAF_B_SF_TL: UK3CB_AAF_B_TL {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_I_AA;
    class UK3CB_AAF_I_SF_AA: UK3CB_AAF_I_AA {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_I_AA_ASST;
    class UK3CB_AAF_I_SF_AA_ASST: UK3CB_AAF_I_AA_ASST {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_I_AR;
    class UK3CB_AAF_I_SF_AR: UK3CB_AAF_I_AR {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_I_AT;
    class UK3CB_AAF_I_SF_AT: UK3CB_AAF_I_AT {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_I_AT_ASST;
    class UK3CB_AAF_I_SF_AT_ASST: UK3CB_AAF_I_AT_ASST {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_I_ENG;
    class UK3CB_AAF_I_SF_ENG: UK3CB_AAF_I_ENG {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_I_GL;
    class UK3CB_AAF_I_SF_GL: UK3CB_AAF_I_GL {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_I_LAT;
    class UK3CB_AAF_I_SF_LAT: UK3CB_AAF_I_LAT {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_I_MD;
    class UK3CB_AAF_I_SF_MD: UK3CB_AAF_I_MD {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_I_MG;
    class UK3CB_AAF_I_SF_MG: UK3CB_AAF_I_MG {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_I_MG_ASST;
    class UK3CB_AAF_I_SF_MG_ASST: UK3CB_AAF_I_MG_ASST {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_I_MK;
    class UK3CB_AAF_I_SF_MK: UK3CB_AAF_I_MK {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_I_RIF_1;
    class UK3CB_AAF_I_SF_RIF_1: UK3CB_AAF_I_RIF_1 {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_I_RIF_2;
    class UK3CB_AAF_I_SF_RIF_2: UK3CB_AAF_I_RIF_2 {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_I_SL;
    class UK3CB_AAF_I_SF_SL: UK3CB_AAF_I_SL {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_I_TL;
    class UK3CB_AAF_I_SF_TL: UK3CB_AAF_I_TL {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_O_AA;
    class UK3CB_AAF_O_SF_AA: UK3CB_AAF_O_AA {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_O_AA_ASST;
    class UK3CB_AAF_O_SF_AA_ASST: UK3CB_AAF_O_AA_ASST {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_O_AR;
    class UK3CB_AAF_O_SF_AR: UK3CB_AAF_O_AR {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_O_AT;
    class UK3CB_AAF_O_SF_AT: UK3CB_AAF_O_AT {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_O_AT_ASST;
    class UK3CB_AAF_O_SF_AT_ASST: UK3CB_AAF_O_AT_ASST {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_O_ENG;
    class UK3CB_AAF_O_SF_ENG: UK3CB_AAF_O_ENG {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_O_GL;
    class UK3CB_AAF_O_SF_GL: UK3CB_AAF_O_GL {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_O_LAT;
    class UK3CB_AAF_O_SF_LAT: UK3CB_AAF_O_LAT {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_O_MD;
    class UK3CB_AAF_O_SF_MD: UK3CB_AAF_O_MD {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_O_MG;
    class UK3CB_AAF_O_SF_MG: UK3CB_AAF_O_MG {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_O_MG_ASST;
    class UK3CB_AAF_O_SF_MG_ASST: UK3CB_AAF_O_MG_ASST {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_O_MK;
    class UK3CB_AAF_O_SF_MK: UK3CB_AAF_O_MK {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_O_RIF_1;
    class UK3CB_AAF_O_SF_RIF_1: UK3CB_AAF_O_RIF_1 {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_O_RIF_2;
    class UK3CB_AAF_O_SF_RIF_2: UK3CB_AAF_O_RIF_2 {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_O_SL;
    class UK3CB_AAF_O_SF_SL: UK3CB_AAF_O_SL {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_AAF_O_TL;
    class UK3CB_AAF_O_SF_TL: UK3CB_AAF_O_TL {
        PVAR(packs)[] = { QEGVAR(almyra,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_B_AA;
    class UK3CB_ADA_B_SF_AA: UK3CB_ADA_B_AA {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_B_AA_ASST;
    class UK3CB_ADA_B_SF_AA_ASST: UK3CB_ADA_B_AA_ASST {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_B_AR;
    class UK3CB_ADA_B_SF_AR: UK3CB_ADA_B_AR {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_B_AT;
    class UK3CB_ADA_B_SF_AT: UK3CB_ADA_B_AT {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_B_AT_ASST;
    class UK3CB_ADA_B_SF_AT_ASST: UK3CB_ADA_B_AT_ASST {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_B_ENG;
    class UK3CB_ADA_B_SF_ENG: UK3CB_ADA_B_ENG {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_B_GL;
    class UK3CB_ADA_B_SF_GL: UK3CB_ADA_B_GL {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_B_LAT;
    class UK3CB_ADA_B_SF_LAT: UK3CB_ADA_B_LAT {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_B_MD;
    class UK3CB_ADA_B_SF_MD: UK3CB_ADA_B_MD {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_B_MG;
    class UK3CB_ADA_B_SF_MG: UK3CB_ADA_B_MG {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_B_MG_ASST;
    class UK3CB_ADA_B_SF_MG_ASST: UK3CB_ADA_B_MG_ASST {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_B_MK;
    class UK3CB_ADA_B_SF_MK: UK3CB_ADA_B_MK {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_B_RIF_1;
    class UK3CB_ADA_B_SF_RIF_1: UK3CB_ADA_B_RIF_1 {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_B_RIF_2;
    class UK3CB_ADA_B_SF_RIF_2: UK3CB_ADA_B_RIF_2 {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_B_SL;
    class UK3CB_ADA_B_SF_SL: UK3CB_ADA_B_SL {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_B_SNI;
    class UK3CB_ADA_B_SF_SNI: UK3CB_ADA_B_SNI {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_B_SPOT;
    class UK3CB_ADA_B_SF_SPOT: UK3CB_ADA_B_SPOT {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_B_TL;
    class UK3CB_ADA_B_SF_TL: UK3CB_ADA_B_TL {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_I_AA;
    class UK3CB_ADA_I_SF_AA: UK3CB_ADA_I_AA {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_I_AA_ASST;
    class UK3CB_ADA_I_SF_AA_ASST: UK3CB_ADA_I_AA_ASST {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_I_AR;
    class UK3CB_ADA_I_SF_AR: UK3CB_ADA_I_AR {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_I_AT;
    class UK3CB_ADA_I_SF_AT: UK3CB_ADA_I_AT {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_I_AT_ASST;
    class UK3CB_ADA_I_SF_AT_ASST: UK3CB_ADA_I_AT_ASST {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_I_ENG;
    class UK3CB_ADA_I_SF_ENG: UK3CB_ADA_I_ENG {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_I_GL;
    class UK3CB_ADA_I_SF_GL: UK3CB_ADA_I_GL {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_I_LAT;
    class UK3CB_ADA_I_SF_LAT: UK3CB_ADA_I_LAT {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_I_MD;
    class UK3CB_ADA_I_SF_MD: UK3CB_ADA_I_MD {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_I_MG;
    class UK3CB_ADA_I_SF_MG: UK3CB_ADA_I_MG {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_I_MG_ASST;
    class UK3CB_ADA_I_SF_MG_ASST: UK3CB_ADA_I_MG_ASST {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_I_MK;
    class UK3CB_ADA_I_SF_MK: UK3CB_ADA_I_MK {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_I_RIF_1;
    class UK3CB_ADA_I_SF_RIF_1: UK3CB_ADA_I_RIF_1 {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_I_RIF_2;
    class UK3CB_ADA_I_SF_RIF_2: UK3CB_ADA_I_RIF_2 {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_I_SL;
    class UK3CB_ADA_I_SF_SL: UK3CB_ADA_I_SL {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_I_TL;
    class UK3CB_ADA_I_SF_TL: UK3CB_ADA_I_TL {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_O_AA;
    class UK3CB_ADA_O_SF_AA: UK3CB_ADA_O_AA {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_O_AA_ASST;
    class UK3CB_ADA_O_SF_AA_ASST: UK3CB_ADA_O_AA_ASST {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_O_AR;
    class UK3CB_ADA_O_SF_AR: UK3CB_ADA_O_AR {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_O_AT;
    class UK3CB_ADA_O_SF_AT: UK3CB_ADA_O_AT {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_O_AT_ASST;
    class UK3CB_ADA_O_SF_AT_ASST: UK3CB_ADA_O_AT_ASST {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_O_ENG;
    class UK3CB_ADA_O_SF_ENG: UK3CB_ADA_O_ENG {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_O_GL;
    class UK3CB_ADA_O_SF_GL: UK3CB_ADA_O_GL {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_O_LAT;
    class UK3CB_ADA_O_SF_LAT: UK3CB_ADA_O_LAT {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_O_MD;
    class UK3CB_ADA_O_SF_MD: UK3CB_ADA_O_MD {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_O_MG;
    class UK3CB_ADA_O_SF_MG: UK3CB_ADA_O_MG {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_O_MG_ASST;
    class UK3CB_ADA_O_SF_MG_ASST: UK3CB_ADA_O_MG_ASST {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_O_MK;
    class UK3CB_ADA_O_SF_MK: UK3CB_ADA_O_MK {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_O_RIF_1;
    class UK3CB_ADA_O_SF_RIF_1: UK3CB_ADA_O_RIF_1 {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_O_RIF_2;
    class UK3CB_ADA_O_SF_RIF_2: UK3CB_ADA_O_RIF_2 {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_O_SL;
    class UK3CB_ADA_O_SF_SL: UK3CB_ADA_O_SL {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ADA_O_TL;
    class UK3CB_ADA_O_SF_TL: UK3CB_ADA_O_TL {
        PVAR(packs)[] = { QEGVAR(sportsman,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_AA;
    class UK3CB_ANA_B_CMDO_AA: UK3CB_ANA_B_AA {
        PVAR(packs)[] = { QEGVAR(jaffudi,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_AA_ASST;
    class UK3CB_ANA_B_CMDO_AA_ASST: UK3CB_ANA_B_AA_ASST {
        PVAR(packs)[] = { QEGVAR(jaffudi,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_AR;
    class UK3CB_ANA_B_CMDO_AR: UK3CB_ANA_B_AR {
        PVAR(packs)[] = { QEGVAR(jaffudi,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_AT;
    class UK3CB_ANA_B_CMDO_AT: UK3CB_ANA_B_AT {
        PVAR(packs)[] = { QEGVAR(jaffudi,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_AT_ASST;
    class UK3CB_ANA_B_CMDO_AT_ASST: UK3CB_ANA_B_AT_ASST {
        PVAR(packs)[] = { QEGVAR(jaffudi,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_ENG;
    class UK3CB_ANA_B_CMDO_ENG: UK3CB_ANA_B_ENG {
        PVAR(packs)[] = { QEGVAR(jaffudi,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_GL;
    class UK3CB_ANA_B_CMDO_GL: UK3CB_ANA_B_GL {
        PVAR(packs)[] = { QEGVAR(jaffudi,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_LAT;
    class UK3CB_ANA_B_CMDO_LAT: UK3CB_ANA_B_LAT {
        PVAR(packs)[] = { QEGVAR(jaffudi,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_MD;
    class UK3CB_ANA_B_CMDO_MD: UK3CB_ANA_B_MD {
        PVAR(packs)[] = { QEGVAR(jaffudi,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_MG;
    class UK3CB_ANA_B_CMDO_MG: UK3CB_ANA_B_MG {
        PVAR(packs)[] = { QEGVAR(jaffudi,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_MG_ASST;
    class UK3CB_ANA_B_CMDO_MG_ASST: UK3CB_ANA_B_MG_ASST {
        PVAR(packs)[] = { QEGVAR(jaffudi,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_MK;
    class UK3CB_ANA_B_CMDO_MK: UK3CB_ANA_B_MK {
        PVAR(packs)[] = { QEGVAR(jaffudi,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_RIF_1;
    class UK3CB_ANA_B_CMDO_RIF_1: UK3CB_ANA_B_RIF_1 {
        PVAR(packs)[] = { QEGVAR(jaffudi,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_RIF_2;
    class UK3CB_ANA_B_CMDO_RIF_2: UK3CB_ANA_B_RIF_2 {
        PVAR(packs)[] = { QEGVAR(jaffudi,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_SL;
    class UK3CB_ANA_B_CMDO_SL: UK3CB_ANA_B_SL {
        PVAR(packs)[] = { QEGVAR(jaffudi,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_TL;
    class UK3CB_ANA_B_CMDO_TL: UK3CB_ANA_B_TL {
        PVAR(packs)[] = { QEGVAR(jaffudi,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_SF_AA: UK3CB_ANA_B_AA {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_SF_AA_ASST: UK3CB_ANA_B_AA_ASST {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_SF_AR: UK3CB_ANA_B_AR {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_SF_AT: UK3CB_ANA_B_AT {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_SF_AT_ASST: UK3CB_ANA_B_AT_ASST {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_SF_ENG: UK3CB_ANA_B_ENG {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_SF_GL: UK3CB_ANA_B_GL {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_SF_LAT: UK3CB_ANA_B_LAT {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_SF_MD: UK3CB_ANA_B_MD {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_SF_MG: UK3CB_ANA_B_MG {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_SF_MG_ASST: UK3CB_ANA_B_MG_ASST {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_SF_MK: UK3CB_ANA_B_MK {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_SF_RIF_1: UK3CB_ANA_B_RIF_1 {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_SF_RIF_2: UK3CB_ANA_B_RIF_2 {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_SF_SL: UK3CB_ANA_B_SL {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ANA_B_SF_TL: UK3CB_ANA_B_TL {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ARD_B_Infantry_base;
    class UK3CB_ARD_B_SF_Infantry_base: UK3CB_ARD_B_Infantry_base {
        PVAR(packs)[] = { QEGVAR(sharig,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ARD_I_Infantry_base;
    class UK3CB_ARD_I_SF_Infantry_base: UK3CB_ARD_I_Infantry_base {
        PVAR(packs)[] = { QEGVAR(sharig,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_ARD_O_Infantry_base;
    class UK3CB_ARD_O_SF_Infantry_base: UK3CB_ARD_O_Infantry_base {
        PVAR(packs)[] = { QEGVAR(sharig,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_B_AA;
    class UK3CB_CHD_B_SF_AA: UK3CB_CHD_B_AA {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_B_AA_ASST;
    class UK3CB_CHD_B_SF_AA_ASST: UK3CB_CHD_B_AA_ASST {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_B_AR;
    class UK3CB_CHD_B_SF_AR: UK3CB_CHD_B_AR {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_B_AT;
    class UK3CB_CHD_B_SF_AT: UK3CB_CHD_B_AT {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_B_AT_ASST;
    class UK3CB_CHD_B_SF_AT_ASST: UK3CB_CHD_B_AT_ASST {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_B_ENG;
    class UK3CB_CHD_B_SF_ENG: UK3CB_CHD_B_ENG {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_B_GL;
    class UK3CB_CHD_B_SF_GL: UK3CB_CHD_B_GL {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_B_LAT;
    class UK3CB_CHD_B_SF_LAT: UK3CB_CHD_B_LAT {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_B_LMG;
    class UK3CB_CHD_B_SF_LMG: UK3CB_CHD_B_LMG {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_B_MD;
    class UK3CB_CHD_B_SF_MD: UK3CB_CHD_B_MD {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_B_MG;
    class UK3CB_CHD_B_SF_MG: UK3CB_CHD_B_MG {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_B_MG_ASST;
    class UK3CB_CHD_B_SF_MG_ASST: UK3CB_CHD_B_MG_ASST {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_B_MK;
    class UK3CB_CHD_B_SF_MK: UK3CB_CHD_B_MK {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_B_RIF_1;
    class UK3CB_CHD_B_SF_RIF_1: UK3CB_CHD_B_RIF_1 {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_B_RIF_2;
    class UK3CB_CHD_B_SF_RIF_2: UK3CB_CHD_B_RIF_2 {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_B_RIF_3;
    class UK3CB_CHD_B_SF_RIF_3: UK3CB_CHD_B_RIF_3 {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_B_SL;
    class UK3CB_CHD_B_SF_SL: UK3CB_CHD_B_SL {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_B_TL;
    class UK3CB_CHD_B_SF_TL: UK3CB_CHD_B_TL {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_I_AA;
    class UK3CB_CHD_I_SF_AA: UK3CB_CHD_I_AA {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_I_AA_ASST;
    class UK3CB_CHD_I_SF_AA_ASST: UK3CB_CHD_I_AA_ASST {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_I_AR;
    class UK3CB_CHD_I_SF_AR: UK3CB_CHD_I_AR {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_I_AT;
    class UK3CB_CHD_I_SF_AT: UK3CB_CHD_I_AT {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_I_AT_ASST;
    class UK3CB_CHD_I_SF_AT_ASST: UK3CB_CHD_I_AT_ASST {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_I_ENG;
    class UK3CB_CHD_I_SF_ENG: UK3CB_CHD_I_ENG {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_I_GL;
    class UK3CB_CHD_I_SF_GL: UK3CB_CHD_I_GL {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_I_LAT;
    class UK3CB_CHD_I_SF_LAT: UK3CB_CHD_I_LAT {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_I_LMG;
    class UK3CB_CHD_I_SF_LMG: UK3CB_CHD_I_LMG {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_I_MD;
    class UK3CB_CHD_I_SF_MD: UK3CB_CHD_I_MD {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_I_MG;
    class UK3CB_CHD_I_SF_MG: UK3CB_CHD_I_MG {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_I_MG_ASST;
    class UK3CB_CHD_I_SF_MG_ASST: UK3CB_CHD_I_MG_ASST {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_I_MK;
    class UK3CB_CHD_I_SF_MK: UK3CB_CHD_I_MK {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_I_RIF_1;
    class UK3CB_CHD_I_SF_RIF_1: UK3CB_CHD_I_RIF_1 {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_I_RIF_2;
    class UK3CB_CHD_I_SF_RIF_2: UK3CB_CHD_I_RIF_2 {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_I_RIF_3;
    class UK3CB_CHD_I_SF_RIF_3: UK3CB_CHD_I_RIF_3 {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_I_SL;
    class UK3CB_CHD_I_SF_SL: UK3CB_CHD_I_SL {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_I_TL;
    class UK3CB_CHD_I_SF_TL: UK3CB_CHD_I_TL {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_O_AA;
    class UK3CB_CHD_O_SF_AA: UK3CB_CHD_O_AA {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_O_AA_ASST;
    class UK3CB_CHD_O_SF_AA_ASST: UK3CB_CHD_O_AA_ASST {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_O_AR;
    class UK3CB_CHD_O_SF_AR: UK3CB_CHD_O_AR {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_O_AT;
    class UK3CB_CHD_O_SF_AT: UK3CB_CHD_O_AT {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_O_AT_ASST;
    class UK3CB_CHD_O_SF_AT_ASST: UK3CB_CHD_O_AT_ASST {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_O_ENG;
    class UK3CB_CHD_O_SF_ENG: UK3CB_CHD_O_ENG {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_O_GL;
    class UK3CB_CHD_O_SF_GL: UK3CB_CHD_O_GL {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_O_LAT;
    class UK3CB_CHD_O_SF_LAT: UK3CB_CHD_O_LAT {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_O_LMG;
    class UK3CB_CHD_O_SF_LMG: UK3CB_CHD_O_LMG {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_O_MD;
    class UK3CB_CHD_O_SF_MD: UK3CB_CHD_O_MD {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_O_MG;
    class UK3CB_CHD_O_SF_MG: UK3CB_CHD_O_MG {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_O_MG_ASST;
    class UK3CB_CHD_O_SF_MG_ASST: UK3CB_CHD_O_MG_ASST {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_O_MK;
    class UK3CB_CHD_O_SF_MK: UK3CB_CHD_O_MK {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_O_RIF_1;
    class UK3CB_CHD_O_SF_RIF_1: UK3CB_CHD_O_RIF_1 {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_O_RIF_2;
    class UK3CB_CHD_O_SF_RIF_2: UK3CB_CHD_O_RIF_2 {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_O_RIF_3;
    class UK3CB_CHD_O_SF_RIF_3: UK3CB_CHD_O_RIF_3 {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_O_SL;
    class UK3CB_CHD_O_SF_SL: UK3CB_CHD_O_SL {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_O_TL;
    class UK3CB_CHD_O_SF_TL: UK3CB_CHD_O_TL {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_B_AA;
    class UK3CB_CHD_W_B_SF_AA: UK3CB_CHD_W_B_AA {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_B_AA_ASST;
    class UK3CB_CHD_W_B_SF_AA_ASST: UK3CB_CHD_W_B_AA_ASST {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_B_AR;
    class UK3CB_CHD_W_B_SF_AR: UK3CB_CHD_W_B_AR {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_B_AT;
    class UK3CB_CHD_W_B_SF_AT: UK3CB_CHD_W_B_AT {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_B_AT_ASST;
    class UK3CB_CHD_W_B_SF_AT_ASST: UK3CB_CHD_W_B_AT_ASST {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_B_ENG;
    class UK3CB_CHD_W_B_SF_ENG: UK3CB_CHD_W_B_ENG {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_B_GL;
    class UK3CB_CHD_W_B_SF_GL: UK3CB_CHD_W_B_GL {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_B_LAT;
    class UK3CB_CHD_W_B_SF_LAT: UK3CB_CHD_W_B_LAT {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_B_LMG;
    class UK3CB_CHD_W_B_SF_LMG: UK3CB_CHD_W_B_LMG {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_B_MD;
    class UK3CB_CHD_W_B_SF_MD: UK3CB_CHD_W_B_MD {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_B_MG;
    class UK3CB_CHD_W_B_SF_MG: UK3CB_CHD_W_B_MG {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_B_MG_ASST;
    class UK3CB_CHD_W_B_SF_MG_ASST: UK3CB_CHD_W_B_MG_ASST {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_B_MK;
    class UK3CB_CHD_W_B_SF_MK: UK3CB_CHD_W_B_MK {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_B_RIF_1;
    class UK3CB_CHD_W_B_SF_RIF_1: UK3CB_CHD_W_B_RIF_1 {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_B_RIF_2;
    class UK3CB_CHD_W_B_SF_RIF_2: UK3CB_CHD_W_B_RIF_2 {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_B_RIF_3;
    class UK3CB_CHD_W_B_SF_RIF_3: UK3CB_CHD_W_B_RIF_3 {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_B_SL;
    class UK3CB_CHD_W_B_SF_SL: UK3CB_CHD_W_B_SL {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_B_TL;
    class UK3CB_CHD_W_B_SF_TL: UK3CB_CHD_W_B_TL {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_I_AA;
    class UK3CB_CHD_W_I_SF_AA: UK3CB_CHD_W_I_AA {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_I_AA_ASST;
    class UK3CB_CHD_W_I_SF_AA_ASST: UK3CB_CHD_W_I_AA_ASST {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_I_AR;
    class UK3CB_CHD_W_I_SF_AR: UK3CB_CHD_W_I_AR {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_I_AT;
    class UK3CB_CHD_W_I_SF_AT: UK3CB_CHD_W_I_AT {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_I_AT_ASST;
    class UK3CB_CHD_W_I_SF_AT_ASST: UK3CB_CHD_W_I_AT_ASST {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_I_ENG;
    class UK3CB_CHD_W_I_SF_ENG: UK3CB_CHD_W_I_ENG {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_I_GL;
    class UK3CB_CHD_W_I_SF_GL: UK3CB_CHD_W_I_GL {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_I_LAT;
    class UK3CB_CHD_W_I_SF_LAT: UK3CB_CHD_W_I_LAT {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_I_LMG;
    class UK3CB_CHD_W_I_SF_LMG: UK3CB_CHD_W_I_LMG {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_I_MD;
    class UK3CB_CHD_W_I_SF_MD: UK3CB_CHD_W_I_MD {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_I_MG;
    class UK3CB_CHD_W_I_SF_MG: UK3CB_CHD_W_I_MG {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_I_MG_ASST;
    class UK3CB_CHD_W_I_SF_MG_ASST: UK3CB_CHD_W_I_MG_ASST {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_I_MK;
    class UK3CB_CHD_W_I_SF_MK: UK3CB_CHD_W_I_MK {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_I_RIF_1;
    class UK3CB_CHD_W_I_SF_RIF_1: UK3CB_CHD_W_I_RIF_1 {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_I_RIF_2;
    class UK3CB_CHD_W_I_SF_RIF_2: UK3CB_CHD_W_I_RIF_2 {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_I_RIF_3;
    class UK3CB_CHD_W_I_SF_RIF_3: UK3CB_CHD_W_I_RIF_3 {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_I_SL;
    class UK3CB_CHD_W_I_SF_SL: UK3CB_CHD_W_I_SL {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_I_TL;
    class UK3CB_CHD_W_I_SF_TL: UK3CB_CHD_W_I_TL {
        PVAR(packs)[] = { QEGVAR(sosna,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_O_AA;
    class UK3CB_CHD_W_O_SF_AA: UK3CB_CHD_W_O_AA {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_O_AA_ASST;
    class UK3CB_CHD_W_O_SF_AA_ASST: UK3CB_CHD_W_O_AA_ASST {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_O_AR;
    class UK3CB_CHD_W_O_SF_AR: UK3CB_CHD_W_O_AR {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_O_AT;
    class UK3CB_CHD_W_O_SF_AT: UK3CB_CHD_W_O_AT {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_O_AT_ASST;
    class UK3CB_CHD_W_O_SF_AT_ASST: UK3CB_CHD_W_O_AT_ASST {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_O_ENG;
    class UK3CB_CHD_W_O_SF_ENG: UK3CB_CHD_W_O_ENG {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_O_GL;
    class UK3CB_CHD_W_O_SF_GL: UK3CB_CHD_W_O_GL {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_O_LAT;
    class UK3CB_CHD_W_O_SF_LAT: UK3CB_CHD_W_O_LAT {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_O_LMG;
    class UK3CB_CHD_W_O_SF_LMG: UK3CB_CHD_W_O_LMG {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_O_MD;
    class UK3CB_CHD_W_O_SF_MD: UK3CB_CHD_W_O_MD {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_O_MG;
    class UK3CB_CHD_W_O_SF_MG: UK3CB_CHD_W_O_MG {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_O_MG_ASST;
    class UK3CB_CHD_W_O_SF_MG_ASST: UK3CB_CHD_W_O_MG_ASST {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_O_MK;
    class UK3CB_CHD_W_O_SF_MK: UK3CB_CHD_W_O_MK {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_O_RIF_1;
    class UK3CB_CHD_W_O_SF_RIF_1: UK3CB_CHD_W_O_RIF_1 {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_O_RIF_2;
    class UK3CB_CHD_W_O_SF_RIF_2: UK3CB_CHD_W_O_RIF_2 {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_O_RIF_3;
    class UK3CB_CHD_W_O_SF_RIF_3: UK3CB_CHD_W_O_RIF_3 {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_O_SL;
    class UK3CB_CHD_W_O_SF_SL: UK3CB_CHD_W_O_SL {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CHD_W_O_TL;
    class UK3CB_CHD_W_O_SF_TL: UK3CB_CHD_W_O_TL {
        PVAR(packs)[] = { QEGVAR(gudok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_CSAT_A_O_AA;
    class UK3CB_CSAT_A_O_SF_AA: UK3CB_CSAT_A_O_AA {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_A_O_AA_ASST;
    class UK3CB_CSAT_A_O_SF_AA_ASST: UK3CB_CSAT_A_O_AA_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_A_O_AR;
    class UK3CB_CSAT_A_O_SF_AR: UK3CB_CSAT_A_O_AR {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_A_O_AT;
    class UK3CB_CSAT_A_O_SF_AT: UK3CB_CSAT_A_O_AT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_A_O_AT_ASST;
    class UK3CB_CSAT_A_O_SF_AT_ASST: UK3CB_CSAT_A_O_AT_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_A_O_ENG;
    class UK3CB_CSAT_A_O_SF_ENG: UK3CB_CSAT_A_O_ENG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_A_O_GL;
    class UK3CB_CSAT_A_O_SF_GL: UK3CB_CSAT_A_O_GL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_A_O_HAT;
    class UK3CB_CSAT_A_O_SF_HAT: UK3CB_CSAT_A_O_HAT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_A_O_LAT;
    class UK3CB_CSAT_A_O_SF_LAT: UK3CB_CSAT_A_O_LAT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_A_O_LMG;
    class UK3CB_CSAT_A_O_SF_LMG: UK3CB_CSAT_A_O_LMG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_A_O_MD;
    class UK3CB_CSAT_A_O_SF_MD: UK3CB_CSAT_A_O_MD {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_A_O_MG;
    class UK3CB_CSAT_A_O_SF_MG: UK3CB_CSAT_A_O_MG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_A_O_MG_ASST;
    class UK3CB_CSAT_A_O_SF_MG_ASST: UK3CB_CSAT_A_O_MG_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_A_O_MK;
    class UK3CB_CSAT_A_O_SF_MK: UK3CB_CSAT_A_O_MK {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_A_O_RIF_1;
    class UK3CB_CSAT_A_O_SF_RIF_1: UK3CB_CSAT_A_O_RIF_1 {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_A_O_RIF_2;
    class UK3CB_CSAT_A_O_SF_RIF_2: UK3CB_CSAT_A_O_RIF_2 {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_A_O_SL;
    class UK3CB_CSAT_A_O_SF_SL: UK3CB_CSAT_A_O_SL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_A_O_TL;
    class UK3CB_CSAT_A_O_SF_TL: UK3CB_CSAT_A_O_TL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_B_O_AA;
    class UK3CB_CSAT_B_O_SF_AA: UK3CB_CSAT_B_O_AA {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_B_O_AA_ASST;
    class UK3CB_CSAT_B_O_SF_AA_ASST: UK3CB_CSAT_B_O_AA_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_B_O_AR;
    class UK3CB_CSAT_B_O_SF_AR: UK3CB_CSAT_B_O_AR {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_B_O_AT;
    class UK3CB_CSAT_B_O_SF_AT: UK3CB_CSAT_B_O_AT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_B_O_AT_ASST;
    class UK3CB_CSAT_B_O_SF_AT_ASST: UK3CB_CSAT_B_O_AT_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_B_O_ENG;
    class UK3CB_CSAT_B_O_SF_ENG: UK3CB_CSAT_B_O_ENG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_B_O_GL;
    class UK3CB_CSAT_B_O_SF_GL: UK3CB_CSAT_B_O_GL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_B_O_HAT;
    class UK3CB_CSAT_B_O_SF_HAT: UK3CB_CSAT_B_O_HAT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_B_O_LAT;
    class UK3CB_CSAT_B_O_SF_LAT: UK3CB_CSAT_B_O_LAT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_B_O_LMG;
    class UK3CB_CSAT_B_O_SF_LMG: UK3CB_CSAT_B_O_LMG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_B_O_MD;
    class UK3CB_CSAT_B_O_SF_MD: UK3CB_CSAT_B_O_MD {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_B_O_MG;
    class UK3CB_CSAT_B_O_SF_MG: UK3CB_CSAT_B_O_MG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_B_O_MG_ASST;
    class UK3CB_CSAT_B_O_SF_MG_ASST: UK3CB_CSAT_B_O_MG_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_B_O_MK;
    class UK3CB_CSAT_B_O_SF_MK: UK3CB_CSAT_B_O_MK {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_B_O_RIF_1;
    class UK3CB_CSAT_B_O_SF_RIF_1: UK3CB_CSAT_B_O_RIF_1 {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_B_O_RIF_2;
    class UK3CB_CSAT_B_O_SF_RIF_2: UK3CB_CSAT_B_O_RIF_2 {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_B_O_SL;
    class UK3CB_CSAT_B_O_SF_SL: UK3CB_CSAT_B_O_SL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_B_O_TL;
    class UK3CB_CSAT_B_O_SF_TL: UK3CB_CSAT_B_O_TL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_F_O_AA;
    class UK3CB_CSAT_F_O_SF_AA: UK3CB_CSAT_F_O_AA {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_F_O_AA_ASST;
    class UK3CB_CSAT_F_O_SF_AA_ASST: UK3CB_CSAT_F_O_AA_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_F_O_AR;
    class UK3CB_CSAT_F_O_SF_AR: UK3CB_CSAT_F_O_AR {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_F_O_AT;
    class UK3CB_CSAT_F_O_SF_AT: UK3CB_CSAT_F_O_AT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_F_O_AT_ASST;
    class UK3CB_CSAT_F_O_SF_AT_ASST: UK3CB_CSAT_F_O_AT_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_F_O_ENG;
    class UK3CB_CSAT_F_O_SF_ENG: UK3CB_CSAT_F_O_ENG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_F_O_GL;
    class UK3CB_CSAT_F_O_SF_GL: UK3CB_CSAT_F_O_GL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_F_O_HAT;
    class UK3CB_CSAT_F_O_SF_HAT: UK3CB_CSAT_F_O_HAT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_F_O_LAT;
    class UK3CB_CSAT_F_O_SF_LAT: UK3CB_CSAT_F_O_LAT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_F_O_LMG;
    class UK3CB_CSAT_F_O_SF_LMG: UK3CB_CSAT_F_O_LMG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_F_O_MD;
    class UK3CB_CSAT_F_O_SF_MD: UK3CB_CSAT_F_O_MD {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_F_O_MG;
    class UK3CB_CSAT_F_O_SF_MG: UK3CB_CSAT_F_O_MG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_F_O_MG_ASST;
    class UK3CB_CSAT_F_O_SF_MG_ASST: UK3CB_CSAT_F_O_MG_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_F_O_MK;
    class UK3CB_CSAT_F_O_SF_MK: UK3CB_CSAT_F_O_MK {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_F_O_RIF_1;
    class UK3CB_CSAT_F_O_SF_RIF_1: UK3CB_CSAT_F_O_RIF_1 {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_F_O_RIF_2;
    class UK3CB_CSAT_F_O_SF_RIF_2: UK3CB_CSAT_F_O_RIF_2 {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_F_O_SL;
    class UK3CB_CSAT_F_O_SF_SL: UK3CB_CSAT_F_O_SL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_F_O_TL;
    class UK3CB_CSAT_F_O_SF_TL: UK3CB_CSAT_F_O_TL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_G_O_AA;
    class UK3CB_CSAT_G_O_SF_AA: UK3CB_CSAT_G_O_AA {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_G_O_AA_ASST;
    class UK3CB_CSAT_G_O_SF_AA_ASST: UK3CB_CSAT_G_O_AA_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_G_O_AR;
    class UK3CB_CSAT_G_O_SF_AR: UK3CB_CSAT_G_O_AR {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_G_O_AT;
    class UK3CB_CSAT_G_O_SF_AT: UK3CB_CSAT_G_O_AT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_G_O_AT_ASST;
    class UK3CB_CSAT_G_O_SF_AT_ASST: UK3CB_CSAT_G_O_AT_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_G_O_ENG;
    class UK3CB_CSAT_G_O_SF_ENG: UK3CB_CSAT_G_O_ENG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_G_O_GL;
    class UK3CB_CSAT_G_O_SF_GL: UK3CB_CSAT_G_O_GL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_G_O_HAT;
    class UK3CB_CSAT_G_O_SF_HAT: UK3CB_CSAT_G_O_HAT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_G_O_LAT;
    class UK3CB_CSAT_G_O_SF_LAT: UK3CB_CSAT_G_O_LAT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_G_O_LMG;
    class UK3CB_CSAT_G_O_SF_LMG: UK3CB_CSAT_G_O_LMG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_G_O_MD;
    class UK3CB_CSAT_G_O_SF_MD: UK3CB_CSAT_G_O_MD {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_G_O_MG;
    class UK3CB_CSAT_G_O_SF_MG: UK3CB_CSAT_G_O_MG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_G_O_MG_ASST;
    class UK3CB_CSAT_G_O_SF_MG_ASST: UK3CB_CSAT_G_O_MG_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_G_O_MK;
    class UK3CB_CSAT_G_O_SF_MK: UK3CB_CSAT_G_O_MK {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_G_O_RIF_1;
    class UK3CB_CSAT_G_O_SF_RIF_1: UK3CB_CSAT_G_O_RIF_1 {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_G_O_RIF_2;
    class UK3CB_CSAT_G_O_SF_RIF_2: UK3CB_CSAT_G_O_RIF_2 {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_G_O_SL;
    class UK3CB_CSAT_G_O_SF_SL: UK3CB_CSAT_G_O_SL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_G_O_TL;
    class UK3CB_CSAT_G_O_SF_TL: UK3CB_CSAT_G_O_TL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_M_O_AA;
    class UK3CB_CSAT_M_O_SF_AA: UK3CB_CSAT_M_O_AA {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_M_O_AA_ASST;
    class UK3CB_CSAT_M_O_SF_AA_ASST: UK3CB_CSAT_M_O_AA_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_M_O_AR;
    class UK3CB_CSAT_M_O_SF_AR: UK3CB_CSAT_M_O_AR {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_M_O_AT;
    class UK3CB_CSAT_M_O_SF_AT: UK3CB_CSAT_M_O_AT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_M_O_AT_ASST;
    class UK3CB_CSAT_M_O_SF_AT_ASST: UK3CB_CSAT_M_O_AT_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_M_O_ENG;
    class UK3CB_CSAT_M_O_SF_ENG: UK3CB_CSAT_M_O_ENG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_M_O_GL;
    class UK3CB_CSAT_M_O_SF_GL: UK3CB_CSAT_M_O_GL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_M_O_HAT;
    class UK3CB_CSAT_M_O_SF_HAT: UK3CB_CSAT_M_O_HAT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_M_O_LAT;
    class UK3CB_CSAT_M_O_SF_LAT: UK3CB_CSAT_M_O_LAT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_M_O_LMG;
    class UK3CB_CSAT_M_O_SF_LMG: UK3CB_CSAT_M_O_LMG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_M_O_MD;
    class UK3CB_CSAT_M_O_SF_MD: UK3CB_CSAT_M_O_MD {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_M_O_MG;
    class UK3CB_CSAT_M_O_SF_MG: UK3CB_CSAT_M_O_MG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_M_O_MG_ASST;
    class UK3CB_CSAT_M_O_SF_MG_ASST: UK3CB_CSAT_M_O_MG_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_M_O_MK;
    class UK3CB_CSAT_M_O_SF_MK: UK3CB_CSAT_M_O_MK {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_M_O_RIF_1;
    class UK3CB_CSAT_M_O_SF_RIF_1: UK3CB_CSAT_M_O_RIF_1 {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_M_O_RIF_2;
    class UK3CB_CSAT_M_O_SF_RIF_2: UK3CB_CSAT_M_O_RIF_2 {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_M_O_SL;
    class UK3CB_CSAT_M_O_SF_SL: UK3CB_CSAT_M_O_SL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_M_O_TL;
    class UK3CB_CSAT_M_O_SF_TL: UK3CB_CSAT_M_O_TL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_N_O_AA;
    class UK3CB_CSAT_N_O_SF_AA: UK3CB_CSAT_N_O_AA {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_N_O_AA_ASST;
    class UK3CB_CSAT_N_O_SF_AA_ASST: UK3CB_CSAT_N_O_AA_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_N_O_AR;
    class UK3CB_CSAT_N_O_SF_AR: UK3CB_CSAT_N_O_AR {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_N_O_AT;
    class UK3CB_CSAT_N_O_SF_AT: UK3CB_CSAT_N_O_AT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_N_O_AT_ASST;
    class UK3CB_CSAT_N_O_SF_AT_ASST: UK3CB_CSAT_N_O_AT_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_N_O_ENG;
    class UK3CB_CSAT_N_O_SF_ENG: UK3CB_CSAT_N_O_ENG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_N_O_GL;
    class UK3CB_CSAT_N_O_SF_GL: UK3CB_CSAT_N_O_GL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_N_O_HAT;
    class UK3CB_CSAT_N_O_SF_HAT: UK3CB_CSAT_N_O_HAT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_N_O_LAT;
    class UK3CB_CSAT_N_O_SF_LAT: UK3CB_CSAT_N_O_LAT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_N_O_LMG;
    class UK3CB_CSAT_N_O_SF_LMG: UK3CB_CSAT_N_O_LMG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_N_O_MD;
    class UK3CB_CSAT_N_O_SF_MD: UK3CB_CSAT_N_O_MD {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_N_O_MG;
    class UK3CB_CSAT_N_O_SF_MG: UK3CB_CSAT_N_O_MG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_N_O_MG_ASST;
    class UK3CB_CSAT_N_O_SF_MG_ASST: UK3CB_CSAT_N_O_MG_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_N_O_MK;
    class UK3CB_CSAT_N_O_SF_MK: UK3CB_CSAT_N_O_MK {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_N_O_RIF_1;
    class UK3CB_CSAT_N_O_SF_RIF_1: UK3CB_CSAT_N_O_RIF_1 {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_N_O_RIF_2;
    class UK3CB_CSAT_N_O_SF_RIF_2: UK3CB_CSAT_N_O_RIF_2 {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_N_O_SL;
    class UK3CB_CSAT_N_O_SF_SL: UK3CB_CSAT_N_O_SL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_N_O_TL;
    class UK3CB_CSAT_N_O_SF_TL: UK3CB_CSAT_N_O_TL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_S_O_AA;
    class UK3CB_CSAT_S_O_SF_AA: UK3CB_CSAT_S_O_AA {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_S_O_AA_ASST;
    class UK3CB_CSAT_S_O_SF_AA_ASST: UK3CB_CSAT_S_O_AA_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_S_O_AR;
    class UK3CB_CSAT_S_O_SF_AR: UK3CB_CSAT_S_O_AR {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_S_O_AT;
    class UK3CB_CSAT_S_O_SF_AT: UK3CB_CSAT_S_O_AT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_S_O_AT_ASST;
    class UK3CB_CSAT_S_O_SF_AT_ASST: UK3CB_CSAT_S_O_AT_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_S_O_ENG;
    class UK3CB_CSAT_S_O_SF_ENG: UK3CB_CSAT_S_O_ENG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_S_O_GL;
    class UK3CB_CSAT_S_O_SF_GL: UK3CB_CSAT_S_O_GL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_S_O_HAT;
    class UK3CB_CSAT_S_O_SF_HAT: UK3CB_CSAT_S_O_HAT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_S_O_LAT;
    class UK3CB_CSAT_S_O_SF_LAT: UK3CB_CSAT_S_O_LAT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_S_O_LMG;
    class UK3CB_CSAT_S_O_SF_LMG: UK3CB_CSAT_S_O_LMG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_S_O_MD;
    class UK3CB_CSAT_S_O_SF_MD: UK3CB_CSAT_S_O_MD {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_S_O_MG;
    class UK3CB_CSAT_S_O_SF_MG: UK3CB_CSAT_S_O_MG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_S_O_MG_ASST;
    class UK3CB_CSAT_S_O_SF_MG_ASST: UK3CB_CSAT_S_O_MG_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_S_O_MK;
    class UK3CB_CSAT_S_O_SF_MK: UK3CB_CSAT_S_O_MK {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_S_O_RIF_1;
    class UK3CB_CSAT_S_O_SF_RIF_1: UK3CB_CSAT_S_O_RIF_1 {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_S_O_RIF_2;
    class UK3CB_CSAT_S_O_SF_RIF_2: UK3CB_CSAT_S_O_RIF_2 {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_S_O_SL;
    class UK3CB_CSAT_S_O_SF_SL: UK3CB_CSAT_S_O_SL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_S_O_TL;
    class UK3CB_CSAT_S_O_SF_TL: UK3CB_CSAT_S_O_TL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_U_O_AA;
    class UK3CB_CSAT_U_O_SF_AA: UK3CB_CSAT_U_O_AA {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_U_O_AA_ASST;
    class UK3CB_CSAT_U_O_SF_AA_ASST: UK3CB_CSAT_U_O_AA_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_U_O_AR;
    class UK3CB_CSAT_U_O_SF_AR: UK3CB_CSAT_U_O_AR {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_U_O_AT;
    class UK3CB_CSAT_U_O_SF_AT: UK3CB_CSAT_U_O_AT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_U_O_AT_ASST;
    class UK3CB_CSAT_U_O_SF_AT_ASST: UK3CB_CSAT_U_O_AT_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_U_O_ENG;
    class UK3CB_CSAT_U_O_SF_ENG: UK3CB_CSAT_U_O_ENG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_U_O_GL;
    class UK3CB_CSAT_U_O_SF_GL: UK3CB_CSAT_U_O_GL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_U_O_HAT;
    class UK3CB_CSAT_U_O_SF_HAT: UK3CB_CSAT_U_O_HAT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_U_O_LAT;
    class UK3CB_CSAT_U_O_SF_LAT: UK3CB_CSAT_U_O_LAT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_U_O_LMG;
    class UK3CB_CSAT_U_O_SF_LMG: UK3CB_CSAT_U_O_LMG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_U_O_MD;
    class UK3CB_CSAT_U_O_SF_MD: UK3CB_CSAT_U_O_MD {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_U_O_MG;
    class UK3CB_CSAT_U_O_SF_MG: UK3CB_CSAT_U_O_MG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_U_O_MG_ASST;
    class UK3CB_CSAT_U_O_SF_MG_ASST: UK3CB_CSAT_U_O_MG_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_U_O_MK;
    class UK3CB_CSAT_U_O_SF_MK: UK3CB_CSAT_U_O_MK {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_U_O_RIF_1;
    class UK3CB_CSAT_U_O_SF_RIF_1: UK3CB_CSAT_U_O_RIF_1 {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_U_O_RIF_2;
    class UK3CB_CSAT_U_O_SF_RIF_2: UK3CB_CSAT_U_O_RIF_2 {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_U_O_SL;
    class UK3CB_CSAT_U_O_SF_SL: UK3CB_CSAT_U_O_SL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_U_O_TL;
    class UK3CB_CSAT_U_O_SF_TL: UK3CB_CSAT_U_O_TL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_W_O_AA;
    class UK3CB_CSAT_W_O_SF_AA: UK3CB_CSAT_W_O_AA {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_W_O_AA_ASST;
    class UK3CB_CSAT_W_O_SF_AA_ASST: UK3CB_CSAT_W_O_AA_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_W_O_AR;
    class UK3CB_CSAT_W_O_SF_AR: UK3CB_CSAT_W_O_AR {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_W_O_AT;
    class UK3CB_CSAT_W_O_SF_AT: UK3CB_CSAT_W_O_AT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_W_O_AT_ASST;
    class UK3CB_CSAT_W_O_SF_AT_ASST: UK3CB_CSAT_W_O_AT_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_W_O_ENG;
    class UK3CB_CSAT_W_O_SF_ENG: UK3CB_CSAT_W_O_ENG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_W_O_GL;
    class UK3CB_CSAT_W_O_SF_GL: UK3CB_CSAT_W_O_GL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_W_O_HAT;
    class UK3CB_CSAT_W_O_SF_HAT: UK3CB_CSAT_W_O_HAT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_W_O_LAT;
    class UK3CB_CSAT_W_O_SF_LAT: UK3CB_CSAT_W_O_LAT {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_W_O_LMG;
    class UK3CB_CSAT_W_O_SF_LMG: UK3CB_CSAT_W_O_LMG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_W_O_MD;
    class UK3CB_CSAT_W_O_SF_MD: UK3CB_CSAT_W_O_MD {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_W_O_MG;
    class UK3CB_CSAT_W_O_SF_MG: UK3CB_CSAT_W_O_MG {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_W_O_MG_ASST;
    class UK3CB_CSAT_W_O_SF_MG_ASST: UK3CB_CSAT_W_O_MG_ASST {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_W_O_MK;
    class UK3CB_CSAT_W_O_SF_MK: UK3CB_CSAT_W_O_MK {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_W_O_RIF_1;
    class UK3CB_CSAT_W_O_SF_RIF_1: UK3CB_CSAT_W_O_RIF_1 {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_W_O_RIF_2;
    class UK3CB_CSAT_W_O_SF_RIF_2: UK3CB_CSAT_W_O_RIF_2 {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_W_O_SL;
    class UK3CB_CSAT_W_O_SF_SL: UK3CB_CSAT_W_O_SL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_CSAT_W_O_TL;
    class UK3CB_CSAT_W_O_SF_TL: UK3CB_CSAT_W_O_TL {
        PVAR(packs)[] = { QEGVAR(alborz,cigpack), QEGVAR(parliament,cigpack) };
    };
    class UK3CB_GAF_B_Infantry_base;
    class UK3CB_GAF_B_SF_Infantry_base: UK3CB_GAF_B_Infantry_base {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_GAF_I_Infantry_base;
    class UK3CB_GAF_I_SF_Infantry_base: UK3CB_GAF_I_Infantry_base {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_GAF_O_Infantry_base;
    class UK3CB_GAF_O_SF_Infantry_base: UK3CB_GAF_O_Infantry_base {
        PVAR(packs)[] = { QEGVAR(zamok,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_KDF_B_Infantry_base;
    class UK3CB_KDF_B_SF_Infantry_base: UK3CB_KDF_B_Infantry_base {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_KDF_I_Infantry_base;
    class UK3CB_KDF_I_SF_Infantry_base: UK3CB_KDF_I_Infantry_base {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_KDF_O_Infantry_base;
    class UK3CB_KDF_O_SF_Infantry_base: UK3CB_KDF_O_Infantry_base {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_KRG_B_Infantry_base;
    class UK3CB_KRG_B_SF_Infantry_base: UK3CB_KRG_B_Infantry_base {
        PVAR(packs)[] = { QEGVAR(jaffudi,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_KRG_I_Infantry_base;
    class UK3CB_KRG_I_SF_Infantry_base: UK3CB_KRG_I_Infantry_base {
        PVAR(packs)[] = { QEGVAR(jaffudi,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_KRG_O_Infantry_base;
    class UK3CB_KRG_O_SF_Infantry_base: UK3CB_KRG_O_Infantry_base {
        PVAR(packs)[] = { QEGVAR(jaffudi,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_B_AA;
    class UK3CB_LDF_B_SF_AA: UK3CB_LDF_B_AA {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_B_AA_ASST;
    class UK3CB_LDF_B_SF_AA_ASST: UK3CB_LDF_B_AA_ASST {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_B_AR;
    class UK3CB_LDF_B_SF_AR: UK3CB_LDF_B_AR {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_B_AT;
    class UK3CB_LDF_B_SF_AT: UK3CB_LDF_B_AT {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_B_AT_ASST;
    class UK3CB_LDF_B_SF_AT_ASST: UK3CB_LDF_B_AT_ASST {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_B_ENG;
    class UK3CB_LDF_B_SF_ENG: UK3CB_LDF_B_ENG {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_B_GL;
    class UK3CB_LDF_B_SF_GL: UK3CB_LDF_B_GL {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_B_LAT;
    class UK3CB_LDF_B_SF_LAT: UK3CB_LDF_B_LAT {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_B_MD;
    class UK3CB_LDF_B_SF_MD: UK3CB_LDF_B_MD {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_B_MG;
    class UK3CB_LDF_B_SF_MG: UK3CB_LDF_B_MG {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_B_MG_ASST;
    class UK3CB_LDF_B_SF_MG_ASST: UK3CB_LDF_B_MG_ASST {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_B_MK;
    class UK3CB_LDF_B_SF_MK: UK3CB_LDF_B_MK {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_B_RIF_1;
    class UK3CB_LDF_B_SF_RIF_1: UK3CB_LDF_B_RIF_1 {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_B_RIF_2;
    class UK3CB_LDF_B_SF_RIF_2: UK3CB_LDF_B_RIF_2 {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_B_SL;
    class UK3CB_LDF_B_SF_SL: UK3CB_LDF_B_SL {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_B_TL;
    class UK3CB_LDF_B_SF_TL: UK3CB_LDF_B_TL {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_I_AA;
    class UK3CB_LDF_I_SF_AA: UK3CB_LDF_I_AA {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_I_AA_ASST;
    class UK3CB_LDF_I_SF_AA_ASST: UK3CB_LDF_I_AA_ASST {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_I_AR;
    class UK3CB_LDF_I_SF_AR: UK3CB_LDF_I_AR {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_I_AT;
    class UK3CB_LDF_I_SF_AT: UK3CB_LDF_I_AT {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_I_AT_ASST;
    class UK3CB_LDF_I_SF_AT_ASST: UK3CB_LDF_I_AT_ASST {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_I_ENG;
    class UK3CB_LDF_I_SF_ENG: UK3CB_LDF_I_ENG {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_I_GL;
    class UK3CB_LDF_I_SF_GL: UK3CB_LDF_I_GL {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_I_LAT;
    class UK3CB_LDF_I_SF_LAT: UK3CB_LDF_I_LAT {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_I_MD;
    class UK3CB_LDF_I_SF_MD: UK3CB_LDF_I_MD {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_I_MG;
    class UK3CB_LDF_I_SF_MG: UK3CB_LDF_I_MG {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_I_MG_ASST;
    class UK3CB_LDF_I_SF_MG_ASST: UK3CB_LDF_I_MG_ASST {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_I_MK;
    class UK3CB_LDF_I_SF_MK: UK3CB_LDF_I_MK {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_I_RIF_1;
    class UK3CB_LDF_I_SF_RIF_1: UK3CB_LDF_I_RIF_1 {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_I_RIF_2;
    class UK3CB_LDF_I_SF_RIF_2: UK3CB_LDF_I_RIF_2 {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_I_SL;
    class UK3CB_LDF_I_SF_SL: UK3CB_LDF_I_SL {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_I_TL;
    class UK3CB_LDF_I_SF_TL: UK3CB_LDF_I_TL {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_O_AA;
    class UK3CB_LDF_O_SF_AA: UK3CB_LDF_O_AA {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_O_AA_ASST;
    class UK3CB_LDF_O_SF_AA_ASST: UK3CB_LDF_O_AA_ASST {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_O_AR;
    class UK3CB_LDF_O_SF_AR: UK3CB_LDF_O_AR {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_O_AT;
    class UK3CB_LDF_O_SF_AT: UK3CB_LDF_O_AT {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_O_AT_ASST;
    class UK3CB_LDF_O_SF_AT_ASST: UK3CB_LDF_O_AT_ASST {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_O_ENG;
    class UK3CB_LDF_O_SF_ENG: UK3CB_LDF_O_ENG {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_O_GL;
    class UK3CB_LDF_O_SF_GL: UK3CB_LDF_O_GL {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_O_LAT;
    class UK3CB_LDF_O_SF_LAT: UK3CB_LDF_O_LAT {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_O_MD;
    class UK3CB_LDF_O_SF_MD: UK3CB_LDF_O_MD {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_O_MG;
    class UK3CB_LDF_O_SF_MG: UK3CB_LDF_O_MG {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_O_MG_ASST;
    class UK3CB_LDF_O_SF_MG_ASST: UK3CB_LDF_O_MG_ASST {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_O_MK;
    class UK3CB_LDF_O_SF_MK: UK3CB_LDF_O_MK {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_O_RIF_1;
    class UK3CB_LDF_O_SF_RIF_1: UK3CB_LDF_O_RIF_1 {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_O_RIF_2;
    class UK3CB_LDF_O_SF_RIF_2: UK3CB_LDF_O_RIF_2 {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_O_SL;
    class UK3CB_LDF_O_SF_SL: UK3CB_LDF_O_SL {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LDF_O_TL;
    class UK3CB_LDF_O_SF_TL: UK3CB_LDF_O_TL {
        PVAR(packs)[] = { QEGVAR(lipa_dzwonek,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_B_AA;
    class UK3CB_LNM_B_SF_AA: UK3CB_LNM_B_AA {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_B_AA_ASST;
    class UK3CB_LNM_B_SF_AA_ASST: UK3CB_LNM_B_AA_ASST {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_B_AR;
    class UK3CB_LNM_B_SF_AR: UK3CB_LNM_B_AR {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_B_AT;
    class UK3CB_LNM_B_SF_AT: UK3CB_LNM_B_AT {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_B_AT_ASST;
    class UK3CB_LNM_B_SF_AT_ASST: UK3CB_LNM_B_AT_ASST {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_B_ENG;
    class UK3CB_LNM_B_SF_ENG: UK3CB_LNM_B_ENG {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_B_GL;
    class UK3CB_LNM_B_SF_GL: UK3CB_LNM_B_GL {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_B_LAT;
    class UK3CB_LNM_B_SF_LAT: UK3CB_LNM_B_LAT {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_B_LMG;
    class UK3CB_LNM_B_SF_LMG: UK3CB_LNM_B_LMG {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_B_MD;
    class UK3CB_LNM_B_SF_MD: UK3CB_LNM_B_MD {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_B_MG;
    class UK3CB_LNM_B_SF_MG: UK3CB_LNM_B_MG {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_B_MG_ASST;
    class UK3CB_LNM_B_SF_MG_ASST: UK3CB_LNM_B_MG_ASST {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_B_MK;
    class UK3CB_LNM_B_SF_MK: UK3CB_LNM_B_MK {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_B_RIF_1;
    class UK3CB_LNM_B_SF_RIF_1: UK3CB_LNM_B_RIF_1 {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_B_RIF_2;
    class UK3CB_LNM_B_SF_RIF_2: UK3CB_LNM_B_RIF_2 {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_B_SL;
    class UK3CB_LNM_B_SF_SL: UK3CB_LNM_B_SL {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_B_TL;
    class UK3CB_LNM_B_SF_TL: UK3CB_LNM_B_TL {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_I_AA;
    class UK3CB_LNM_I_SF_AA: UK3CB_LNM_I_AA {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_I_AA_ASST;
    class UK3CB_LNM_I_SF_AA_ASST: UK3CB_LNM_I_AA_ASST {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_I_AR;
    class UK3CB_LNM_I_SF_AR: UK3CB_LNM_I_AR {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_I_AT;
    class UK3CB_LNM_I_SF_AT: UK3CB_LNM_I_AT {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_I_AT_ASST;
    class UK3CB_LNM_I_SF_AT_ASST: UK3CB_LNM_I_AT_ASST {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_I_ENG;
    class UK3CB_LNM_I_SF_ENG: UK3CB_LNM_I_ENG {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_I_GL;
    class UK3CB_LNM_I_SF_GL: UK3CB_LNM_I_GL {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_I_LAT;
    class UK3CB_LNM_I_SF_LAT: UK3CB_LNM_I_LAT {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_I_LMG;
    class UK3CB_LNM_I_SF_LMG: UK3CB_LNM_I_LMG {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_I_MD;
    class UK3CB_LNM_I_SF_MD: UK3CB_LNM_I_MD {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_I_MG;
    class UK3CB_LNM_I_SF_MG: UK3CB_LNM_I_MG {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_I_MG_ASST;
    class UK3CB_LNM_I_SF_MG_ASST: UK3CB_LNM_I_MG_ASST {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_I_MK;
    class UK3CB_LNM_I_SF_MK: UK3CB_LNM_I_MK {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_I_RIF_1;
    class UK3CB_LNM_I_SF_RIF_1: UK3CB_LNM_I_RIF_1 {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_I_RIF_2;
    class UK3CB_LNM_I_SF_RIF_2: UK3CB_LNM_I_RIF_2 {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_I_SL;
    class UK3CB_LNM_I_SF_SL: UK3CB_LNM_I_SL {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_I_TL;
    class UK3CB_LNM_I_SF_TL: UK3CB_LNM_I_TL {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_O_AA;
    class UK3CB_LNM_O_SF_AA: UK3CB_LNM_O_AA {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_O_AA_ASST;
    class UK3CB_LNM_O_SF_AA_ASST: UK3CB_LNM_O_AA_ASST {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_O_AR;
    class UK3CB_LNM_O_SF_AR: UK3CB_LNM_O_AR {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_O_AT;
    class UK3CB_LNM_O_SF_AT: UK3CB_LNM_O_AT {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_O_AT_ASST;
    class UK3CB_LNM_O_SF_AT_ASST: UK3CB_LNM_O_AT_ASST {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_O_ENG;
    class UK3CB_LNM_O_SF_ENG: UK3CB_LNM_O_ENG {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_O_GL;
    class UK3CB_LNM_O_SF_GL: UK3CB_LNM_O_GL {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_O_LAT;
    class UK3CB_LNM_O_SF_LAT: UK3CB_LNM_O_LAT {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_O_LMG;
    class UK3CB_LNM_O_SF_LMG: UK3CB_LNM_O_LMG {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_O_MD;
    class UK3CB_LNM_O_SF_MD: UK3CB_LNM_O_MD {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_O_MG;
    class UK3CB_LNM_O_SF_MG: UK3CB_LNM_O_MG {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_O_MG_ASST;
    class UK3CB_LNM_O_SF_MG_ASST: UK3CB_LNM_O_MG_ASST {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_O_MK;
    class UK3CB_LNM_O_SF_MK: UK3CB_LNM_O_MK {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_O_RIF_1;
    class UK3CB_LNM_O_SF_RIF_1: UK3CB_LNM_O_RIF_1 {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_O_RIF_2;
    class UK3CB_LNM_O_SF_RIF_2: UK3CB_LNM_O_RIF_2 {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_O_SL;
    class UK3CB_LNM_O_SF_SL: UK3CB_LNM_O_SL {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LNM_O_TL;
    class UK3CB_LNM_O_SF_TL: UK3CB_LNM_O_TL {
        PVAR(packs)[] = { QEGVAR(lipa,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_B_AA;
    class UK3CB_LSM_B_SF_AA: UK3CB_LSM_B_AA {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_B_AA_ASST;
    class UK3CB_LSM_B_SF_AA_ASST: UK3CB_LSM_B_AA_ASST {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_B_AR;
    class UK3CB_LSM_B_SF_AR: UK3CB_LSM_B_AR {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_B_AT;
    class UK3CB_LSM_B_SF_AT: UK3CB_LSM_B_AT {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_B_AT_ASST;
    class UK3CB_LSM_B_SF_AT_ASST: UK3CB_LSM_B_AT_ASST {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_B_ENG;
    class UK3CB_LSM_B_SF_ENG: UK3CB_LSM_B_ENG {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_B_GL;
    class UK3CB_LSM_B_SF_GL: UK3CB_LSM_B_GL {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_B_LAT;
    class UK3CB_LSM_B_SF_LAT: UK3CB_LSM_B_LAT {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_B_LMG;
    class UK3CB_LSM_B_SF_LMG: UK3CB_LSM_B_LMG {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_B_MD;
    class UK3CB_LSM_B_SF_MD: UK3CB_LSM_B_MD {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_B_MG;
    class UK3CB_LSM_B_SF_MG: UK3CB_LSM_B_MG {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_B_MG_ASST;
    class UK3CB_LSM_B_SF_MG_ASST: UK3CB_LSM_B_MG_ASST {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_B_MK;
    class UK3CB_LSM_B_SF_MK: UK3CB_LSM_B_MK {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_B_RIF_1;
    class UK3CB_LSM_B_SF_RIF_1: UK3CB_LSM_B_RIF_1 {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_B_RIF_2;
    class UK3CB_LSM_B_SF_RIF_2: UK3CB_LSM_B_RIF_2 {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_B_RIF_3;
    class UK3CB_LSM_B_SF_RIF_3: UK3CB_LSM_B_RIF_3 {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_B_RIF_4;
    class UK3CB_LSM_B_SF_RIF_4: UK3CB_LSM_B_RIF_4 {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_B_RIF_5;
    class UK3CB_LSM_B_SF_RIF_5: UK3CB_LSM_B_RIF_5 {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_B_SL;
    class UK3CB_LSM_B_SF_SL: UK3CB_LSM_B_SL {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_B_TL;
    class UK3CB_LSM_B_SF_TL: UK3CB_LSM_B_TL {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_I_AA;
    class UK3CB_LSM_I_SF_AA: UK3CB_LSM_I_AA {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_I_AA_ASST;
    class UK3CB_LSM_I_SF_AA_ASST: UK3CB_LSM_I_AA_ASST {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_I_AR;
    class UK3CB_LSM_I_SF_AR: UK3CB_LSM_I_AR {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_I_AT;
    class UK3CB_LSM_I_SF_AT: UK3CB_LSM_I_AT {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_I_AT_ASST;
    class UK3CB_LSM_I_SF_AT_ASST: UK3CB_LSM_I_AT_ASST {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_I_ENG;
    class UK3CB_LSM_I_SF_ENG: UK3CB_LSM_I_ENG {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_I_GL;
    class UK3CB_LSM_I_SF_GL: UK3CB_LSM_I_GL {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_I_LAT;
    class UK3CB_LSM_I_SF_LAT: UK3CB_LSM_I_LAT {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_I_LMG;
    class UK3CB_LSM_I_SF_LMG: UK3CB_LSM_I_LMG {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_I_MD;
    class UK3CB_LSM_I_SF_MD: UK3CB_LSM_I_MD {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_I_MG;
    class UK3CB_LSM_I_SF_MG: UK3CB_LSM_I_MG {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_I_MG_ASST;
    class UK3CB_LSM_I_SF_MG_ASST: UK3CB_LSM_I_MG_ASST {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_I_MK;
    class UK3CB_LSM_I_SF_MK: UK3CB_LSM_I_MK {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_I_RIF_1;
    class UK3CB_LSM_I_SF_RIF_1: UK3CB_LSM_I_RIF_1 {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_I_RIF_2;
    class UK3CB_LSM_I_SF_RIF_2: UK3CB_LSM_I_RIF_2 {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_I_RIF_3;
    class UK3CB_LSM_I_SF_RIF_3: UK3CB_LSM_I_RIF_3 {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_I_RIF_4;
    class UK3CB_LSM_I_SF_RIF_4: UK3CB_LSM_I_RIF_4 {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_I_RIF_5;
    class UK3CB_LSM_I_SF_RIF_5: UK3CB_LSM_I_RIF_5 {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_I_SL;
    class UK3CB_LSM_I_SF_SL: UK3CB_LSM_I_SL {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_I_TL;
    class UK3CB_LSM_I_SF_TL: UK3CB_LSM_I_TL {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_O_AA;
    class UK3CB_LSM_O_SF_AA: UK3CB_LSM_O_AA {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_O_AA_ASST;
    class UK3CB_LSM_O_SF_AA_ASST: UK3CB_LSM_O_AA_ASST {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_O_AR;
    class UK3CB_LSM_O_SF_AR: UK3CB_LSM_O_AR {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_O_AT;
    class UK3CB_LSM_O_SF_AT: UK3CB_LSM_O_AT {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_O_AT_ASST;
    class UK3CB_LSM_O_SF_AT_ASST: UK3CB_LSM_O_AT_ASST {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_O_ENG;
    class UK3CB_LSM_O_SF_ENG: UK3CB_LSM_O_ENG {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_O_GL;
    class UK3CB_LSM_O_SF_GL: UK3CB_LSM_O_GL {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_O_LAT;
    class UK3CB_LSM_O_SF_LAT: UK3CB_LSM_O_LAT {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_O_LMG;
    class UK3CB_LSM_O_SF_LMG: UK3CB_LSM_O_LMG {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_O_MD;
    class UK3CB_LSM_O_SF_MD: UK3CB_LSM_O_MD {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_O_MG;
    class UK3CB_LSM_O_SF_MG: UK3CB_LSM_O_MG {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_O_MG_ASST;
    class UK3CB_LSM_O_SF_MG_ASST: UK3CB_LSM_O_MG_ASST {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_O_MK;
    class UK3CB_LSM_O_SF_MK: UK3CB_LSM_O_MK {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_O_RIF_1;
    class UK3CB_LSM_O_SF_RIF_1: UK3CB_LSM_O_RIF_1 {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_O_RIF_2;
    class UK3CB_LSM_O_SF_RIF_2: UK3CB_LSM_O_RIF_2 {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_O_RIF_3;
    class UK3CB_LSM_O_SF_RIF_3: UK3CB_LSM_O_RIF_3 {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_O_RIF_4;
    class UK3CB_LSM_O_SF_RIF_4: UK3CB_LSM_O_RIF_4 {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_O_RIF_5;
    class UK3CB_LSM_O_SF_RIF_5: UK3CB_LSM_O_RIF_5 {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_O_SL;
    class UK3CB_LSM_O_SF_SL: UK3CB_LSM_O_SL {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_LSM_O_TL;
    class UK3CB_LSM_O_SF_TL: UK3CB_LSM_O_TL {
        PVAR(packs)[] = { QEGVAR(belomorkanal,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_MDF_B_Infantry_base;
    class UK3CB_MDF_B_SF_Infantry_base: UK3CB_MDF_B_Infantry_base {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_MDF_I_Infantry_base;
    class UK3CB_MDF_I_SF_Infantry_base: UK3CB_MDF_I_Infantry_base {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_MDF_O_Infantry_base;
    class UK3CB_MDF_O_SF_Infantry_base: UK3CB_MDF_O_Infantry_base {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_B_AA;
    class UK3CB_TKA_B_SF_AA: UK3CB_TKA_B_AA {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_B_AA_ASST;
    class UK3CB_TKA_B_SF_AA_ASST: UK3CB_TKA_B_AA_ASST {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_B_AR;
    class UK3CB_TKA_B_SF_AR: UK3CB_TKA_B_AR {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_B_AT;
    class UK3CB_TKA_B_SF_AT: UK3CB_TKA_B_AT {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_B_AT_ASST;
    class UK3CB_TKA_B_SF_AT_ASST: UK3CB_TKA_B_AT_ASST {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_B_ENG;
    class UK3CB_TKA_B_SF_ENG: UK3CB_TKA_B_ENG {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_B_GL;
    class UK3CB_TKA_B_SF_GL: UK3CB_TKA_B_GL {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_B_LAT;
    class UK3CB_TKA_B_SF_LAT: UK3CB_TKA_B_LAT {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_B_MD;
    class UK3CB_TKA_B_SF_MD: UK3CB_TKA_B_MD {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_B_MG;
    class UK3CB_TKA_B_SF_MG: UK3CB_TKA_B_MG {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_B_MG_ASST;
    class UK3CB_TKA_B_SF_MG_ASST: UK3CB_TKA_B_MG_ASST {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_B_MK;
    class UK3CB_TKA_B_SF_MK: UK3CB_TKA_B_MK {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_B_RIF_1;
    class UK3CB_TKA_B_SF_RIF_1: UK3CB_TKA_B_RIF_1 {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_B_RIF_2;
    class UK3CB_TKA_B_SF_RIF_2: UK3CB_TKA_B_RIF_2 {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_B_SL;
    class UK3CB_TKA_B_SF_SL: UK3CB_TKA_B_SL {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_B_TL;
    class UK3CB_TKA_B_SF_TL: UK3CB_TKA_B_TL {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_I_AA;
    class UK3CB_TKA_I_SF_AA: UK3CB_TKA_I_AA {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_I_AA_ASST;
    class UK3CB_TKA_I_SF_AA_ASST: UK3CB_TKA_I_AA_ASST {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_I_AR;
    class UK3CB_TKA_I_SF_AR: UK3CB_TKA_I_AR {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_I_AT;
    class UK3CB_TKA_I_SF_AT: UK3CB_TKA_I_AT {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_I_AT_ASST;
    class UK3CB_TKA_I_SF_AT_ASST: UK3CB_TKA_I_AT_ASST {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_I_ENG;
    class UK3CB_TKA_I_SF_ENG: UK3CB_TKA_I_ENG {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_I_GL;
    class UK3CB_TKA_I_SF_GL: UK3CB_TKA_I_GL {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_I_LAT;
    class UK3CB_TKA_I_SF_LAT: UK3CB_TKA_I_LAT {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_I_SF_LMG: UK3CB_TKA_I_AR {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_I_MD;
    class UK3CB_TKA_I_SF_MD: UK3CB_TKA_I_MD {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_I_MG;
    class UK3CB_TKA_I_SF_MG: UK3CB_TKA_I_MG {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_I_MG_ASST;
    class UK3CB_TKA_I_SF_MG_ASST: UK3CB_TKA_I_MG_ASST {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_I_MK;
    class UK3CB_TKA_I_SF_MK: UK3CB_TKA_I_MK {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_I_RIF_1;
    class UK3CB_TKA_I_SF_RIF_1: UK3CB_TKA_I_RIF_1 {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_I_RIF_2;
    class UK3CB_TKA_I_SF_RIF_2: UK3CB_TKA_I_RIF_2 {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_I_SL;
    class UK3CB_TKA_I_SF_SL: UK3CB_TKA_I_SL {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_I_TL;
    class UK3CB_TKA_I_SF_TL: UK3CB_TKA_I_TL {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_O_AA;
    class UK3CB_TKA_O_SF_AA: UK3CB_TKA_O_AA {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_O_AA_ASST;
    class UK3CB_TKA_O_SF_AA_ASST: UK3CB_TKA_O_AA_ASST {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_O_AR;
    class UK3CB_TKA_O_SF_AR: UK3CB_TKA_O_AR {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_O_AT;
    class UK3CB_TKA_O_SF_AT: UK3CB_TKA_O_AT {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_O_AT_ASST;
    class UK3CB_TKA_O_SF_AT_ASST: UK3CB_TKA_O_AT_ASST {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_O_ENG;
    class UK3CB_TKA_O_SF_ENG: UK3CB_TKA_O_ENG {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_O_GL;
    class UK3CB_TKA_O_SF_GL: UK3CB_TKA_O_GL {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_O_LAT;
    class UK3CB_TKA_O_SF_LAT: UK3CB_TKA_O_LAT {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_O_SF_LMG: UK3CB_TKA_O_AR {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_O_MD;
    class UK3CB_TKA_O_SF_MD: UK3CB_TKA_O_MD {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_O_MG;
    class UK3CB_TKA_O_SF_MG: UK3CB_TKA_O_MG {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_O_MG_ASST;
    class UK3CB_TKA_O_SF_MG_ASST: UK3CB_TKA_O_MG_ASST {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_O_MK;
    class UK3CB_TKA_O_SF_MK: UK3CB_TKA_O_MK {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_O_RIF_1;
    class UK3CB_TKA_O_SF_RIF_1: UK3CB_TKA_O_RIF_1 {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_O_RIF_2;
    class UK3CB_TKA_O_SF_RIF_2: UK3CB_TKA_O_RIF_2 {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_O_SL;
    class UK3CB_TKA_O_SF_SL: UK3CB_TKA_O_SL {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TKA_O_TL;
    class UK3CB_TKA_O_SF_TL: UK3CB_TKA_O_TL {
        PVAR(packs)[] = { QEGVAR(zargabad,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_B_AA;
    class UK3CB_TNM_B_SF_AA: UK3CB_TNM_B_AA {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_B_AA_ASST;
    class UK3CB_TNM_B_SF_AA_ASST: UK3CB_TNM_B_AA_ASST {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_B_AR;
    class UK3CB_TNM_B_SF_AR: UK3CB_TNM_B_AR {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_B_AT;
    class UK3CB_TNM_B_SF_AT: UK3CB_TNM_B_AT {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_B_AT_ASST;
    class UK3CB_TNM_B_SF_AT_ASST: UK3CB_TNM_B_AT_ASST {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_B_ENG;
    class UK3CB_TNM_B_SF_ENG: UK3CB_TNM_B_ENG {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_B_GL;
    class UK3CB_TNM_B_SF_GL: UK3CB_TNM_B_GL {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_B_LAT;
    class UK3CB_TNM_B_SF_LAT: UK3CB_TNM_B_LAT {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_B_MD;
    class UK3CB_TNM_B_SF_MD: UK3CB_TNM_B_MD {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_B_MG;
    class UK3CB_TNM_B_SF_MG: UK3CB_TNM_B_MG {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_B_MG_ASST;
    class UK3CB_TNM_B_SF_MG_ASST: UK3CB_TNM_B_MG_ASST {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_B_MK;
    class UK3CB_TNM_B_SF_MK: UK3CB_TNM_B_MK {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_B_RIF_1;
    class UK3CB_TNM_B_SF_RIF_1: UK3CB_TNM_B_RIF_1 {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_B_SL;
    class UK3CB_TNM_B_SF_SL: UK3CB_TNM_B_SL {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_B_SNI;
    class UK3CB_TNM_B_SF_SNI: UK3CB_TNM_B_SNI {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_B_SPOT;
    class UK3CB_TNM_B_SF_SPOT: UK3CB_TNM_B_SPOT {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_B_TL;
    class UK3CB_TNM_B_SF_TL: UK3CB_TNM_B_TL {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_I_AA;
    class UK3CB_TNM_I_SF_AA: UK3CB_TNM_I_AA {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_I_AA_ASST;
    class UK3CB_TNM_I_SF_AA_ASST: UK3CB_TNM_I_AA_ASST {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_I_AR;
    class UK3CB_TNM_I_SF_AR: UK3CB_TNM_I_AR {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_I_AT;
    class UK3CB_TNM_I_SF_AT: UK3CB_TNM_I_AT {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_I_AT_ASST;
    class UK3CB_TNM_I_SF_AT_ASST: UK3CB_TNM_I_AT_ASST {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_I_ENG;
    class UK3CB_TNM_I_SF_ENG: UK3CB_TNM_I_ENG {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_I_GL;
    class UK3CB_TNM_I_SF_GL: UK3CB_TNM_I_GL {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_I_LAT;
    class UK3CB_TNM_I_SF_LAT: UK3CB_TNM_I_LAT {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_I_MD;
    class UK3CB_TNM_I_SF_MD: UK3CB_TNM_I_MD {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_I_MG;
    class UK3CB_TNM_I_SF_MG: UK3CB_TNM_I_MG {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_I_MG_ASST;
    class UK3CB_TNM_I_SF_MG_ASST: UK3CB_TNM_I_MG_ASST {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_I_MK;
    class UK3CB_TNM_I_SF_MK: UK3CB_TNM_I_MK {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_I_RIF_1;
    class UK3CB_TNM_I_SF_RIF_1: UK3CB_TNM_I_RIF_1 {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_I_SL;
    class UK3CB_TNM_I_SF_SL: UK3CB_TNM_I_SL {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_I_SNI;
    class UK3CB_TNM_I_SF_SNI: UK3CB_TNM_I_SNI {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_I_SPOT;
    class UK3CB_TNM_I_SF_SPOT: UK3CB_TNM_I_SPOT {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_I_TL;
    class UK3CB_TNM_I_SF_TL: UK3CB_TNM_I_TL {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_O_AA;
    class UK3CB_TNM_O_SF_AA: UK3CB_TNM_O_AA {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_O_AA_ASST;
    class UK3CB_TNM_O_SF_AA_ASST: UK3CB_TNM_O_AA_ASST {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_O_AR;
    class UK3CB_TNM_O_SF_AR: UK3CB_TNM_O_AR {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_O_AT;
    class UK3CB_TNM_O_SF_AT: UK3CB_TNM_O_AT {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_O_AT_ASST;
    class UK3CB_TNM_O_SF_AT_ASST: UK3CB_TNM_O_AT_ASST {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_O_ENG;
    class UK3CB_TNM_O_SF_ENG: UK3CB_TNM_O_ENG {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_O_GL;
    class UK3CB_TNM_O_SF_GL: UK3CB_TNM_O_GL {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_O_LAT;
    class UK3CB_TNM_O_SF_LAT: UK3CB_TNM_O_LAT {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_O_MD;
    class UK3CB_TNM_O_SF_MD: UK3CB_TNM_O_MD {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_O_MG;
    class UK3CB_TNM_O_SF_MG: UK3CB_TNM_O_MG {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_O_MG_ASST;
    class UK3CB_TNM_O_SF_MG_ASST: UK3CB_TNM_O_MG_ASST {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_O_MK;
    class UK3CB_TNM_O_SF_MK: UK3CB_TNM_O_MK {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_O_RIF_1;
    class UK3CB_TNM_O_SF_RIF_1: UK3CB_TNM_O_RIF_1 {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_O_SL;
    class UK3CB_TNM_O_SF_SL: UK3CB_TNM_O_SL {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_O_SNI;
    class UK3CB_TNM_O_SF_SNI: UK3CB_TNM_O_SNI {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_O_SPOT;
    class UK3CB_TNM_O_SF_SPOT: UK3CB_TNM_O_SPOT {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };
    class UK3CB_TNM_O_TL;
    class UK3CB_TNM_O_SF_TL: UK3CB_TNM_O_TL {
        PVAR(packs)[] = { QEGVAR(matelot,cigpack), QEGVAR(marlboro,cigpack) };
    };

    // ------------------------------------------------------------------------ Snipers, spotters and divers: non-smokers (cigs_noCigs), generated - see docs/modders.md
    class UK3CB_AAF_B_Infantry_base;
    class UK3CB_AAF_B_SF_Diver_base: UK3CB_AAF_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_AAF_B_Sniper_base: UK3CB_AAF_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_AAF_I_Infantry_base;
    class UK3CB_AAF_I_SF_Diver_base: UK3CB_AAF_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_AAF_I_Sniper_base: UK3CB_AAF_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_AAF_O_Infantry_base;
    class UK3CB_AAF_O_SF_Diver_base: UK3CB_AAF_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_AAF_O_Sniper_base: UK3CB_AAF_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ADA_B_Infantry_base;
    class UK3CB_ADA_B_Sniper_base: UK3CB_ADA_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ADA_I_Infantry_base;
    class UK3CB_ADA_I_Sniper_base: UK3CB_ADA_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ADA_O_Infantry_base;
    class UK3CB_ADA_O_Sniper_base: UK3CB_ADA_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ADE_I_Infantry_base;
    class UK3CB_ADE_I_SNI: UK3CB_ADE_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ADE_I_SPOT: UK3CB_ADE_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ADE_O_Infantry_base;
    class UK3CB_ADE_O_SNI: UK3CB_ADE_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ADE_O_SPOT: UK3CB_ADE_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ADM_B_Infantry_base;
    class UK3CB_ADM_B_SNI: UK3CB_ADM_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ADM_B_Infantry_02_base;
    class UK3CB_ADM_B_SPOT: UK3CB_ADM_B_Infantry_02_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ADM_I_Infantry_base;
    class UK3CB_ADM_I_SNI: UK3CB_ADM_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ADM_I_Infantry_02_base;
    class UK3CB_ADM_I_SPOT: UK3CB_ADM_I_Infantry_02_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ADM_O_Infantry_base;
    class UK3CB_ADM_O_SNI: UK3CB_ADM_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ADM_O_Infantry_02_base;
    class UK3CB_ADM_O_SPOT: UK3CB_ADM_O_Infantry_02_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ANA_B_Infantry_base;
    class UK3CB_ANA_B_Sniper_base: UK3CB_ANA_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_APD_B_EKAM_Infantry_base;
    class UK3CB_APD_B_EKAM_SNI: UK3CB_APD_B_EKAM_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_APD_B_EKAM_SPOT: UK3CB_APD_B_EKAM_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_APD_B_Infantry_base;
    class UK3CB_APD_B_SNI: UK3CB_APD_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_APD_B_SPOT: UK3CB_APD_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_APD_I_EKAM_Infantry_base;
    class UK3CB_APD_I_EKAM_SNI: UK3CB_APD_I_EKAM_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_APD_I_EKAM_SPOT: UK3CB_APD_I_EKAM_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_APD_I_Infantry_base;
    class UK3CB_APD_I_SNI: UK3CB_APD_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_APD_I_SPOT: UK3CB_APD_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_APD_O_EKAM_Infantry_base;
    class UK3CB_APD_O_EKAM_SNI: UK3CB_APD_O_EKAM_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_APD_O_EKAM_SPOT: UK3CB_APD_O_EKAM_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_APD_O_Infantry_base;
    class UK3CB_APD_O_SNI: UK3CB_APD_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_APD_O_SPOT: UK3CB_APD_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ARD_B_SF_Sniper_base: UK3CB_ARD_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ARD_B_Sniper_base: UK3CB_ARD_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ARD_I_SF_Sniper_base: UK3CB_ARD_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ARD_I_Sniper_base: UK3CB_ARD_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ARD_O_SF_Sniper_base: UK3CB_ARD_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ARD_O_Sniper_base: UK3CB_ARD_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CCM_B_Infantry_base;
    class UK3CB_CCM_B_SNI: UK3CB_CCM_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CCM_B_SPOT: UK3CB_CCM_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CCM_I_Infantry_base;
    class UK3CB_CCM_I_SNI: UK3CB_CCM_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CCM_I_SPOT: UK3CB_CCM_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CCM_O_Infantry_base;
    class UK3CB_CCM_O_SNI: UK3CB_CCM_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CCM_O_SPOT: UK3CB_CCM_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CHD_B_Infantry_base;
    class UK3CB_CHD_B_Sniper_base: UK3CB_CHD_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CHD_I_Infantry_base;
    class UK3CB_CHD_I_Sniper_base: UK3CB_CHD_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CHD_O_Infantry_base;
    class UK3CB_CHD_O_Sniper_base: UK3CB_CHD_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CHD_W_B_Infantry_base;
    class UK3CB_CHD_W_B_Sniper_base: UK3CB_CHD_W_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CHD_W_I_Infantry_base;
    class UK3CB_CHD_W_I_Sniper_base: UK3CB_CHD_W_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CHD_W_O_Infantry_base;
    class UK3CB_CHD_W_O_Sniper_base: UK3CB_CHD_W_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CPD_B_ARU_Infantry_base;
    class UK3CB_CPD_B_ARU_SNI: UK3CB_CPD_B_ARU_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CPD_B_ARU_SPOT: UK3CB_CPD_B_ARU_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CPD_B_OREL_Infantry_base;
    class UK3CB_CPD_B_OREL_SNI: UK3CB_CPD_B_OREL_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CPD_B_OREL_SPOT: UK3CB_CPD_B_OREL_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CPD_I_ARU_Infantry_base;
    class UK3CB_CPD_I_ARU_SNI: UK3CB_CPD_I_ARU_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CPD_I_ARU_SPOT: UK3CB_CPD_I_ARU_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CPD_I_OREL_Infantry_base;
    class UK3CB_CPD_I_OREL_SNI: UK3CB_CPD_I_OREL_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CPD_I_OREL_SPOT: UK3CB_CPD_I_OREL_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CPD_O_ARU_Infantry_base;
    class UK3CB_CPD_O_ARU_SNI: UK3CB_CPD_O_ARU_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CPD_O_ARU_SPOT: UK3CB_CPD_O_ARU_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CPD_O_OREL_Infantry_base;
    class UK3CB_CPD_O_OREL_SNI: UK3CB_CPD_O_OREL_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CPD_O_OREL_SPOT: UK3CB_CPD_O_OREL_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_A_O_Infantry_base;
    class UK3CB_CSAT_A_O_SF_Diver_base: UK3CB_CSAT_A_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_A_O_SF_Sniper_base: UK3CB_CSAT_A_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_A_O_Sniper_base: UK3CB_CSAT_A_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_A_O_Sniper_Heavy_base: UK3CB_CSAT_A_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_B_O_Infantry_base;
    class UK3CB_CSAT_B_O_SF_Diver_base: UK3CB_CSAT_B_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_B_O_SF_Sniper_base: UK3CB_CSAT_B_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_B_O_Sniper_base: UK3CB_CSAT_B_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_B_O_Sniper_Heavy_base: UK3CB_CSAT_B_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_F_O_Infantry_base;
    class UK3CB_CSAT_F_O_SF_Diver_base: UK3CB_CSAT_F_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_F_O_SF_Sniper_base: UK3CB_CSAT_F_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_F_O_Sniper_base: UK3CB_CSAT_F_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_F_O_Sniper_Heavy_base: UK3CB_CSAT_F_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_G_O_Infantry_base;
    class UK3CB_CSAT_G_O_SF_Diver_base: UK3CB_CSAT_G_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_G_O_SF_Sniper_base: UK3CB_CSAT_G_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_G_O_Sniper_base: UK3CB_CSAT_G_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_G_O_Sniper_Heavy_base: UK3CB_CSAT_G_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_M_O_Infantry_base;
    class UK3CB_CSAT_M_O_SF_Diver_base: UK3CB_CSAT_M_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_M_O_SF_Sniper_base: UK3CB_CSAT_M_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_M_O_Sniper_base: UK3CB_CSAT_M_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_M_O_Sniper_Heavy_base: UK3CB_CSAT_M_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_N_O_Infantry_base;
    class UK3CB_CSAT_N_O_SF_Diver_base: UK3CB_CSAT_N_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_N_O_SF_Sniper_base: UK3CB_CSAT_N_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_N_O_Sniper_base: UK3CB_CSAT_N_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_N_O_Sniper_Heavy_base: UK3CB_CSAT_N_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_S_O_Infantry_base;
    class UK3CB_CSAT_S_O_SF_Diver_base: UK3CB_CSAT_S_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_S_O_SF_Sniper_base: UK3CB_CSAT_S_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_S_O_Sniper_base: UK3CB_CSAT_S_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_S_O_Sniper_Heavy_base: UK3CB_CSAT_S_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_U_O_Infantry_base;
    class UK3CB_CSAT_U_O_SF_Diver_base: UK3CB_CSAT_U_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_U_O_SF_Sniper_base: UK3CB_CSAT_U_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_U_O_Sniper_base: UK3CB_CSAT_U_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_U_O_Sniper_Heavy_base: UK3CB_CSAT_U_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_W_O_Infantry_base;
    class UK3CB_CSAT_W_O_SF_Diver_base: UK3CB_CSAT_W_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_W_O_SF_Sniper_base: UK3CB_CSAT_W_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_W_O_Sniper_base: UK3CB_CSAT_W_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CSAT_W_O_Sniper_Heavy_base: UK3CB_CSAT_W_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CW_SOV_O_Early_Infantry_base;
    class UK3CB_CW_SOV_O_Early_Sniper_base: UK3CB_CW_SOV_O_Early_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CW_SOV_O_Late_Infantry_base;
    class UK3CB_CW_SOV_O_Late_Sniper_base: UK3CB_CW_SOV_O_Late_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CW_US_B_Early_Infantry_base;
    class UK3CB_CW_US_B_Early_Sniper_base: UK3CB_CW_US_B_Early_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_CW_US_B_LATE_Infantry_base;
    class UK3CB_CW_US_B_LATE_Sniper_base: UK3CB_CW_US_B_LATE_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_FIA_B_Infantry_base;
    class UK3CB_FIA_B_Sniper_base: UK3CB_FIA_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_FIA_I_Infantry_base;
    class UK3CB_FIA_I_Sniper_base: UK3CB_FIA_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_FIA_O_Infantry_base;
    class UK3CB_FIA_O_Sniper_base: UK3CB_FIA_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_GAF_B_SF_Sniper_base: UK3CB_GAF_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_GAF_B_Sniper_base: UK3CB_GAF_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_GAF_I_SF_Sniper_base: UK3CB_GAF_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_GAF_I_Sniper_base: UK3CB_GAF_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_GAF_O_SF_Sniper_base: UK3CB_GAF_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_GAF_O_Sniper_base: UK3CB_GAF_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_B_Desert_Infantry_base;
    class UK3CB_ION_B_Desert_SF_Sniper_base: UK3CB_ION_B_Desert_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_B_Desert_Sniper_base: UK3CB_ION_B_Desert_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_B_Urban_Infantry_base;
    class UK3CB_ION_B_Urban_SF_Sniper_base: UK3CB_ION_B_Urban_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_B_Urban_Sniper_base: UK3CB_ION_B_Urban_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_B_Winter_Infantry_base;
    class UK3CB_ION_B_Winter_SF_Sniper_base: UK3CB_ION_B_Winter_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_B_Winter_Sniper_base: UK3CB_ION_B_Winter_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_B_Woodland_Infantry_base;
    class UK3CB_ION_B_Woodland_SF_Sniper_base: UK3CB_ION_B_Woodland_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_B_Woodland_Sniper_base: UK3CB_ION_B_Woodland_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_I_Desert_Infantry_base;
    class UK3CB_ION_I_Desert_SF_Sniper_base: UK3CB_ION_I_Desert_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_I_Desert_Sniper_base: UK3CB_ION_I_Desert_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_I_Urban_Infantry_base;
    class UK3CB_ION_I_Urban_SF_Sniper_base: UK3CB_ION_I_Urban_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_I_Urban_Sniper_base: UK3CB_ION_I_Urban_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_I_Winter_Infantry_base;
    class UK3CB_ION_I_Winter_SF_Sniper_base: UK3CB_ION_I_Winter_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_I_Winter_Sniper_base: UK3CB_ION_I_Winter_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_I_Woodland_Infantry_base;
    class UK3CB_ION_I_Woodland_SF_Sniper_base: UK3CB_ION_I_Woodland_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_I_Woodland_Sniper_base: UK3CB_ION_I_Woodland_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_O_Desert_Infantry_base;
    class UK3CB_ION_O_Desert_SF_Sniper_base: UK3CB_ION_O_Desert_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_O_Desert_Sniper_base: UK3CB_ION_O_Desert_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_O_Urban_Infantry_base;
    class UK3CB_ION_O_Urban_SF_Sniper_base: UK3CB_ION_O_Urban_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_O_Urban_Sniper_base: UK3CB_ION_O_Urban_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_O_Winter_Infantry_base;
    class UK3CB_ION_O_Winter_SF_Sniper_base: UK3CB_ION_O_Winter_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_O_Winter_Sniper_base: UK3CB_ION_O_Winter_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_O_Woodland_Infantry_base;
    class UK3CB_ION_O_Woodland_SF_Sniper_base: UK3CB_ION_O_Woodland_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_ION_O_Woodland_Sniper_base: UK3CB_ION_O_Woodland_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_KDF_B_SF_Sniper_base: UK3CB_KDF_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_KDF_B_Sniper_base: UK3CB_KDF_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_KDF_I_SF_Sniper_base: UK3CB_KDF_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_KDF_I_Sniper_base: UK3CB_KDF_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_KDF_O_SF_Sniper_base: UK3CB_KDF_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_KDF_O_Sniper_base: UK3CB_KDF_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_KRG_B_SF_Sniper_base: UK3CB_KRG_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_KRG_B_Sniper_base: UK3CB_KRG_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_KRG_I_SF_Sniper_base: UK3CB_KRG_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_KRG_I_Sniper_base: UK3CB_KRG_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_KRG_O_SF_Sniper_base: UK3CB_KRG_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_KRG_O_Sniper_base: UK3CB_KRG_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_LDF_B_Infantry_base;
    class UK3CB_LDF_B_Sniper_base: UK3CB_LDF_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_LDF_I_Infantry_base;
    class UK3CB_LDF_I_Sniper_base: UK3CB_LDF_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_LDF_O_Infantry_base;
    class UK3CB_LDF_O_Sniper_base: UK3CB_LDF_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_LNM_B_Infantry_base;
    class UK3CB_LNM_B_Sniper_base: UK3CB_LNM_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_LNM_I_Infantry_base;
    class UK3CB_LNM_I_Sniper_base: UK3CB_LNM_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_LNM_O_Infantry_base;
    class UK3CB_LNM_O_Sniper_base: UK3CB_LNM_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_LSM_B_Infantry_base;
    class UK3CB_LSM_B_Sniper_base: UK3CB_LSM_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_LSM_I_Infantry_base;
    class UK3CB_LSM_I_Sniper_base: UK3CB_LSM_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_LSM_O_Infantry_base;
    class UK3CB_LSM_O_Sniper_base: UK3CB_LSM_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_MDF_B_SF_Sniper_base: UK3CB_MDF_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_MDF_B_Sniper_base: UK3CB_MDF_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_MDF_I_SF_Sniper_base: UK3CB_MDF_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_MDF_I_Sniper_base: UK3CB_MDF_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_MDF_O_SF_Sniper_base: UK3CB_MDF_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_MDF_O_Sniper_base: UK3CB_MDF_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_MEE_I_Infantry_02_base;
    class UK3CB_MEE_I_SNI: UK3CB_MEE_I_Infantry_02_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_MEE_I_SPOT: UK3CB_MEE_I_Infantry_02_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_MEE_O_Infantry_02_base;
    class UK3CB_MEE_O_SNI: UK3CB_MEE_O_Infantry_02_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_MEE_O_SPOT: UK3CB_MEE_O_Infantry_02_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_MEI_B_Infantry_base;
    class UK3CB_MEI_B_SNI: UK3CB_MEI_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_MEI_B_SPOT: UK3CB_MEI_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_MEI_I_Infantry_base;
    class UK3CB_MEI_I_SNI: UK3CB_MEI_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_MEI_I_SPOT: UK3CB_MEI_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_MEI_O_Infantry_base;
    class UK3CB_MEI_O_SNI: UK3CB_MEI_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_MEI_O_SPOT: UK3CB_MEI_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_NAP_B_Infantry_base;
    class UK3CB_NAP_B_Sniper_base: UK3CB_NAP_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_NAP_I_Infantry_base;
    class UK3CB_NAP_I_Sniper_base: UK3CB_NAP_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_NAP_O_Infantry_base;
    class UK3CB_NAP_O_Sniper_base: UK3CB_NAP_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_NFA_B_Infantry_base;
    class UK3CB_NFA_B_Sniper_base: UK3CB_NFA_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_NFA_I_Infantry_base;
    class UK3CB_NFA_I_Sniper_base: UK3CB_NFA_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_NFA_O_Infantry_base;
    class UK3CB_NFA_O_Sniper_base: UK3CB_NFA_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_PLM_B_Infantry_base;
    class UK3CB_PLM_B_Sniper_base: UK3CB_PLM_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_PLM_I_Infantry_base;
    class UK3CB_PLM_I_Sniper_base: UK3CB_PLM_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_PLM_O_Infantry_base;
    class UK3CB_PLM_O_Sniper_base: UK3CB_PLM_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TKA_B_Infantry_base;
    class UK3CB_TKA_B_Sniper_base: UK3CB_TKA_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TKA_I_Infantry_base;
    class UK3CB_TKA_I_Sniper_base: UK3CB_TKA_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TKA_O_Infantry_base;
    class UK3CB_TKA_O_Sniper_base: UK3CB_TKA_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TKM_B_Infantry_base;
    class UK3CB_TKM_B_SNI: UK3CB_TKM_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TKM_B_SPOT: UK3CB_TKM_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TKM_I_Infantry_base;
    class UK3CB_TKM_I_SNI: UK3CB_TKM_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TKM_I_SPOT: UK3CB_TKM_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TKM_O_Infantry_base;
    class UK3CB_TKM_O_SNI: UK3CB_TKM_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TKM_O_SPOT: UK3CB_TKM_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TNM_B_Infantry_base;
    class UK3CB_TNM_B_Sniper_base: UK3CB_TNM_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TNM_I_Infantry_base;
    class UK3CB_TNM_I_Sniper_base: UK3CB_TNM_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TNM_O_Infantry_base;
    class UK3CB_TNM_O_Sniper_base: UK3CB_TNM_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TPD_B_GIGN_Infantry_base;
    class UK3CB_TPD_B_GIGN_SNI: UK3CB_TPD_B_GIGN_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TPD_B_GIGN_SPOT: UK3CB_TPD_B_GIGN_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TPD_B_Infantry_base;
    class UK3CB_TPD_B_SNI: UK3CB_TPD_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TPD_B_SPOT: UK3CB_TPD_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TPD_I_GIGN_Infantry_base;
    class UK3CB_TPD_I_GIGN_SNI: UK3CB_TPD_I_GIGN_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TPD_I_GIGN_SPOT: UK3CB_TPD_I_GIGN_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TPD_I_Infantry_base;
    class UK3CB_TPD_I_SNI: UK3CB_TPD_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TPD_I_SPOT: UK3CB_TPD_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TPD_O_GIGN_Infantry_base;
    class UK3CB_TPD_O_GIGN_SNI: UK3CB_TPD_O_GIGN_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TPD_O_GIGN_SPOT: UK3CB_TPD_O_GIGN_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TPD_O_Infantry_base;
    class UK3CB_TPD_O_SNI: UK3CB_TPD_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_TPD_O_SPOT: UK3CB_TPD_O_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_WEI_B_Infantry_base;
    class UK3CB_WEI_B_Sniper_base: UK3CB_WEI_B_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_WEI_I_Infantry_base;
    class UK3CB_WEI_I_Sniper_base: UK3CB_WEI_I_Infantry_base {
        PVAR(noCigs) = 1;
    };
    class UK3CB_WEI_O_Infantry_base;
    class UK3CB_WEI_O_Sniper_base: UK3CB_WEI_O_Infantry_base {
        PVAR(noCigs) = 1;
    };

    OFFICER_CIGARS(UK3CB_AAF_B_OFF,UK3CB_AAF_B_Officer_base);                               // AAF - Officer
    OFFICER_CIGARS_SAME_PARENT(UK3CB_AAF_B_SF_OFF,UK3CB_AAF_B_Officer_base);                       // AAF - SF Officer
    OFFICER_CIGARS(UK3CB_AAF_I_OFF,UK3CB_AAF_I_Officer_base);                               // AAF - Officer
    OFFICER_CIGARS_SAME_PARENT(UK3CB_AAF_I_SF_OFF,UK3CB_AAF_I_Officer_base);                       // AAF - SF Officer
    OFFICER_CIGARS(UK3CB_AAF_O_OFF,UK3CB_AAF_O_Officer_base);                               // AAF - Officer
    OFFICER_CIGARS_SAME_PARENT(UK3CB_AAF_O_SF_OFF,UK3CB_AAF_O_Officer_base);                       // AAF - SF Officer

    OFFICER_CIGARS(UK3CB_ADA_B_OFF,UK3CB_ADA_B_Officer_base);                               // African Desert Army - Officer
    OFFICER_CIGARS(UK3CB_ADA_I_OFF,UK3CB_ADA_I_Officer_base);                               // African Desert Army - Officer
    OFFICER_CIGARS(UK3CB_ADA_O_OFF,UK3CB_ADA_O_Officer_base);                               // African Desert Army - Officer

    OFFICER_CIGARS(UK3CB_ANA_B_OFF,UK3CB_ANA_B_Officer_base);                               // Afghan National Army - Officer

    OFFICER_CIGARS(UK3CB_ARD_B_OFF,UK3CB_ARD_B_Officer_base);                               // Ardistan Army - Officer
    OFFICER_CIGARS(UK3CB_ARD_I_OFF,UK3CB_ARD_I_Officer_base);                               // Ardistan Army - Officer
    OFFICER_CIGARS(UK3CB_ARD_O_OFF,UK3CB_ARD_O_Officer_base);                               // Ardistan Army - Officer

    OFFICER_CIGARS_SAME_PARENT(UK3CB_CCM_B_OFF,UK3CB_CCM_B_Infantry_base);                              // Chernarus Local Defence Volunteers - Officer
    OFFICER_CIGARS_SAME_PARENT(UK3CB_CCM_I_OFF,UK3CB_CCM_I_Infantry_base);                              // Chernarus Nationalist Militia - Officer
    OFFICER_CIGARS_SAME_PARENT(UK3CB_CCM_O_OFF,UK3CB_CCM_O_Infantry_base);                              // Chernarus Communist Militia - Officer

    OFFICER_CIGARS(UK3CB_CHD_B_OFF,UK3CB_CHD_B_Officer_base);                               // ChDSZ (Blue Star) - Officer
    OFFICER_CIGARS(UK3CB_CHD_I_OFF,UK3CB_CHD_I_Officer_base);                               // ChDZZ (Green Star) - Officer
    OFFICER_CIGARS(UK3CB_CHD_O_OFF,UK3CB_CHD_O_Officer_base);                               // ChDKZ (Red Star) - Officer

    OFFICER_CIGARS(UK3CB_CHD_W_B_OFF,UK3CB_CHD_W_B_Officer_base);                           // ChDSZ Winter (Blue Star) - Officer
    OFFICER_CIGARS(UK3CB_CHD_W_I_OFF,UK3CB_CHD_W_I_Officer_base);                           // ChDZZ Winter (Green Star) - Officer
    OFFICER_CIGARS(UK3CB_CHD_W_O_OFF,UK3CB_CHD_W_O_Officer_base);                           // ChDKZ Winter (Red Star) - Officer

    OFFICER_CIGARS_SAME_PARENT(UK3CB_CSAT_A_O_FIELD_OFF,UK3CB_CSAT_A_O_Infantry_base);                  // CSAT - Africa - Field Officer
    OFFICER_CIGARS(UK3CB_CSAT_A_O_OFF,UK3CB_CSAT_A_O_Officer_base);                         // CSAT - Africa - Officer
    OFFICER_CIGARS_SAME_PARENT(UK3CB_CSAT_B_O_FIELD_OFF,UK3CB_CSAT_B_O_Infantry_base);                  // CSAT - Middle East - Field Officer
    OFFICER_CIGARS(UK3CB_CSAT_B_O_OFF,UK3CB_CSAT_B_O_Officer_base);                         // CSAT - Middle East - Officer
    OFFICER_CIGARS_SAME_PARENT(UK3CB_CSAT_F_O_FIELD_OFF,UK3CB_CSAT_F_O_Infantry_base);                  // CSAT - Navy - Field Officer
    OFFICER_CIGARS(UK3CB_CSAT_F_O_OFF,UK3CB_CSAT_F_O_Officer_base);                         // CSAT - Navy - Officer
    OFFICER_CIGARS_SAME_PARENT(UK3CB_CSAT_G_O_FIELD_OFF,UK3CB_CSAT_G_O_Infantry_base);                  // CSAT - Pacific - Field Officer
    OFFICER_CIGARS(UK3CB_CSAT_G_O_OFF,UK3CB_CSAT_G_O_Officer_base);                         // CSAT - Pacific - Officer
    OFFICER_CIGARS_SAME_PARENT(UK3CB_CSAT_M_O_FIELD_OFF,UK3CB_CSAT_M_O_Infantry_base);                  // CSAT - Mediterranean - Field Officer
    OFFICER_CIGARS(UK3CB_CSAT_M_O_OFF,UK3CB_CSAT_M_O_Officer_base);                         // CSAT - Mediterranean - Officer
    OFFICER_CIGARS_SAME_PARENT(UK3CB_CSAT_N_O_FIELD_OFF,UK3CB_CSAT_N_O_Infantry_base);                  // CSAT - Navy (Pacific) - Field Officer
    OFFICER_CIGARS(UK3CB_CSAT_N_O_OFF,UK3CB_CSAT_N_O_Officer_base);                         // CSAT - Navy (Pacific) - Officer
    OFFICER_CIGARS_SAME_PARENT(UK3CB_CSAT_S_O_FIELD_OFF,UK3CB_CSAT_S_O_Infantry_base);                  // CSAT - Winter - Field Officer
    OFFICER_CIGARS(UK3CB_CSAT_S_O_OFF,UK3CB_CSAT_S_O_Officer_base);                         // CSAT - Winter - Officer
    OFFICER_CIGARS_SAME_PARENT(UK3CB_CSAT_U_O_FIELD_OFF,UK3CB_CSAT_U_O_Infantry_base);                  // CSAT - Urban - Field Officer
    OFFICER_CIGARS(UK3CB_CSAT_U_O_OFF,UK3CB_CSAT_U_O_Officer_base);                         // CSAT - Urban - Officer
    OFFICER_CIGARS_SAME_PARENT(UK3CB_CSAT_W_O_FIELD_OFF,UK3CB_CSAT_W_O_Infantry_base);                  // CSAT - Europe - Field Officer
    OFFICER_CIGARS(UK3CB_CSAT_W_O_OFF,UK3CB_CSAT_W_O_Officer_base);                         // CSAT - Europe - Officer

    OFFICER_CIGARS_SAME_PARENT(UK3CB_CW_SOV_O_EARLY_FIELD_OFF,UK3CB_CW_SOV_O_Early_Infantry_base);      // Cold War USSR - Early - MSV Field Officer
    OFFICER_CIGARS(UK3CB_CW_SOV_O_EARLY_OFF,UK3CB_CW_SOV_O_Early_Officer_base);             // Cold War USSR - Early - MSV Officer
    OFFICER_CIGARS(UK3CB_CW_SOV_O_EARLY_VDV_FIELD_OFF,UK3CB_CW_SOV_O_EARLY_VDV_Infantry_base);// Cold War USSR - Early - VDV Field Officer
    OFFICER_CIGARS_SAME_PARENT(UK3CB_CW_SOV_O_LATE_FIELD_OFF,UK3CB_CW_SOV_O_Late_Infantry_base);        // Cold War USSR - Late - MSV Field Officer
    OFFICER_CIGARS(UK3CB_CW_SOV_O_LATE_OFF,UK3CB_CW_SOV_O_Late_Officer_base);               // Cold War USSR - Late - MSV Officer
    OFFICER_CIGARS(UK3CB_CW_SOV_O_LATE_VDV_FIELD_OFF,UK3CB_CW_SOV_O_LATE_VDV_Infantry_base);// Cold War USSR - Late - VDV Field Officer

    OFFICER_CIGARS_SAME_PARENT(UK3CB_CW_US_B_EARLY_FIELD_OFF,UK3CB_CW_US_B_Early_Infantry_base);        // Cold War US - Early - Field Officer
    OFFICER_CIGARS(UK3CB_CW_US_B_EARLY_OFF,UK3CB_CW_US_B_Early_Officer_base);               // Cold War US - Early - Officer
    OFFICER_CIGARS_SAME_PARENT(UK3CB_CW_US_B_LATE_FIELD_OFF,UK3CB_CW_US_B_LATE_Infantry_base);          // Cold War US - Late - Field Officer
    OFFICER_CIGARS(UK3CB_CW_US_B_LATE_OFF,UK3CB_CW_US_B_LATE_Officer_base);                 // Cold War US - Late - Officer

    OFFICER_CIGARS(UK3CB_FIA_B_OFF,UK3CB_FIA_B_Officer_base);                               // FIA - Officer
    OFFICER_CIGARS(UK3CB_FIA_I_OFF,UK3CB_FIA_I_Officer_base);                               // FIA - Officer
    OFFICER_CIGARS(UK3CB_FIA_O_OFF,UK3CB_FIA_O_Officer_base);                               // FIA - Officer

    OFFICER_CIGARS(UK3CB_GAF_B_OFF,UK3CB_GAF_B_Officer_base);                               // Grozovia Armed Forces - Officer
    OFFICER_CIGARS(UK3CB_GAF_I_OFF,UK3CB_GAF_I_Officer_base);                               // Grozovia Armed Forces - Officer
    OFFICER_CIGARS(UK3CB_GAF_O_OFF,UK3CB_GAF_O_Officer_base);                               // Grozovia Armed Forces - Officer

    OFFICER_CIGARS(UK3CB_ION_B_Desert_OFF,UK3CB_ION_B_Desert_Officer_base);                 // ION Services - Desert - Regional Coordinator
    OFFICER_CIGARS(UK3CB_ION_B_Urban_OFF,UK3CB_ION_B_Urban_Officer_base);                   // ION Services - Urban - Regional Coordinator
    OFFICER_CIGARS(UK3CB_ION_B_Winter_OFF,UK3CB_ION_B_Winter_Officer_base);                 // ION Services - Winter - Regional Coordinator
    OFFICER_CIGARS(UK3CB_ION_B_Woodland_OFF,UK3CB_ION_B_Woodland_Officer_base);             // ION Services - Woodland - Regional Coordinator
    OFFICER_CIGARS(UK3CB_ION_I_Desert_OFF,UK3CB_ION_I_Desert_Officer_base);                 // ION Services - Desert - Regional Coordinator
    OFFICER_CIGARS(UK3CB_ION_I_Urban_OFF,UK3CB_ION_I_Urban_Officer_base);                   // ION Services - Urban - Regional Coordinator
    OFFICER_CIGARS(UK3CB_ION_I_Winter_OFF,UK3CB_ION_I_Winter_Officer_base);                 // ION Services - Winter - Regional Coordinator
    OFFICER_CIGARS(UK3CB_ION_I_Woodland_OFF,UK3CB_ION_I_Woodland_Officer_base);             // ION Services - Woodland - Regional Coordinator
    OFFICER_CIGARS(UK3CB_ION_O_Desert_OFF,UK3CB_ION_O_Desert_Officer_base);                 // ION Services - Desert - Regional Coordinator
    OFFICER_CIGARS(UK3CB_ION_O_Urban_OFF,UK3CB_ION_O_Urban_Officer_base);                   // ION Services - Urban - Regional Coordinator
    OFFICER_CIGARS(UK3CB_ION_O_Winter_OFF,UK3CB_ION_O_Winter_Officer_base);                 // ION Services - Winter - Regional Coordinator
    OFFICER_CIGARS(UK3CB_ION_O_Woodland_OFF,UK3CB_ION_O_Woodland_Officer_base);             // ION Services - Woodland - Regional Coordinator

    OFFICER_CIGARS(UK3CB_KDF_B_OFF,UK3CB_KDF_B_Officer_base);                               // Kolgujev Defence Force - Officer
    OFFICER_CIGARS(UK3CB_KDF_I_OFF,UK3CB_KDF_I_Officer_base);                               // Kolgujev Defence Force - Officer
    OFFICER_CIGARS(UK3CB_KDF_O_OFF,UK3CB_KDF_O_Officer_base);                               // Kolgujev Defence Force - Officer

    OFFICER_CIGARS(UK3CB_KRG_B_OFF,UK3CB_KRG_B_Officer_base);                               // Karzeghistan Royal Guard - Officer
    OFFICER_CIGARS(UK3CB_KRG_I_OFF,UK3CB_KRG_I_Officer_base);                               // Karzeghistan Royal Guard - Officer
    OFFICER_CIGARS(UK3CB_KRG_O_OFF,UK3CB_KRG_O_Officer_base);                               // Karzeghistan Royal Guard - Officer

    OFFICER_CIGARS(UK3CB_LDF_B_OFF,UK3CB_LDF_B_Officer_base);                               // Livonia Defence Force - Officer
    OFFICER_CIGARS(UK3CB_LDF_I_OFF,UK3CB_LDF_I_Officer_base);                               // Livonia Defence Force - Officer
    OFFICER_CIGARS(UK3CB_LDF_O_OFF,UK3CB_LDF_O_Officer_base);                               // Livonia Defence Force - Officer

    OFFICER_CIGARS(UK3CB_LNM_B_OFF,UK3CB_LNM_B_Officer_base);                               // Livonian Nationalist Militia - Officer
    OFFICER_CIGARS(UK3CB_LNM_I_OFF,UK3CB_LNM_I_Officer_base);                               // Livonian Nationalist Militia - Officer
    OFFICER_CIGARS(UK3CB_LNM_O_OFF,UK3CB_LNM_O_Officer_base);                               // Livonian Nationalist Militia - Officer

    OFFICER_CIGARS(UK3CB_LSM_B_OFF,UK3CB_LSM_B_Officer_base);                               // Livonia Separatist Militia - Officer
    OFFICER_CIGARS(UK3CB_LSM_I_OFF,UK3CB_LSM_I_Officer_base);                               // Livonia Separatist Militia - Officer
    OFFICER_CIGARS(UK3CB_LSM_O_OFF,UK3CB_LSM_O_Officer_base);                               // Livonia Separatist Militia - Officer

    OFFICER_CIGARS(UK3CB_MDF_B_OFF,UK3CB_MDF_B_Officer_base);                               // Malden Defence Force - Officer
    OFFICER_CIGARS(UK3CB_MDF_I_OFF,UK3CB_MDF_I_Officer_base);                               // Malden Defence Force - Officer
    OFFICER_CIGARS(UK3CB_MDF_O_OFF,UK3CB_MDF_O_Officer_base);                               // Malden Defence Force - Officer

    OFFICER_CIGARS(UK3CB_NAP_B_OFF,UK3CB_NAP_B_Officer_base);                               // NAPA - Officer
    OFFICER_CIGARS(UK3CB_NAP_I_OFF,UK3CB_NAP_I_Officer_base);                               // NAPA - Officer
    OFFICER_CIGARS(UK3CB_NAP_O_OFF,UK3CB_NAP_O_Officer_base);                               // NAPA - Officer

    OFFICER_CIGARS(UK3CB_NFA_B_OFF,UK3CB_NFA_B_Officer_base);                               // Nogovan Freedom Alliance - Officer
    OFFICER_CIGARS(UK3CB_NFA_I_OFF,UK3CB_NFA_I_Officer_base);                               // Nogovan Freedom Alliance - Officer
    OFFICER_CIGARS(UK3CB_NFA_O_OFF,UK3CB_NFA_O_Officer_base);                               // Nogovan Freedom Alliance - Officer

    OFFICER_CIGARS(UK3CB_PLM_B_OFF,UK3CB_PLM_B_Officer_base);                               // PLM (People's Liberation Movement) - Regulars Officer
    OFFICER_CIGARS(UK3CB_PLM_B_OFF_COMM,UK3CB_PLM_B_Officer_Comm_base);                     // PLM (People's Liberation Movement) - Political Officer
    OFFICER_CIGARS(UK3CB_PLM_I_OFF,UK3CB_PLM_I_Officer_base);                               // PLM (People's Liberation Movement) - Regulars Officer
    OFFICER_CIGARS(UK3CB_PLM_I_OFF_COMM,UK3CB_PLM_I_Officer_Comm_base);                     // PLM (People's Liberation Movement) - Political Officer
    OFFICER_CIGARS(UK3CB_PLM_O_OFF,UK3CB_PLM_O_Officer_base);                               // PLM (People's Liberation Movement) - Regulars Officer
    OFFICER_CIGARS(UK3CB_PLM_O_OFF_COMM,UK3CB_PLM_O_Officer_Comm_base);                     // PLM (People's Liberation Movement) - Political Officer

    OFFICER_CIGARS(UK3CB_TKA_B_OFF,UK3CB_TKA_B_Officer_base);                               // Takistan National Army - Officer
    OFFICER_CIGARS(UK3CB_TKA_I_OFF,UK3CB_TKA_I_Officer_base);                               // Takistan National Army - Officer
    OFFICER_CIGARS(UK3CB_TKA_O_OFF,UK3CB_TKA_O_Officer_base);                               // Takistan National Army - Officer

    OFFICER_CIGARS(UK3CB_TNM_B_OFF,UK3CB_TNM_B_Officer_base);                               // Tanoa Nationalist Militia - Officer
    OFFICER_CIGARS(UK3CB_TNM_I_OFF,UK3CB_TNM_I_Officer_base);                               // Tanoa Nationalist Militia - Officer
    OFFICER_CIGARS(UK3CB_TNM_O_OFF,UK3CB_TNM_O_Officer_base);                               // Tanoa Nationalist Militia - Officer

    OFFICER_CIGARS(UK3CB_UN_B_OFF,UK3CB_UN_B_Officer_base);                                 // UN Peacekeepers - Officer
    OFFICER_CIGARS(UK3CB_UN_I_OFF,UK3CB_UN_I_Officer_base);                                 // UN Peacekeepers - Officer

    OFFICER_CIGARS(UK3CB_WEI_B_OFF,UK3CB_WEI_B_Officer_base);                               // Western European Insurgents - Officer
    OFFICER_CIGARS(UK3CB_WEI_I_OFF,UK3CB_WEI_I_Officer_base);                               // Western European Insurgents - Officer
    OFFICER_CIGARS(UK3CB_WEI_O_OFF,UK3CB_WEI_O_Officer_base);                               // Western European Insurgents - Officer

    // ------------------------------------------------------------------------ Demolition experts: cigars; crews and pilots: a lighter
    // Generated from the 3CB configs: _DEM classes (no divers), _CREW / _PILOT classes and their base classes where every
    // unit below a base class is a crewman or pilot. Civilian factions get none. Engineers get none.
    CREW_LIGHTER_SAME_PARENT(UK3CB_AAF_B_Crew_base,UK3CB_AAF_B_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_AAF_B_DEM,UK3CB_AAF_B_Infantry_base);                          // Demolition Expert
    CREW_LIGHTER(UK3CB_AAF_B_NAVY_CREW,UK3CB_AAF_B_Navy_base);                                  // Navy Crewman
    CREW_LIGHTER_SAME_PARENT(UK3CB_AAF_B_Tank_Crew_base,UK3CB_AAF_B_Infantry_base);             // tank crews
    CREW_LIGHTER_SAME_PARENT(UK3CB_AAF_I_Crew_base,UK3CB_AAF_I_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_AAF_I_DEM,UK3CB_AAF_I_Infantry_base);                          // Demolition Expert
    CREW_LIGHTER(UK3CB_AAF_I_NAVY_CREW,UK3CB_AAF_I_Navy_base);                                  // Navy Crewman
    CREW_LIGHTER_SAME_PARENT(UK3CB_AAF_I_Tank_Crew_base,UK3CB_AAF_I_Infantry_base);             // tank crews
    CREW_LIGHTER_SAME_PARENT(UK3CB_AAF_O_Crew_base,UK3CB_AAF_O_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_AAF_O_DEM,UK3CB_AAF_O_Infantry_base);                          // Demolition Expert
    CREW_LIGHTER(UK3CB_AAF_O_NAVY_CREW,UK3CB_AAF_O_Navy_base);                                  // Navy Crewman
    CREW_LIGHTER_SAME_PARENT(UK3CB_AAF_O_Tank_Crew_base,UK3CB_AAF_O_Infantry_base);             // tank crews

    CREW_LIGHTER_SAME_PARENT(UK3CB_ADA_B_Crew_base,UK3CB_ADA_B_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_ADA_B_DEM,UK3CB_ADA_B_Infantry_base);                          // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_ADA_I_Crew_base,UK3CB_ADA_I_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_ADA_I_DEM,UK3CB_ADA_I_Infantry_base);                          // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_ADA_O_Crew_base,UK3CB_ADA_O_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_ADA_O_DEM,UK3CB_ADA_O_Infantry_base);                          // Demolition Expert

    EOD_CIGARS(UK3CB_ADE_I_DEM,UK3CB_ADE_I_Infantry_02_base);                                   // Demolition Expert
    EOD_CIGARS(UK3CB_ADE_O_DEM,UK3CB_ADE_O_Infantry_02_base);                                   // Demolition Expert

    EOD_CIGARS(UK3CB_ADG_B_DEM,UK3CB_ADG_B_Infantry_base);                                      // Rebel Demolition Expert
    EOD_CIGARS(UK3CB_ADG_B_DEM_ISL,UK3CB_ADG_B_Infantry_02_base);                               // Islamic Rebel Demolition Expert
    EOD_CIGARS(UK3CB_ADG_I_DEM,UK3CB_ADG_I_Infantry_base);                                      // Rebel Demolition Expert
    EOD_CIGARS(UK3CB_ADG_I_DEM_ISL,UK3CB_ADG_I_Infantry_02_base);                               // Islamic Rebel Demolition Expert
    EOD_CIGARS(UK3CB_ADG_O_DEM,UK3CB_ADG_O_Infantry_base);                                      // Rebel Demolition Expert
    EOD_CIGARS(UK3CB_ADG_O_DEM_ISL,UK3CB_ADG_O_Infantry_02_base);                               // Islamic Rebel Demolition Expert

    EOD_CIGARS_SAME_PARENT(UK3CB_ADM_B_DEM,UK3CB_ADM_B_Infantry_02_base);                                   // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_ADM_I_DEM,UK3CB_ADM_I_Infantry_02_base);                                   // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_ADM_O_DEM,UK3CB_ADM_O_Infantry_02_base);                                   // Demolition Expert

    EOD_CIGARS(UK3CB_ADR_B_DEM,UK3CB_ADR_B_Infantry_base);                                      // Demolition Expert
    EOD_CIGARS(UK3CB_ADR_I_DEM,UK3CB_ADR_I_Infantry_base);                                      // Demolition Expert
    EOD_CIGARS(UK3CB_ADR_O_DEM,UK3CB_ADR_O_Infantry_base);                                      // Demolition Expert

    CREW_LIGHTER_SAME_PARENT(UK3CB_ANA_B_Crew_base,UK3CB_ANA_B_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_ANA_B_DEM,UK3CB_ANA_B_Infantry_base);                          // Demolition Expert

    EOD_CIGARS_SAME_PARENT(UK3CB_APD_B_DEM,UK3CB_APD_B_Infantry_base);                                      // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_APD_B_EKAM_DEM,UK3CB_APD_B_EKAM_Infantry_base);                            // EKAM Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_APD_B_Pilot_base,UK3CB_APD_B_Infantry_base);                 // pilots
    EOD_CIGARS_SAME_PARENT(UK3CB_APD_I_DEM,UK3CB_APD_I_Infantry_base);                                      // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_APD_I_EKAM_DEM,UK3CB_APD_I_EKAM_Infantry_base);                            // EKAM Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_APD_I_Pilot_base,UK3CB_APD_I_Infantry_base);                 // pilots
    EOD_CIGARS_SAME_PARENT(UK3CB_APD_O_DEM,UK3CB_APD_O_Infantry_base);                                      // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_APD_O_EKAM_DEM,UK3CB_APD_O_EKAM_Infantry_base);                            // EKAM Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_APD_O_Pilot_base,UK3CB_APD_O_Infantry_base);                 // pilots

    CREW_LIGHTER_SAME_PARENT(UK3CB_ARD_B_Crew_base,UK3CB_ARD_B_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_ARD_B_DEM,UK3CB_ARD_B_Infantry_base);                          // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_ARD_B_SF_DEM,UK3CB_ARD_B_SF_Infantry_base);                                // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_ARD_I_Crew_base,UK3CB_ARD_I_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_ARD_I_DEM,UK3CB_ARD_I_Infantry_base);                          // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_ARD_I_SF_DEM,UK3CB_ARD_I_SF_Infantry_base);                                // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_ARD_O_Crew_base,UK3CB_ARD_O_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_ARD_O_DEM,UK3CB_ARD_O_Infantry_base);                          // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_ARD_O_SF_DEM,UK3CB_ARD_O_SF_Infantry_base);                                // Demolition Expert

    EOD_CIGARS_SAME_PARENT(UK3CB_CCM_B_DEM,UK3CB_CCM_B_Infantry_base);                          // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_CCM_I_DEM,UK3CB_CCM_I_Infantry_base);                          // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_CCM_O_DEM,UK3CB_CCM_O_Infantry_base);                          // Demolition Expert

    CREW_LIGHTER_SAME_PARENT(UK3CB_CHD_B_Crew_base,UK3CB_CHD_B_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_CHD_B_DEM,UK3CB_CHD_B_Infantry_base);                          // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_CHD_I_Crew_base,UK3CB_CHD_I_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_CHD_I_DEM,UK3CB_CHD_I_Infantry_base);                          // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_CHD_O_Crew_base,UK3CB_CHD_O_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_CHD_O_DEM,UK3CB_CHD_O_Infantry_base);                          // Demolition Expert

    CREW_LIGHTER_SAME_PARENT(UK3CB_CHD_W_B_Crew_base,UK3CB_CHD_W_B_Infantry_base);                          // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_CHD_W_B_DEM,UK3CB_CHD_W_B_Infantry_base);                      // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_CHD_W_I_Crew_base,UK3CB_CHD_W_I_Infantry_base);                          // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_CHD_W_I_DEM,UK3CB_CHD_W_I_Infantry_base);                      // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_CHD_W_O_Crew_base,UK3CB_CHD_W_O_Infantry_base);                          // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_CHD_W_O_DEM,UK3CB_CHD_W_O_Infantry_base);                      // Demolition Expert

    EOD_CIGARS_SAME_PARENT(UK3CB_CPD_B_ARU_DEM,UK3CB_CPD_B_ARU_Infantry_base);                              // ARU Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_CPD_B_OREL_DEM,UK3CB_CPD_B_OREL_Infantry_base);                            // OREL Demolition Expert
    CREW_LIGHTER(UK3CB_CPD_B_Pilot_base,UK3CB_CPD_B_Infantry_base);                             // pilots
    EOD_CIGARS_SAME_PARENT(UK3CB_CPD_I_ARU_DEM,UK3CB_CPD_I_ARU_Infantry_base);                              // ARU Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_CPD_I_OREL_DEM,UK3CB_CPD_I_OREL_Infantry_base);                            // OREL Demolition Expert
    CREW_LIGHTER(UK3CB_CPD_I_Pilot_base,UK3CB_CPD_I_Infantry_base);                             // pilots
    EOD_CIGARS_SAME_PARENT(UK3CB_CPD_O_ARU_DEM,UK3CB_CPD_O_ARU_Infantry_base);                              // ARU Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_CPD_O_OREL_DEM,UK3CB_CPD_O_OREL_Infantry_base);                            // OREL Demolition Expert
    CREW_LIGHTER(UK3CB_CPD_O_Pilot_base,UK3CB_CPD_O_Infantry_base);                             // pilots

    CREW_LIGHTER_SAME_PARENT(UK3CB_CSAT_B_O_Crew_base,UK3CB_CSAT_B_O_Infantry_base);            // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_CSAT_B_O_DEM,UK3CB_CSAT_B_O_Infantry_base);                    // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_CSAT_B_O_Tank_Crew_base,UK3CB_CSAT_B_O_Infantry_base);       // tank crews

    CREW_LIGHTER_SAME_PARENT(UK3CB_CSAT_A_O_Crew_base,UK3CB_CSAT_A_O_Infantry_base);            // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_CSAT_A_O_DEM,UK3CB_CSAT_A_O_Infantry_base);                    // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_CSAT_A_O_Tank_Crew_base,UK3CB_CSAT_A_O_Infantry_base);       // tank crews

    CREW_LIGHTER_SAME_PARENT(UK3CB_CSAT_F_O_Crew_base,UK3CB_CSAT_F_O_Infantry_base);            // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_CSAT_F_O_DEM,UK3CB_CSAT_F_O_Infantry_base);                    // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_CSAT_F_O_Tank_Crew_base,UK3CB_CSAT_F_O_Infantry_base);       // tank crews

    CREW_LIGHTER_SAME_PARENT(UK3CB_CSAT_G_O_Crew_base,UK3CB_CSAT_G_O_Infantry_base);            // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_CSAT_G_O_DEM,UK3CB_CSAT_G_O_Infantry_base);                    // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_CSAT_G_O_TANK_Crew_base,UK3CB_CSAT_G_O_Infantry_base);       // tank crews

    CREW_LIGHTER_SAME_PARENT(UK3CB_CSAT_M_O_Crew_base,UK3CB_CSAT_M_O_Infantry_base);            // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_CSAT_M_O_DEM,UK3CB_CSAT_M_O_Infantry_base);                    // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_CSAT_M_O_Tank_Crew_base,UK3CB_CSAT_M_O_Infantry_base);       // tank crews

    CREW_LIGHTER_SAME_PARENT(UK3CB_CSAT_N_O_Crew_base,UK3CB_CSAT_N_O_Infantry_base);            // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_CSAT_N_O_DEM,UK3CB_CSAT_N_O_Infantry_base);                    // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_CSAT_N_O_TANK_Crew_base,UK3CB_CSAT_N_O_Infantry_base);       // tank crews

    CREW_LIGHTER_SAME_PARENT(UK3CB_CSAT_S_O_Crew_base,UK3CB_CSAT_S_O_Infantry_base);            // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_CSAT_S_O_DEM,UK3CB_CSAT_S_O_Infantry_base);                    // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_CSAT_S_O_Tank_Crew_base,UK3CB_CSAT_S_O_Infantry_base);       // tank crews

    CREW_LIGHTER_SAME_PARENT(UK3CB_CSAT_U_O_Crew_base,UK3CB_CSAT_U_O_Infantry_base);            // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_CSAT_U_O_DEM,UK3CB_CSAT_U_O_Infantry_base);                    // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_CSAT_U_O_Tank_Crew_base,UK3CB_CSAT_U_O_Infantry_base);       // tank crews

    CREW_LIGHTER_SAME_PARENT(UK3CB_CSAT_W_O_Crew_base,UK3CB_CSAT_W_O_Infantry_base);            // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_CSAT_W_O_DEM,UK3CB_CSAT_W_O_Infantry_base);                    // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_CSAT_W_O_Tank_Crew_base,UK3CB_CSAT_W_O_Infantry_base);       // tank crews

    CREW_LIGHTER_SAME_PARENT(UK3CB_CW_SOV_O_Early_Crew_base,UK3CB_CW_SOV_O_Early_Infantry_base);// crews
    EOD_CIGARS_SAME_PARENT(UK3CB_CW_SOV_O_EARLY_DEM,UK3CB_CW_SOV_O_Early_Infantry_base);        // MSV Demolition Expert
    EOD_CIGARS(UK3CB_CW_SOV_O_EARLY_SF_DEM,UK3CB_CW_SOV_O_Early_SF_Infantry_Hood_base);         // Spetsnaz Demolition Expert
    CREW_LIGHTER(UK3CB_CW_SOV_O_EARLY_TANK_CREW,UK3CB_CW_SOV_O_Early_Tank_Crew_base);           // Tank Crewman
    CREW_LIGHTER_SAME_PARENT(UK3CB_CW_SOV_O_Early_VDV_Crew_base,UK3CB_CW_SOV_O_Early_Infantry_base);// VDV crews
    EOD_CIGARS_SAME_PARENT(UK3CB_CW_SOV_O_EARLY_VDV_DEM,UK3CB_CW_SOV_O_EARLY_VDV_Infantry_base);// VDV Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_CW_SOV_O_Late_Crew_base,UK3CB_CW_SOV_O_Late_Infantry_base);  // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_CW_SOV_O_LATE_DEM,UK3CB_CW_SOV_O_Late_Infantry_base);          // MSV Demolition Expert
    EOD_CIGARS(UK3CB_CW_SOV_O_LATE_SF_DEM,UK3CB_CW_SOV_O_Late_SF_Infantry_02_base);             // Spetsnaz Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_CW_SOV_O_Late_Tank_Crew_base,UK3CB_CW_SOV_O_Late_Infantry_base);// tank crews
    CREW_LIGHTER_SAME_PARENT(UK3CB_CW_SOV_O_Late_VDV_Crew_base,UK3CB_CW_SOV_O_Late_Infantry_base);// VDV crews
    EOD_CIGARS_SAME_PARENT(UK3CB_CW_SOV_O_LATE_VDV_DEM,UK3CB_CW_SOV_O_LATE_VDV_Infantry_base);  // VDV Demolition Expert

    CREW_LIGHTER_SAME_PARENT(UK3CB_CW_US_B_Early_Crew_base,UK3CB_CW_US_B_Early_Infantry_base);  // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_CW_US_B_EARLY_DEM,UK3CB_CW_US_B_Early_Infantry_base);          // Demolition Expert
    EOD_CIGARS(UK3CB_CW_US_B_EARLY_SF_DEM,UK3CB_CW_US_B_EARLY_SF_Infantry_base);                // SF Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_CW_US_B_LATE_Crew_base,UK3CB_CW_US_B_LATE_Infantry_base);    // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_CW_US_B_LATE_DEM,UK3CB_CW_US_B_LATE_Infantry_base);            // Demolition Expert
    EOD_CIGARS(UK3CB_CW_US_B_LATE_SF_BO_DEM,UK3CB_CW_US_B_LATE_SF_BO_Infantry_Bala_base);       // Black Ops Demolition Expert
    EOD_CIGARS(UK3CB_CW_US_B_LATE_SF_DEM,UK3CB_CW_US_B_LATE_SF_Infantry_base);                  // SF Demolition Expert

    CREW_LIGHTER_SAME_PARENT(UK3CB_FIA_B_Crew_base,UK3CB_FIA_B_Infantry_base);                              // crews
    EOD_CIGARS(UK3CB_FIA_B_DEM,UK3CB_FIA_B_Infantry_05);                                        // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_FIA_I_Crew_base,UK3CB_FIA_I_Infantry_base);                              // crews
    EOD_CIGARS(UK3CB_FIA_I_DEM,UK3CB_FIA_I_Infantry_05);                                        // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_FIA_O_Crew_base,UK3CB_FIA_O_Infantry_base);                              // crews
    EOD_CIGARS(UK3CB_FIA_O_DEM,UK3CB_FIA_O_Infantry_05);                                        // Demolition Expert

    CREW_LIGHTER_SAME_PARENT(UK3CB_GAF_B_Crew_base,UK3CB_GAF_B_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_GAF_B_DEM,UK3CB_GAF_B_Infantry_base);                          // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_GAF_B_SF_DEM,UK3CB_GAF_B_SF_Infantry_base);                                // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_GAF_I_Crew_base,UK3CB_GAF_I_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_GAF_I_DEM,UK3CB_GAF_I_Infantry_base);                          // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_GAF_I_SF_DEM,UK3CB_GAF_I_SF_Infantry_base);                                // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_GAF_O_Crew_base,UK3CB_GAF_O_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_GAF_O_DEM,UK3CB_GAF_O_Infantry_base);                          // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_GAF_O_SF_DEM,UK3CB_GAF_O_SF_Infantry_base);                                // Demolition Expert

    CREW_LIGHTER_SAME_PARENT(UK3CB_ION_B_Desert_Crew_base,UK3CB_ION_B_Desert_Infantry_base);                // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_ION_B_Desert_DEM,UK3CB_ION_B_Desert_Infantry_base);            // Demolition Expert
    EOD_CIGARS(UK3CB_ION_B_Desert_SF_DEM,UK3CB_ION_B_Desert_SF_Infantry_04_base);               // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_ION_B_Urban_Crew_base,UK3CB_ION_B_Urban_Infantry_base);                  // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_ION_B_Urban_DEM,UK3CB_ION_B_Urban_Infantry_base);              // Demolition Expert
    EOD_CIGARS(UK3CB_ION_B_Urban_SF_DEM,UK3CB_ION_B_Urban_SF_Infantry_04_base);                 // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_ION_B_Winter_Crew_base,UK3CB_ION_B_Winter_Infantry_base);                // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_ION_B_Winter_DEM,UK3CB_ION_B_Winter_Infantry_base);            // Demolition Expert
    EOD_CIGARS(UK3CB_ION_B_Winter_SF_DEM,UK3CB_ION_B_Winter_SF_Infantry_04_base);               // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_ION_B_Woodland_Crew_base,UK3CB_ION_B_Woodland_Infantry_base);            // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_ION_B_Woodland_DEM,UK3CB_ION_B_Woodland_Infantry_base);        // Demolition Expert
    EOD_CIGARS(UK3CB_ION_B_Woodland_SF_DEM,UK3CB_ION_B_Woodland_SF_Infantry_04_base);           // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_ION_I_Desert_Crew_base,UK3CB_ION_I_Desert_Infantry_base);                // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_ION_I_Desert_DEM,UK3CB_ION_I_Desert_Infantry_base);            // Demolition Expert
    EOD_CIGARS(UK3CB_ION_I_Desert_SF_DEM,UK3CB_ION_I_Desert_SF_Infantry_04_base);               // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_ION_I_Urban_Crew_base,UK3CB_ION_I_Urban_Infantry_base);                  // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_ION_I_Urban_DEM,UK3CB_ION_I_Urban_Infantry_base);              // Demolition Expert
    EOD_CIGARS(UK3CB_ION_I_Urban_SF_DEM,UK3CB_ION_I_Urban_SF_Infantry_04_base);                 // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_ION_I_Winter_Crew_base,UK3CB_ION_I_Winter_Infantry_base);                // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_ION_I_Winter_DEM,UK3CB_ION_I_Winter_Infantry_base);            // Demolition Expert
    EOD_CIGARS(UK3CB_ION_I_Winter_SF_DEM,UK3CB_ION_I_Winter_SF_Infantry_04_base);               // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_ION_I_Woodland_Crew_base,UK3CB_ION_I_Woodland_Infantry_base);            // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_ION_I_Woodland_DEM,UK3CB_ION_I_Woodland_Infantry_base);        // Demolition Expert
    EOD_CIGARS(UK3CB_ION_I_Woodland_SF_DEM,UK3CB_ION_I_Woodland_SF_Infantry_04_base);           // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_ION_O_Desert_Crew_base,UK3CB_ION_O_Desert_Infantry_base);                // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_ION_O_Desert_DEM,UK3CB_ION_O_Desert_Infantry_base);            // Demolition Expert
    EOD_CIGARS(UK3CB_ION_O_Desert_SF_DEM,UK3CB_ION_O_Desert_SF_Infantry_04_base);               // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_ION_O_Urban_Crew_base,UK3CB_ION_O_Urban_Infantry_base);                  // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_ION_O_Urban_DEM,UK3CB_ION_O_Urban_Infantry_base);              // Demolition Expert
    EOD_CIGARS(UK3CB_ION_O_Urban_SF_DEM,UK3CB_ION_O_Urban_SF_Infantry_04_base);                 // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_ION_O_Winter_Crew_base,UK3CB_ION_O_Winter_Infantry_base);                // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_ION_O_Winter_DEM,UK3CB_ION_O_Winter_Infantry_base);            // Demolition Expert
    EOD_CIGARS(UK3CB_ION_O_Winter_SF_DEM,UK3CB_ION_O_Winter_SF_Infantry_04_base);               // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_ION_O_Woodland_Crew_base,UK3CB_ION_O_Woodland_Infantry_base);            // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_ION_O_Woodland_DEM,UK3CB_ION_O_Woodland_Infantry_base);        // Demolition Expert
    EOD_CIGARS(UK3CB_ION_O_Woodland_SF_DEM,UK3CB_ION_O_Woodland_SF_Infantry_04_base);           // Demolition Expert

    CREW_LIGHTER_SAME_PARENT(UK3CB_KDF_B_Crew_base,UK3CB_KDF_B_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_KDF_B_DEM,UK3CB_KDF_B_Infantry_base);                          // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_KDF_B_SF_DEM,UK3CB_KDF_B_SF_Infantry_base);                                // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_KDF_I_Crew_base,UK3CB_KDF_I_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_KDF_I_DEM,UK3CB_KDF_I_Infantry_base);                          // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_KDF_I_SF_DEM,UK3CB_KDF_I_SF_Infantry_base);                                // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_KDF_O_Crew_base,UK3CB_KDF_O_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_KDF_O_DEM,UK3CB_KDF_O_Infantry_base);                          // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_KDF_O_SF_DEM,UK3CB_KDF_O_SF_Infantry_base);                                // Demolition Expert

    CREW_LIGHTER_SAME_PARENT(UK3CB_KRG_B_Crew_base,UK3CB_KRG_B_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_KRG_B_DEM,UK3CB_KRG_B_Infantry_base);                          // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_KRG_B_SF_DEM,UK3CB_KRG_B_SF_Infantry_base);                                // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_KRG_I_Crew_base,UK3CB_KRG_I_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_KRG_I_DEM,UK3CB_KRG_I_Infantry_base);                          // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_KRG_I_SF_DEM,UK3CB_KRG_I_SF_Infantry_base);                                // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_KRG_O_Crew_base,UK3CB_KRG_O_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_KRG_O_DEM,UK3CB_KRG_O_Infantry_base);                          // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_KRG_O_SF_DEM,UK3CB_KRG_O_SF_Infantry_base);                                // Demolition Expert

    CREW_LIGHTER_SAME_PARENT(UK3CB_LDF_B_Crew_base,UK3CB_LDF_B_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_LDF_B_DEM,UK3CB_LDF_B_Infantry_base);                          // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_LDF_B_Tank_Crew_base,UK3CB_LDF_B_Infantry_base);             // tank crews
    CREW_LIGHTER_SAME_PARENT(UK3CB_LDF_I_Crew_base,UK3CB_LDF_I_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_LDF_I_DEM,UK3CB_LDF_I_Infantry_base);                          // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_LDF_I_Tank_Crew_base,UK3CB_LDF_I_Infantry_base);             // tank crews
    CREW_LIGHTER_SAME_PARENT(UK3CB_LDF_O_Crew_base,UK3CB_LDF_O_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_LDF_O_DEM,UK3CB_LDF_O_Infantry_base);                          // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_LDF_O_Tank_Crew_base,UK3CB_LDF_O_Infantry_base);             // tank crews

    CREW_LIGHTER(UK3CB_LFR_B_Crew_Medic_base,UK3CB_LFR_B_Infantry_base);                        // crew medics
    CREW_LIGHTER_SAME_PARENT(UK3CB_LFR_B_Pilot_base,UK3CB_LFR_B_Infantry_base);                 // pilots
    CREW_LIGHTER(UK3CB_LFR_I_Crew_Medic_base,UK3CB_LFR_I_Infantry_base);                        // crew medics
    CREW_LIGHTER_SAME_PARENT(UK3CB_LFR_I_Pilot_base,UK3CB_LFR_I_Infantry_base);                 // pilots
    CREW_LIGHTER(UK3CB_LFR_O_Crew_Medic_base,UK3CB_LFR_O_Infantry_base);                        // crew medics
    CREW_LIGHTER_SAME_PARENT(UK3CB_LFR_O_Pilot_base,UK3CB_LFR_O_Infantry_base);                 // pilots

    CREW_LIGHTER_SAME_PARENT(UK3CB_LNM_B_Crew_base,UK3CB_LNM_B_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_LNM_B_DEM,UK3CB_LNM_B_Infantry_base);                          // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_LNM_I_Crew_base,UK3CB_LNM_I_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_LNM_I_DEM,UK3CB_LNM_I_Infantry_base);                          // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_LNM_O_Crew_base,UK3CB_LNM_O_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_LNM_O_DEM,UK3CB_LNM_O_Infantry_base);                          // Demolition Expert

    CREW_LIGHTER_SAME_PARENT(UK3CB_LSM_B_Crew_base,UK3CB_LSM_B_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_LSM_B_DEM,UK3CB_LSM_B_Infantry_base);                          // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_LSM_I_Crew_base,UK3CB_LSM_I_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_LSM_I_DEM,UK3CB_LSM_I_Infantry_base);                          // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_LSM_O_Crew_base,UK3CB_LSM_O_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_LSM_O_DEM,UK3CB_LSM_O_Infantry_base);                          // Demolition Expert

    CREW_LIGHTER_SAME_PARENT(UK3CB_MDF_B_Crew_base,UK3CB_MDF_B_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_MDF_B_DEM,UK3CB_MDF_B_Infantry_base);                          // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_MDF_B_Navy_Crew_base,UK3CB_MDF_B_Infantry_base);             // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_MDF_B_SF_DEM,UK3CB_MDF_B_SF_Infantry_base);                                // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_MDF_I_Crew_base,UK3CB_MDF_I_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_MDF_I_DEM,UK3CB_MDF_I_Infantry_base);                          // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_MDF_I_Navy_Crew_base,UK3CB_MDF_I_Infantry_base);             // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_MDF_I_SF_DEM,UK3CB_MDF_I_SF_Infantry_base);                                // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_MDF_O_Crew_base,UK3CB_MDF_O_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_MDF_O_DEM,UK3CB_MDF_O_Infantry_base);                          // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_MDF_O_Navy_Crew_base,UK3CB_MDF_O_Infantry_base);             // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_MDF_O_SF_DEM,UK3CB_MDF_O_SF_Infantry_base);                                // Demolition Expert

    CREW_LIGHTER(UK3CB_MEE_I_CREW,UK3CB_MEE_I_Infantry_base);                                   // Crew 01 (AKMS)
    CREW_LIGHTER_SAME_PARENT(UK3CB_MEE_I_CREW_2,UK3CB_MEE_I_Infantry_02_base);                              // Crew 02 (AKMS)
    CREW_LIGHTER(UK3CB_MEE_I_CREW_3,UK3CB_MEE_I_Infantry_03_base);                              // Crew 03 (AKMS)
    EOD_CIGARS_SAME_PARENT(UK3CB_MEE_I_DEM,UK3CB_MEE_I_Infantry_base);                          // Demolition Expert
    CREW_LIGHTER(UK3CB_MEE_O_CREW,UK3CB_MEE_O_Infantry_base);                                   // Crew 01 (AKMS)
    CREW_LIGHTER_SAME_PARENT(UK3CB_MEE_O_CREW_2,UK3CB_MEE_O_Infantry_02_base);                              // Crew 02 (AKMS)
    CREW_LIGHTER(UK3CB_MEE_O_CREW_3,UK3CB_MEE_O_Infantry_03_base);                              // Crew 03 (AKMS)
    EOD_CIGARS_SAME_PARENT(UK3CB_MEE_O_DEM,UK3CB_MEE_O_Infantry_base);                          // Demolition Expert

    EOD_CIGARS(UK3CB_MEI_B_DEM,UK3CB_MEI_B_Infantry_05_base);                                   // Demolition Expert
    EOD_CIGARS(UK3CB_MEI_I_DEM,UK3CB_MEI_I_Infantry_05_base);                                   // Demolition Expert
    EOD_CIGARS(UK3CB_MEI_O_DEM,UK3CB_MEI_O_Infantry_05_base);                                   // Demolition Expert

    CREW_LIGHTER_SAME_PARENT(UK3CB_NAP_B_Crew_base,UK3CB_NAP_B_Infantry_base);                              // crews
    EOD_CIGARS(UK3CB_NAP_B_DEM,UK3CB_NAP_B_Infantry_03_base);                                   // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_NAP_I_Crew_base,UK3CB_NAP_I_Infantry_base);                              // crews
    EOD_CIGARS(UK3CB_NAP_I_DEM,UK3CB_NAP_I_Infantry_03_base);                                   // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_NAP_O_Crew_base,UK3CB_NAP_O_Infantry_base);                              // crews
    EOD_CIGARS(UK3CB_NAP_O_DEM,UK3CB_NAP_O_Infantry_03_base);                                   // Demolition Expert

    CREW_LIGHTER_SAME_PARENT(UK3CB_NFA_B_Crew_base,UK3CB_NFA_B_Infantry_base);                              // crews
    EOD_CIGARS(UK3CB_NFA_B_DEM,UK3CB_NFA_B_Infantry_02_base);                                   // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_NFA_I_Crew_base,UK3CB_NFA_I_Infantry_base);                              // crews
    EOD_CIGARS(UK3CB_NFA_I_DEM,UK3CB_NFA_I_Infantry_02_base);                                   // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_NFA_O_Crew_base,UK3CB_NFA_O_Infantry_base);                              // crews
    EOD_CIGARS(UK3CB_NFA_O_DEM,UK3CB_NFA_O_Infantry_02_base);                                   // Demolition Expert

    CREW_LIGHTER(UK3CB_PLM_B_Crew_base,UK3CB_PLM_B_Infantry_05_base);                           // crews
    CREW_LIGHTER_SAME_PARENT(UK3CB_PLM_B_Crew_Irregular_base,UK3CB_PLM_B_Infantry_05_base);     // crews / pilots
    EOD_CIGARS(UK3CB_PLM_B_DEM,UK3CB_PLM_B_Infantry_04_base);                                   // Regulars Demolition Expert
    EOD_CIGARS(UK3CB_PLM_B_DEM_IRR,UK3CB_PLM_B_Infantry_08_base);                               // Irregulars Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_PLM_B_PILOT_base,UK3CB_PLM_B_Infantry_05_base);              // pilots
    CREW_LIGHTER(UK3CB_PLM_I_Crew_base,UK3CB_PLM_I_Infantry_05_base);                           // crews
    CREW_LIGHTER_SAME_PARENT(UK3CB_PLM_I_Crew_Irregular_base,UK3CB_PLM_I_Infantry_05_base);     // crews / pilots
    EOD_CIGARS(UK3CB_PLM_I_DEM,UK3CB_PLM_I_Infantry_04_base);                                   // Regulars Demolition Expert
    EOD_CIGARS(UK3CB_PLM_I_DEM_IRR,UK3CB_PLM_I_Infantry_08_base);                               // Irregulars Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_PLM_I_PILOT_base,UK3CB_PLM_I_Infantry_05_base);              // pilots
    CREW_LIGHTER(UK3CB_PLM_O_Crew_base,UK3CB_PLM_O_Infantry_05_base);                           // crews
    CREW_LIGHTER_SAME_PARENT(UK3CB_PLM_O_Crew_Irregular_base,UK3CB_PLM_O_Infantry_05_base);     // crews / pilots
    EOD_CIGARS(UK3CB_PLM_O_DEM,UK3CB_PLM_O_Infantry_04_base);                                   // Regulars Demolition Expert
    EOD_CIGARS(UK3CB_PLM_O_DEM_IRR,UK3CB_PLM_O_Infantry_08_base);                               // Irregulars Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_PLM_O_PILOT_base,UK3CB_PLM_O_Infantry_05_base);              // pilots

    CREW_LIGHTER_SAME_PARENT(UK3CB_TKA_B_Crew_base,UK3CB_TKA_B_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_TKA_B_DEM,UK3CB_TKA_B_Infantry_base);                          // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_TKA_I_Crew_base,UK3CB_TKA_I_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_TKA_I_DEM,UK3CB_TKA_I_Infantry_base);                          // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_TKA_O_Crew_base,UK3CB_TKA_O_Infantry_base);                              // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_TKA_O_DEM,UK3CB_TKA_O_Infantry_base);                          // Demolition Expert

    EOD_CIGARS_SAME_PARENT(UK3CB_TKM_B_DEM,UK3CB_TKM_B_Infantry_base);                                      // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_TKM_I_DEM,UK3CB_TKM_I_Infantry_base);                                      // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_TKM_O_DEM,UK3CB_TKM_O_Infantry_base);                                      // Demolition Expert

    CREW_LIGHTER_SAME_PARENT(UK3CB_TNM_B_Airforce_Crew_base,UK3CB_TNM_B_Infantry_base);                     // crews
    CREW_LIGHTER_SAME_PARENT(UK3CB_TNM_B_Crew_base,UK3CB_TNM_B_Infantry_base);                  // crews
    EOD_CIGARS(UK3CB_TNM_B_DEM,UK3CB_TNM_B_Infantry_09_base);                                   // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_TNM_B_Navy_Crew_base,UK3CB_TNM_B_Infantry_base);             // crews
    CREW_LIGHTER_SAME_PARENT(UK3CB_TNM_I_Airforce_Crew_base,UK3CB_TNM_I_Infantry_base);                     // crews
    CREW_LIGHTER_SAME_PARENT(UK3CB_TNM_I_Crew_base,UK3CB_TNM_I_Infantry_base);                  // crews
    EOD_CIGARS(UK3CB_TNM_I_DEM,UK3CB_TNM_I_Infantry_09_base);                                   // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_TNM_I_Navy_Crew_base,UK3CB_TNM_I_Infantry_base);             // crews
    CREW_LIGHTER_SAME_PARENT(UK3CB_TNM_O_Airforce_Crew_base,UK3CB_TNM_O_Infantry_base);                     // crews
    CREW_LIGHTER_SAME_PARENT(UK3CB_TNM_O_Crew_base,UK3CB_TNM_O_Infantry_base);                  // crews
    EOD_CIGARS(UK3CB_TNM_O_DEM,UK3CB_TNM_O_Infantry_09_base);                                   // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_TNM_O_Navy_Crew_base,UK3CB_TNM_O_Infantry_base);             // crews

    EOD_CIGARS_SAME_PARENT(UK3CB_TPD_B_DEM,UK3CB_TPD_B_Infantry_base);                                      // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_TPD_B_GIGN_DEM,UK3CB_TPD_B_GIGN_Infantry_base);                            // GIGN Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_TPD_B_HELI_PILOT_base,UK3CB_TPD_B_Infantry_base);            // pilots
    EOD_CIGARS(UK3CB_TPD_B_RRU_DEM,UK3CB_TPD_B_RRU_Infantry_base);                              // Rapid Response Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_TPD_I_DEM,UK3CB_TPD_I_Infantry_base);                                      // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_TPD_I_GIGN_DEM,UK3CB_TPD_I_GIGN_Infantry_base);                            // GIGN Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_TPD_I_HELI_PILOT_base,UK3CB_TPD_I_Infantry_base);            // pilots
    EOD_CIGARS(UK3CB_TPD_I_RRU_DEM,UK3CB_TPD_I_RRU_Infantry_base);                              // Rapid Response Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_TPD_O_DEM,UK3CB_TPD_O_Infantry_base);                                      // Demolition Expert
    EOD_CIGARS_SAME_PARENT(UK3CB_TPD_O_GIGN_DEM,UK3CB_TPD_O_GIGN_Infantry_base);                            // GIGN Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_TPD_O_HELI_PILOT_base,UK3CB_TPD_O_Infantry_base);            // pilots
    EOD_CIGARS(UK3CB_TPD_O_RRU_DEM,UK3CB_TPD_O_RRU_Infantry_base);                              // Rapid Response Demolition Expert

    CREW_LIGHTER(UK3CB_UN_B_Crew_base,UK3CB_UN_B_Infantry_base);                                // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_UN_B_DEM,UK3CB_UN_B_Infantry_base);                            // Demolition Expert
    CREW_LIGHTER(UK3CB_UN_I_Crew_base,UK3CB_UN_I_Infantry_base);                                // crews
    EOD_CIGARS_SAME_PARENT(UK3CB_UN_I_DEM,UK3CB_UN_I_Infantry_base);                            // Demolition Expert

    CREW_LIGHTER_SAME_PARENT(UK3CB_WEI_B_Crew_base,UK3CB_WEI_B_Infantry_base);                              // crews
    EOD_CIGARS(UK3CB_WEI_B_DEM,UK3CB_WEI_B_Infantry_04_base);                                   // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_WEI_I_Crew_base,UK3CB_WEI_I_Infantry_base);                              // crews
    EOD_CIGARS(UK3CB_WEI_I_DEM,UK3CB_WEI_I_Infantry_04_base);                                   // Demolition Expert
    CREW_LIGHTER_SAME_PARENT(UK3CB_WEI_O_Crew_base,UK3CB_WEI_O_Infantry_base);                              // crews
    EOD_CIGARS(UK3CB_WEI_O_DEM,UK3CB_WEI_O_Infantry_04_base);                                   // Demolition Expert
};
