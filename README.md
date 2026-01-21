Prolog Sudoku Solver
Este projeto é um solucionador de Sudoku escrito em Prolog. Ele resolve grelhas de vários tamanhos (ex: 4x4, 9x9) utilizando lógica recursiva.

1. Aceder ao Ambiente Prolog
Abre o browser e vai ao site oficial do editor online:

🔗 SWI-Prolog for SHaring (SWISH)

2. Configurar o Código
Ao entrar no site, verás um botão azul ou um menu. Clica em "Program".

Apaga tudo o que lá estiver e cola todo o código do Sudoku que tens.

3. Executar o Solucionador
Olha para o canto inferior direito do ecrã. Verás uma caixa que diz: ?- Type a query and press Enter

Escolhe um dos exemplos abaixo, cola nessa caixa e carrega CNTRL-ENTER (ou no botão Run).

Exemplos de Teste
Exemplo 1: Sudoku Pequeno (4x4)

Prolog

sudoku([[0, 2, 4, 0],[1, 0, 0, 3],[4, 0, 0, 2],[0, 1, 3, 0]], Solucao).

Exemplo 2: Sudoku Clássico (9x9)

Prolog

sudoku([[0, 0, 0, 2, 6, 0, 7, 0, 1],[6, 8, 0, 0, 7, 0, 0, 9, 0],[1, 9, 0, 0, 0, 4, 5, 0, 0],[8, 2, 0, 1, 0, 0, 0, 4, 0],[0, 0, 4, 6, 0, 2, 9, 0, 0],[0, 5, 0, 0, 0, 3, 0, 2, 8],[0, 0, 9, 3, 0, 0, 0, 7, 4],[0, 4, 0, 0, 5, 0, 0, 3, 6],[7, 0, 3, 0, 1, 8, 0, 0, 0]], Solucao).
