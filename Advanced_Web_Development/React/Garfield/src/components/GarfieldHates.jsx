const GarfieldHates = (props) => {

    let results = props.garfieldHates.map((el, i) => {
        return <li key={i}>{el}</li>
    })

    return (
        <>
            <h1>Things that Garfield hates</h1>
            <ul>
                {results}
            </ul>
        </>
    )
}

export default GarfieldHates;