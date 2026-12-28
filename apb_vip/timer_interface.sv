interface timer_if(input logic pclk);
	logic dbg_mode;
	logic tim_int;
	logic pwm_int;
	logic pwm_out;

	clocking mon_cb @(posedge pclk);
		default input #1step;
		input dbg_mode;
		input tim_int;
		input pwm_int;
		input pwm_out;
	endclocking
endinterface
