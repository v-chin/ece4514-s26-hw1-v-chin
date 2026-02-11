`timescale 1ns/1ps

module mult_tb;

   localparam N = 32;
   localparam MAX_VAL = 2**N - 1;

   localparam NUM_RANDOM_TRIALS = 50000;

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
      if (N == 8) begin
         $display("Routine 1: 8-Bit Mutiplication");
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
         
         // --- TEST MULTIPLICATION BY 0 and 1 --- //
         for (int i = 0; i < 2; i++) begin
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

         // --- TEST MULTIPLICATION BY MAX_VAL --- //
         for (int i = 0; i <= MAX_VAL; i++) begin
            wait(!busy);

            @(negedge clk);
            assert(product == a * b)
               tests_passed++;
            else
               $error("TEST FAILED: %0d * %0d != %0d", a, b, product);
               
            @(negedge clk);
            a = i;
            b = MAX_VAL;
            start = '1;

            @(negedge clk);
            start = '0;
         end

         wait(!busy);

         @(negedge clk);
         assert(product == a * b)
            tests_passed++;
         else
            $error("TEST FAILED: %0d * %0d != %0d", a, b, product);
            
         @(negedge clk);
         a = MAX_VAL;
         b = MAX_VAL;
         start = '1;

         @(negedge clk);
         start = '0;

         // --- TEST RANDOM MULTIPLICATION --- //
         for (int i = 0; i < NUM_RANDOM_TRIALS; i++) begin
            wait(!busy);

            @(negedge clk);
            assert(product == a * b)
               tests_passed++;
            else
               $error("TEST FAILED: %0d * %0d != %0d", a, b, product);
               
            @(negedge clk);
            a = $urandom();
            b = $urandom();
            start = '1;

            @(negedge clk);
            start = '0;
         end
         assert (tests_passed == 3*(MAX_VAL+1) + NUM_RANDOM_TRIALS + 1)
            $display("ALL %d TESTS PASSED", tests_passed);
         else
            $error("TESTS PASSED: %d | TESTS FAILED: %d", tests_passed, 3*(MAX_VAL+1) + NUM_RANDOM_TRIALS + 1 - tests_passed);
      end
      $stop;
   end

   endmodule
