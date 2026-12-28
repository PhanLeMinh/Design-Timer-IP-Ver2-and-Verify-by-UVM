set_clock_latency -source -early -min -rise  -0.0363053 [get_ports {sys_clk}] -clock sys_clk 
set_clock_latency -source -early -min -fall  -0.0365917 [get_ports {sys_clk}] -clock sys_clk 
set_clock_latency -source -late -min -rise  -0.0363053 [get_ports {sys_clk}] -clock sys_clk 
set_clock_latency -source -late -min -fall  -0.0365917 [get_ports {sys_clk}] -clock sys_clk 
