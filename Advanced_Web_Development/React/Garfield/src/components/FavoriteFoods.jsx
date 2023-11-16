const FavoriteFoods = (props) => {

    let results = props.favorites.map((el, i) => {
        return <li key={i}>{el}</li>
    })

    return (
        <>
            <h1>Reasons why I am learning:</h1>
            <ul>
                {results}
            </ul>
        </>
    )
}

export default FavoritesFoods;