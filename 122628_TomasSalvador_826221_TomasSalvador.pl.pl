num_between(N, L, H) :-     % verifica se N esta entre L e H
    N >= L, N =< H.

my_length([], 0).   % verifica se a lista está vazia
my_length([_|T], N) :-  
    my_length(T, N1), N is N1+1. %nao ve o primeiro numero e itera um ao N, depois chama recursivamente ate a lista estar vazia

unique([]).     % verifica se a lista está vazia
unique([0|T]) :-    % ignora zeros
    unique(T).  
unique([H|T]) :-    % verifica se a lista nao tem duplicados
    H \= 0, \+ member(H, T), unique(T).

get_column(Grid, Index, Column) :-
    findall(X, (member(Row, Grid), nth(Index, Row, X)), Column). %escolhe o Index pedido de todas as linhas e guarda na Column como se fosse uma linha

nth(0, [H|_], H).  %retorna o primeiro elemento
nth(N, [_|T], X) :- 
    N1 is N-1, nth(N1, T, X).  %retira 1 do N e chama recursivamente ate chegar ao N pedido

validate_row(Row) :-
    my_length(Row, L), num_between(L, 1, L), unique(Row). %verifica se a linha tem o tamanho certo e nao tem numeros duplicados

validate_all_rows([]).
validate_all_rows([Row|Rest]) :-
    validate_row(Row), validate_all_rows(Rest). %valida todas as linhas

validate_column(Grid, Index) :-
    get_column(Grid, Index, Row), validate_row(Row). %valida a coluna apos a transformar em linha

validate_all_columns(_, Size, Size). % quando a coluna for do tamanha do sudoku para
validate_all_columns(Grid, ColIndex, Size) :-
    ColIndex < Size, %coluna tem q ser menor q o tamanho do sudoku
    validate_column(Grid, ColIndex), ColIndex1 is ColIndex+1, validate_all_columns(Grid, ColIndex1, Size). %valida a coluna apos a transformar em linha e chama recursivamente para validar o resto


validate_box(Grid, X, Y, Size) :-
    box_numbers(Grid, Y, X, Size, Box), %transforma a caixa em uma lista
    validate_row(Box). %valida a caixa

validate_all_boxes(Grid, X, Y, Size) :-
    Y < sqrt(Size), %enquanto Y for menor q o tamanho da caixa
    validate_box(Grid, X, Y, Size), %valida a caixa
    Y1 is Y+1, validate_all_boxes(Grid, X, Y1, Size). %valida a proxima caixa
validate_all_boxes(Grid, X, Y, Size) :-
    X < sqrt(Size), %quando Y for maior q o tamanho da caixa e X for menor q o tamanho da caixa
    Y1 is 0, %reseta o Y
    X1 is X+1, validate_all_boxes(Grid, X1, Y1, Size). %valida as proximas caixas dessa linha
validate_all_boxes(_, Size, Size, _). %quando Y e X forem maiores ou iguais q o tamanho da caixa

validate_Grid(Grid, GridSize) :- 
    validate_all_rows(Grid), %valida todas as linhas
    validate_all_columns(Grid, 0, GridSize), %valida todas as colunas
	validate_all_boxes(Grid, 0, 0, GridSize). %valida todas as caixas

place_numb(Grid, Row, Column, Num, NewGrid) :-
    nth(Row, Grid, Row1),  %encontra a posicao a ser subsituida
    replace(Column, Row1, Num, Row2), replace(Row, Grid, Row2, NewGrid). %substitui o numero encontrado

replace(0, [_|T], Num, [Num|T]).
replace(N, [H|T], Num, [H|T1]) :- N > 0, N1 is N-1, replace(N1, T, Num, T1). %na lista T substitui o N pelo Num e cria uma nova lista

next_zero(Grid, Row, Col, Size, Row0, Col0) :- % encontra o proximo 0 e guarda na Row0 e Col0
    Row < Size, Col < Size, %Row e Col nao podem ser maiores que o tamanho do sudoku
    nth(Row, Grid, CurrentRow), %encontra a linha atual
    (nth(Col, CurrentRow, 0), Row0 is Row, Col0 is Col; %encontra o 0 na linha
    Col1 is Col+1, next_0(Grid, Row, Col1, Size, Row0, Col0); %se nao encontrou o 0 na colunha passa pra proxima
    Row1 is Row+1, next_0(Grid, Row1, Col, Size, Row0, Col0)). %se nao encontrou 0 na linha passa pra proxima

has_zero([H|_]) :-
    member(0, H). %verifica se o pimero elemento da lista tem 0
has_zero([H|T]) :-
    \+ member(0, H), %se nao tiver 0 na linha
    has_zero(T). %passa para a linha seguinte

next_0(Grid, Row, Col, Size, Row0, Col0) :- % encontra o proximo 0 e guarda na Row0 e Col0
    Row < Size,
    Col < Size, %Row e Col nao podem ser maiores que o tamanho do sudoku
    nth(Row, Grid, CurrentRow), %encontra a linha atual
    nth(Col, CurrentRow, 0),%encontra o 0 na linha e guarda em Col
    Row0 is Row, %o outpout é igual ao input
    Col0 is Col. %o outpout é igual ao input
next_0(Grid, Row, Col, Size, Row0, Col0):-
    Row < Size,
    Col < Size, %Row e Col nao podem ser maiores que o tamanho do sudoku
    nth(Row, Grid, CurrentRow), %encontra a linha atual
    \+ nth(Col, CurrentRow, 0), %nao encontra o 0 na linha
    Col1 is Col+1, %passa para a proxima coluna
    next_0(Grid, Row, Col1, Size, Row0, Col0).
next_0(Grid, Row, Col, Size, Row0, Col0):-
    Row1 is Row+1, %passa para a proxima linha se o resto falhar
    Col is 0, %reseta a coluna
    next_0(Grid, Row1, Col, Size, Row0, Col0). %se nao encontrou 0 na linha passa pra proxima

sudoku(Grid, SolvedGrid) :-
    \+ has_zero(Grid), %se nao tiver 0 na Matriz
    SolvedGrid = Grid. %retorna a Matriz
sudoku(Grid, SolvedGrid) :-
    my_length(Grid, Size),
    best_0(Grid, 0, 0, Size, Row, Col), %encontra o 0 com menos possibilidades e guarda na Row e Col
    best_numbers(Grid, Row, Col, Size, Numbers), %cria uma lista com os numeros que podem ser colocados
    member(Num, Numbers), %Garante que Num nao existe na linha, coluna ou box
    place_numb(Grid, Row, Col, Num, NewGrid), %substitui o 0 pelo Num
    validate_Grid(NewGrid, Size), %valida a Matriz
    sudoku(NewGrid, SolvedGrid). 

row_numbers(Grid, Row, RowNumbers) :-
    nth(Row, Grid, Row1), % encontra a linha
    findall(N, (member(N, Row1), N \= 0), RowNumbers). %retorna uma lista com os numeros da linha que nao sao 0

column_numbers(Grid, Column, ColumnNumbers) :-
    get_column(Grid, Column, Column1), %encontra a coluna
    findall(N, (member(N, Column1), N \= 0), ColumnNumbers). %retorna uma lista com os numeros da coluna que nao sao 0

box_numbers(Grid, Row, Col, Size, Existing) :-
    BoxSize is integer(sqrt(Size)), % diz nos quantas boxes tem cada linha e qual o tamanho das mesmas
    NumberRowCol is BoxSize-1, %assim comeca no 0 e acaba no 2 em vez de 1 a 3
    StartRow is (Row // BoxSize) * BoxSize, 
    StartCol is (Col // BoxSize) * BoxSize,
    % (Row // BoxSize) transforma o sudoku de, por ex 9x9 em 3x3 ( apenas as boxes contam ), depois ao fazer * BoxSize, diz nos qual a primeira linha da Box no sudoku 9x9
    % o mesmo para as colunas
    % por ex, num sudoku 9x9, escolhemos a linha 2 e a coluna 1( ambas de 0 a 8). Ao fazer Row//BoxSize, 2//3=0, dá as boxes do topo(se desse 1 seria das do meio e 2 as de baixo), que depois ao fazer *BoxSize, 0*3, diz nos qual a linha real do sudoku em que comeca a box, neste caso a 0.
    % Depois nas colunas é igual, 1//3=0, ou seja sao as boxes da esquerda (se desse 1 seria as do meio e 2 as da direita), que ao fazer 0*3 dá 0, e esta é a coluna real em q comeca a box, ou seja a box começa na linha 0 e na coluna 0
    findall(X, (generate_numbers(0, NumberRowCol, I), generate_numbers(0, NumberRowCol, J), %encontra os indices da box
         R is StartRow + I, C is StartCol + J, %encontra a linha e a coluna da box
         nth(R, Grid, RowData), nth(C, RowData, X)), Existing). %encontra os numeros da box
         
numbers( H, H, [H]).
numbers( L, H, [L|R]) :-
    L < H, %o L tem q ser menor q o R
    N is L + 1, % O N é um numero acima do L
    numbers( N, H, R). % coloca o N uma posicao a frente do L até o L ser igual ao H

generate_numbers(H, T, H).
generate_numbers(H, T, I) :-
    H < T, %o H tem q ser menor q o T
    H1 is H+1, %o H1 tem q ser um numero acima do H
    generate_numbers(H1, T, I). %coloca o H1 uma posicao a frente do H até o H ser igual ao T

count_numbers([], 0).
count_numbers([_|T], Num) :-
    count_numbers(T, Num1), %conta quantos numeros podem ser colocados
    Num is Num1+1. %adiciona 1 ao numero de numeros
    

best_numbers(Grid, Row, Col, Size, Numbers) :-
    numbers(1, Size, Num), %cria uma lista de numeros
    row_numbers(Grid, Row, RowNumbers), %cria uma lista com os numeros da linha
    column_numbers(Grid, Col, ColumnNumbers), % cria uma lista com os numeros da coluna
    box_numbers(Grid, Row, Col, Size, BoxNumbers), % cria uma lista com os numeros da caixa correspondente
    findall(N, (member(N, Num), \+ member(N, RowNumbers), \+ member( N, ColumnNumbers), \+ member(N, BoxNumbers)), Numbers).
        %o numero tem q tar na lista criada, mas nao pode tar nas outras

best_0(Grid, Row, Col, Size, Row0, Col0) :- 
    next_0(Grid, Row, Col, Size, Row0, Col0), %encontra o proximo 0 e guarda na Row0 e Col0
    best_numbers(Grid, Row0, Col0, Size, Numbers), %cria uma lista com os numeros que podem ser colocados
    count_numbers(Numbers, Num), %conta quantos numeros podem ser colocados
    Num < 2. %se tiver menos de 2 numeros que podem ser colocados escolhe esse 0