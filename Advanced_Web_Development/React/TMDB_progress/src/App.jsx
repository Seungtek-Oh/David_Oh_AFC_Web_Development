import React from 'react';
import { BrowserRouter as Router, Route, Switch } from 'react-router-dom';
import NavBar from './components/NavBar.jsx';
import Results from './components/Results.jsx';
import Error from './components/Error.jsx';
import ThemeProvider from '@mui/material/styles/ThemeProvider';
import Theme from './components/ui/Theme.jsx';

const App = () => {
  // Retrieving the API key from Vite's env variables
  const apiKey = import.meta.env.VITE_TMDB_API_KEY;

  return (
    <ThemeProvider theme={Theme}>
      <Router>
        <NavBar />
        <Switch>
          {/* The API key is passed as a prop to the Results component */}
          <Route path="/" exact render={(props) => <Results {...props} apiKey={apiKey} />} />
          <Route path="/error" component={Error} />
          {/* Add more routes as needed */}
        </Switch>
      </Router>
    </ThemeProvider>
  );
};

export default App;
