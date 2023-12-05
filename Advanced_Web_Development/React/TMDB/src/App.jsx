import "./App.css"
import Error from "./components/Error";
import NavBar from "./components/NavBar";
import React from 'react';
import Results from "./components/Results";
import { Routes, Route, BrowserRouter as Router } from "react-router-dom";
import ThemeProvider from '@mui/material/styles/ThemeProvider';
import Theme from "./components/Theme";

const App = () => {

  const apiKey = import.meta.env.VITE_TMDB_TOKEN;

  return (
    <>
    {/* <ThemeProvider theme={<Theme/>}> */}
      <NavBar />
      <Router>
        <Routes>
          <Route path="/" element={<Results apiKey={apiKey} />} />
          <Route path="/movie" element={<Results />} />
          <Route path="*" element={<Error />} />
          <Route path="/search/movie" element={<Results />} />
        </Routes>
      </Router>
    {/* </ThemeProvider> */}
    </>
  );
};

export default App;

