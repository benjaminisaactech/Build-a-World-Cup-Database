#!/bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

# 1. Limpiar las tablas
echo $($PSQL "TRUNCATE TABLE games, teams")

# 2. Leer el CSV
cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  # 3. Omitir la cabecera
  if [[ $YEAR != "year" ]]
  then
    
    # --- 4. INSERTAR EQUIPOS ---
    # Sigue siendo necesario para asegurar que existan
    
    # CONSULTA 1: Insertar ganador (si no existe)
    INSERT_WINNER_RESULT=$($PSQL "INSERT INTO teams(name) VALUES('$WINNER') ON CONFLICT(name) DO NOTHING")
    
    # CONSULTA 2: Insertar oponente (si no existe)
    INSERT_OPPONENT_RESULT=$($PSQL "INSERT INTO teams(name) VALUES('$OPPONENT') ON CONFLICT(name) DO NOTHING")

    # --- 5. INSERTAR PARTIDO (LA FORMA EFICIENTE) ---
    # En lugar de usar $WINNER_ID y $OPPONENT_ID,
    # usamos una sub-consulta (SELECT ...) para obtener el ID
    # en la misma consulta de INSERT.
    
    # CONSULTA 3: Insertar el partido
    INSERT_GAME_RESULT=$($PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($YEAR, '$ROUND', (SELECT team_id FROM teams WHERE name='$WINNER'), (SELECT team_id FROM teams WHERE name='$OPPONENT'), $WINNER_GOALS, $OPPONENT_GOALS)")
    
    # (Opcional) Imprimir confirmación
    if [[ $INSERT_GAME_RESULT == "INSERT 0 1" ]]
    then
      echo "Inserted game: $YEAR $ROUND"
    fi
  fi
done