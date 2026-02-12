`timescale 1ns/1ps

module mult_tb;

   localparam N = 16;
   localparam MAX_VAL = 2**N - 1;

   localparam NUM_EDGE_CASES = 3;
   localparam NUM_RANDOM_TRIALS = 50000;
   logic [N-1:0] EDGE_TEST_CASE_VALUES [NUM_EDGE_CASES] = '{0, 1, MAX_VAL};

   logic clk;
   logic reset_n;
   logic start;
   logic [N-1:0] a;
   logic [N-1:0] b;
   logic [N*2-1:0] product;
   logic busy;

   int tests_passed = '0;

   mult #(.N(N)) mult0(.clk(clk),
                       .reset_n(reset_n),
                       .start(start),
                       .a(a),
                       .b(b),
                       .product(product),
                       .busy(busy)
                      );
	
   // TODO

   // --- CLOCK GENERATION --- //
   initial begin
      clk = '0;
      forever begin
         #50ns clk = ~clk;
      end
   end

   // --- INITIALIZE DEVICE SYSTEM --- //
   initial begin
      reset_n = '1;
      #25ns;
      reset_n = '0;
      @(posedge clk);
      #25ns;
      reset_n = '1;
   end

   // --- TEST SEQUENCE --- //
   initial begin
      a     = '0;
      b     = '0;
      start = '0;
      repeat (4) begin
         @(posedge clk);
      end
      // -- TEST 8-BITS -- //
      if (N == 16) begin
         $display("Routine 2: 16-Bit Mutiplication");
         for (int i = 0; i <= MAX_VAL; i++) begin
            for (int j = 0; j <= MAX_VAL; j++) begin
               wait(!busy);

               @(negedge clk);
               assert(product == a * b)
                  tests_passed++;
               else
                  $error("TEST FAILED: %0d * %0d != %0d", a, b, product);
                  
               @(negedge clk);
               a = i;
               b = j;
               start = '1;

               @(negedge clk);
               start = '0;
            end
         end
         assert (tests_passed == 2**(2*N))
            $display("ALL %d TESTS PASSED", tests_passed);
         else
            $error("TESTS PASSED: %d | TESTS FAILED: %d", tests_passed, 2**(2*N) - tests_passed);
      end
      else begin
         if (N == 16)
            $display("Routine 2: 16-Bit Multiplication");
         else if (N == 32)
            $display("Routine 3: 32-Bit Multiplication");
         
         // --- TEST EDGE CASES (MULTIPLICATION BY 0, 1, MAX_VAL) --- //
         for (int i = 0; i < NUM_EDGE_CASES; i++) begin
            wait(!busy);

            @(negedge clk);
            assert(product == a * b)
               tests_passed++;
            else
               $error("TEST FAILED: %0d * %0d != %0d", a, b, product);
               
            @(negedge clk);
            a = MAX_VAL;
            b = EDGE_TEST_CASE_VALUES[i];
            start = '1;

            @(negedge clk);
            start = '0;
         end
         
         // --- TEST EVERY MULTIPLYING BITS IN EVERY POSSIBLE POSITION --- //
         for (int i = 0; i < N; i++) begin
            wait(!busy);

            @(negedge clk);
            assert(product == a * b)
               tests_passed++;
            else
               $error("TEST FAILED: %0d * %0d != %0d", a, b, product);
               
            @(negedge clk);
            a = N'($urandom());
            b = 1'b1 << i;
            start = '1;

            @(negedge clk);
            start = '0;
         end

         // --- TEST RANDOM MULTIPLICATION --- //
         repeat(NUM_RANDOM_TRIALS) begin
            wait(!busy);

            @(negedge clk);
            assert(product == a * b)
               tests_passed++;
            else
               $error("TEST FAILED: %0d * %0d != %0d", a, b, product);
               
            @(negedge clk);
            a = N'($urandom());
            b = N'($urandom());
            start = '1;

            @(negedge clk);
            start = '0;
         end
         assert (tests_passed == NUM_RANDOM_TRIALS + 3 + N)
            $display("ALL %d TESTS PASSED", tests_passed);
         else
            $error("TESTS PASSED: %d | TESTS FAILED: %d", tests_passed, NUM_RANDOM_TRIALS + 3 + N - tests_passed);
      end
      $stop;
   end

endmodule
