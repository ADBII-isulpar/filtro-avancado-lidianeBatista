-- phpMyAdmin SQL Dump
-- version 5.2.2
-- https://www.phpmyadmin.net/
--
-- Host: mysql
-- Tempo de geração: 11/11/2025 às 00:39
-- Versão do servidor: 8.0.43
-- Versão do PHP: 8.2.29

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Banco de dados: `lidiane_db`
--

DELIMITER $$
--
-- Procedimentos
--
CREATE DEFINER=`lidiane`@`%` PROCEDURE `sp_registrar_emprestimo` (IN `p_id_livro` INT, IN `p_nome_aluno` VARCHAR(100), IN `p_quantidade` INT)   BEGIN
    DECLARE v_exemplares INT;

    -- Verifica se o livro existe e obtém a quantidade disponível
    SELECT exemplares_disponiveis INTO v_exemplares
    FROM livros
    WHERE id_livro = p_id_livro;

    -- Caso o livro não exista
    IF v_exemplares IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Livro não encontrado!';

    -- Caso não haja exemplares suficientes
    ELSEIF v_exemplares < p_quantidade THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Exemplares insuficientes para o empréstimo!';

    -- Caso contrário, registra o empréstimo
    ELSE
        INSERT INTO emprestimos (id_livro, nome_aluno, quantidade_emprestada)
        VALUES (p_id_livro, p_nome_aluno, p_quantidade);
    END IF;
END$$

CREATE DEFINER=`lidiane`@`%` PROCEDURE `sp_registrar_venda` (IN `p_id_produto` INT, IN `p_quantidade` INT)   BEGIN
    DECLARE v_estoque_atual INT;

    -- Verifica o estoque do produto
    SELECT quantidade_estoque INTO v_estoque_atual
    FROM produtos
    WHERE id_produto = p_id_produto;

    -- Caso o produto não exista
    IF v_estoque_atual IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Produto não encontrado!';

    -- Caso o estoque seja insuficiente
    ELSEIF v_estoque_atual < p_quantidade THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Estoque insuficiente para a venda!';

    -- Caso contrário, registra a venda
    ELSE
        INSERT INTO vendas (id_produto, quantidade_vendida)
        VALUES (p_id_produto, p_quantidade);
    END IF;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Estrutura para tabela `emprestimos`
--

CREATE TABLE `emprestimos` (
  `id_emprestimo` int NOT NULL,
  `id_livro` int NOT NULL,
  `nome_aluno` varchar(100) NOT NULL,
  `data_emprestimo` datetime DEFAULT CURRENT_TIMESTAMP,
  `quantidade_emprestada` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `emprestimos`
--

INSERT INTO `emprestimos` (`id_emprestimo`, `id_livro`, `nome_aluno`, `data_emprestimo`, `quantidade_emprestada`) VALUES
(1, 1, 'Maria Silva', '2025-11-11 00:38:28', 1),
(2, 2, 'João Souza', '2025-11-11 00:38:28', 2);

--
-- Acionadores `emprestimos`
--
DELIMITER $$
CREATE TRIGGER `trg_after_insert_emprestimo` AFTER INSERT ON `emprestimos` FOR EACH ROW BEGIN
    -- Atualiza o número de exemplares disponíveis
    UPDATE livros
    SET exemplares_disponiveis = exemplares_disponiveis - NEW.quantidade_emprestada
    WHERE id_livro = NEW.id_livro;

    -- Registra o evento no log
    INSERT INTO log_emprestimos (id_emprestimo, id_livro, nome_aluno, observacao)
    VALUES (NEW.id_emprestimo, NEW.id_livro, NEW.nome_aluno, 'Empréstimo registrado e exemplares atualizados.');
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estrutura para tabela `livros`
--

CREATE TABLE `livros` (
  `id_livro` int NOT NULL,
  `titulo` varchar(150) NOT NULL,
  `autor` varchar(100) DEFAULT NULL,
  `exemplares_disponiveis` int NOT NULL,
  `ano_publicacao` int DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `livros`
--

INSERT INTO `livros` (`id_livro`, `titulo`, `autor`, `exemplares_disponiveis`, `ano_publicacao`) VALUES
(1, 'Dom Casmurro', 'Machado de Assis', 4, 1899),
(2, 'O Pequeno Príncipe', 'Antoine de Saint-Exupéry', 8, 1943),
(3, '1984', 'George Orwell', 7, 1949);

-- --------------------------------------------------------

--
-- Estrutura para tabela `log_emprestimos`
--

CREATE TABLE `log_emprestimos` (
  `id_log` int NOT NULL,
  `id_emprestimo` int DEFAULT NULL,
  `id_livro` int DEFAULT NULL,
  `nome_aluno` varchar(100) DEFAULT NULL,
  `data_registro` datetime DEFAULT CURRENT_TIMESTAMP,
  `observacao` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `log_emprestimos`
--

INSERT INTO `log_emprestimos` (`id_log`, `id_emprestimo`, `id_livro`, `nome_aluno`, `data_registro`, `observacao`) VALUES
(1, 1, 1, 'Maria Silva', '2025-11-11 00:38:28', 'Empréstimo registrado e exemplares atualizados.'),
(2, 2, 2, 'João Souza', '2025-11-11 00:38:28', 'Empréstimo registrado e exemplares atualizados.');

-- --------------------------------------------------------

--
-- Estrutura para tabela `log_vendas`
--

CREATE TABLE `log_vendas` (
  `id_log` int NOT NULL,
  `id_venda` int DEFAULT NULL,
  `id_produto` int DEFAULT NULL,
  `quantidade_vendida` int DEFAULT NULL,
  `data_registro` datetime DEFAULT CURRENT_TIMESTAMP,
  `observacao` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `log_vendas`
--

INSERT INTO `log_vendas` (`id_log`, `id_venda`, `id_produto`, `quantidade_vendida`, `data_registro`, `observacao`) VALUES
(1, 1, 1, 2, '2025-11-11 00:35:07', 'Venda registrada e estoque atualizado.'),
(2, 2, 2, 3, '2025-11-11 00:35:07', 'Venda registrada e estoque atualizado.');

-- --------------------------------------------------------

--
-- Estrutura para tabela `produtos`
--

CREATE TABLE `produtos` (
  `id_produto` int NOT NULL,
  `nome` varchar(100) NOT NULL,
  `quantidade_estoque` int NOT NULL,
  `preco` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `produtos`
--

INSERT INTO `produtos` (`id_produto`, `nome`, `quantidade_estoque`, `preco`) VALUES
(1, 'Teclado Mecânico', 8, 250.00),
(2, 'Mouse Gamer', 12, 120.00),
(3, 'Monitor 24\"', 8, 950.00);

-- --------------------------------------------------------

--
-- Estrutura para tabela `vendas`
--

CREATE TABLE `vendas` (
  `id_venda` int NOT NULL,
  `id_produto` int NOT NULL,
  `quantidade_vendida` int NOT NULL,
  `data_venda` datetime DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `vendas`
--

INSERT INTO `vendas` (`id_venda`, `id_produto`, `quantidade_vendida`, `data_venda`) VALUES
(1, 1, 2, '2025-11-11 00:35:07'),
(2, 2, 3, '2025-11-11 00:35:07');

--
-- Acionadores `vendas`
--
DELIMITER $$
CREATE TRIGGER `trg_after_insert_venda` AFTER INSERT ON `vendas` FOR EACH ROW BEGIN
    -- Atualiza o estoque do produto
    UPDATE produtos
    SET quantidade_estoque = quantidade_estoque - NEW.quantidade_vendida
    WHERE id_produto = NEW.id_produto;

    -- Registra o evento no log
    INSERT INTO log_vendas (id_venda, id_produto, quantidade_vendida, observacao)
    VALUES (NEW.id_venda, NEW.id_produto, NEW.quantidade_vendida, 'Venda registrada e estoque atualizado.');
END
$$
DELIMITER ;

--
-- Índices para tabelas despejadas
--

--
-- Índices de tabela `emprestimos`
--
ALTER TABLE `emprestimos`
  ADD PRIMARY KEY (`id_emprestimo`);

--
-- Índices de tabela `livros`
--
ALTER TABLE `livros`
  ADD PRIMARY KEY (`id_livro`);

--
-- Índices de tabela `log_emprestimos`
--
ALTER TABLE `log_emprestimos`
  ADD PRIMARY KEY (`id_log`);

--
-- Índices de tabela `log_vendas`
--
ALTER TABLE `log_vendas`
  ADD PRIMARY KEY (`id_log`);

--
-- Índices de tabela `produtos`
--
ALTER TABLE `produtos`
  ADD PRIMARY KEY (`id_produto`);

--
-- Índices de tabela `vendas`
--
ALTER TABLE `vendas`
  ADD PRIMARY KEY (`id_venda`);

--
-- AUTO_INCREMENT para tabelas despejadas
--

--
-- AUTO_INCREMENT de tabela `emprestimos`
--
ALTER TABLE `emprestimos`
  MODIFY `id_emprestimo` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de tabela `livros`
--
ALTER TABLE `livros`
  MODIFY `id_livro` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de tabela `log_emprestimos`
--
ALTER TABLE `log_emprestimos`
  MODIFY `id_log` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de tabela `log_vendas`
--
ALTER TABLE `log_vendas`
  MODIFY `id_log` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de tabela `produtos`
--
ALTER TABLE `produtos`
  MODIFY `id_produto` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de tabela `vendas`
--
ALTER TABLE `vendas`
  MODIFY `id_venda` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
