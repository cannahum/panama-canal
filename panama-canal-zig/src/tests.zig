const std = @import("std");
const ds = @import("datastructures");

// Pull the module into the test graph so its `test` blocks are discovered.
test "load datastructures" {
    _ = ds; // touch to silence "unused import" in some setups
}
