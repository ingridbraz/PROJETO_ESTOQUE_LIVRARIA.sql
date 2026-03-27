-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Tempo de geração: 27/03/2026 às 01:02
-- Versão do servidor: 10.4.32-MariaDB
-- Versão do PHP: 8.0.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Banco de dados: `estoque`
--

DELIMITER $$
--
-- Procedimentos
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `proc_reajustar_preco` (IN `p_id_livro` INT, IN `p_porcentagem` DECIMAL(5,2))   BEGIN

    UPDATE Livros 
    SET preco = preco * (1 + (p_porcentagem / 100))
    WHERE id_livro = p_id_livro;
    

    SELECT CONCAT('Preço do livro ', p_id_livro, ' reajustado com sucesso!') AS Resultado;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Estrutura para tabela `itens_venda`
--

CREATE TABLE `itens_venda` (
  `id_item` int(11) NOT NULL,
  `id_venda` int(11) DEFAULT NULL,
  `id_livro` int(11) DEFAULT NULL,
  `quantidade` int(11) NOT NULL,
  `preco_unitario` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `itens_venda`
--

INSERT INTO `itens_venda` (`id_item`, `id_venda`, `id_livro`, `quantidade`, `preco_unitario`) VALUES
(2, 3, 6, 2, 25.50),
(3, 4, 3, 1, 85.00);

--
-- Acionadores `itens_venda`
--
DELIMITER $$
CREATE TRIGGER `tg_atualiza_estoque` AFTER INSERT ON `itens_venda` FOR EACH ROW BEGIN 
UPDATE Livros 
SET quantidade_estoque = quantidade_estoque - NEW.quantidade
WHERE id_livro = NEW.id_livro;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `tg_valida_estoque` BEFORE INSERT ON `itens_venda` FOR EACH ROW BEGIN
    DECLARE v_estoque_atual INT;


    SELECT quantidade_estoque INTO v_estoque_atual
    FROM livros
    WHERE id_livro = NEW.id_livro;

    IF NEW.quantidade > v_estoque_atual THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Venda Cancelada: Estoque insuficiente!';
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estrutura para tabela `livros`
--

CREATE TABLE `livros` (
  `id_livro` int(11) NOT NULL,
  `titulo` varchar(100) NOT NULL,
  `autor` varchar(100) NOT NULL,
  `preco` decimal(10,2) NOT NULL,
  `categorias` varchar(50) DEFAULT NULL,
  `quantidade_estoque` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `livros`
--

INSERT INTO `livros` (`id_livro`, `titulo`, `autor`, `preco`, `categorias`, `quantidade_estoque`) VALUES
(1, 'Harry Potter e a Pedra Filosofal', 'J.K. Rowling', 49.90, 'Fantasia', 25),
(2, 'O Senhor dos Anéis: A Sociedade do Anel', 'J.R.R. Tolkien', 65.00, 'Fantasia', 12),
(3, 'Código Limpo (Clean Code)', 'Robert C. Martin', 85.00, 'Tecnologia', 4),
(4, 'Os Sete Maridos de Evelyn Hugo', 'Taylor Jenkins Reid', 44.90, 'Drama', 30),
(5, 'O Hobbit', 'J.R.R. Tolkien', 39.90, 'Fantasia', 18),
(6, 'Orgulho e Preconceito', 'Jane Austen', 25.50, 'Romance Clássico', 1),
(7, 'Duna', 'Frank Herbert', 55.00, 'Ficção Científica', 4),
(8, 'Memórias Póstumas de Brás Cubas', 'Machado de Assis', 30.00, 'Literatura Brasileira', 10),
(9, 'A Garota do Lago', 'Charlie Donlea', 19.90, 'Suspense', 50),
(10, 'It: A Coisa', 'Stephen King', 72.00, 'Terror', 2);

-- --------------------------------------------------------

--
-- Estrutura para tabela `vendas`
--

CREATE TABLE `vendas` (
  `id_venda` int(11) NOT NULL,
  `data_venda` datetime DEFAULT current_timestamp(),
  `total_venda` decimal(10,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `vendas`
--

INSERT INTO `vendas` (`id_venda`, `data_venda`, `total_venda`) VALUES
(1, '2026-03-26 20:53:06', 51.00),
(2, '2026-03-26 20:56:17', 51.00),
(3, '2026-03-26 20:58:20', 51.00),
(4, '2026-03-26 20:58:53', 85.00);

-- --------------------------------------------------------

--
-- Estrutura stand-in para view `v_estoque_baixo`
-- (Veja abaixo para a visão atual)
--
CREATE TABLE `v_estoque_baixo` (
`id_livro` int(11)
,`Livro` varchar(100)
,`Autor` varchar(100)
,`Quantidade Atual` int(11)
,`Categoria` varchar(50)
);

-- --------------------------------------------------------

--
-- Estrutura stand-in para view `v_resumo_vendas`
-- (Veja abaixo para a visão atual)
--
CREATE TABLE `v_resumo_vendas` (
`Título do Livro` varchar(100)
,`Valor Total Gerado` decimal(20,2)
);

-- --------------------------------------------------------

--
-- Estrutura para view `v_estoque_baixo`
--
DROP TABLE IF EXISTS `v_estoque_baixo`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_estoque_baixo`  AS SELECT `livros`.`id_livro` AS `id_livro`, `livros`.`titulo` AS `Livro`, `livros`.`autor` AS `Autor`, `livros`.`quantidade_estoque` AS `Quantidade Atual`, `livros`.`categorias` AS `Categoria` FROM `livros` WHERE `livros`.`quantidade_estoque` < 5 ;

-- --------------------------------------------------------

--
-- Estrutura para view `v_resumo_vendas`
--
DROP TABLE IF EXISTS `v_resumo_vendas`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_resumo_vendas`  AS SELECT `l`.`titulo` AS `Título do Livro`, `iv`.`quantidade`* `iv`.`preco_unitario` AS `Valor Total Gerado` FROM (`itens_venda` `iv` join `livros` `l` on(`iv`.`id_livro` = `l`.`id_livro`)) ;

--
-- Índices para tabelas despejadas
--

--
-- Índices de tabela `itens_venda`
--
ALTER TABLE `itens_venda`
  ADD PRIMARY KEY (`id_item`),
  ADD KEY `id_venda` (`id_venda`),
  ADD KEY `id_livro` (`id_livro`);

--
-- Índices de tabela `livros`
--
ALTER TABLE `livros`
  ADD PRIMARY KEY (`id_livro`);

--
-- Índices de tabela `vendas`
--
ALTER TABLE `vendas`
  ADD PRIMARY KEY (`id_venda`);

--
-- AUTO_INCREMENT para tabelas despejadas
--

--
-- AUTO_INCREMENT de tabela `itens_venda`
--
ALTER TABLE `itens_venda`
  MODIFY `id_item` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de tabela `livros`
--
ALTER TABLE `livros`
  MODIFY `id_livro` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT de tabela `vendas`
--
ALTER TABLE `vendas`
  MODIFY `id_venda` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- Restrições para tabelas despejadas
--

--
-- Restrições para tabelas `itens_venda`
--
ALTER TABLE `itens_venda`
  ADD CONSTRAINT `itens_venda_ibfk_1` FOREIGN KEY (`id_venda`) REFERENCES `vendas` (`id_venda`),
  ADD CONSTRAINT `itens_venda_ibfk_2` FOREIGN KEY (`id_livro`) REFERENCES `livros` (`id_livro`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
