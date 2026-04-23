#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.
cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  # saltar primera linea
  if [[ $YEAR != "year" ]]
  then
    # insertar winner si no existe
    WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'" | xargs)
    if [[ -z $WINNER_ID ]]
    then
    $PSQL "INSERT INTO teams(name) VALUES('$WINNER')"
    WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'" | xargs)
    fi

    # insertar opponent si no existe
    OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'" | xargs)
    if [[ -z $OPPONENT_ID ]]
    then
    $PSQL "INSERT INTO teams(name) VALUES('$OPPONENT')"
    OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'" | xargs)
    fi

    # chequeo de si game existe
   GAME_EXISTS=$($PSQL "
    SELECT game_id 
    FROM games 
    WHERE year=$YEAR 
    AND round='$ROUND' 
    AND winner_id=$WINNER_ID 
    AND opponent_id=$OPPONENT_ID
   ")

    # insertar partido si no existe
   if [[ -z $GAME_EXISTS ]]
    then
      $PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $WINNER_GOALS, $OPPONENT_GOALS)"
    fi
  fi
done