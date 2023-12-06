import React, { useState, useEffect } from "react";
import axios from "axios";
import ImgMediaCard from './Card';
import { useLocation, useNavigate } from 'react-router-dom';

const Results = ({ apiKey }) => {
  const [movies, setMovies] = useState([]);
  const location = useLocation();

  const getNowPlaying = async () => {
    const res = await axios.get("https://api.themoviedb.org/3/movie/now_playing?language=en-US&page=1",
      { headers: { Authorization: `${apiKey}` } }
    );
    return res.data.results;
  };

  const searchMovies = async (query) => {
    const res = await axios.get(`https://api.themoviedb.org/3/search/movie?query=${query}&language=en-US&page=1`,
      { headers: { Authorization: `${apiKey}` } }
    );
    return res.data.results;
  };

  const navigate = useNavigate();

  // useEffect(() => {
  //   const queryParams = new URLSearchParams(location.search);
  //   const query = queryParams.get('query');
  
  //   if (query) {
  //     searchMovies(query)
  //       .then((data) => setMovies(data))
  //       .catch((error) => {
  //         console.error("Error fetching search results", error);
  //         navigate('./Error.jsx');
  //       });
  //   } else {
  //     getNowPlaying()
  //       .then((data) => setMovies(data))
  //       .catch((error) => {
  //         console.error("Error fetching now playing movies", error);
  //         navigate('./Error.jsx');
  //       });
  //   }
  // }, [location, navigate]);
  
  useEffect(() => {
    const queryParams = new URLSearchParams(location.search);
    const query = queryParams.get('query');
  
    const fetchMovies = async () => {
      try {
        let data;
        if (query) {
          data = await searchMovies(query);
        } else {
          data = await getNowPlaying();
        }
  
        if (data.length === 0) {
          navigate('/error'); // Replace '/error' with the correct route path for Error.jsx
        } else {
          setMovies(data);
        }
      } catch (error) {
        console.error("Error fetching movies", error);
        navigate('/error'); // Replace '/error' with the correct route path for Error.jsx
      }
    };
  
    fetchMovies();
  }, [location, navigate]);  


  return (
    <div>
      {movies.map((e, i) => <ImgMediaCard 
      title={e.title}
      overview={e.overview}
      vote_average={e.vote_average}
      poster_path={e.poster_path} 
      key={i}
      onChange={e.handleSearch}/>
      )}
    </div>
  );
};

export default Results;
