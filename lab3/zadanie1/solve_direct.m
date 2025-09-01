function [A,b,L,U,P,y,x,r_norm,t_factorization,t_substitution,t_direct] = ...
        solve_direct()
% A, b - macierz i wektor z równania macierzowego A * x = b
% L - macierz trójkątna dolna pochodząca z wywołania [L,U,P] = lu(A);
% U - macierz trójkątna górna
% P - macierz permutacji
% y - wektor pomocniczy y=L\(P*b)
% x - wektor rozwiązania
% r_norm - norma residuum: norm(A*x-b)
% t_factorization - czas faktoryzacji macierzy A (czas działania funkcji lu)
% t_substitution - czas wyznaczenia rozwiązań równań z macierzami trójkątnymi L i U
% t_direct - czas wyznaczenia rozwiąznia równania macierzowego metodą LU

N = randi([5000, 9000]);

[A,b] = generate_matrix(N);

  % Pomiar czasu faktoryzacji LU
tic;
[L,U,P]= lu(A);
t_factorization = toc;

 % Pomiar czasu podstawienia w przód i wstecz
 tic;
 y = mldivide(L,P*b);
 x = mldivide(U, y);
 t_direct = toc;

 % Ogólny czas 
t_substitution = t_direct + t_factorization;


 % Obliczy normę residuum
 r_norm = norm(A*x-b);

 % Generowanie grafiku 
 r=[t_direct, t_factorization, t_substitution]; 
 bar(r);
  title('Czas obliczeń metodą LU');
    xlabel('Etapy');
    ylabel('Czas [s]');
    xticklabels({'Całkowity', 'Faktoryzacja', 'Podstawienia'});

 % Zapis wykresu do pliku
    print('zadanie1.png', '-dpng');


end 