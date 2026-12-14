hw.module @multi_clock_test_orig(in %clk_a : i1, in %clk_b : i1, in %data_in : i4, out out_a : i4, out out_b : i4) {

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

hw.module @multi_clock_test_reduced(in %clk_a : i1, in %clk_b : i1, in %data_in : i4, out out_a : i4) {
%c1_i4 = hw.constant 1 : i4
    %0 = comb.add %data_in, %c1_i4 : i4
    %1 = seq.to_clock %clk_a
    %out_a = seq.firreg %0 clock %1 : i4
    hw.output %out_a : i4
}

hw.module @miter(in %clk_a : i1, in %clk_b : i1, in %data_in : i4, out match : i1, out orig_out_a : i4, out redu_out_a : i4) {
    %orig_out_a, %orig_out_b = hw.instance "orig" @multi_clock_test_orig(clk_a: %clk_a: i1, clk_b: %clk_b: i1, data_in: %data_in: i4) -> (out_a: i4, out_b: i4)
    %redu_out_a = hw.instance "redu" @multi_clock_test_reduced(clk_a: %clk_a: i1, clk_b: %clk_b: i1, data_in: %data_in: i4) -> (out_a: i4)
    %match = comb.icmp eq %orig_out_a, %redu_out_a : i4
    hw.output %match, %orig_out_a, %redu_out_a : i1, i4, i4
}
