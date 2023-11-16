const FavoriteFoods = (props) => {

    let results = props.garfieldFavorites.map((el, i) => {
        return <li key={i}>{el}</li>
    })
    return (
        <>
            <h1>Garfield's Favorite Foods:</h1>
            <ul>
                {results}
            </ul>
        </>
    );
}

export default FavoriteFoods;