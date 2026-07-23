import DataStructures
import Testing

@Test func queueDequeuesInFIFOOrder() {
  var q = Queue<Int>()
  q.enqueue(1)
  q.enqueue(2)
  q.enqueue(3)

  #expect(q.dequeue() == 1)
  #expect(q.dequeue() == 2)
  #expect(q.dequeue() == 3)
}

@Test func dequeueOnEmptyQueueReturnsNil() {
  var q = Queue<Int>()
  #expect(q.dequeue() == nil)
}
