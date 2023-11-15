const Child = (props) => {

    // let results = props.myChildren.map(el =>{
    //     return <li>{el}</li>
    // })

    return (
        <h1>I am the Child Component: {props.myChildren}</h1>
    )
}

export default Child;
