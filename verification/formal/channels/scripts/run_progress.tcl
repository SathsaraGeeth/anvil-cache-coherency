read_file -f CHANNEL_FILELIST
set_top CHANNEL_TOP
create_clock i_clk
set_reset i_rst_n -active_low
set_engine pdr
set_max_depth 80
prove accepted_item_eventually_leaves
