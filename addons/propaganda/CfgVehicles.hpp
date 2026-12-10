// Pickup objects of the raven Zippos (cigs_base_pickupObject): lie where they're placed, "Take" gives the lighter.
// Hidden like the lighters (scope 1): not in the 3DEN or Zeus lists, for missions to create by script.
class CfgVehicles {
    class PVAR(lighter_zippoObject);
    class PVAR(lighter_zippo_raven_brassObject): PVAR(lighter_zippoObject) {
        scope = 1;
        scopeCurator = 1;
        author = ECSTRING(main,author);
        displayName = CSTRING(lighter_zippo_raven_brass);
        model = QPATHTOF(data\zippo_raven_brass\zippo_raven_brass.p3d);
        PVAR(item) = QPVAR(lighter_zippo_raven_brass);
    };
    class PVAR(lighter_zippo_raven_blackObject): PVAR(lighter_zippo_raven_brassObject) {
        displayName = CSTRING(lighter_zippo_raven_black);
        model = QPATHTOF(data\zippo_raven_black\zippo_raven_black.p3d);
        PVAR(item) = QPVAR(lighter_zippo_raven_black);
    };
};
