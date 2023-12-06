import "./App.css";
import Error from "./components/Error";
import Home from "./components/Home";
import NavBar from "./components/NavBar";
import React from "react";
import Results from "./components/Results";
import { BrowserRouter as Router, Routes, Route } from "react-router-dom";
import { ThemeProvider } from "@mui/material/styles";
import theme from "./components/ui/Theme";

const App = () => {
  const apiKey = import.meta.env.VITE_TMDB_TOKEN;

  return (
    <>
      <div className="App">
        <div className="content">
          <ThemeProvider theme={theme}>
            <Router>
              <NavBar />
              <Routes>
                <Route path="/" element={<Home />} />
                <Route
                  path="/now-playing"
                  element={<Results apiKey={apiKey} />}
                />
                <Route path="*" element={<Error />} />
                <Route
                  path="/search/movie"
                  element={<Results apiKey={apiKey} />}
                />
              </Routes>
            </Router>
          </ThemeProvider>
        </div>
      </div>
    </>
  );
};

export default App;
