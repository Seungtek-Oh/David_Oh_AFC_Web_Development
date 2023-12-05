import React, { useState, useEffect } from "react";
import axios from "axios";
import ImgMediaCard from './Card';
import Grid from '@mui/material/Grid';
import { Card } from "@mui/material";

const Results = ({ apiKey }) => {
  const [movies, setMovies] = useState([]);

  const options = {
    headers: {
      accept: "application/json",
      Authorization: apiKey,
    },
  };

  const getNowPlaying = async () => {
    const res = await axios.get("https://api.themoviedb.org/3/movie/now_playing?language=en-US&page=1",
      { headers: { Authorization: `${apiKey}` } }
    );
    return res.data.results;
  };

  useEffect(() => {
    getNowPlaying()
      .then((data) => {
        console.log(data.results)
        setMovies(data);
      })
      .catch((error) => {
        console.log("Error Message", error);
      });
  }, []);

  return (
    <div>
      {movies.map((e, i) => <ImgMediaCard 
      title={e.title}
      overview={e.overview}
      vote_average={e.vote_average}
      poster_path={e.poster_path} 
      key={i}/>
      )}
    </div>
      // <Grid container spacing={2}>
      //   {movies.map((movie, i) => (
      //     <Grid item xs={12} sm={6} md={4} key={i}>
      //       <ImgMediaCard movie={movie} />
      //     </Grid>
      //   ))}
      // </Grid>
  );
};

export default Results;
