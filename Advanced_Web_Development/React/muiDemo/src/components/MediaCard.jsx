import * as React from 'react';
import { Card, CardActions, CardContent, CardMedia, Button, Typography } from '@mui/material';
import iguana from "../assets/iguana.jpeg";
import { green } from '@mui/material/colors';


export default function MediaCard() {
    const color = green[400];
    const theStyles = {
        maxWidth: 345,
        boxShadow: `3px 3px 5px ${color}`
    }
    
  return (
    <Card sx={theStyles}>
      <CardMedia
        sx={{ height: 400 }}
        image={iguana}
        title="green iguana"
      />
      <CardContent>
        <Typography gutterBottom variant="h5" component="div">
          Lizard
        </Typography>
        <Typography variant="body2" color={color}>
          Lizards are a widespread group of squamate reptiles, with over 6,000
          species, ranging across all continents except Antarctica
        </Typography>
      </CardContent>
      <CardActions>
        <Button size="small">Share</Button>
        <Button size="small">Learn More</Button>
      </CardActions>
    </Card>
  );
}
