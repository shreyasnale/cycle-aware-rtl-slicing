module {
  hw.module @multi_reg_converge_test(in %clk : i1, in %rst : i1, in %data_a : i4, in %data_b : i4, in %data_c : i4, in %extra_in : i4, out output_value : i4, out unrelated_out : i4) {
    %true = hw.constant true
    %c1_i4 = hw.constant 1 : i4
    %c0_i4 = hw.constant 0 : i4
    %0 = comb.add %extra_in, %c1_i4 : i4
    %1 = comb.xor %rst, %true : i1
    %2 = comb.mux %1, %data_a, %c0_i4 : i4
    %3 = comb.mux %1, %data_b, %c0_i4 : i4
    %4 = comb.mux %1, %data_c, %c0_i4 : i4
    %5 = comb.mux %1, %0, %c0_i4 : i4
    %6 = seq.to_clock %clk
    %reg_a = seq.firreg %2 clock %6 : i4
    %reg_b = seq.firreg %3 clock %6 : i4
    %reg_c = seq.firreg %4 clock %6 : i4
    %unrelated_reg = seq.firreg %5 clock %6 : i4
    %7 = comb.add %reg_a, %reg_b, %reg_c : i4
    hw.output %7, %unrelated_reg : i4, i4
  }
}
