module {
  hw.module @multi_clock_test(in %clk_a : i1, in %clk_b : i1, in %data_in : i4, out out_a : i4, out out_b : i4) {
    %c2_i4 = hw.constant 2 : i4
    %c1_i4 = hw.constant 1 : i4
    %0 = comb.add %data_in, %c1_i4 : i4
    %1 = seq.to_clock %clk_a
    %out_a = seq.firreg %0 clock %1 : i4
    %2 = comb.add %data_in, %c2_i4 : i4
    %3 = seq.to_clock %clk_b
    %out_b = seq.firreg %2 clock %3 : i4
    hw.output %out_a, %out_b : i4, i4
  }
}
