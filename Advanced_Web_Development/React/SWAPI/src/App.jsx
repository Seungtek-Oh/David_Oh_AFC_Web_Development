import React, { useState } from 'react';
import axios from 'axios';
import Table from './components/Table';
import './App.css';

function App() {
  const [data, setData] = useState([]);
  const [showTable, setShowTable] = useState(false);

  const handleSubmit = () => {
    axios.get('https://swapi.dev/api/people')
      .then(response => {
        setData(response.data.results);
        setShowTable(true);
      })
      .catch(error => console.error('Error fetching data:', error));
  };

  const handleReset = () => {
    setData([]);
    setShowTable(false);
  };

  return (
    <div className="App">
      <div className="content">
        <h1>SWAPI</h1>
        <h2>The Star Wars API</h2>
        <button className="submitButton" onClick={handleSubmit}>Submit</button>
        <button className="resetButton" onClick={handleReset}>Reset</button>
        {showTable && <Table data={data} />}
      </div>
    </div>
  );
}

export default App;
