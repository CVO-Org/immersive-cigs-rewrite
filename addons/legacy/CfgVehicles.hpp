#define PROPERTIES\
scope = _DEBUG_SCOPE_;\
scopeCurator = 1;\
displayName = "DEPRECATED";\
isDepricated = 1\

class CfgVehicles {
    class EGVAR(pops,poppackItem);
    class immersion_pops_poppackItem: EGVAR(pops,poppackItem) { PROPERTIES; };

    class EGVAR(morley,cigpackItem);
    class murshun_cigs_cigpackItem: EGVAR(morley,cigpackItem) { PROPERTIES; };

    class PVAR(lighterItem);
    class murshun_cigs_lighterItem: PVAR(lighterItem) { PROPERTIES; };

    class PVAR(matchesItem);
    class murshun_cigs_matchesItem: PVAR(matchesItem) { PROPERTIES; };

    // the lighters' and matches' pickup objects, renamed in #532: Take gives the renamed item
    class PVAR(matches_standardObject);
    class PVAR(matchesObject): PVAR(matches_standardObject) { PROPERTIES; };

    class PVAR(matches_stormObject);
    class PVAR(matches_huntingObject): PVAR(matches_stormObject) { PROPERTIES; };

    class PVAR(matches_storm_openObject);
    class PVAR(matches_hunting_openObject): PVAR(matches_storm_openObject) { PROPERTIES; };

    class PVAR(lighter_zippoObject);
    class PVAR(lighterObject): PVAR(lighter_zippoObject) { PROPERTIES; };

    class PVAR(lighter_disposableObject);
    class PVAR(lighter_cheapObject): PVAR(lighter_disposableObject) { PROPERTIES; };
};

#undef PROPERTIES
