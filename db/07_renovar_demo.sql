-- =====================================================================
-- FoodConnect - 07 - Renovação dos dados de demonstração
-- Problema: a lista de excedentes só mostra lotes com validade futura, então
-- os dados de teste vencem com o tempo e a tela fica vazia.
-- Solução: o procedimento sp_renovar_demo() marca os lotes vencidos e cadastra
-- lotes novos com validade a partir do dia em que é executado. Rodar de novo no
-- mesmo dia não duplica nada. Uso:  CALL sp_renovar_demo();
-- =====================================================================
USE foodconnect_db;

DROP PROCEDURE IF EXISTS sp_renovar_demo;
DELIMITER $$
CREATE PROCEDURE sp_renovar_demo()
BEGIN
    CALL sp_atualizar_vencidos();

    IF (SELECT COUNT(*) FROM excedente
         WHERE observacoes LIKE 'Lote de demonstração%'
           AND DATE(data_cadastro) = CURDATE()) = 0 THEN

        INSERT INTO excedente
            (id_estabelecimento, id_alimento, quantidade, quantidade_disponivel, data_validade, data_cadastro, status, observacoes)
        VALUES
        (1, 1, 15.00, 15.00, CURDATE() + INTERVAL 4 DAY, NOW() - INTERVAL 5 HOUR, 'disponivel', 'Lote de demonstração: sobra do turno da manhã'),
        (1, 2, 12.00, 12.00, CURDATE() + INTERVAL 5 DAY, NOW() - INTERVAL 4 HOUR, 'disponivel', 'Lote de demonstração'),
        (2, 3, 30.00, 30.00, CURDATE() + INTERVAL 4 DAY, NOW() - INTERVAL 3 HOUR, 'disponivel', 'Lote de demonstração: retirar até 21h'),
        (2, 3, 20.00, 20.00, CURDATE() + INTERVAL 5 DAY, NOW() - INTERVAL 2 HOUR, 'disponivel', 'Lote de demonstração'),
        (3, 4, 25.00, 25.00, CURDATE() + INTERVAL 7 DAY, NOW() - INTERVAL 6 HOUR, 'disponivel', 'Lote de demonstração: maduras, boas para consumo'),
        (3, 5, 18.00, 18.00, CURDATE() + INTERVAL 6 DAY, NOW() - INTERVAL 3 HOUR, 'disponivel', 'Lote de demonstração'),
        (3, 6, 40.00, 40.00, CURDATE() + INTERVAL 5 DAY, NOW() - INTERVAL 2 HOUR, 'disponivel', 'Lote de demonstração: validade curta'),
        (1, 1,  9.00,  9.00, CURDATE() + INTERVAL 8 DAY, NOW() - INTERVAL 1 HOUR, 'disponivel', 'Lote de demonstração');
    END IF;

    CALL sp_gerar_previsoes();
END$$
DELIMITER ;

CALL sp_renovar_demo();

SELECT COUNT(*) AS lotes_disponiveis FROM vw_excedentes_disponiveis;
