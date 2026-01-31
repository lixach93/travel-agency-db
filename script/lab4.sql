--------------------------------------------------
-- Очистка старых объектов
--------------------------------------------------
DROP TABLE IF EXISTS ttt_board;
DROP TABLE IF EXISTS ttt_state;

--------------------------------------------------
-- Таблица игрового поля
-- Каждая строка = одна клетка
--------------------------------------------------
CREATE TABLE ttt_board (
                           x INT CHECK (x BETWEEN 1 AND 3),
                           y INT CHECK (y BETWEEN 1 AND 3),
                           val CHAR(1),
                           PRIMARY KEY (x, y)
);

--------------------------------------------------
-- Таблица состояния игры
--------------------------------------------------
CREATE TABLE ttt_state (
                           id INT PRIMARY KEY CHECK (id = 1),
                           next_symbol CHAR(1),
                           game_over BOOLEAN,
                           result TEXT
);

--------------------------------------------------
-- Начало новой игры
--------------------------------------------------
CREATE OR REPLACE FUNCTION NewGame()
    RETURNS TEXT AS $$
BEGIN
    DELETE FROM ttt_board;
    DELETE FROM ttt_state;

    INSERT INTO ttt_board (x, y, val)
    SELECT i, j, NULL
    FROM generate_series(1,3) i,
         generate_series(1,3) j;

    INSERT INTO ttt_state
    VALUES (1, 'X', FALSE, NULL);

    RETURN 'New game started. X goes first.';
END;
$$ LANGUAGE plpgsql;

--------------------------------------------------
-- Следующий ход
--------------------------------------------------
CREATE OR REPLACE FUNCTION NextMove(px INT, py INT)
    RETURNS TEXT AS $$
DECLARE
    cur_symbol CHAR(1);
    winner CHAR(1);
    filled_cells INT;
    board_text TEXT := '';
    i INT;
BEGIN
    -- Проверка: игра уже закончена
    IF (SELECT game_over FROM ttt_state WHERE id = 1) THEN
        RETURN (SELECT result FROM ttt_state WHERE id = 1);
    END IF;

    -- Проверка координат
    IF px NOT BETWEEN 1 AND 3 OR py NOT BETWEEN 1 AND 3 THEN
        RETURN 'Invalid coordinates.';
    END IF;

    -- Проверка занятости клетки
    IF (SELECT val FROM ttt_board WHERE x = px AND y = py) IS NOT NULL THEN
        RETURN 'Cell already occupied.';
    END IF;

    -- Текущий символ
    SELECT next_symbol INTO cur_symbol FROM ttt_state WHERE id = 1;

    -- Делаем ход
    UPDATE ttt_board
    SET val = cur_symbol
    WHERE x = px AND y = py;

    --------------------------------------------------
    -- Проверка победы
    --------------------------------------------------
    winner := NULL;

    -- Ряды
    FOR i IN 1..3 LOOP
            SELECT val INTO winner
            FROM ttt_board
            WHERE x = i
            GROUP BY val
            HAVING COUNT(*) = 3 AND COUNT(val) = 3;

            IF winner IS NOT NULL THEN EXIT; END IF;
        END LOOP;

    -- Столбцы
    IF winner IS NULL THEN
        FOR i IN 1..3 LOOP
                SELECT val INTO winner
                FROM ttt_board
                WHERE y = i
                GROUP BY val
                HAVING COUNT(*) = 3 AND COUNT(val) = 3;

                IF winner IS NOT NULL THEN EXIT; END IF;
            END LOOP;
    END IF;

    -- Диагонали
    IF winner IS NULL THEN
        SELECT val INTO winner
        FROM ttt_board
        WHERE (x, y) IN ((1,1),(2,2),(3,3))
        GROUP BY val
        HAVING COUNT(*) = 3 AND COUNT(val) = 3;

        IF winner IS NULL THEN
            SELECT val INTO winner
            FROM ttt_board
            WHERE (x, y) IN ((1,3),(2,2),(3,1))
            GROUP BY val
            HAVING COUNT(*) = 3 AND COUNT(val) = 3;
        END IF;
    END IF;

    -- Если есть победитель
    IF winner IS NOT NULL THEN
        UPDATE ttt_state
        SET game_over = TRUE,
            result = 'Player ' || winner || ' wins!';
        RETURN 'Player ' || winner || ' wins!';
    END IF;

    --------------------------------------------------
    -- Проверка ничьей
    --------------------------------------------------
    SELECT COUNT(*) INTO filled_cells FROM ttt_board WHERE val IS NOT NULL;

    IF filled_cells = 9 THEN
        UPDATE ttt_state
        SET game_over = TRUE,
            result = 'Draw!';
        RETURN 'Draw!';
    END IF;

    -- Смена игрока
    UPDATE ttt_state
    SET next_symbol = CASE WHEN cur_symbol = 'X' THEN 'O' ELSE 'X' END;

    --------------------------------------------------
    -- Возврат состояния поля
    --------------------------------------------------
    FOR i IN 1..3 LOOP
            board_text := board_text ||
                          (SELECT string_agg(COALESCE(val,'.'), ' ' ORDER BY y)
                           FROM ttt_board WHERE x = i) || E'\n';
        END LOOP;

    RETURN board_text;
END;
$$ LANGUAGE plpgsql;
