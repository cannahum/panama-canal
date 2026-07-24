import DataStructures
import Testing

@Test func stackPopsInLIFOOrder() {
  var stack = Stack<Int>()
  stack.push(1)
  stack.push(2)
  stack.push(3)

  #expect(stack.pop() == 3)
  #expect(stack.pop() == 2)
  #expect(stack.pop() == 1)
  #expect(stack.pop() == nil)
}
