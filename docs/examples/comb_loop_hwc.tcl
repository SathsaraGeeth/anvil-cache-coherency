read_file -f comb_loop_file.f
set_top comb_loop
set_engine pdr
set_formal_task safety
set_max_depth 2
prove signal_converges
