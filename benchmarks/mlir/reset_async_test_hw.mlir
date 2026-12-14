module {
  hw.module @reset_async_test(in %clk : i1, in %rst : i1, in %data_in : i4, out output_value : i4) {
    %c1_i4 = hw.constant 1 : i4
    %c0_i4 = hw.constant 0 : i4
    %0 = comb.add %data_in, %c1_i4 : i4
    %1 = seq.to_clock %clk
    %output_value = seq.firreg %0 clock %1 reset async %rst, %c0_i4 : i4
    hw.output %output_value : i4
  }
}
