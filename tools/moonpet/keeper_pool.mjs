export class KeeperPool {
  constructor(size = 3) {
    if (!Number.isInteger(size) || size < 1 || size > 16) {
      throw new Error("keeper pool size must be between 1 and 16");
    }
    this.size = size;
    this.active = 0;
    this.queue = [];
    this.completed = 0;
  }

  run(task) {
    return new Promise((resolve, reject) => {
      this.queue.push({ task, resolve, reject });
      this.#drain();
    });
  }

  stats() {
    return {
      size: this.size,
      active: this.active,
      queued: this.queue.length,
      completed: this.completed,
    };
  }

  #drain() {
    while (this.active < this.size && this.queue.length > 0) {
      const work = this.queue.shift();
      this.active += 1;
      Promise.resolve()
        .then(work.task)
        .then(work.resolve, work.reject)
        .finally(() => {
          this.active -= 1;
          this.completed += 1;
          this.#drain();
        });
    }
  }
}
