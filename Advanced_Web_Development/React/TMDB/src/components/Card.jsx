import * as React from "react";
import Card from "@mui/material/Card";
import CardActions from "@mui/material/CardActions";
import CardContent from "@mui/material/CardContent";
import CardMedia from "@mui/material/CardMedia";
import Rating from "@mui/material/Rating";
import Typography from "@mui/material/Typography";
import defaultImage from "../assets/default-poster.jpg";

export default function ImgMediaCard({
  title,
  overview,
  vote_average,
  poster_path,
  defaultPoster = defaultImage
}) {

  const imageSrc = poster_path ? `https://image.tmdb.org/t/p/w500${poster_path}` : defaultPoster;

  return (
    <Card sx={{ 
      maxWidth: 630, 
      margin: 'auto',
      marginBottom: 5, 
      boxShadow: 3
    }}>
      <CardMedia
        component="img"
        alt="movie poster"
        height="auto"
        width="auto"
        image={imageSrc}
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
