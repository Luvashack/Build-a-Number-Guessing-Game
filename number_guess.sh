#!/bin/bash

# Variável para facilitar as queries no banco number_guess
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Pede o nome de usuário
echo "Enter your username:"
read USERNAME

# Verifica se o usuário já existe no banco
USER_ROW=$($PSQL "SELECT user_id, games_played, best_game FROM users WHERE username='$USERNAME'")