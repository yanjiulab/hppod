#include <concurrentqueue/concurrentqueue.h>
#include <iostream>

int main() {
  moodycamel::ConcurrentQueue<int> q;
  q.enqueue(7);

  int value = 0;
  if (q.try_dequeue(value)) {
    std::cout << "demo_concurrentqueue: " << value << std::endl;
  }
  return 0;
}
