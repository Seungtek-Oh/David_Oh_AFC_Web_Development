Application Programming Interface
- allowing two different applications/code to talk to each other

Consuming an API
- They (third party) decide on what endpoints to use
- They decide what type of data to send back - i.e. typically JSON or XML
- They decide HOW much data to send back - i.e. One type of data, multiple, millions of things/types of data
- They decide WHAT data to send back - i.e. first name, last name, etc.

Serving/Building an API
- WE decide on what endpoints to use
- WE decide what type of data to send back - i.e. typically JSON or XML
- WE decide HOW much data to send back - i.e. One type of data, multiple, millions of things/types of data
- WE decide WHAT data to send back - i.e. first name, last name, etc.

HTTP Requests
1) Utilize an endpoint
2) If everything is okay, then we need to parse the data. Else, we throw an error.
3) Do something with the parsed data
4) Error handling

<!-- Fetch uses built-in promises -->
fetch(endpoint) // Utilize an endpoint
.then() // If everything is okay, then we need to parse the data. Else, we throw an error.
.then() // Do something with the parsed data
.catch() // Error handling

<!-- Axios uses built-in promises -->
axios(endpoint) // Utilize the endpoint
.then() // If everything is okay, then we need to parse the data, and do something with the parsed data
.then // else throw an error
.catch() // error handling

<!-- Request uses callback functions -->
request(endpoint, (error, data, body) => {
    // If data is okay, then parse and use it
    // Else, handle the error
})

async fetch(endpoint)
await to get data
do something with the data