const express = require('express')
const app = express()
const port = process.env.PORT || 3000
const pokemon = require('pokemon');


// 1. "/" root route with response: "I am the Pokemon root route"
app.get("/", (req, res) => {
    res.send(("I am the Pokemon root route."))
})

// 2. "/pokemon" and send back a response of a random pokemon.
app.get("/pokemon", (req, res) => {
    res.send(pokemon.random());
})

// 3. "/dex" and send back a response that is an array of 5 Pokemon - representing our Pokedex
app.get("/dex", (req, res) => {

    let pokemonArray = []
    for (let i = 0; i < 5; i++) {
    pokemonArray.push(pokemon.random());
    }
    res.send(pokemonArray);
});

// 4. "/pokemon/dex" and send back a response that is an array of 5 Pokemon BUT each element is an object that includes the following in the doc
function randomNumber(min, max) {
    return Math.floor(Math.random() * (max - min) + min);
}

app.get("/pokemon/dex", (req, res) => {

    let pokemonCharacter = []
    for (let i = 0; i < 5; i++) {

    pokemonCharacter.push({pokemon: pokemon.random(), attack: randomNumber(50, 150), defense: randomNumber(0, 100)})
    }
    res.send(pokemonCharacter);
});

// 5. "/battle" will send back a "winner" and a "loser" between two Pokemon.
app.get('/battle', (req, res) => {
    const pokemon1 = {
      name: pokemon.random(),
      attack: Math.floor(Math.random() * 100),
      defense: Math.floor(Math.random() * 100),
    };
    const pokemon2 = {
      name: pokemon.random(),
      attack: Math.floor(Math.random() * 100),
      defense: Math.floor(Math.random() * 100),
    };
  
    let winner, loser;
  
    if (pokemon1.attack - pokemon2.defense > pokemon2.attack - pokemon1.defense) {
      winner = pokemon1;
      loser = pokemon2;
    } else {
      winner = pokemon2;
      loser = pokemon1;
    }
  
    const resultString = `And the winner is ${winner.name} with an attack of ${winner.attack} and a defense of ${winner.defense} versus ${loser.name} who has an attack of ${loser.attack} and a defense of ${loser.defense}`;
  
    res.send(resultString);
  });


app.listen(port, ()=> console.log('Basic server with routing on port ${port}'));
