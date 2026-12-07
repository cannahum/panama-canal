pub struct Queue<T> {
    list_cap_exp: u32,
    list: Vec<Option<T>>,
    stats_size: usize,
    stats_high_watermark: usize,
    index_head: usize,
    index_tail: usize,
}

impl<T> Queue<T> {
    pub fn new() -> Self {
        todo!()
    }
    pub fn enqueue(&mut self, item: T) {
        if self.len() * 10 > self.capacity() * 7 {
            self.resize_queue();
        }
        self.index_tail = (self.index_tail + 1) % self.capacity();
        self.list[self.index_tail] = Some(item);
        self.stats_size += 1;
        if self.stats_size > self.stats_high_watermark {
            self.stats_high_watermark = self.stats_size;
        }
    }
    pub fn dequeue(&mut self) -> Option<T> {
        if self.is_empty() {
            return None;
        }
        let item = self.list[self.index_head];
        self.index_head += 1;
        self.stats_size -= 1;
        return item;
    }
    pub fn peek(&self) -> Option<&T> {
        self.list[self.index_head].as_ref()
    }
    pub fn len(&self) -> usize {
        self.stats_size
    }
    pub fn is_empty(&self) -> bool {
        self.len() == 0
    }
    fn capacity(&self) -> usize {
        1 << self.list_cap_exp
    }
    fn resize_queue(&self) {
        todo!()
    }
}

mod tests {
    use super::*;

    #[test]
    fn new_queue_is_empty() {
        let q: Queue<i32> = Queue::new();
        assert!(q.is_empty());
        assert_eq!(q.len(), 0);
    }

    #[test]
    fn dequeue_on_empty_returns_none() {
        let mut q: Queue<i32> = Queue::new();
        assert_eq!(q.dequeue(), None);
    }

    #[test]
    fn dequeues_in_fifo_order() {
        let mut q: Queue<i32> = Queue::new();
        q.enqueue(1);
        q.enqueue(2);
        q.enqueue(3);
        assert_eq!(q.dequeue(), Some(1));
        assert_eq!(q.dequeue(), Some(2));
        assert_eq!(q.dequeue(), Some(3));
        assert_eq!(q.dequeue(), None);
    }
}
