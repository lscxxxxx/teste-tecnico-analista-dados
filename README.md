# Teste Técnico — Analista de Dados Júnior

Este repositório contém as duas entregas do teste técnico: as respostas em SQL (`respostas.sql`) e a tela de cadastro de não conformidade (`nao_conformidade.html`).

## Parte 1 — SQL Server

### Decisões tomadas

- **Questões 1 e 2**: resolvidas com `WHERE` e `GROUP BY` diretos, sem maiores decisões a destacar.
- **Questão 3**: junto com o total por pedido, o `SELECT` também traz `c.Nome` e `p.PedidoID`. Como essas colunas não estão em uma função de agregação, elas precisam aparecer no `GROUP BY` — diferente de bancos que fazem inferência de dependência funcional, o SQL Server exige que toda coluna não agregada do `SELECT` esteja explicitamente no agrupamento.
- **Questão 4**: usei `LEFT JOIN` a partir de `Cliente`, com o filtro `Status = 'Faturado'` na própria condição do `JOIN`, e não no `WHERE`. Colocar o filtro no `WHERE` transformaria o `LEFT JOIN` em um `INNER JOIN` na prática, e os clientes sem pedido faturado desapareceriam do resultado. Usei `COALESCE` para exibir `0` no lugar de `NULL`.
- **Questão 5**: precisei do pedido faturado mais recente por cliente. Optei por `ROW_NUMBER() OVER (PARTITION BY ClienteID ORDER BY DataPedido DESC)` em vez de `MAX(DataPedido)`, porque o `MAX` sozinho não me garante o valor correspondente àquela data sem um segundo `JOIN` — o `ROW_NUMBER` resolve isso em uma única passada.
- **Questão 6**: identifiquei que o `JOIN` duplicado com a tabela `Pedido` (`p2`) criava um produto cartesiano — cada item de pedido era multiplicado pela quantidade de pedidos que o cliente tinha, inflando o total. A correção foi remover esse `JOIN` redundante, que não era usado em nenhum lugar da query.

### Dificuldades encontradas

Duas dificuldades principais:

1. Na Questão 4, eu sabia que resolver com `LEFT JOIN` e o filtro de `Status` na condição do `JOIN` (em vez do `WHERE`) garantiria que os clientes sem pedido faturado continuassem aparecendo no resultado — mas eles apareceriam com `NULL` no lugar do total. Eu não conhecia a função `COALESCE`, que resolve exatamente isso, substituindo o `NULL` por um valor padrão (no caso, `0`). Foi uma função nova para mim, aprendida durante o teste.
2. A Questão 5 foi a que exigiu mais esforço, com apoio de documentação e de IA. Eu sabia que precisava de uma consulta que calculasse o resultado por pedido, agrupasse isso em uma espécie de "tabela temporária" e, só então, filtrasse o que era pedido (o pedido mais recente de cada cliente) — mas precisei de ajuda para entender melhor como estruturar isso com `WITH` (CTE) e como garantir que o pedido retornado fosse, de fato, o de data mais recente para cada cliente.

### Como testar

1. Execute o script de criação das tabelas e inserts fornecido no enunciado em uma instância do SQL Server (Express ou similar).
2. Execute cada bloco de `respostas.sql` separadamente — as questões estão identificadas por comentários (`-- Questão 1`, `-- Questão 2` etc.).
3. Compare o resultado de cada query com o que é pedido no enunciado correspondente.

## Parte 2 — HTML / CSS / JavaScript

### Decisões tomadas

- **Layout**: o formulário fica sempre acima da lista de registros, conforme pedido no enunciado. Optei por um visual de "ficha de inspeção" (campos contornados, como um fieldset) por combinar com o contexto de não conformidade industrial.
- **CSS embutido**: todas as cores estão centralizadas em variáveis (`:root`), sem nenhum valor hexadecimal solto no restante do arquivo — facilita manter consistência visual.
- **Validação e reaproveitamento**: preferi trabalhar com variáveis diretas dos campos por ser um formulário pequeno, sem envio a servidor.
- **Melhorias além do pedido no enunciado**: adicionei a remoção do erro em tempo real (assim que o campo é corrigido, sem precisar clicar em Registrar de novo), uma mensagem de "nenhum registro" antes do primeiro cadastro, e uma linha extra abaixo de cada registro com a descrição completa e o nome do fornecedor — isso evita que a tabela principal fique poluída com um texto de tamanho variável.

### Dificuldades encontradas

A única dificuldade encontrada nesta parte foi escrever o HTML com o CSS e o JavaScript embutidos no mesmo arquivo. Entendo que, para os fins do teste, essa simplificação facilita a entrega e a avaliação. Ainda assim, na minha experiência, separar os arquivos de estilo e de comportamento costuma deixar o projeto mais organizado — e também seria uma boa oportunidade para demonstrar conhecimento sobre arquitetura e organização de um projeto front-end.

### Como testar

1. Abra `nao_conformidade.html` diretamente no navegador.
2. Clique em "Registrar" com o formulário vazio — todos os campos devem ficar com borda vermelha e mensagem de erro.
3. Preencha os campos aos poucos e observe os erros sumindo individualmente, conforme cada campo é corrigido.
4. Selecione "Fornecedor" no campo Origem — o campo "Nome do Fornecedor" deve aparecer (e desaparecer ao trocar para outra origem).
5. Registre uma não conformidade com gravidade "Alta" — a linha correspondente deve aparecer destacada em vermelho na tabela.
6. Confira se a data aparece no formato brasileiro (DD/MM/AAAA) e se a descrição (e o nome do fornecedor, quando aplicável) aparece na linha abaixo do registro.
7. Verifique se o formulário é limpo automaticamente após o registro, e se o console do navegador (F12) não exibe nenhum erro.
8. Abra as ferramentas de desenvolvedor do navegador (F12) e ative o modo de dispositivo móvel para conferir que o layout se adapta corretamente a telas menores.