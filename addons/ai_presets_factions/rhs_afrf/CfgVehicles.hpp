// Unit class presets for the RHS: AFRF officers, crews and pilots (see docs/modders.md, "Unit class presets").
// Officers get a cigar box on top of their faction's cigarettes (cigs_packsExtra[]). Child classes inherit it,
// so the armored officers carry it for the unarmoured ones and all their camo variants, and the VDV officers for the VMF ones.
// Crews and pilots get a lighter instead of their faction's lighters (cigs_lighters[]): the MSV and VDV crews cover their
// camo variants, rhs_pilot_base every AFRF pilot and the Serbian air force pilots, who inherit from it.
// AFRF has no explosive specialist (only engineers), so no EOD cigars here.
// Each class is declared with its real parent (rhs_c_troops), or the inheritance breaks. A parent is declared only once:
// later classes with the same parent use the _SAME_PARENT macros, and rhs_rva_crew comes before its officer.

class CfgVehicles {
    // ------------------------------------------------------------------------ Special forces: their own packs (cigs_packs[]), see docs/modders.md
    class rhs_vdv_rifleman;
    class rhs_vdv_recon_rifleman: rhs_vdv_rifleman {
        PVAR(packs)[] = { QEGVAR(parliament,cigpack), QEGVAR(apollo,cigpack) };
    };

    OFFICER_CIGARS(rhs_msv_officer_armored,rhs_msv_rifleman);                   // MSV (and EMR)
    OFFICER_CIGARS_SAME_PARENT(rhs_vdv_officer_armored,rhs_vdv_rifleman);                   // VDV (all camos), VMF
    OFFICER_CIGARS_SAME_PARENT(rhs_vdv_recon_officer_armored,rhs_vdv_recon_rifleman);       // VDV recon, VMF recon

    CREW_LIGHTER(rhs_rva_crew,rhs_infantry_msv_base);                           // RVA crew (and armored, officers)
    OFFICER_CIGARS_SAME_PARENT(rhs_rva_crew_officer,rhs_rva_crew);              // RVA

    CREW_LIGHTER_SAME_PARENT(rhs_msv_crew,rhs_msv_rifleman);                    // MSV crews (all camos)
    CREW_LIGHTER_SAME_PARENT(rhs_vdv_crew,rhs_vdv_rifleman);                    // VDV crews (all camos), VMF
    CREW_LIGHTER_SAME_PARENT(rhs_pilot_base,rhs_infantry_msv_base);             // VVS pilots, heli pilots (and Serbian air force)
};
