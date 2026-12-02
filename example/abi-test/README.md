# ABI Test

This is for checking that the custom ABI is being used properly:

The `doit` function should receive its arguments in registers instead
of on the stack. Particularly, data registers should be used for its
integer arguments, and address registers for its pointer arguments.
Its return value, being a pointer, should be returned in an address
register instead of a data register.

The division in `_start` should result in a call to `__divsi3` being
emitted, and it should take its arguments on the stack instead of in
registers; this is done for compatibility with the hand-written
assembly helpers, which were not designed with the new ABI in mind.
