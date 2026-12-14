module {
  hw.module private @child(in %data_in : i4, out result : i4) {
    %c1_i4 = hw.constant 1 : i4
    %0 = comb.add %data_in, %c1_i4 : i4
    hw.output %0 : i4
  }
  hw.module @top(in %data_in : i4, out output_value : i4) {
    %child_inst.result = hw.instance "child_inst" @child(data_in: %data_in: i4) -> (result: i4)
    hw.output %child_inst.result : i4
  }
}
