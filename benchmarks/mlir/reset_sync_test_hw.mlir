module {
  hw.module @reset_sync_test(
      in %clk : i1,
      in %rst : i1,
      in %data_in : i4,
      out output_value : i4
  ) {
    %c0 = hw.constant 0 : i4
    %c1 = hw.constant 1 : i4

    %next = comb.add %data_in, %c1 : i4
    %clk_wire = seq.to_clock %clk

    %reg = seq.firreg %next clock %clk_wire reset sync %rst, %c0 : i4

    hw.output %reg : i4
  }
}
