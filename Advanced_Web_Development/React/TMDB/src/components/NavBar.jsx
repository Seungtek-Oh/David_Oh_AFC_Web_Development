import React from "react";
import {
  AppBar,
  Toolbar,
  Typography,
  Button,
  InputBase,
  Box,
  IconButton,
} from "@mui/material";
import { Search as SearchIcon } from "@mui/icons-material";
// import { useNavigate } from 'react-router-dom';

const MyAppBar = () => {
  const [searchValue, setSearchValue] = React.useState("");
  // const navigate = useNavigate();

  const handleSearchChange = (event) => {
    setSearchValue(event.target.value);
  };

  const handleSearchSubmit = (event) => {
    event.preventDefault();
    // Add search logic here
    console.log("Search:", searchValue);
  };

  // const handleHomeClick = () => {
  //   navigate('/');
  // };

  return (
    <AppBar position="static">
      <Toolbar>
        <Button color="inherit" onClick={() => console.log("Button 1 clicked")}>
          My Movie App
        </Button>
        <Button color="inherit" onClick={() => console.log("Button 2 clicked")}>
          Now Playing
        </Button>
        <Typography variant="h6" component="div" sx={{ flexGrow: 1 }}>
          TMDB Movie App
        </Typography>
        <Box sx={{ display: "flex", alignItems: "center" }}>
          <Box sx={{ position: "relative", marginRight: 2 }}>
            <InputBase
              placeholder="Search…"
              inputProps={{ "aria-label": "search" }}
              value={searchValue}
              onChange={handleSearchChange}
              sx={{
                color: "inherit",
                "& .MuiInputBase-input": {
                  padding: 1,
                  paddingLeft: `calc(1em + ${(theme) => theme.spacing(4)})`,
                  transition: (theme) => theme.transitions.create("width"),
                  width: "100%",
                  [(theme) => theme.breakpoints.up("sm")]: {
                    width: "12ch",
                    "&:focus": {
                      width: "20ch",
                    },
                  },
                },
              }}
            />
            <IconButton
              onClick={handleSearchSubmit}
              sx={{ position: "absolute", right: 0, top: 0, color: "inherit" }}
            >
              <SearchIcon />
            </IconButton>
          </Box>
        </Box>
      </Toolbar>
    </AppBar>
  );
};

export default MyAppBar;
