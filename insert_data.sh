#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

#limpiar bases de datos
CLEAN_DB=$($PSQL " TRUNCATE TABLE games,teams RESTART IDENTITY")

#variables de almacenamiento
#TEAMS=""
#GAMES=""

#lectura games.csv
while IFS=',' read -r YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS || [[ -n "$YEAR" ]]
  do  
    #detectar el país
    INSERT_TEAMS=$($PSQL "INSERT INTO TEAMS(name) VALUES('$WINNER'),('$OPPONENT') ON CONFLICT (name) DO NOTHING")
    #reviso si lo tengo en la base de datos !!consulta
    WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'")
    OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'")
    #genero la lista con lo que se insertará
    GAMES="$GAMES('$YEAR','$ROUND',$WINNER_ID,$OPPONENT_ID,'$WINNER_GOALS','$OPPONENT_GOALS'),"

  done < <(tail -n +2 games.csv)
#insertar Games
GAMES="${GAMES%,}"
#echo $GAMES
INSERT_GAMES=$($PSQL "INSERT INTO games(year,round,winner_id,opponent_id,winner_goals,opponent_goals) VALUES $GAMES")

