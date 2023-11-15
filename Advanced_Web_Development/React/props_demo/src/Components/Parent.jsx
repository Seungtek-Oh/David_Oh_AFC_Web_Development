import Child from "./Child";

const Parent = (props) => {
    let { father, mother } = props;

    return (
        <>
        <h1>I am the Parent Component</h1>
        <p>
            My parents are: {mother} and {father}
            </p>
        <Child myChildren={["Joe", "Gooder"]} />
        </>
    );
};

// Hey, I am ready to go.
export default Parent;
