// Generics allow us to write code now BUT define the data types later
// Note: queues and stacks are terminology different
// We are going over a basic queue structure
class Queue {
    elements;
    constructor() {
        this.elements = [];
    }
    // newElement: T adds this to the queue
    // unshift adds object to the left ; shift removes element from the left
    add = (newElement) => this.elements.unshift(newElement);
    // this will remove the element from the queue: i.e. it will hold to use 'T' or undefined
    // push adds elements to the right ; pop removes the element from the right
    remove = () => this.elements.pop();
    // view the item; void returns nothing if nothing is there
    view = () => console.log(this.elements);
    // expect to return a number
    count = () => this.elements.length;
}
// now we need to actually use the Queue
let stringQueue = new Queue();
// different example
// we have methods already created above
let numberQueue = new Queue();
stringQueue.add("dog");
stringQueue.view();
stringQueue.add("cat");
stringQueue.view();
stringQueue.add("bird");
stringQueue.view();
stringQueue.remove();
stringQueue.view();
console.log(`There are ${stringQueue.count()} elements left in our queue.`);
