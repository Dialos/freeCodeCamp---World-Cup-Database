#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.


echo -e "\n🏆 Inserting data from games.csv...\n"

# Read CSV file line by line, skipping the header
cat games.csv | while IFS="," read -r YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  # Skip the header line
  if [[ $YEAR != "year" && -n $YEAR ]]
  then
    # Trim spaces (in case some fields have trailing spaces)
    WINNER=$(echo "$WINNER" | xargs)
    OPPONENT=$(echo "$OPPONENT" | xargs)

    # === Insert WINNER if not exists ===
    TEAM_ID=$($PSQL "SELECT team_id FROM teams WHERE name='${WINNER//\'/\'\'}'")
    if [[ -z $TEAM_ID ]]
    then
      INSERT_TEAM=$($PSQL "INSERT INTO teams(name) VALUES('${WINNER//\'/\'\'}')")
      if [[ $INSERT_TEAM == "INSERT 0 1" ]]
      then
        echo "Inserted into teams: $WINNER"
      fi
    fi

    # === Insert OPPONENT if not exists ===
    TEAM_ID=$($PSQL "SELECT team_id FROM teams WHERE name='${OPPONENT//\'/\'\'}'")
    if [[ -z $TEAM_ID ]]
    then
      INSERT_TEAM=$($PSQL "INSERT INTO teams(name) VALUES('${OPPONENT//\'/\'\'}')")
      if [[ $INSERT_TEAM == "INSERT 0 1" ]]
      then
        echo "Inserted into teams: $OPPONENT"
      fi
    fi

    # === Insert GAME result ===
    INSERT_GAME_RESULT=$($PSQL "
      INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals)
      VALUES(
        $YEAR,
        '$ROUND',
        (SELECT team_id FROM teams WHERE name='${WINNER//\'/\'\'}'),
        (SELECT team_id FROM teams WHERE name='${OPPONENT//\'/\'\'}'),
        $WINNER_GOALS,
        $OPPONENT_GOALS
      );
    ")

    if [[ $INSERT_GAME_RESULT == "INSERT 0 1" ]]
    then
      echo "Inserted into games: $YEAR - $ROUND ($WINNER vs $OPPONENT)"
    fi
  fi
done

echo -e "\n✅ Import complete!"