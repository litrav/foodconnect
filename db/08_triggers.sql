-- =====================================================================
-- FoodConnect - Entrega final
-- 08 - Triggers: auditoria e regras de negócio dentro do banco
-- Rodar com o usuário administrador (precisa do privilégio TRIGGER).
-- =====================================================================
USE foodconnect_db;

-- Tabela de auditoria: guarda quem mudou o quê no excedente e quando.
-- Não tem FK de propósito: o histórico precisa sobreviver a qualquer limpeza.
CREATE TABLE IF NOT EXISTS auditoria_excedente (
    id_auditoria  BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_excedente  INT          NOT NULL,
    campo         VARCHAR(30)  NOT NULL,
    valor_antigo  VARCHAR(30),
    valor_novo    VARCHAR(30),
    usuario_bd    VARCHAR(100) NOT NULL,
    data_hora     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY idx_auditoria_excedente (id_excedente, data_hora)
) ENGINE=InnoDB;

DELIMITER $$

-- 1) Auditoria: toda mudança de status ou de saldo do excedente é registrada.
--    USER() grava quem está conectado de fato (CURRENT_USER() mostraria o dono do trigger).
DROP TRIGGER IF EXISTS trg_excedente_auditoria $$
CREATE TRIGGER trg_excedente_auditoria AFTER UPDATE ON excedente
FOR EACH ROW
BEGIN
    IF NOT (OLD.status <=> NEW.status) THEN
        INSERT INTO auditoria_excedente (id_excedente, campo, valor_antigo, valor_novo, usuario_bd)
        VALUES (NEW.id_excedente, 'status', OLD.status, NEW.status, USER());
    END IF;
    IF NOT (OLD.quantidade_disponivel <=> NEW.quantidade_disponivel) THEN
        INSERT INTO auditoria_excedente (id_excedente, campo, valor_antigo, valor_novo, usuario_bd)
        VALUES (NEW.id_excedente, 'quantidade_disponivel', OLD.quantidade_disponivel, NEW.quantidade_disponivel, USER());
    END IF;
END $$

-- 2) Regra de negócio: uma doação nunca pode ser maior que o lote ofertado.
DROP TRIGGER IF EXISTS trg_doacao_valida_bi $$
CREATE TRIGGER trg_doacao_valida_bi BEFORE INSERT ON doacao
FOR EACH ROW
BEGIN
    DECLARE v_total DECIMAL(8,2);
    SELECT quantidade INTO v_total FROM excedente WHERE id_excedente = NEW.id_excedente;
    IF v_total IS NOT NULL AND NEW.quantidade > v_total THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Doação maior que a quantidade do excedente';
    END IF;
END $$

-- 3) Ciclo de vida da doação: preenche a data da retirada e impede
--    que uma doação já encerrada volte a ficar aberta.
DROP TRIGGER IF EXISTS trg_doacao_status_bu $$
CREATE TRIGGER trg_doacao_status_bu BEFORE UPDATE ON doacao
FOR EACH ROW
BEGIN
    IF OLD.status IN ('retirada', 'cancelada') AND NEW.status <> OLD.status THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Doação encerrada não pode mudar de status';
    END IF;
    IF NEW.status = 'retirada' AND NEW.data_retirada IS NULL THEN
        SET NEW.data_retirada = NOW();
    END IF;
END $$

-- 4) Doação é registro histórico: não se apaga, cancela-se.
DROP TRIGGER IF EXISTS trg_doacao_sem_delete_bd $$
CREATE TRIGGER trg_doacao_sem_delete_bd BEFORE DELETE ON doacao
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Doação não pode ser apagada: use o status cancelada';
END $$

-- 5) Padroniza o e-mail (minúsculas, sem espaços) para o UNIQUE funcionar de verdade.
DROP TRIGGER IF EXISTS trg_usuario_email_bi $$
CREATE TRIGGER trg_usuario_email_bi BEFORE INSERT ON usuario
FOR EACH ROW
BEGIN
    SET NEW.email = LOWER(TRIM(NEW.email));
END $$

DROP TRIGGER IF EXISTS trg_usuario_email_bu $$
CREATE TRIGGER trg_usuario_email_bu BEFORE UPDATE ON usuario
FOR EACH ROW
BEGIN
    SET NEW.email = LOWER(TRIM(NEW.email));
END $$

DELIMITER ;
