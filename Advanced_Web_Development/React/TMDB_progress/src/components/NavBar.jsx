import React, { useState } from 'react';
import { AppBar, Toolbar, Typography, InputBase, IconButton } from '@mui/material';
import SearchIcon from '@mui/icons-material/Search'; // Ensure correct import of SearchIcon
import { useNavigate } from 'react-router-dom';

const NavBar = () => {
  const [searchQuery, setSearchQuery] = useState('');
  const navigate = useNavigate();

  const handleSearchChange = (event) => {
    setSearchQuery(event.target.value);
  };

  const handleSearch = (event) => {
    // Check for 'Enter' key or button click event
    if (event.key === 'Enter' || event.type === 'click') {
      console.log('Search:', searchQuery); // Logging the search query
      navigate('/results', { state: { query: searchQuery } }); // Navigate to the results page with the search query
      setSearchQuery(''); // Reset the search field
    }
  };

  return (
    <AppBar position="sticky">
      <Toolbar>
        <Typography variant="h6" noWrap sx={{ flexGrow: 1 }}>
          TMDB
        </Typography>
        <div>
          <InputBase
            placeholder="Search movies…"
            inputProps={{ 'aria-label': 'search' }}
            value={searchQuery}
            onChange={handleSearchChange}
            onKeyPress={handleSearch}
          />
          <IconButton
            aria-label="search"
            onClick={handleSearch}
          >
            <SearchIcon />
          </IconButton>
        </div>
      </Toolbar>
    </AppBar>
  );
};

export default NavBar;