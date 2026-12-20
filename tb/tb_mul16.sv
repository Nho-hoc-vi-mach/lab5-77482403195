`timescale 1ns/1ps
// =============================================================
// Testbench Lab 5 cho mul16 - KHUNG. Sinh vien viet cac phan TODO
// theo tung buoc cua tai lieu Lab 5. Chay: make sim TB_TOP=tb_mul16
// =============================================================
module tb_mul16;
    localparam int W    = 16;
    localparam int N    = 300;   // so phep nhan ngau nhien
    localparam int MAXQ = 16;    // so o cua hang doi ket qua mong doi

    logic           clk = 0;
    logic           rst;
    logic           req_valid, req_ready;
    logic [W-1:0]   a, b;
    logic           resp_valid, resp_ready;
    logic [2*W-1:0] p;

    int          errors = 0;
    int          n_gui  = 0;     // so yeu cau da duoc nhan (driver dem)
    int          n_nhan = 0;     // so ket qua da nhan (scoreboard dem)
    int unsigned r;

    mul16 #(.W(W)) dut (
        .clk(clk), .rst(rst),
        .req_valid(req_valid), .req_ready(req_ready), .a(a), .b(b),
        .resp_valid(resp_valid), .resp_ready(resp_ready), .p(p)
    );

    always #5 clk = ~clk;   // chu ky 10 ns

    // ---------- Driver ----------
    // Dat a, b, req_valid = 1 roi giu nguyen den canh len co req_ready = 1.
    task automatic gui(input logic [W-1:0] x, input logic [W-1:0] y);
        // TODO (buoc 2)
	a = x;
	b = y;
	req_valid = 1'b1;
	
	@(posedge clk);
	while (!req_ready) @(posedge clk);
	
	#1;
	req_valid = 1'b0;
	
	r = $urandom;
	a = r[15:0];
	b = r[31:16];
	
	n_gui = n_gui + 1;
    endtask

    task automatic nghi(input int k);
        repeat (k) @(posedge clk);
        if (k > 0) #1;
    endtask

    // ---------- Backpressure ----------
        int unsigned r_bp;

    always @(negedge clk) begin
        r_bp = $urandom;
        resp_ready = (r_bp[1:0] != 2'b00);
    end

    // ---------- Scoreboard, kiem tra giao thuc, do phu ----------
    logic [2*W-1:0] exp_q [0:MAXQ-1];   // hang doi vong: ket qua mong doi
    int             wr = 0, rd = 0;     // vi tri ghi, vi tri doc



    logic prev_stall = 0;
    logic [2*W-1:0] prev_p;
    logic prev_rst = 0;
    logic waiting_resp = 0;
    int age = 0;
        // ---------- Functional Coverage ----------
    int cov_bp = 0;
    int cov_cho = 0;
    int cov_b15 = 0;
    int cov_zero = 0;
    int cov_max = 0;
 
    always @(posedge clk) begin
	    if (!rst) begin
	// A4: Kiem tra trang thai sau reset
        if (prev_rst) begin
            if (req_ready !== 1'b1 ||
                resp_valid !== 1'b0) begin
                errors = errors + 1;
                $display("LOI A4 t=%0t: reset sai", $time);
            end
        end

        prev_rst = rst;

        if (rst) begin
            prev_stall = 0;
            waiting_resp = 0;
            age = 0;
        end
	// A1: Giu ket qua khi backpressure
        if (prev_stall && (!resp_valid || p !== prev_p)) begin
            errors = errors + 1;
            $display("LOI A1 t=%0t: khong giu ket qua", $time);
        end

        // A2: Khong dong thoi ready va valid
        if (req_ready && resp_valid) begin
            errors = errors + 1;
            $display("LOI A2 t=%0t: sai giao thuc", $time);
        end

        prev_stall = resp_valid && !resp_ready;
        prev_p = p;
	
	// Functional Coverage
        if (resp_valid && !resp_ready)
            cov_bp = cov_bp + 1;

        if (req_valid && !req_ready)
            cov_cho = cov_cho + 1;

        if (req_valid && req_ready) begin
            if (b[W-1])
                cov_b15 = cov_b15 + 1;

            if (a == '0 || b == '0)
                cov_zero = cov_zero + 1;

            if (a == {W{1'b1}} && b == {W{1'b1}})
                cov_max = cov_max + 1;
        end
	// A3: Kiem tra do tre W chu ky
        if (waiting_resp) begin
            age = age + 1;

            if (resp_valid) begin
                if (age != W + 1) begin
                    errors = errors + 1;
                    $display("LOI A3 t=%0t: sai do tre, age=%0d",
                             $time, age);
                end
                waiting_resp = 0;
            end
            else if (age == W + 1) begin
                errors = errors + 1;
                $display("LOI A3 t=%0t: ket qua qua muon", $time);
                waiting_resp = 0;
            end
        end

        if (req_valid && req_ready) begin
            waiting_resp = 1;
            age = 0;
        end


    // TODO (buoc 2): khoi always @(posedge clk) - nhan yeu cau, nhan ket qua, so sanh
    if (resp_valid && resp_ready) begin
    if (rd == wr) begin
        errors = errors + 1;
        if (errors <= 10)
            $display("LOI t=%0t: ket qua thua", $time);
    end
    else begin
        if (p !== exp_q[rd % MAXQ]) begin
            errors = errors + 1;
            if (errors <= 10)
                $display("LOI t=%0t: ket qua thu %0d p=0x%h, mong doi 0x%h",
                         $time, rd + 1, p, exp_q[rd % MAXQ]);
        end
        rd = rd + 1;
    end
    n_nhan = n_nhan + 1;
end



    if (req_valid && req_ready) begin

    // Tính trước đáp án và lưu vào ô nhớ
    exp_q[wr % MAXQ] = {{W{1'b0}}, a} * {{W{1'b0}}, b};

    // Chuyển vị trí ghi sang ô tiếp theo
    wr = wr + 1;
    end
    end

end
    // TODO (buoc 4): kiem tra giao thuc A1-A4 (trong cung khoi always)
    // TODO (buoc 5): dem do phu (trong cung khoi always)

    // ---------- Chuong trinh chinh ----------
    int t;
    initial begin
        $dumpfile("sim/dump.vcd");
        $dumpvars(0, tb_mul16);
        rst = 1; req_valid = 0; a = '0; b = '0;
        repeat (3) @(posedge clk);
        #1;
        rst = 0;

        gui(16'd13,    16'd11);
        gui(16'd0,     16'd0);
        gui(16'd1,     16'd1);
        gui(16'hFFFF,  16'hFFFF);
        gui(16'h8000,  16'd2);
        gui(16'd3,     16'h8001);
        gui(16'd12345, 16'd0);
        gui(16'd0,     16'hFFFF);
        repeat (N) begin
            r = $urandom;
            if (r[1:0] == 2'b00) nghi(int'(r[3:2]));   // 1/4 so lan nghi 0..3 chu ky
            r = $urandom;
            gui(r[15:0], r[31:16]);
        end

        // cho nhan het ket qua, toi da 2000 chu ky
        t = 0;
        while (n_nhan < n_gui && t < 2000) begin
            @(posedge clk);
            t = t + 1;
        end

        // TODO (buoc 5): in do phu va bao loi neu thieu
	$display("========== FUNCTIONAL COVERAGE ==========");
        $display("cov_bp   = %0d", cov_bp);
        $display("cov_cho  = %0d", cov_cho);
        $display("cov_b15  = %0d", cov_b15);
        $display("cov_zero = %0d", cov_zero);
        $display("cov_max  = %0d", cov_max);

        if (cov_bp == 0 || cov_cho == 0 ||
            cov_b15 == 0 || cov_zero == 0 ||
            cov_max == 0) begin
            errors = errors + 1;
            $display("LOI: chua du do phu chuc nang");
        end
        else begin
            $display("COVERAGE: DAT 5/5");
        end


	if (n_gui != N + 8) begin
            errors = errors + 1;
            $display("LOI: driver moi gui %0d/%0d yeu cau", n_gui, N + 8);
        end
        if (n_nhan != n_gui) begin
            errors = errors + 1;
            $display("LOI: gui %0d yeu cau, nhan %0d ket qua", n_gui, n_nhan);
        end
        if (errors == 0) $display("PASS: tb_mul16 %0d/%0d phep nhan dung", n_nhan, n_gui);
        else             $display("FAIL: tb_mul16 co %0d loi", errors);
        $finish;
    end

    // Chong treo
    initial begin
        #2000000;
        $display("FAIL: het thoi gian (gui %0d, nhan %0d)", n_gui, n_nhan);
        $finish;
    end
endmodule
