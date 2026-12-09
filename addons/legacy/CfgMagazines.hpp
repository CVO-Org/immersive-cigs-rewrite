#define PROPERTIES\
scope = _DEBUG_SCOPE_;\
displayName = "DEPRECATED";\
isDepricated = 1\

class CfgMagazines {
    // renamed in #532: each classname says what it is
    class PVAR(lighter_zippo);
    class PVAR(lighter): PVAR(lighter_zippo) { PROPERTIES; };
    class murshun_cigs_lighter: PVAR(lighter_zippo) { PROPERTIES; };

    class PVAR(lighter_disposable);
    class PVAR(lighter_cheap): PVAR(lighter_disposable) { PROPERTIES; };

    class PVAR(matches_standard);
    class PVAR(matches): PVAR(matches_standard) { PROPERTIES; };
    class murshun_cigs_matches: PVAR(matches_standard) { PROPERTIES; };

    class PVAR(matches_storm);
    class PVAR(matches_hunting): PVAR(matches_storm) { PROPERTIES; };

    class EGVAR(morley,cigpack);
    class murshun_cigs_cigpack: EGVAR(morley,cigpack) { PROPERTIES; };
};
