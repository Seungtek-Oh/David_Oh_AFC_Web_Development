import {useState} from "react"

const Wishlist = (props) => {
    // set state
    const [inputValue, setInputValue] = useState("")

    let wishlist = props.list.map((el, i) => {
        return <li key={i}>{el}</li>;
    });

    const handleChange = (event) => {
        // need to get the value
        setInputValue(event.target.value);
        console.log(inputValue)
    };

    const handleSubmit = (event) => {
        event.preventDefault()
        // add value to wishlist
        const wishListItems = [...props.list, inputValue]
        // set the new state
        props.updateList(wishListItems);
        setInputValue("");
    }

    return (
        <>
            <h1>My Wishlist:</h1>
            <ul>{wishlist}</ul>
            <form onSubmit={handleSubmit} method="get">
                <input type="text" 
                placeholder="Enter new birthday wish here..."
                name="newListItem"
                onChange = {handleChange}
                value={inputValue}
                />
                <button type="submit">Submit</button>
            </form>
        </>
    );
};

export default Wishlist;