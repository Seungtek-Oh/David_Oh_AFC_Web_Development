import {useState} from 'react';

const App = () => {
  let initialData = {
    fname: "",
    lname: "",
    age: 0,
  };

  const [data, setData] = useState(initialData);

  const handleChange = (event) => {
    console.log(event.target.name)
    setData({...data, [event.target.name]:event.target.value})
  }

  const handleSubmit = (event) => {
    event.preventDefault()
    console.log(data)
  }

  return (
    <>
    <h1>Form Demo</h1>
    <form onSubmit="{handleSubmit}">
      <label htmlFor="">
        First Name:
      <input 
      type="text" 
      name="fname" 
      id="" 
      minLength="2"
      maxLength="5"
      required
      onChange={handleChange}
      value={data.fname}
      />
      </label>
      <label htmlFor="">
        Last Name:
      <input 
      type="text" 
      name="lname" 
      id="" 
      required
      onChange={handleChange}
      value={data.lname}
      />
      </label>
      <label htmlFor="">
        Age:
      <input 
      type="number" 
      name="age" 
      id="" 
      min="1"
      max="5" 
      onChange={handleChange}
      value={data.age}
      />
      </label>
    <button type="submit">Submit</button>
      </form>
      </>
  )
}

export default App;