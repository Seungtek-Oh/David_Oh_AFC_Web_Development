import "./App.css"

const App = () => {

  // A lot of stuff can happen here.
  const theStyles = {
    color: "red",
    fontSize: "38px"
  }

  return (
    // div becomes the parent element
    // below is called a fragment - no default styling or browser default(?)
    <>
      <h1 style={theStyles}>My First App</h1>
      <h1 className="doggy">My Second line</h1>
    </>
  );
};

export default App;