# Loaded only when mruby is built with USE_YK (see tasks/mrblib.rake).

class Array
  alias __c_initialize initialize

  # Array#initialize is the C function mrb_ary_init.
  # It loops over the elements and calls mrb_yield for each one:
  #
  #   mrb_vm_exec          interpreter running the code that calls Array.new
  #     mrb_ary_init       C loop over the elements
  #       mrb_yield        call per element
  #         mrb_vm_run
  #           mrb_vm_exec  nested run of the interpreter loop
  #
  # yk cannot trace across C calls, so the loop in mrb_ary_init is not traced.
  # With the loop in Ruby, the block body runs in mrb_vm_exec, so a yk can trace
  # it.
  def initialize(size = 0, obj = nil, &blk)
    return __c_initialize(size, obj, &blk) unless blk && size.kind_of?(Integer)
    __c_initialize(size)  # sets the length (nil-filled)
    n = self.size
    i = 0
    while i < n
      self[i] = yield i
      i += 1
    end
    self
  end
end
