import "../App.css";
import React from "react";
import { ThemeProvider } from "@mui/material/styles";
import theme from "../components/ui/Theme";
import poster from "../assets/default-poster.jpg";

const Home = () => {

  return (
    <>
      <div className="App">
        <div className="content">
          <ThemeProvider theme={theme}>
              <h1>Welcome to the TMDB App Site!</h1>
              <h2>
                Here, you can find what is currently playing in most major
                theaters in the United States.
              </h2>
              <h3>
                Please navigate the website using the top buttons and/or search
                bar to find a movie for you!
              </h3>
              <img src={poster} alt="Default Poster" />
              <h4>
                Woah! You have reached the bottom of the page. Please scroll
                back up to see your options.
              </h4>
          </ThemeProvider>
        </div>
      </div>
    </>
  );
};

export default Home;
