#! /bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"
echo "Enter your username:"
read USERNAME
USERNAME_RESULT=$($PSQL "SELECT username FROM users WHERE username = '$USERNAME'")
if [[ -z $USERNAME_RESULT ]]
then
  USER_INSERT=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
  echo -e "\nWelcome, $USERNAME! It looks like this is your first time here."
else
  GAMES_PLAYED=$($PSQL "SELECT games_played FROM users WHERE username = '$USERNAME'")
  BEST_GAME=$($PSQL "SELECT best_game FROM users WHERE username = '$USERNAME'")
  echo -e "\nWelcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
i=1
echo -e "\nGuess the secret number between 1 and 1000:"
read NUMBER
while [[ true ]]
do
  if [[ ! $NUMBER =~ ^[0-9]+$ ]]
  then
    echo -e "\nThat is not an integer, guess again:"
    read NUMBER
    continue
  elif [[ $NUMBER == $SECRET_NUMBER ]]
  then
    echo -e "\nYou guessed it in $i tries. The secret number was $SECRET_NUMBER. Nice job!"
    GAMES_PLAYED=$($PSQL "SELECT games_played FROM users WHERE username = '$USERNAME'")
    ((GAMES_PLAYED++))
    GAMES_PLAYED_CHANGE=$($PSQL "UPDATE users SET games_played = $GAMES_PLAYED WHERE username = '$USERNAME'")
    BEST_GAME=$($PSQL "SELECT best_game FROM users WHERE username = '$USERNAME'")
    if [[ -z $BEST_GAME || $BEST_GAME -gt $i ]]
    then
      BEST_GAME_CHANGE=$($PSQL "UPDATE users SET best_game = $i WHERE username = '$USERNAME'")
    fi
    break
  elif [[ $NUMBER -lt $SECRET_NUMBER ]]
  then
    echo -e "\nIt's higher than that, guess again:"
  else
    echo -e "\nIt's lower than that, guess again:"
  fi
  read NUMBER
  ((i++))
done
