#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read USERNAME

# Buscar datos del usuario - Traemos el username de la BD por si acaso
USER_DATA=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_DATA ]]
then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  INSERT_USER=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
else
  # Usamos una forma de lectura más estricta para evitar espacios
  echo "$USER_DATA" | while IFS="|" read GAMES_PLAYED BEST_GAME
  do
    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  done
fi

# Generar número secreto
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
TRIES=0
echo "Guess the secret number between 1 and 1000:"

while true
do
  read GUESS

  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  else
    TRIES=$(( $TRIES + 1 ))
    
    if [[ $GUESS -eq $SECRET_NUMBER ]]
    then
      echo "You guessed it in $TRIES tries. The secret number was $SECRET_NUMBER. Nice job!"
      
      # Actualizar juegos jugados
      UPDATE_GAMES=$($PSQL "UPDATE users SET games_played = games_played + 1 WHERE username = '$USERNAME'")
      
      # Obtener mejor juego actual
      CURRENT_BEST=$($PSQL "SELECT best_game FROM users WHERE username = '$USERNAME'")
      
      # Si es el primer juego o es un nuevo récord
      if [[ -z $CURRENT_BEST || $TRIES -lt $CURRENT_BEST ]]
      then
        UPDATE_BEST=$($PSQL "UPDATE users SET best_game = $TRIES WHERE username = '$USERNAME'")
      fi
      break
    elif [[ $GUESS -gt $SECRET_NUMBER ]]
    then
      echo "It's lower than that, guess again:"
    else
      echo "It's higher than that, guess again:"
    fi
  fi
done