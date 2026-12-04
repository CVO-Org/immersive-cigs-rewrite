// Unit class presets for the RHS: GREF officers, militia commanders, saboteurs, crews and pilots (see docs/modders.md, "Unit class presets").
// Officers and saboteurs get a cigar box on top of their faction's cigarettes (cigs_packsExtra[]); crews and pilots a
// lighter instead of their faction's lighters (cigs_lighters[]). Child classes inherit both: the CDF classes carry it
// for their BLUFOR and UN variants, the ChDKZ and TLA ones for the Green Star / _g_ variants. The CDF air force pilots
// inherit the lighter from the CDF crewman.
// The ChDKZ engineer stays out: engineers get no cigars.
// Each class is declared with its real parent (rhsgref_c_troops), or the inheritance breaks. A parent is declared only
// once: later classes with the same parent use the _SAME_PARENT macros.

class CfgVehicles {
    // ------------------------------------------------------------------------ Snipers, spotters and divers: non-smokers (cigs_noCigs), generated - see docs/modders.md
    class rhsgref_hidf_marksman;
    class rhsgref_hidf_sniper: rhsgref_hidf_marksman {
        PVAR(noCigs) = 1;
    };
    class rhsgref_ins_uniform_izlom;
    class rhsgref_ins_sniper: rhsgref_ins_uniform_izlom {
        PVAR(noCigs) = 1;
    };
    class rhsgref_ins_uniform_gorka_y;
    class rhsgref_ins_spotter: rhsgref_ins_uniform_gorka_y {
        PVAR(noCigs) = 1;
    };

    OFFICER_CIGARS(rhsgref_cdf_reg_officer,rhsgref_cdf_reg_rifleman);           // CDF ground forces (and BLUFOR, UN)
    OFFICER_CIGARS(rhsgref_cdf_para_officer,rhsgref_cdf_para_rifleman);         // CDF paratroopers (and BLUFOR)
    OFFICER_CIGARS(rhsgref_cdf_ngd_officer,rhsgref_cdf_ngd_rifleman);           // CDF national guard (and BLUFOR)
    OFFICER_CIGARS(rhsgref_ins_commander,rhsgref_ins_reed);                     // ChDKZ commander (and Green Star)
    OFFICER_CIGARS(rhsgref_ins_squadleader,rhsgref_ins_uniform_specter);        // ChDKZ officer (and Green Star)
    OFFICER_CIGARS(rhsgref_nat_commander,rhsgref_nat_base);                     // Nationalist field commander
    OFFICER_CIGARS(rhsgref_nat_pmil_commander,rhsgref_nat_pmil_rifleman);       // Nationalist paramilitary field commander

    // Saboteurs
    EOD_CIGARS_SAME_PARENT(rhsgref_ins_saboteur,rhsgref_ins_uniform_specter);   // ChDKZ (and Green Star)
    EOD_CIGARS_SAME_PARENT(rhsgref_nat_saboteur,rhsgref_nat_base);              // Nationalists
    EOD_CIGARS_SAME_PARENT(rhsgref_nat_pmil_saboteur,rhsgref_nat_pmil_rifleman);// Nationalist paramilitaries
    EOD_CIGARS(rhsgref_tla_saboteur,rhsgref_tla_para2);                         // TLA (and _g_)

    // Crews and pilots
    CREW_LIGHTER_SAME_PARENT(rhsgref_cdf_reg_crew,rhsgref_cdf_reg_rifleman);    // CDF crews (and BLUFOR, UN), CDF air force pilots
    CREW_LIGHTER_SAME_PARENT(rhsgref_cdf_para_crew,rhsgref_cdf_para_rifleman);  // CDF para crew (and BLUFOR)
    CREW_LIGHTER_SAME_PARENT(rhsgref_cdf_ngd_crew,rhsgref_cdf_ngd_rifleman);    // CDF national guard crew (and BLUFOR)
    CREW_LIGHTER(rhsgref_hidf_crewman,rhsgref_hidf_base);                       // HIDF crew
    CREW_LIGHTER_SAME_PARENT(rhsgref_hidf_helipilot,rhsgref_hidf_base);         // HIDF heli pilot
    CREW_LIGHTER_SAME_PARENT(rhsgref_ins_crew,rhsgref_ins_uniform_specter);     // ChDKZ crew (and Green Star)
    CREW_LIGHTER_SAME_PARENT(rhsgref_ins_pilot,rhsgref_ins_uniform_specter);    // ChDKZ pilot (and Green Star)
    CREW_LIGHTER_SAME_PARENT(rhsgref_nat_crew,rhsgref_nat_base);                // Nationalist crew
    CREW_LIGHTER_SAME_PARENT(rhsgref_nat_pmil_crew,rhsgref_nat_pmil_rifleman);  // Nationalist paramilitary crew
    CREW_LIGHTER_SAME_PARENT(rhsgref_tla_crew,rhsgref_tla_para2);               // TLA crew (and _g_)
};
