module {
  hw.module @fsm_unrelated_test(in %clk : i1, in %rst : i1, in %start : i1, in %extra_in : i4, out state : i2, out unrelated_out : i4) {
    %true = hw.constant true
    %c1_i4 = hw.constant 1 : i4
    %c1_i2 = hw.constant 1 : i2
    %c0_i2 = hw.constant 0 : i2
    %false = hw.constant false
    %0 = comb.icmp ceq %state, %c0_i2 : i2
    %1 = comb.concat %false, %start : i1, i1
    %2 = comb.icmp ceq %state, %c1_i2 : i2
    %3 = comb.concat %2, %false : i1, i1
    %4 = comb.xor %rst, %true : i1
    %5 = comb.or %0, %rst : i1
    %6 = comb.mux %5, %c0_i2, %3 : i2
    %7 = comb.and %0, %4 : i1
    %8 = comb.mux %7, %1, %6 : i2
    %9 = seq.to_clock %clk
    %state = seq.firreg %8 clock %9 : i2
    %10 = comb.add %extra_in, %c1_i4 : i4
    %unrelated_out = seq.firreg %10 clock %9 : i4
    hw.output %state, %unrelated_out : i2, i4
  }
}
