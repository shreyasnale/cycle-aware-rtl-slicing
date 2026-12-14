hw.module @multi_clock_test(in %clk_a : i1, in %clk_b : i1, in %data_in : i4, out out_a : i4) {
    %c1_i4 = hw.constant 1 : i4
    %0 = comb.add %data_in, %c1_i4 : i4
    %1 = seq.to_clock %clk_a
    %out_a = seq.firreg %0 clock %1 : i4
    hw.output %out_a : i4
}
