hw.module @reset_async_test_orig(in %clk : i1, in %rst : i1, in %data_in : i4, out output_value : i4) {

    %c1_i4 = hw.constant 1 : i4
    %c0_i4 = hw.constant 0 : i4
    %0 = comb.add %data_in, %c1_i4 : i4
    %1 = seq.to_clock %clk
    %output_value = seq.firreg %0 clock %1 reset async %rst, %c0_i4 : i4
    hw.output %output_value : i4
}

hw.module @reset_async_test_reduced(in %clk : i1, in %rst : i1, in %data_in : i4, out output_value : i4) {
%c1_i4 = hw.constant 1 : i4
    %c0_i4 = hw.constant 0 : i4
    %0 = comb.add %data_in, %c1_i4 : i4
    %1 = seq.to_clock %clk
    %output_value = seq.firreg %0 clock %1 reset async %rst, %c0_i4 : i4
    hw.output %output_value : i4
}

hw.module @miter(in %clk : i1, in %rst : i1, in %data_in : i4, out match : i1, out orig_output_value : i4, out redu_output_value : i4) {
    %orig_output_value = hw.instance "orig" @reset_async_test_orig(clk: %clk: i1, rst: %rst: i1, data_in: %data_in: i4) -> (output_value: i4)
    %redu_output_value = hw.instance "redu" @reset_async_test_reduced(clk: %clk: i1, rst: %rst: i1, data_in: %data_in: i4) -> (output_value: i4)
    %match = comb.icmp eq %orig_output_value, %redu_output_value : i4
    hw.output %match, %orig_output_value, %redu_output_value : i1, i4, i4
}
