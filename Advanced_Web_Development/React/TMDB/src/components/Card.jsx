import * as React from "react";
import Card from "@mui/material/Card";
import CardActions from "@mui/material/CardActions";
import CardContent from "@mui/material/CardContent";
import CardMedia from "@mui/material/CardMedia";
import Rating from "@mui/material/Rating";
import Typography from "@mui/material/Typography";

export default function ImgMediaCard({
  title,
  overview,
  vote_average,
  poster_path,
}) {
  
  return (
    <Card sx={{ 
      maxWidth: 750, 
      margin: 'auto', // Centering the card
      marginBottom: 10, // Bottom margin for spacing between cards
      boxShadow: 3, // Optional: adding some shadow for better aesthetics
    }}>
      <CardMedia
        component="img"
        alt="movie poster"
        height="auto"
        width="auto"
        image={`https://image.tmdb.org/t/p/w500/${poster_path}`}
      />
      <CardContent>
        <Typography gutterBottom variant="h5" component="div">
          {title}
        </Typography>
        <Typography 
          variant="body2" 
          color="text.secondary">
          {overview}
        </Typography>
      </CardContent>
      <CardActions>
        <Rating
          name="half-rating-read"
          defaultValue={vote_average}
          precision={0.1}
          max={10}
          readOnly
        />
      </CardActions>
    </Card>
  );
}
