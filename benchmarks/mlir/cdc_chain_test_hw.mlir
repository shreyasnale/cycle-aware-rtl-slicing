module {
  hw.module @cdc_chain_test(in %clk_a : i1, in %clk_b : i1, in %data_in : i4, out output_value : i4) {
    %c1_i4 = hw.constant 1 : i4
    %0 = comb.add %data_in, %c1_i4 : i4
    %1 = seq.to_clock %clk_b
    %reg_b = seq.firreg %0 clock %1 : i4
    %2 = comb.add %reg_b, %c1_i4 : i4
    %3 = seq.to_clock %clk_a
    %reg_a = seq.firreg %2 clock %3 : i4
    hw.output %reg_a : i4
  }
}
