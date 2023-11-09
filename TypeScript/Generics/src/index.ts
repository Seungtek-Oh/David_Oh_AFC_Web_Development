// Generics allow us to write code now BUT define the data types later
// Note: queues and stacks are terminology different
// We are going over a basic queue structure

class Queue<T> {
    private elements: T[];

    constructor() {
        this.elements = []
    }
// newElement: T adds this to the queue
// unshift adds object to the left ; shift removes element from the left
    public add = (newElement: T) => this.elements.unshift(newElement);
// this will remove the element from the queue: i.e. it will hold to use 'T' or undefined
// push adds elements to the right ; pop removes the element from the right
    public remove = (): T | undefined => this.elements.pop();
// view the item; void returns nothing if nothing is there
    public view = (): void => console.log(this.elements);
// expect to return a number
    public count = (): number => this.elements.length;
}

// now we need to actually use the Queue
let stringQueue = new Queue<string>()
// different example
// we have methods already created above
let numberQueue = new Queue<number>()
stringQueue.add("dog")
stringQueue.view()
stringQueue.add("cat")
stringQueue.view()
stringQueue.add("bird")
stringQueue.view()
stringQueue.remove()
stringQueue.view()
console.log(`There are ${stringQueue.count()} elements left in our queue.`)