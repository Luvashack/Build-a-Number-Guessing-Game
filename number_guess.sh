#!/bin/bash

# Variável para facilitar as queries no banco number_guess
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Pede o nome de usuário
echo "Enter your username:"
read USERNAME

# Verifica se o usuário já existe no banco
USER_ROW=$($PSQL "SELECT user_id, games_played, best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_ROW ]]
then
  # Usuário não encontrado -> cria um novo registro
  INSERT_USER_RESULT=$($PSQL "INSERT INTO users(username, games_played, best_game) VALUES('$USERNAME', 0, 0)")
  echo "Welcome, $USERNAME! It looks like this is your first time here."