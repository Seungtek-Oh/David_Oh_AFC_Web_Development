/* the below confirms jQuery specifically is connected, not just JavaScript. Just a helpful habit to validate the connection.
    $(document).ready(console.log("Hello")) */

/* Below is the 'READ' functionality during our CRUD process
    When the document loads, data is hard-coded in HTML */

/* Below is the 'UPDATE' functionality during our CRUD process.
    adds or removes completed class when user clicks */

/* Notes below:
    we add 'li' so we can specifically have the click function for that list. Without it, then the function will apply to the entire 'ul' instead.
    toggleClass will remove the line-through and color made from the CSS rules. Therefore, it is the "toggleClass" toggling the function.
    function() means it is an 'annonymous' function */

$('ul').on('click', 'li', function(){
    $(this).toggleClass('completed');
});


/* Below is the 'DELETE' functionality during our CRUD process.

Below is bad, because it will delete the entire 'ul'. Additionally, clicking anywhere in the 'ul' will delete it. It isn't specified.
$('ul').on('click', function(){
    $(this).remove();
})
Instead, do the below */

// Add span. The span is the child of the 'li'. Adding .parent instead will remove the li.

$('ul').on('click', "span", function(){
    $(this).parent().remove();
})

/* Below is the 'CREATE' functionality during our CRUD process.
    Whatever object you pass in the function, it needs to be the same. 
    It can be named whatever you want as long as it is reused. 13 is the return key
    Additionally, adding the trim will remove all spaces left and right of the value inputted
    Remember, if both event and value is true, then its TRUE. 
    If it doesn't exist, then its FALSE.. it won't have to 'activate' the function. */

$('input').keypress(function(event){
    //we'll add stuff below. Use let instead of var because var is static. This is getting the item.
    let listItem = $(this).val().trim()
    if(event.which===13 && listItem) {
        
        /*  For Lab 4, we use a form. Instead of a keypress, we could a buttonOnClick or EventListener.
            Build out the row with uppend and/or prepend. Use <tr> and <td></td> </tr> instead of ul or li. */

        /* grab the ul
           .append will add new the list item under the user list */
        $("ul").append(
           ` <li>
                ${listItem}
                <span><i class="fa-solid fa-trash-can"></i></span>
            </li>`
        )
        $(this).val("")
    }
});