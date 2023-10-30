const {TMDB_TOKEN} = process.env // This processes the TMDB Token in the self-created env file with the API token

exports.url = 'https://api.themoviedb.org/3/movie/now_playing?language=en-US&page=1';

exports.options = {
  method: 'GET',
  headers: {
    accept: 'application/json',
    Authorization: TMDB_TOKEN, // Add a .env file to hide confidential information
  },
};
