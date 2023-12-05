import React from 'react';
import { Card as MuiCard, CardMedia, CardContent, Typography } from '@mui/material';

const Card = ({ movie }) => {
  const posterUrl = movie.poster_path
    ? `https://image.tmdb.org/t/p/w500${movie.poster_path}`
    : './assets/default-poster.jpg'; // Replace with your default image path

  return (
    <MuiCard>
      <CardMedia
        component="img"
        height="140"
        image={posterUrl}
        alt={movie.title}
      />
      <CardContent>
        <Typography gutterBottom variant="h5" component="div">
          {movie.title}
        </Typography>
        <Typography variant="body2" color="text.secondary">
          {movie.overview}
        </Typography>
        {/* Add more movie details here */}
      </CardContent>
    </MuiCard>
  );
};

export default Card;
