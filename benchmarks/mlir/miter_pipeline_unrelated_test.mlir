hw.module @pipeline_unrelated_test_orig(in %clk : i1, in %rst : i1, in %data_in : i4, in %extra_in : i4, out output_value : i4, out unrelated_out : i4) {

    %true = hw.constant true
    %c1_i4 = hw.constant 1 : i4
    %c0_i4 = hw.constant 0 : i4
    %0 = comb.add %data_in, %c1_i4 : i4
    %1 = comb.add %stage1, %c1_i4 : i4
    %2 = comb.add %stage2, %c1_i4 : i4
    %3 = comb.add %extra_in, %c1_i4 : i4
    %4 = comb.xor %rst, %true : i1
    %5 = comb.mux %4, %0, %c0_i4 : i4
    %6 = comb.mux %4, %1, %c0_i4 : i4
    %7 = comb.mux %4, %2, %c0_i4 : i4
    %8 = comb.mux %4, %3, %c0_i4 : i4
    %9 = seq.to_clock %clk
    %stage1 = seq.firreg %5 clock %9 : i4
    %stage2 = seq.firreg %6 clock %9 : i4
    %stage3 = seq.firreg %7 clock %9 : i4
    %unrelated_reg = seq.firreg %8 clock %9 : i4
    hw.output %stage3, %unrelated_reg : i4, i4
}

hw.module @pipeline_unrelated_test_reduced(in %clk : i1, in %rst : i1, in %data_in : i4, in %extra_in : i4, out output_value : i4) {
%true = hw.constant true
    %c1_i4 = hw.constant 1 : i4
    %c0_i4 = hw.constant 0 : i4
    %0 = comb.add %data_in, %c1_i4 : i4
    %1 = comb.add %stage1, %c1_i4 : i4
    %2 = comb.add %stage2, %c1_i4 : i4
    %4 = comb.xor %rst, %true : i1
    %5 = comb.mux %4, %0, %c0_i4 : i4
    %6 = comb.mux %4, %1, %c0_i4 : i4
    %7 = comb.mux %4, %2, %c0_i4 : i4
    %9 = seq.to_clock %clk
    %stage1 = seq.firreg %5 clock %9 : i4
    %stage2 = seq.firreg %6 clock %9 : i4
    %stage3 = seq.firreg %7 clock %9 : i4
    hw.output %stage3 : i4
}

hw.module @miter(in %clk : i1, in %rst : i1, in %data_in : i4, in %extra_in : i4, out match : i1, out orig_output_value : i4, out redu_output_value : i4) {
    %orig_output_value, %orig_unrelated_out = hw.instance "orig" @pipeline_unrelated_test_orig(clk: %clk: i1, rst: %rst: i1, data_in: %data_in: i4, extra_in: %extra_in: i4) -> (output_value: i4, unrelated_out: i4)
    %redu_output_value = hw.instance "redu" @pipeline_unrelated_test_reduced(clk: %clk: i1, rst: %rst: i1, data_in: %data_in: i4, extra_in: %extra_in: i4) -> (output_value: i4)
    %match = comb.icmp eq %orig_output_value, %redu_output_value : i4
    hw.output %match, %orig_output_value, %redu_output_value : i1, i4, i4
}
