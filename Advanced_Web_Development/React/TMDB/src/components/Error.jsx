import React from "react";
import { Typography } from "@mui/material";
import ErrorImage from '../assets/error.jpg';

const Error = () => {
  return (
    <div>
    <Typography variant="h4" color="error" align="center">
      Something went wrong. Please search again or click My Movie App.
    </Typography>
    <img src={ ErrorImage } alt="Error Image" align="center" height={780} width={1200}/>
    </div>
  );
};

export default Error;
