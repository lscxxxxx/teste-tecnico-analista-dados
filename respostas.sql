/* ============================================================
   Teste Técnico - Analista de Dados Júnior
   Parte 1 - SQL Server
   ============================================================ */


-- ============================================================
-- Questão 1
-- Liste todos os clientes ativos, ordenados por cidade.
-- ============================================================

SELECT *
FROM Cliente
WHERE Ativo = 1
ORDER BY Cidade;


-- ============================================================
-- Questão 2
-- Quantos pedidos existem por status? Retorne o status e a
-- contagem de pedidos.
-- ============================================================

SELECT
    Status,
    COUNT(*) AS QuantPedidos
FROM Pedido
GROUP BY Status;


-- ============================================================
-- Questão 3
-- Traga o valor total (Quantidade x ValorUnit) de cada pedido
-- faturado, junto com o nome do cliente. Ordene do maior para
-- o menor total.
-- ============================================================

SELECT
    p.PedidoID,
    c.Nome,
    SUM(i.Quantidade * i.ValorUnit) AS ValorPedido
FROM ItemPedido AS i
JOIN Pedido AS p ON p.PedidoID = i.PedidoID
JOIN Cliente AS c ON c.ClienteID = p.ClienteID
WHERE p.Status = 'Faturado'
GROUP BY
    p.PedidoID,
    c.Nome
ORDER BY ValorPedido DESC;


-- ============================================================
-- Questão 4
-- Traga o faturamento total por cliente, incluindo clientes
-- que nunca tiveram pedido faturado (estes devem aparecer no
-- resultado com total 0 ou NULL).
--
-- O filtro Status = 'Faturado' fica na condição do JOIN, e não
-- no WHERE. Colocar no WHERE transformaria o LEFT JOIN em um
-- INNER JOIN na prática, e os clientes sem pedido faturado
-- desapareceriam do resultado.
-- ============================================================

SELECT
    c.Nome,
    COALESCE(SUM(i.Quantidade * i.ValorUnit), 0) AS FaturamentoTotal
FROM Cliente AS c
LEFT JOIN Pedido AS p
    ON p.ClienteID = c.ClienteID
    AND p.Status = 'Faturado'
LEFT JOIN ItemPedido AS i
    ON i.PedidoID = p.PedidoID
GROUP BY c.Nome;


-- ============================================================
-- Questão 5
-- Para cada cliente, traga apenas o pedido faturado mais
-- recente: data do pedido e valor total dele. Se um cliente
-- tem vários pedidos faturados, deve aparecer somente o último.
--
-- Optei por ROW_NUMBER() OVER (PARTITION BY ClienteID ORDER BY
-- DataPedido DESC) em vez de MAX(DataPedido), porque o MAX
-- sozinho não garante o valor correspondente àquela data sem
-- um segundo JOIN -- o ROW_NUMBER resolve isso em uma única
-- passada.
-- ============================================================

WITH PedidoTotal AS (
    SELECT
        p.PedidoID,
        p.ClienteID,
        p.DataPedido,
        SUM(i.Quantidade * i.ValorUnit) AS ValorTotal
    FROM Pedido AS p
    JOIN ItemPedido AS i ON i.PedidoID = p.PedidoID
    WHERE p.Status = 'Faturado'
    GROUP BY
        p.PedidoID,
        p.ClienteID,
        p.DataPedido
),
Ranqueado AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY ClienteID ORDER BY DataPedido DESC) AS rn
    FROM PedidoTotal
)
SELECT
    c.Nome,
    r.DataPedido,
    r.ValorTotal
FROM Ranqueado AS r
JOIN Cliente AS c ON c.ClienteID = r.ClienteID
WHERE r.rn = 1;


-- ============================================================
-- Questão 6
-- A query abaixo deveria retornar o faturamento por cliente,
-- mas está errada, os totais saem inflados. Explique em um
-- comentário por que isso acontece e escreva a versão
-- corrigida.
--
-- SELECT c.Nome, SUM(i.Quantidade * i.ValorUnit) AS Total
-- FROM Cliente c
-- JOIN Pedido p ON p.ClienteID = c.ClienteID
-- JOIN ItemPedido i ON i.PedidoID = p.PedidoID
-- JOIN Pedido p2 ON p2.ClienteID = c.ClienteID
-- GROUP BY c.Nome;
--
-- O erro está no segundo JOIN com Pedido (p2), que não tem
-- nenhuma finalidade na query e não é usado em nenhum lugar do
-- SELECT ou do GROUP BY. Só serve para "juntar" novamente
-- todos os pedidos daquele cliente, criando um produto
-- cartesiano: para cada item de pedido (i), a query passa a
-- multiplicar a linha por TODOS os pedidos que aquele cliente
-- já fez (p2). Ou seja, se o cliente tem 2 pedidos, cada item
-- aparece 2 vezes na soma; se tem 3 pedidos, aparece 3 vezes --
-- daí o total "inflado".
-- ============================================================

-- Versão corrigida (removendo o JOIN redundante com p2):
SELECT
    c.Nome,
    SUM(i.Quantidade * i.ValorUnit) AS Total
FROM Cliente AS c
JOIN Pedido AS p ON p.ClienteID = c.ClienteID
JOIN ItemPedido AS i ON i.PedidoID = p.PedidoID
GROUP BY c.Nome;