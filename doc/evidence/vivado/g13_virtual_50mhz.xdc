# Virtual 50 MHz reference for standalone combinational block timing.
create_clock -name VIRTUAL_50MHZ -period 20.000
set_input_delay -clock VIRTUAL_50MHZ 0.000 [all_inputs]
set_output_delay -clock VIRTUAL_50MHZ 0.000 [all_outputs]
