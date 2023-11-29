import {Button, Stack} from '@mui/material';

const App = () => {

  return (
    <>
      <h1>MUI Forms Demo</h1>
      <Button variant="contained" color="success" sx={{ml:5}}>
        Success
      </Button>
      <Button variant="contained" color="error">
        Error
      </Button>
      <MediaCard />
    </>
  );
};

export default App;