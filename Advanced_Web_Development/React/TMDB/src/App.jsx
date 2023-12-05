import "./App.css";
import Error from "./components/Error";
import NavBar from "./components/NavBar";
import React from "react";
import Results from "./components/Results";
import { Routes, Route, BrowserRouter as Router } from "react-router-dom";
import { ThemeProvider } from "@mui/material/styles";
import theme from "./components/ui/Theme";

const App = () => {
  const apiKey = import.meta.env.VITE_TMDB_TOKEN;

  return (
    <>
      <div className="App">
        <div className="content">
          <ThemeProvider theme={theme}>
            <NavBar />
            <Router>
              <Routes>
                <Route path="/" />
                <Route path="/movie" element={<Results apiKey={apiKey} />} />
                <Route path="*" element={<Error />} />
                <Route path="/search/movie" element={<Results />} />
              </Routes>
            </Router>
          </ThemeProvider>
        </div>
      </div>
    </>
  );
};

export default App;
