#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read USERNAME

# Verifica se o usuário já existe
USER_ROW=$($PSQL "SELECT user_id, games_played, best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_ROW ]]
then
  # Usuário novo — insere no banco
  INSERT_USER_RESULT=$($PSQL "INSERT INTO users(username, games_played, best_game) VALUES('$USERNAME', 0, 0)")
  echo "Welcome, $USERNAME! It looks like this is your first time here."
else
  # Usuário existente — pega os dados
  USER_ID=$(echo $USER_ROW | cut -d '|' -f 1)
  GAMES_PLAYED=$(echo $USER_ROW | cut -d '|' -f 2)
  BEST_GAME=$(echo $USER_ROW | cut -d '|' -f 3)
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Gera número secreto entre 1 e 1000
SECRET_NUMBER=$(( ( RANDOM % 1000 ) + 1 ))
GUESSES=0

echo "Guess the secret number between 1 and 1000:"
read GUESS

while true
do
  # Verifica se é inteiro
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    read GUESS
    continue
  fi

  GUESSES=$((GUESSES + 1))

  if [[ $GUESS -eq $SECRET_NUMBER ]]
  then
    echo "You guessed it in $GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"

    # Atualiza games_played e best_game (se for melhor ou primeiro jogo)
    UPDATED_USER=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$USERNAME'")
    CURRENT_GAMES=$(echo $UPDATED_USER | cut -d '|' -f 1)
    CURRENT_BEST=$(echo $UPDATED_USER | cut -d '|' -f 2)

    NEW_GAMES=$((CURRENT_GAMES + 1))

    if [[ $CURRENT_BEST -eq 0 || $GUESSES -lt $CURRENT_BEST ]]
    then
      NEW_BEST=$GUESSES
    else
      NEW_BEST=$CURRENT_BEST
    fi

    $PSQL "UPDATE users SET games_played=$NEW_GAMES, best_game=$NEW_BEST WHERE username='$USERNAME'" > /dev/null

    break
  elif [[ $GUESS -gt $SECRET_NUMBER ]]
  then
    echo "It's lower than that, guess again:"
    read GUESS
  else
    echo "It's higher than that, guess again:"
    read GUESS
  fi
done