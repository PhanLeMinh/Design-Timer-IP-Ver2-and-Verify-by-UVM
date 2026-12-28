set_clock_latency -source -early -max -rise  -0.106907 [get_ports {sys_clk}] -clock sys_clk 
set_clock_latency -source -early -max -fall  -0.108387 [get_ports {sys_clk}] -clock sys_clk 
set_clock_latency -source -late -max -rise  -0.106907 [get_ports {sys_clk}] -clock sys_clk 
set_clock_latency -source -late -max -fall  -0.108387 [get_ports {sys_clk}] -clock sys_clk 
