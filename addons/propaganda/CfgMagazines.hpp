// The CVO Raven Zippo: the refillable lighter with the CVO raven etched into its front (tools/models/raven_zippo.py).
// scope 1: only handed out with the member kit (CfgKits.hpp). Every list of lighters takes scope 2 only
// (cigs_core_fnc_getAllItems: AI fallback, arsenal tab, SP settings) and the AI pools name their classes, so it
// never ends up there. A real lighter all the same: cigs_isLighter and the uses come from the plain Zippo.
class CfgMagazines {
    class PVAR(lighter_zippo);
    class PVAR(lighter_zippo_raven): PVAR(lighter_zippo) {
        author = ECSTRING(main,author);
        scope = 1;
        scopeArsenal = 0;
        scopeCurator = 0;

        displayName = CSTRING(lighter_zippo_raven);
        descriptionShort = CSTRING(lighter_zippo_raven_desc);
        model = QPATHTOF(data\zippo_raven\zippo_raven.p3d);
        picture = QPATHTOF(data\ui\gear_zippo_raven_x_ca.paa);
    };
};
