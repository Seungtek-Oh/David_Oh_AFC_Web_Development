// $(document).ready(console.log("Connected"))

// $("h1").text("I am the Header")
// $("h1").eq(2).text("I am the last header");
// or
// $("h1").last().text("I am the last header");

// let result = $("h1").eq(1).text();
// console.log(result);

$("button").on("click", (e) => {
    e.preventDefault();
    // do something which is "get values from the form"
    let value1 = $("#likes").val();
    let value2 = $("#dislikes").val();

    
    // display value in browser
    $("p span").eq(0).text(value1)
    $("p span").eq(1).text(value2)
    // above reads: select all "span" at the 0 or first part between "span" and then insert text.

    // (re)set values
    $("#likes").val("");
    $("#dislikes").val("");

});