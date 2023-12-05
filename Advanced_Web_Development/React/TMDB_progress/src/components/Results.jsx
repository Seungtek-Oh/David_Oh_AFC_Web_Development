import React, { useState, useEffect } from 'react';
import axios from 'axios';
import Card from './Card';
import Grid from '@mui/material/Grid';

const Results = ({ apiKey }) => {
  const [movies, setMovies] = useState([]);

  useEffect(() => {
    const fetchMovies = async () => {
      try {
        const response = await axios.get('https://api.themoviedb.org/3/movie/now_playing', {
          params: {
            api_key: apiKey,
          },
        });
        setMovies(response.data.results);
      } catch (error) {
        // You could navigate to an error route or set an error state here
        console.error('Error fetching movies:', error);
      }
    };

    fetchMovies();
  }, [apiKey]);

  return (
    <Grid container spacing={2}>
      {movies.map((movie) => (
        <Grid item xs={12} sm={6} md={4} key={movie.id}>
          <Card movie={movie} />
        </Grid>
      ))}
    </Grid>
  );
};

export default Results;