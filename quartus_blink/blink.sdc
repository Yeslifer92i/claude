# ===================================================================
#  blink.sdc - Contraintes de timing (Synopsys Design Constraints)
# ===================================================================

# Horloge d'entree 50 MHz -> periode 20 ns.
# Adapte la periode si ton oscillateur n'est pas a 50 MHz.
create_clock -name clk_50 -period 20.000 [get_ports {clk}]

# Derive les incertitudes d'horloge (PLL, etc.)
derive_clock_uncertainty

# Les E/S du clignotant ne sont pas critiques en timing : on relache
# les contraintes d'entree/sortie pour eviter des faux warnings.
set_false_path -from [get_ports {rst_n}] -to *
set_false_path -from * -to [get_ports {led[*]}]
