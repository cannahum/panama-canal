struct StandardOutput: TextOutputStream {
  mutating func write(_ string: String) {
    Swift.print(string, terminator: "")
  }
}
